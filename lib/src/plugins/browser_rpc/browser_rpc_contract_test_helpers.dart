part of 'browser_rpc_plugin.dart';

extension _BrowserRpcContractTestHelpers on _BrowserRpcEmitter {
  Class _recordingPolicyClass() => Class(
    (c) => c
      ..name = '_RecordingPolicy'
      ..modifier = ClassModifier.final$
      ..implements.add(refer(policyName))
      ..fields.add(
        Field(
          (f) => f
            ..name = 'denyNext'
            ..type = refer('bool')
            ..assignment = literalBool(false).code,
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'evaluate'
            ..annotations.add(refer('override'))
            ..modifier = MethodModifier.async
            ..returns = _futureOf(policyDecisionName)
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'request'
                  ..named = true
                  ..required = true
                  ..type = refer(requestName),
              ),
              Parameter(
                (q) => q
                  ..name = 'descriptor'
                  ..named = true
                  ..required = true
                  ..type = refer(descriptorName),
              ),
              Parameter(
                (q) => q
                  ..name = 'ctx'
                  ..named = true
                  ..required = true
                  ..type = _zfaContext(),
              ),
            ])
            ..body = Code(
              'if (denyNext) {\n'
              '  return const $policyDecisionName.deny(\n'
              "    'denied by the contract suite',\n"
              '  );\n'
              '}\n'
              'return const $policyDecisionName.allow();\n',
            ),
        ),
      ),
  );

  // ---------------------------------------------------------------------------
  // Shared helpers.
  // ---------------------------------------------------------------------------

  Reference get _handlerType =>
      refer('Future<Object?> Function(Map<String, Object?>)');

  /// A sample value for a declared argument [type], so the contract suite can
  /// send a request the dispatcher accepts.
  Object? _sampleValue(String type) {
    final trimmed = type.trim();
    if (trimmed == 'String') return 'sample';
    if (trimmed == 'int') return 1;
    if (trimmed == 'double' || trimmed == 'num') return 1.0;
    if (trimmed == 'bool') return true;
    if (trimmed == 'Map<String, Object?>') return <String, Object?>{};
    if (trimmed == 'List<String>') return <String>[];
    return null;
  }

  /// The Dart source of [expression], so it can be spliced into a raw [Code]
  /// body (an Expression's own toString is a debug form, not source).
  String _source(Expression expression) => expression
      .accept<StringSink>(
        DartEmitter(allocator: Allocator(), useNullSafetySyntax: true),
      )
      .toString();

  /// Emits a JSON value as a const literal expression.
  Expression _literalJson(Object? value) {
    if (value is Map) {
      return literalConstMap({
        for (final entry in value.entries) entry.key: _literalJson(entry.value),
      });
    }
    if (value is List) {
      return literalConstList([for (final item in value) _literalJson(item)]);
    }
    if (value is String) return literalString(value);
    if (value is bool) return literalBool(value);
    if (value is num) return literal(value);
    return literalNull;
  }

  Reference _mapOf(String key, Object value) => TypeReference(
    (t) => t
      ..symbol = 'Map'
      ..types.addAll([refer(key), _asReference(value)]),
  );

  Reference _asReference(Object value) =>
      value is Reference ? value : refer(value as String);

  Reference _listOf(String element) => TypeReference(
    (t) => t
      ..symbol = 'List'
      ..types.add(refer(element)),
  );

  Reference _setOf(String element) => TypeReference(
    (t) => t
      ..symbol = 'Set'
      ..types.add(refer(element)),
  );

  Reference _futureOf(Object value) => TypeReference(
    (t) => t
      ..symbol = 'Future'
      ..types.add(_asReference(value)),
  );

  /// The import URI of [path] as seen from [from] (both repo-relative).
  String _uriOf(String path, {required String from}) {
    final package = packageName;
    if (package != null && path.startsWith('lib/')) {
      return 'package:$package/${path.substring('lib/'.length)}';
    }
    return p.url.relative(path, from: p.url.dirname(from));
  }
}
