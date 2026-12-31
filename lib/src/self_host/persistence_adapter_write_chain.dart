part of 'persistence_adapter_mutation_emitters.dart';

extension PersistenceAdapterWriteChainEmitters on PersistenceFactory {
  /// The per-key mutation chain every mechanism-backed mutator of a key
  /// (`upsert`, `patch`, `compareAndSet`, `delete`) runs through.
  ///
  /// A durable write suspends, and a mutation that suspends can be overtaken
  /// by a newer one for the same key: the older write then publishes over the
  /// newer value. Chaining per principal key keeps each key's mutations in
  /// issue order without serializing unrelated keys; a bulk mutation is
  /// ordered through [_serializedAll] instead.
  Method serializedMethod() => Method(
    (m) => m
      ..name = '_serialized'
      ..returns = refer('Future<R>')
      ..types.add(refer('R'))
      ..docs.add(
        '/// Runs [body] after every mutation already issued for [key] (and\n'
        '/// every bulk mutation) settled. A mutation issued on a disposed\n'
        '/// adapter is refused.\n',
      )
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'body'
            ..type = refer('Future<R> Function()'),
        ),
      ])
      ..body = Code(
        'if (_disposed) {\n'
        '  throw ZfaMisuseError(\n'
        "    'the adapter is disposed',\n"
        "    fixHint: 'dispose the adapter after its last mutation, then open a new one',\n"
        '  );\n'
        '}\n'
        'final String identity;\n'
        'try {\n'
        '  identity = zfaPrincipalKeyDigest(_descriptor, key);\n'
        '} on Object {\n'
        '  // An unaddressable key: [body] refuses it exactly as before, and no\n'
        '  // mutation of it can ever be durable, so there is nothing to order.\n'
        '  return body();\n'
        '}\n'
        'final previous = Future.wait<void>(<Future<void>>[\n'
        '  _mutations[identity] ?? Future<void>.value(),\n'
        '  _barrier,\n'
        ']);\n'
        'final result = previous.then((_) => body());\n'
        'final tail = result.then<void>((_) {}, onError: (Object _) {});\n'
        '_mutations[identity] = tail;\n'
        'unawaited(tail.whenComplete(() {\n'
        '  if (identical(_mutations[identity], tail)) {\n'
        '    unawaited(_mutations.remove(identity));\n'
        '  }\n'
        '}));\n'
        'return result;',
      ),
  );

  /// The bulk mutation chain `batch` and `load` run through.
  ///
  /// They touch an arbitrary set of keys (a batch) or the whole mirror (a
  /// load), so a per-key chain cannot order them: they wait for every
  /// mutation already issued, and every later mutation waits for them.
  Method serializedAllMethod() => Method(
    (m) => m
      ..name = '_serializedAll'
      ..returns = refer('Future<R>')
      ..types.add(refer('R'))
      ..docs.add(
        '/// Runs [body] after every mutation already issued settled, and\n'
        '/// holds later mutations until it does.\n',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'body'
            ..type = refer('Future<R> Function()'),
        ),
      )
      ..body = Code(
        'if (_disposed) {\n'
        '  throw ZfaMisuseError(\n'
        "    'the adapter is disposed',\n"
        "    fixHint: 'dispose the adapter after its last mutation, then open a new one',\n"
        '  );\n'
        '}\n'
        'final previous = Future.wait<void>(<Future<void>>[\n'
        '  _barrier,\n'
        '  ..._mutations.values,\n'
        ']);\n'
        'final result = previous.then((_) => body());\n'
        'final tail = result.then<void>((_) {}, onError: (Object _) {});\n'
        '_barrier = tail;\n'
        'unawaited(tail.whenComplete(() {\n'
        '  if (identical(_barrier, tail)) {\n'
        '    _barrier = Future<void>.value();\n'
        '  }\n'
        '}));\n'
        'return result;',
      ),
  );
}
