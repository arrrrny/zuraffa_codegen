/// Offline-injectable GraphQL introspection client with detailed,
/// actionable errors.
///
/// Introspection failures NEVER surface as a silent `null` — the caller gets
/// an [IntrospectionException] naming the HTTP status, the GraphQL error
/// message + path (the specific field/type that failed), or the structural
/// problem with the response.
///
/// The transport is injectable ([IntrospectionTransport]) so tests and the
/// schema cache can serve committed fixtures without network access; the CLI
/// layer supplies the live transport. The client itself performs no I/O.
library;

import 'dart:convert';

/// One HTTP round-trip result of an introspection POST.
class IntrospectionResponse {
  const IntrospectionResponse(this.statusCode, this.body);

  /// The HTTP status code.
  final int statusCode;

  /// The raw response body.
  final String body;
}

/// Performs the introspection POST for [endpoint].
///
/// [headers] always contains at least `Content-Type: application/json`;
/// [query] is the introspection document text.
typedef IntrospectionTransport =
    Future<IntrospectionResponse> Function(
      Uri endpoint,
      Map<String, String> headers,
      String query,
    );

/// Raised for every introspection failure mode with a human-actionable
/// message. Carries the HTTP status (transport-level failures) and the raw
/// GraphQL error objects (server-reported failures).
class IntrospectionException implements Exception {
  IntrospectionException(this.message, {this.statusCode, this.graphqlErrors});

  /// Human-readable, actionable description of the failure.
  final String message;

  /// HTTP status code when the failure was transport-level.
  final int? statusCode;

  /// Raw GraphQL error objects reported by the server, if any.
  final List<Map<String, dynamic>>? graphqlErrors;

  @override
  String toString() => 'IntrospectionException: $message';
}

/// Fetches and validates an introspection result through an injected
/// transport.
class IntrospectionClient {
  IntrospectionClient({required this.transport});

  /// The injected transport performing the POST.
  final IntrospectionTransport transport;

  static const Set<String> _knownKinds = {
    'SCALAR',
    'OBJECT',
    'INTERFACE',
    'UNION',
    'ENUM',
    'INPUT_OBJECT',
    'LIST',
    'NON_NULL',
  };

  static const Set<String> _namedKinds = {
    'SCALAR',
    'OBJECT',
    'INTERFACE',
    'UNION',
    'ENUM',
    'INPUT_OBJECT',
  };

  /// The standard introspection document. It asks for `interfaces`,
  /// `possibleTypes` and input field defaults so the SDL printer and the
  /// diff engine see the full type graph.
  static const String introspectionQuery = '''
query IntrospectionQuery {
  __schema {
    queryType { name }
    mutationType { name }
    subscriptionType { name }
    types { ...FullType }
    directives {
      name
      description
      locations
      args { ...InputValue }
    }
  }
}

fragment TypeRef on __Type {
  kind
  name
  ofType {
    kind
    name
    ofType {
      kind
      name
      ofType {
        kind
        name
        ofType {
          kind
          name
          ofType {
            kind
            name
            ofType {
              kind
              name
              ofType {
                kind
                name
              }
            }
          }
        }
      }
    }
  }
}

fragment InputValue on __InputValue {
  name
  description
  type { ...TypeRef }
  defaultValue
}

fragment FullType on __Type {
  kind
  name
  description
  fields(includeDeprecated: true) {
    name
    description
    args { ...InputValue }
    type { ...TypeRef }
    isDeprecated
    deprecationReason
  }
  inputFields {
    name
    description
    type { ...TypeRef }
    defaultValue
  }
  interfaces { ...TypeRef }
  enumValues(includeDeprecated: true) {
    name
    description
    isDeprecated
    deprecationReason
  }
  possibleTypes { ...TypeRef }
}
''';

  /// Fetches and validates an introspection result for [endpoint], returning
  /// the parsed `data` object (containing `__schema`).
  ///
  /// Throws [IntrospectionException] on every failure mode: non-200
  /// statuses, malformed JSON, server-reported GraphQL errors (message +
  /// path), missing `data`/`__schema`, missing query root, and unknown or
  /// unnamed type kinds.
  Future<Map<String, dynamic>> fetch(
    Uri endpoint, {
    Map<String, String>? headers,
  }) async {
    final requestHeaders = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?headers,
    };

