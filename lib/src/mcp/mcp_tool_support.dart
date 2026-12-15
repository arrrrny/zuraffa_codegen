/// JSON-RPC and MCP tool plumbing shared by the MCP server and its tool
/// groups.
///
/// Split out of `zfa_mcp_server.dart` (module-size ceiling): the envelopes and
/// argument readers below are wire shapes, not server state, so they live
/// where a tool group can answer without the server class.
library;

import 'dart:convert';

/// JSON-RPC error codes this server can return.
abstract final class JsonRpcError {
  /// The request is not a valid JSON-RPC 2.0 request.
  static const int invalidRequest = -32600;

  /// The requested method is not served.
  static const int methodNotFound = -32601;

  /// The request's parameters are malformed.
  static const int invalidParams = -32602;

  /// A handler failed.
  static const int internalError = -32603;
}

/// JSON-RPC 2.0 response envelopes.
abstract final class JsonRpcEnvelope {
  /// A success response carrying [result] for [id].
  static Map<String, Object?> result(Object? id, Object? result) => {
    'jsonrpc': '2.0',
    'id': id,
    'result': result,
  };

  /// An error response carrying [code] and [message] for [id].
  static Map<String, Object?> error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  /// An error envelope carrying a null id — the shape every failure detected
  /// before a request is attributable takes (parse error, invalid request, an
  /// internal error outside dispatch).
  static Map<String, Object?> nullIdError(int code, String message) =>
      error(null, code, message);
}

/// Readers for one tool call's `arguments` object.
abstract final class McpToolArguments {
  /// Whether [value] is absent, `null` or blank.
  static bool isMissing(Object? value) =>
      value == null || (value is String && value.trim().isEmpty);

  /// The non-empty string at [key], or an [ArgumentError] naming it.
  static String requiredString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw ArgumentError.value(
        value,
        key,
        '"$key" must be a non-empty string',
      );
    }
    return value;
  }

  /// The string at [key], `null` when absent, or an [ArgumentError].
  static String? optionalString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is! String) {
      throw ArgumentError.value(value, key, '"$key" must be a string');
    }
    return value;
  }

  /// The boolean at [key], `false` when absent, or an [ArgumentError].
  static bool optionalBool(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return false;
    if (value is! bool) {
      throw ArgumentError.value(value, key, '"$key" must be a boolean');
    }
    return value;
  }

  /// The list of strings at [key], empty when absent, or an [ArgumentError].
  static List<String> stringList(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value == null) return const <String>[];
    if (value is! List) {
      throw ArgumentError.value(
        value,
        key,
        '"$key" must be an array of strings',
      );
    }
    return <String>[
      for (final entry in value)
        if (entry is! String)
          throw ArgumentError.value(
            entry,
            key,
            '"$key" must contain only strings',
          )
        else
          entry,
    ];
  }

  /// [value] as a list, or the empty list when it is not one.
  static List<Object?> listOf(Object? value) =>
      value is List ? value.cast<Object?>() : const [];

  /// [value] as a string-keyed map, or the empty map when it is not one.
  static Map<String, Object?> mapOf(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  /// The string at [key], or an [ArgumentError] naming it.
  static String string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw ArgumentError('"$key" must be a string');
    }
    return value;
  }
}

/// The result envelopes a tool answers with.
abstract final class McpToolResult {
  /// A successful tool result whose `structuredContent` is [structured].
  static Map<String, Object?> structured(Map<String, Object?> structured) => {
    'content': [
      {'type': 'text', 'text': jsonEncode(structured)},
    ],
    'structuredContent': structured,
    'isError': false,
  };

  /// A failing tool result: the same envelope with `isError` and the findings
  /// under `structuredContent`, so an agent reads them without parsing prose.
  static Map<String, Object?> failure(
    Map<String, Object?> structured, {
    String? text,
  }) => {
    'content': [
      {'type': 'text', 'text': text ?? jsonEncode(structured)},
    ],
    'structuredContent': structured,
    'isError': true,
  };

  /// A tool result carrying [text] as its one content block.
  static Map<String, Object?> json(String text) => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    'isError': false,
  };

  /// The tool error for an X-Ray call on a server with no VM bridge.
  static Map<String, Object?> xrayUnavailable(String tool) => error(
    '$tool needs a running app and this server has no Dart VM service '
    'bridge — start the server with --vm-service <the URI the app printed> '
    '(or set VM_SERVICE_URL).',
  );

  /// One tool failure, in the same machine-readable shape every merged
  /// capability answers: the message JSON-encoded under `error`.
  static Map<String, Object?> error(String message) => {
    'content': [
      {
        'type': 'text',
        'text': jsonEncode({'error': message, 'isError': true}),
      },
    ],
    'isError': true,
  };
}
