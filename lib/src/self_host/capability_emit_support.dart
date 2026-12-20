/// Shared emit primitives for the Layer 3 capability providers
/// (split out of `CapabilityFactory`).
library;

import 'package:code_builder/code_builder.dart';

/// The three `SessionService` methods shared by the session providers.
List<Method> capabilitySessionMethods({bool persist = false}) => [
  capabilityMethod(
    'read',
    'return _tokens[key];',
    returnType: 'Object?',
    params: [(name: 'key', type: 'String')],
  ),
  capabilityMethod(
    'write',
    persist
        ? 'if (_disposed) {\n'
              '  return;\n'
              '}\n'
              'final store = _store;\n'
              'if (store == null) {\n'
              '  _tokens[key] = value;\n'
              '  return;\n'
              '}\n'
              '_pendingWrites.update(key, (n) => n + 1, ifAbsent: () => 1);\n'
              'final generation = _generation;\n'
              'unawaited(_enqueue(() => _persist(store, key, value, generation)));'
        : '_tokens[key] = value;',
    returnType: 'void',
    params: [(name: 'key', type: 'String'), (name: 'value', type: 'Object?')],
  ),
  capabilityMethod(
    'clear',
    persist
        ? 'if (_disposed) {\n'
              '  return;\n'
              '}\n'
              'final store = _store;\n'
              'final keys = <String>{\n'
              '  ..._tokens.keys,\n'
              '  ..._pendingWrites.keys,\n'
              '  ..._failedTombstones,\n'
              '}.toList();\n'
              '_tokens.clear();\n'
              '_generation++;\n'
              'if (store != null) {\n'
              '  _failedTombstones.clear();\n'
              '  unawaited(_enqueue(() => _clearStore(store, keys)));\n'
              '}'
        : '_tokens.clear();',
    returnType: 'void',
  ),
];

/// A single method (or getter) with a code body.
///
/// [override] adds `@override` (an interface implementation); [static] marks
/// a static member; [modifier] carries `async` / `async*` / `sync*`.
Method capabilityMethod(
  String name,
  String body, {
  required String returnType,
  List<({String name, String type})> params = const [],
  List<({String name, String type})> optionalParams = const [],
  bool getter = false,
  bool override = true,
  bool static = false,
  MethodModifier? modifier,
  List<String> docs = const [],
}) => Method((m) {
  m
    ..name = name
    ..returns = refer(returnType)
    ..body = Code(body);
  if (docs.isNotEmpty) {
    m.docs.addAll(docs);
  }
  if (override) {
    m.annotations.add(refer('override'));
  }
  if (static) {
    m.static = true;
  }
  if (modifier != null) {
    m.modifier = modifier;
  }
  if (getter) {
    m.type = MethodType.getter;
  }
  for (final param in params) {
    m.requiredParameters.add(
      Parameter((p) {
        p
          ..name = param.name
          ..type = refer(param.type);
      }),
    );
  }
  for (final param in optionalParams) {
    m.optionalParameters.add(
      Parameter((p) {
        p
          ..name = param.name
          ..type = refer(param.type);
      }),
    );
  }
});