    final response = await transport(
      endpoint,
      requestHeaders,
      introspectionQuery,
    );
    if (response.statusCode != 200) {
      throw IntrospectionException(
        'Endpoint $endpoint returned HTTP ${response.statusCode} '
        '(body: ${_truncate(response.body)}). Verify the URL points at a '
        'GraphQL endpoint.',
        statusCode: response.statusCode,
      );
    }

    final Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException catch (e) {
      throw IntrospectionException(
        'Endpoint $endpoint returned a non-JSON body '
        '(${_truncate(response.body)}). Is this a GraphQL endpoint? '
        '(JSON parse error: ${e.message})',
        statusCode: response.statusCode,
      );
    }

    final rawErrors = body['errors'];
    if (rawErrors is List && rawErrors.isNotEmpty) {
      final errors = [
        for (final e in rawErrors)
          if (e is Map<String, dynamic>) e,
      ];
      if (errors.isNotEmpty) {
        final first = errors.first;
        final message = first['message']?.toString() ?? 'unknown error';
        final path = _formatPath(first['path']);
        throw IntrospectionException(
          'GraphQL introspection failed${path.isEmpty ? '' : ' at $path'}: '
          '$message'
          '${errors.length > 1 ? ' (+${errors.length - 1} more errors)' : ''}',
          graphqlErrors: errors,
        );
      }
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw IntrospectionException(
        'Introspection response has no data object '
        '(body: ${_truncate(jsonEncode(body))}).',
      );
    }

    final schema = data['__schema'];
    if (schema is! Map<String, dynamic>) {
      throw IntrospectionException(
        'Introspection response has no __schema object. The endpoint may '
        'have introspection disabled, or it may not be a GraphQL endpoint.',
      );
    }

    final queryType = schema['queryType'];
    if (queryType is! Map<String, dynamic>) {
      throw IntrospectionException(
        'Introspection result has no query root type (__schema.queryType '
        'is null). A GraphQL schema must define a Query type.',
      );
    }
    if ((queryType['name'] as String?) == null) {
      throw IntrospectionException(
        'Introspection result has no query root type name. A GraphQL '
        'schema must define a Query type.',
      );
    }

    _validateTypes(schema['types']);

    return data;
  }

  /// Validates that every type entry has a known kind and, for named kinds,
  /// a non-empty name. Names the type that failed.
  void _validateTypes(dynamic types) {
    if (types is! List) {
      throw IntrospectionException(
        'Introspection result __schema.types is missing or not a list.',
      );
    }
    for (final entry in types) {
      if (entry is! Map<String, dynamic>) {
        throw IntrospectionException(
          'Introspection result contains a non-object type entry: $entry.',
        );
      }
      final kind = entry['kind'] as String?;
      final name = entry['name'] as String?;
      if (kind == null || !_knownKinds.contains(kind)) {
        throw IntrospectionException(
          'Introspection result contains type '
          '"${name ?? '<unnamed>'}" with unknown kind "$kind".',
        );
      }
      if (_namedKinds.contains(kind) && (name == null || name.isEmpty)) {
        throw IntrospectionException(
          'Introspection result contains a $kind type with a null or empty '
          'name.',
        );
      }
    }
  }

  /// Formats a GraphQL error path (`['__schema', 'types', 'Product',
  /// 'fields', 'ghost']`) into a compact location (`Product.fields.ghost`),
  /// dropping the mechanical `__schema` prefix.
  static String _formatPath(dynamic path) {
    if (path is! List) return '';
    final segments = path.map((s) => s.toString()).toList();
    if (segments.isNotEmpty && segments.first == '__schema') {
      segments.removeAt(0);
      if (segments.isNotEmpty && segments.first == 'types') {
        segments.removeAt(0);
      }
    }
    return segments.join('.');
  }

  static String _truncate(String text, [int max = 200]) {
    if (text.length <= max) return text;
    return '${text.substring(0, max)}...';
  }
}
