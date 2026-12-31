/// The GraphQL transport emitters (split out of `SyncFactory`).
///
/// Every member moves here verbatim; `SyncFactory` keeps only its
/// constants, `emit()` orchestration and this extension import set.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/sync_config.dart';
import 'package:zuraffa_codegen/src/self_host/sync_emit_support.dart';

extension SyncGraphqlEmitters on SyncFactoryTarget {
  /// The GraphQL transport module.
  Library graphqlLibrary() => Library(
    (b) => b
      ..directives.addAll([
        durableImport(),
        runtimeImport(),
        annotationImport(),
      ])
      ..body.add(graphqlClass()),
  );

  /// `GraphQLSyncTransport<T, K>` — a transport over an injected executor.
  Class graphqlClass() => Class(
    (b) => b
      ..name = 'GraphQLSyncTransport'
      ..types.addAll([entityTypeParam(), keyTypeParam()])
      ..implements.add(refer('ZfaSyncTransport<T, K>'))
      ..docs.addAll([
        '/// A `ZfaSyncTransport` over a caller-supplied GraphQL executor.',
        '///',
        '/// The facade owns no GraphQL client: a consumer already has one, and',
        '/// pinning a specific client here would force every consumer onto it.',
        '/// [execute] receives the document and variables and answers the',
        '/// decoded `data` map, so the app\'s existing client plugs in',
        '/// unchanged.',
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..docs.addAll([
              '/// Creates a transport over [execute].',
              '///',
              '/// [fetchDocument] and [pushDocument] default to the documents',
              '/// in this file; override them to match an app\'s own schema.',
              '/// The pull document takes the cursor as the `cursor` variable,',
              '/// requests `syncCursorRejected` and answers `syncPull` as',
              '/// `{cursor, entries}`; the push',
              '/// document takes `batch` and `idempotencyKey`.',
              '/// [encodePatch] and [decodePatch] are caller-owned, so the',
              '/// transport carries no per-entity wire logic.',
            ])
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'execute'
                  ..type = refer(executorType),
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'fetchDocument'
                  ..named = true
                  ..type = refer('String')
                  ..defaultTo = Code(
                    r"'query SyncPull(\$cursor: String) {"
                    r" syncCursorRejected syncPull(cursor: \$cursor) }'",
                  ),
              ),
              Parameter(
                (p) => p
                  ..name = 'pushDocument'
                  ..named = true
                  ..type = refer('String')
                  ..defaultTo = Code(
                    r"'mutation SyncPush(\$batch: JSON, \$idempotencyKey: String!) {"
                    r" syncPush(batch: \$batch, idempotencyKey: \$idempotencyKey) }'",
                  ),
              ),
              Parameter(
                (p) => p
                  ..name = 'encodePatch'
                  ..named = true
                  ..required = true
                  ..type = refer('Object? Function(ZorphyPatch<T> patch)'),
              ),
              Parameter(
                (p) => p
                  ..name = 'decodePatch'
                  ..named = true
                  ..required = true
                  ..type = refer('ZorphyPatch<T> Function(Object? json)'),
              ),
              Parameter(
                (p) => p
                  ..name = 'encodeKey'
                  ..named = true
                  ..type = refer('Object? Function(K key)?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'decodeKey'
                  ..named = true
                  ..type = refer('K? Function(Object? json)?'),
              ),
            ])
            ..initializers.addAll([
              Code('_execute = execute'),
              Code('_fetchDocument = fetchDocument'),
              Code('_pushDocument = pushDocument'),
              Code('_encodePatch = encodePatch'),
              Code('_decodePatch = decodePatch'),
              Code('_encodeKey = encodeKey'),
              Code('_decodeKey = decodeKey'),
            ]),
        ),
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = '_execute'
            ..modifier = FieldModifier.final$
            ..type = refer(executorType),
        ),
        Field(
          (f) => f
            ..name = '_fetchDocument'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = '_pushDocument'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = '_encodeKey'
            ..modifier = FieldModifier.final$
            ..type = refer('Object? Function(K key)?'),
        ),
        Field(
          (f) => f
            ..name = '_decodeKey'
            ..modifier = FieldModifier.final$
            ..type = refer('K? Function(Object? json)?'),
        ),
        Field(
          (f) => f
            ..name = '_encodePatch'
            ..modifier = FieldModifier.final$
            ..type = refer('Object? Function(ZorphyPatch<T> patch)'),
        ),
        Field(
          (f) => f
            ..name = '_decodePatch'
            ..modifier = FieldModifier.final$
            ..type = refer('ZorphyPatch<T> Function(Object? json)'),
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
              'final Map<String, Object?> data;\n'
              'try {\n'
              '  data = await _execute(\n'
              '    _fetchDocument,\n'
              '    <String, Object?>{\'cursor\': cursor},\n'
              '  );\n'
              '} on AppFailure catch (failure) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(failure);\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.from(error, stackTrace),\n'
              '  );\n'
              '}\n'
              'if (data[\'syncCursorRejected\'] == true) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.syncCursorRejected(\n'
              '      message: \'the server no longer holds the cursor\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final payload = data[\'syncPull\'];\n'
              'if (payload is! Map) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'syncPull answered a non-object payload\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.graphql.pull\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final envelope = Map<String, Object?>.from(payload);\n'
              'final next = envelope[\'cursor\'];\n'
              'if (next != null && next is! String) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'syncPull cursor is not a string\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.graphql.cursor\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final entries = envelope[\'entries\'];\n'
              'if (entries is! List) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'syncPull answered a non-list entries\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.graphql.pull\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final patches = <K, ZorphyPatch<T>>{};\n'
              'for (final element in entries) {\n'
              '  if (element is! Map) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPull entry is not a JSON object\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.entry\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  final entry = Map<String, Object?>.from(element);\n'
              '  final decodedKey = entry[\'key\'];\n'
              '  final decodeKey = _decodeKey;\n'
              '  final K? key;\n'
              '  try {\n'
              '    key = decodeKey == null\n'
              '        ? (decodedKey is K ? decodedKey : null)\n'
              '        : decodeKey(decodedKey);\n'
              '  } on Object catch (error) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPull key did not decode: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.key\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  if (key == null) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPull key did not decode to \$K\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.key\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  final ZorphyPatch<T> patch;\n'
              '  try {\n'
              '    patch = _decodePatch(entry[\'patch\']);\n'
              '  } on Object catch (error) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPull patch is corrupt: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.patch\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  if (patches.containsKey(key)) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPull entry repeats a key\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.duplicate\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  patches[key] = patch;\n'
              '}\n'
              'return Ok<ZfaSyncPull<T, K>, AppFailure>(\n'
              '  ZfaSyncPull<T, K>(patches: patches, cursor: next as String?),\n'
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
              'final encodeKey = _encodeKey;\n'
              'final batch = <Map<String, Object?>>[];\n'
              'for (final entry in patches.entries) {\n'
              '  final Object? encodedKey;\n'
              '  try {\n'
              '    encodedKey = encodeKey == null\n'
              '        ? entry.key\n'
              '        : encodeKey(entry.key);\n'
              '  } on Object catch (error) {\n'
              '    return Err<void, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPush key could not be encoded: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.key\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  final Object? encodedPatch;\n'
              '  try {\n'
              '    encodedPatch = _encodePatch(entry.value);\n'
              '  } on Object catch (error) {\n'
              '    return Err<void, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPush patch could not be encoded: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.patch\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  batch.add(<String, Object?>{\'key\': encodedKey, \'patch\': encodedPatch});\n'
              '}\n'
              'try {\n'
              '  final data = await _execute(_pushDocument, <String, Object?>{\n'
              '    \'batch\': batch,\n'
              '    \'idempotencyKey\': idempotencyKey,\n'
              '  });\n'
              '  if (data[\'syncPush\'] != true) {\n'
              '    return Err<void, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'syncPush was rejected\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.graphql.push\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '} on AppFailure catch (failure) {\n'
              '  return Err<void, AppFailure>(failure);\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Err<void, AppFailure>(AppFailure.from(error, stackTrace));\n'
              '}\n'
              'return const Ok<void, AppFailure>(null);',
            ),
        ),
        Method(
          (m) => m
            ..name = 'close'
            ..returns = refer('Future<void>')
            ..docs.add('/// The injected executor owns its own transport.')
            ..body = Code('return Future<void>.value();'),
        ),
      ]),
  );
}
