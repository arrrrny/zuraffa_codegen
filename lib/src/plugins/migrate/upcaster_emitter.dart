/// The upcaster-chain emitter for `zfa entity migrate` (issue #71 / ZCG-005).
///
/// This is the codegen half of schema migration: given a versioned entity and
/// a `--from`/`--to` range it emits the `migrate<Entity>` upcaster a generated
/// `_<Entity>Descriptor.migrateWire` returns by name (zorphy#542). The chain is
/// one `_<entity>V<n>ToV<n+1>` step per hop plus a runner that applies every
/// step whose `fromVersion` is at or below the running version and stamps the
/// target `schemaVersion` — without mutating the caller's map (each step copies
/// first), so a persisted v1 payload decodes through a v2 entity with no data
/// loss (zuraffa_core#44).
///
/// 100% `package:code_builder` emission, zero `StringBuffer` (AGENTS.md rule 2);
/// a pure function of its inputs, so the same input yields byte-identical output
/// (rule 3).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/errors/zfa_misuse_error.dart';
import '../../core/builder/shared/naming.dart';

/// Builds the upcaster-chain library for one entity over `[fromVersion,
/// toVersion)`.
///
/// [entity] is the clean PascalCase entity name (e.g. `'Product'`); the runner
/// is named `migrate<Entity>` and each step `_<snake>V<n>ToV<n+1>`.
///
/// Throws [ZfaMisuseError] — never emits — when [entity] is not a valid Dart
/// identifier, or when [fromVersion] is below 1 or not below [toVersion]:
/// an inverted range would silently emit zero steps and stamp the payload
/// backwards, and an invalid name would emit code that does not compile.
Library buildUpcasterLibrary({
  required String entity,
  required int fromVersion,
  required int toVersion,
}) {
  if (!RegExp(r'^[A-Za-z$][A-Za-z0-9_$]*$').hasMatch(entity)) {
    throw ZfaMisuseError(
      'entity must be a valid Dart identifier, got "$entity"',
      fixHint: 'pass a PascalCase entity name such as "Product"',
    );
  }
  if (fromVersion < 1 || fromVersion >= toVersion) {
    throw ZfaMisuseError(
      'invalid migration range: fromVersion ($fromVersion) must be >= 1 and '
      'less than toVersion ($toVersion)',
      fixHint: 'pass --from >= 1 and --to above --from',
    );
  }
  final snake = snakeCase(entity);
  final steps = <Method>[
    for (var version = fromVersion; version < toVersion; version++)
      _stepMethod(snake: snake, from: version, to: version + 1),
  ];
  return Library(
    (builder) => builder
      ..body.addAll(steps)
      ..body.add(
        _runnerMethod(
          entity: entity,
          snake: snake,
          fromVersion: fromVersion,
          toVersion: toVersion,
        ),
      ),
  );
}

/// One `_<snake>V<from>ToV<to>` step: copy the wire map, stamp the next
/// `schemaVersion`, return it. The copy is what keeps the upcaster from
/// mutating the persisted map it was handed.
Method _stepMethod({
  required String snake,
  required int from,
  required int to,
}) {
  return Method(
    (builder) => builder
      ..name = '_${snake}V${from}ToV$to'
      ..requiredParameters.add(
        Parameter(
          (param) => param
            ..name = 'raw'
            ..type = refer('Map<String, Object?>'),
        ),
      )
      ..returns = refer('Map<String, Object?>')
      ..body = Block.of([
        const Code('final migrated = Map<String, Object?>.of(raw);'),
        Code("migrated['schemaVersion'] = $to;"),
        const Code('return migrated;'),
      ]),
  );
}

/// The `migrate<Entity>(raw, fromVersion)` runner: apply each step whose hop
/// starts at or below `fromVersion`, then stamp the target `schemaVersion`.
Method _runnerMethod({
  required String entity,
  required String snake,
  required int fromVersion,
  required int toVersion,
}) {
  final body = <Code>[
    const Code('var current = Map<String, Object?>.of(raw);'),
    Code(
      'if (fromVersion < $fromVersion) { '
      'throw RangeError.range(fromVersion, $fromVersion, null, '
      "'fromVersion', 'payload predates the baked --from ($fromVersion)'); }",
    ),
    for (var version = fromVersion; version < toVersion; version++)
      Code(
        'if (fromVersion <= $version) '
        '{ current = _${snake}V${version}ToV${version + 1}(current); }',
      ),
    Code("current['schemaVersion'] = $toVersion;"),
    const Code('return current;'),
  ];
  return Method(
    (builder) => builder
      ..name = 'migrate$entity'
      ..requiredParameters.add(
        Parameter(
          (param) => param
            ..name = 'raw'
            ..type = refer('Map<String, Object?>'),
        ),
      )
      ..requiredParameters.add(
        Parameter(
          (param) => param
            ..name = 'fromVersion'
            ..type = refer('int'),
        ),
      )
      ..returns = refer('Map<String, Object?>')
      ..body = Block.of(body),
  );
}
