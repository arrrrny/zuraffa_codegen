/// The `PersistentStoreRows` seam emitter (split out of `PersistenceFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_config.dart';

extension PersistenceRowsSeamEmitters on PersistenceFactoryTarget {
  /// The `PersistentStoreRows` seam: three durable row operations, no backend.
  Class rowsSeam() => Class(
    (b) => b
      ..name = 'PersistentStoreRows'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.add(
        '/// The durable rows a persistent store adapter reads and writes its '
        'wire maps through (ZCG-011 / issue #192).\n'
        '///\n'
        '/// The seam is deliberately mechanism-neutral: the `sqlite3` table '
        'wrapper and the emitted [FileWalRows] '
        'driver all satisfy it, so an adapter never names — and the emitted '
        'facade never depends on — a backend package.',
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'rows'
            ..returns = refer('Future<List<Map<String, Object?>>>')
            ..docs.add(
              '/// Every row persisted for [collection], in first-write order.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            ),
        ),
        Method(
          (m) => m
            ..name = 'put'
            ..returns = refer('Future<void>')
            ..docs.add(
              '/// Persists [row] under [key] in [collection], replacing any '
              'row previously stored under that key.\n'
              '///\n'
              '/// The key\'s JSON encoding identifies the row, never its '
              '`toString()`: `1` and `\'1\'` are distinct principal keys to '
              '[ZfaStore] and must stay distinct rows here. A driver may '
              'reject a key `jsonEncode` cannot represent.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
              Parameter(
                (p) => p
                  ..name = 'row'
                  ..type = refer('Map<String, Object?>'),
              ),
            ]),
        ),
        Method(
          (m) => m
            ..name = 'erase'
            ..returns = refer('Future<bool>')
            ..docs.add(
              '/// Erases the row stored under [key] in [collection], reporting '
              'whether one was present.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
            ]),
        ),
      ]),
  );
}
