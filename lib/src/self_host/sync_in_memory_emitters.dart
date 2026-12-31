/// The in-memory transport emitters (split out of `SyncFactory`).
///
/// Every member moves here verbatim; `SyncFactory` keeps only its
/// constants, `emit()` orchestration and this extension import set.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/sync_config.dart';
import 'package:zuraffa_codegen/src/self_host/sync_emit_support.dart';

extension SyncInMemoryEmitters on SyncFactoryTarget {
  /// The in-memory transport module.
  Library inMemoryLibrary() => Library(
    (b) => b
      ..directives.addAll([
        durableImport(),
        runtimeImport(),
        annotationImport(),
      ])
      ..body.add(inMemoryClass()),
  );

  /// `InMemorySyncTransport<T, K>` — a transport keeping the remote in a map.
  Class inMemoryClass() => Class(
    (b) => b
      ..name = 'InMemorySyncTransport'
      ..types.addAll([entityTypeParam(), keyTypeParam()])
      ..implements.add(refer('ZfaSyncTransport<T, K>'))
      ..docs.addAll([
        '/// A `ZfaSyncTransport` whose remote is a map in memory.',
        '///',
        '/// The deterministic double: a test seeds the remote, drains, and',
        '/// asserts on what was pushed — no socket and no real clock.',
        '///',
        '/// It is also the cursor-aware double the kernel contract is tested',
        '/// against: every accepted push advances a version cursor, a pull',
        '/// returns the patches applied since the cursor it was given, and a',
        '/// cursor this remote no longer holds answers',
        '/// `SyncCursorRejectedFailure`. A repeated idempotency key is a no-op,',
        '/// exactly as the server contract promises.',
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..docs.addAll([
              '/// Creates a transport over [remote].',
              '///',
              '/// Pass [failWith] to make every call answer that failure, which',
              '/// is how a test drives the deferred path and asserts that retry',
              '/// state was stamped rather than swallowed.',
            ])
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'remote'
                  ..named = true
                  ..type = refer('Map<K, ZorphyPatch<T>>?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'failWith'
                  ..named = true
                  ..type = refer('AppFailure?'),
              ),
            ])
            ..initializers.addAll([
              Code('_remote = remote ?? <K, ZorphyPatch<T>>{}'),
              Code('_failWith = failWith'),
            ]),
        ),
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = '_remote'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<K, ZorphyPatch<T>>')
            ..docs.add(
              '/// The simulated server state this transport answers from.',
            ),
        ),
        Field(
          (f) => f
            ..name = '_failWith'
            ..modifier = FieldModifier.final$
            ..type = refer('AppFailure?'),
        ),
        Field(
          (f) => f
            ..name = 'pushed'
            ..modifier = FieldModifier.final$
            ..type = refer('List<Map<K, ZorphyPatch<T>>>')
            ..assignment = const Code('<Map<K, ZorphyPatch<T>>>[]')
            ..docs.add('/// Every batch `push` accepted, in order.'),
        ),
        Field(
          (f) => f
            ..name = 'pullCount'
            ..modifier = FieldModifier.var$
            ..type = refer('int')
            ..assignment = const Code('0')
            ..docs.add('/// How many times `remotePatches` was called.'),
        ),
        Field(
          (f) => f
            ..name = 'pushedKeys'
            ..modifier = FieldModifier.final$
            ..type = refer('List<String>')
            ..assignment = const Code('<String>[]')
            ..docs.add(
              '/// Every idempotency key `push` applied, in order. A repeated '
              '/// key is not added a second time.',
            ),
        ),
        Field(
          (f) => f
            ..name = '_version'
            ..modifier = FieldModifier.var$
            ..type = refer('int')
            ..assignment = const Code('0')
            ..docs.add(
              '/// The remote version the current cursor names. Every accepted '
              '/// push (and every `seed`) advances it by one.',
            ),
        ),
        Field(
          (f) => f
            ..name = '_baseVersion'
            ..modifier = FieldModifier.var$
            ..type = refer('int')
            ..assignment = const Code('0')
            ..docs.add(
              '/// The version the last `seed` reset the remote to. A cursor '
              '/// older than it cannot reconstruct the state that was '
              '/// replaced, so `remotePatches` rejects it.',
            ),
        ),
        Field(
          (f) => f
            ..name = '_history'
            ..modifier = FieldModifier.final$
            ..type = refer('List<Map<K, ZorphyPatch<T>>>')
            ..assignment = const Code('<Map<K, ZorphyPatch<T>>>[]')
            ..docs.addAll([
              '/// `_history[i]` is the batch that moved version `i` to `i + 1`,',
              '/// so a delta from a cursor is the union of the batches after it.',
            ]),
        ),
        Field(
          (f) => f
            ..name = '_appliedKeys'
            ..modifier = FieldModifier.final$
            ..type = refer('Set<String>')
            ..assignment = const Code('<String>{}')
            ..docs.add('/// The idempotency keys the remote already applied.'),
        ),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'remotePatches'
            ..returns = refer('Future<Result<ZfaSyncPull<T, K>, AppFailure>>')
            ..modifier = MethodModifier.async
            ..annotations.add(refer('override'))
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'cursor'
                  ..named = true
                  ..type = refer('String?'),
              ),
            )
            ..body = Code(
              'pullCount++;\n'
              'final failure = _failWith;\n'
              'if (failure != null) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(failure);\n'
              '}\n'
              'final current = \'v\$_version\';\n'
              'if (cursor == null) {\n'
              '  return Ok<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    ZfaSyncPull<T, K>(\n'
              '      patches: Map<K, ZorphyPatch<T>>.unmodifiable(_remote),\n'
              '      cursor: current,\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final digits = cursor.startsWith(\'v\') ? cursor.substring(1) : \'\';\n'
              'final base = int.tryParse(digits);\n'
              'if (base == null || base < 0 || base < _baseVersion || base > _version) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.syncCursorRejected(\n'
              '      message: \'the in-memory remote no longer holds \$cursor\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final delta = <K, ZorphyPatch<T>>{};\n'
              'for (var index = base; index < _version; index++) {\n'
              '  delta.addAll(_history[index]);\n'
              '}\n'
              'return Ok<ZfaSyncPull<T, K>, AppFailure>(\n'
              '  ZfaSyncPull<T, K>(\n'
              '    patches: Map<K, ZorphyPatch<T>>.unmodifiable(delta),\n'
              '    cursor: current,\n'
              '  ),\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'push'
            ..returns = refer('Future<Result<void, AppFailure>>')
            ..modifier = MethodModifier.async
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'patches'
                  ..type = refer('Map<K, ZorphyPatch<T>>'),
              ),
            )
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'idempotencyKey'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final failure = _failWith;\n'
              'if (failure != null) {\n'
              '  return Err<void, AppFailure>(failure);\n'
              '}\n'
              'if (_appliedKeys.add(idempotencyKey)) {\n'
              '  _remote.addAll(patches);\n'
              '  _history.add(Map<K, ZorphyPatch<T>>.of(patches));\n'
              '  _version++;\n'
              '  pushed.add(Map<K, ZorphyPatch<T>>.unmodifiable(patches));\n'
              '  pushedKeys.add(idempotencyKey);\n'
              '}\n'
              'return const Ok<void, AppFailure>(null);',
            ),
        ),
        Method(
          (m) => m
            ..name = 'seed'
            ..returns = refer('void')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'patches'
                  ..type = refer('Map<K, ZorphyPatch<T>>'),
              ),
            )
            ..docs.add(
              '/// Replaces the simulated remote state with [patches].',
            )
            ..body = Block.of([
              refer('_remote')
                  .cascade('clear')
                  .call([])
                  .cascade('addAll')
                  .call([refer('patches')])
                  .statement,
              refer('_history').property('add').call([
                TypeReference(
                  (t) => t
                    ..symbol = 'Map'
                    ..types.addAll([
                      refer('K'),
                      TypeReference(
                        (t) => t
                          ..symbol = 'ZorphyPatch'
                          ..types.add(refer('T')),
                      ),
                    ]),
                ).newInstanceNamed('of', [refer('patches')]),
              ]).statement,
              refer('_version').operatorUnaryPostfixIncrement().statement,
              refer('_baseVersion').assign(refer('_version')).statement,
            ]),
        ),
      ]),
  );
}
