import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/upcaster_emitter.dart';

/// `zfa entity migrate <Entity> --from 1 --to 2` — the codegen half of schema
/// migration (issue #71 / ZCG-005).
///
/// The emitter produces the upcaster chain a versioned entity's generated
/// `_<Entity>Descriptor.migrateWire` returns by name (`migrate<Entity>`): a
/// per-version step function plus a runner that upgrades a persisted wire map
/// from `fromVersion` to the target `schemaVersion` without mutating the input.
/// These tests pin the emitted shape (golden), prove it analyzes clean (the
/// AGENTS.md rule 4 compiles-clean gate) and prove it actually runs (a v1
/// payload comes out stamped at v2 with its data intact).
String emit(Library library) => library.accept(DartEmitter()).toString();

void main() {
  group('upcaster emitter', () {
    test('emits a migrate<Entity> runner and a per-version step (golden)', () {
      final code = emit(
        buildUpcasterLibrary(entity: 'Product', fromVersion: 1, toVersion: 2),
      );

      expect(
        code,
        contains(
          'Map<String, Object?> migrateProduct('
          'Map<String, Object?> raw, int fromVersion, )',
        ),
      );
      expect(code, contains('if (fromVersion <= 1) {'));
      expect(code, contains('current = _productV1ToV2(current);'));
      expect(code, contains("current['schemaVersion'] = 2;"));
      // The runner rejects a runtime fromVersion below the baked --from.
      expect(code, contains('if (fromVersion < 1) {'));
      expect(code, contains('RangeError.range(fromVersion, 1, null,'));
      expect(
        code,
        contains(
          'Map<String, Object?> _productV1ToV2('
          'Map<String, Object?> raw)',
        ),
      );
      expect(code, contains("migrated['schemaVersion'] = 2;"));
    });

    test('a multi-version range emits one step per hop', () {
      final code = emit(
        buildUpcasterLibrary(entity: 'Order', fromVersion: 1, toVersion: 3),
      );

      expect(code, contains('current = _orderV1ToV2(current);'));
      expect(code, contains('current = _orderV2ToV3(current);'));
      expect(code, contains("current['schemaVersion'] = 3;"));
      // Only the hops in [from, to) are emitted — no stray v3->v4 step.
      expect(code, isNot(contains('_orderV3ToV4')));
    });
  });

  group('upcaster compiles clean (AGENTS.md rule 4)', () {
    test('dart analyze accepts the emitted library', () {
      final temp = Directory.systemTemp.createTempSync('zcg_upcaster_cc_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      File('${temp.path}/pubspec.yaml').writeAsStringSync(
        'name: zcg_upcaster_cc\n'
        'environment:\n'
        '  sdk: $emittedSdkConstraint\n',
      );
      final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
      File('${lib.path}/product_migrate.dart').writeAsStringSync(
        emit(
          buildUpcasterLibrary(entity: 'Product', fromVersion: 1, toVersion: 2),
        ),
      );

      final pubCache = Platform.environment['PUB_CACHE'];
      final get = Process.runSync(
        Platform.resolvedExecutable,
        ['pub', 'get'],
        workingDirectory: temp.path,
        environment: {
          if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
        },
      );
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
      ], workingDirectory: temp.path);
      expect(
        analyze.exitCode,
        0,
        reason: 'emitted upcaster does not compile:\n${analyze.stdout}',
      );
    });
  });

  group('upcaster works at runtime', () {
    test('a v1 payload is upgraded to v2 without data loss or mutation', () {
      final temp = Directory.systemTemp.createTempSync('zcg_upcaster_run_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      final source = emit(
        buildUpcasterLibrary(entity: 'Product', fromVersion: 1, toVersion: 2),
      );
      final driver = '''
void main() {
  final input = <String, Object?>{'id': 'p1', 'name': 'Widget', 'legacy': 42};
  final out = migrateProduct(input, 1);
  if (out['schemaVersion'] != 2) {
    throw StateError('schemaVersion not stamped: \${out['schemaVersion']}');
  }
  if (out['id'] != 'p1' || out['name'] != 'Widget') {
    throw StateError('data lost: \$out');
  }
  // An unknown key the upcaster never names survives the round-trip.
  if (out['legacy'] != 42) {
    throw StateError('unknown key dropped: \$out');
  }
  if (input.containsKey('schemaVersion')) {
    throw StateError('input map was mutated: \$input');
  }
  print('ok');
}
''';
      final file = File('${temp.path}/run.dart')
        ..writeAsStringSync('$source\n$driver');

      final run = Process.runSync(Platform.resolvedExecutable, [
        'run',
        file.path,
      ]);
      expect(
        run.exitCode,
        0,
        reason:
            'upcaster failed at runtime:\n'
            '${run.stdout}\n${run.stderr}',
      );
      expect(run.stdout, contains('ok'));
    });

    test(
      'a payload below the baked --from is rejected, not under-transformed',
      () {
        final temp = Directory.systemTemp.createTempSync('zcg_upcaster_run_');
        addTearDown(() {
          if (temp.existsSync()) temp.deleteSync(recursive: true);
        });

        final source = emit(
          buildUpcasterLibrary(entity: 'Product', fromVersion: 2, toVersion: 4),
        );
        final driver = '''
void main() {
  final input = <String, Object?>{'id': 'p1'};
  try {
    migrateProduct(input, 1);
  } on RangeError catch (e) {
    print('rejected: \${e.name}');
    return;
  }
  throw StateError('v1 payload was not rejected by a --from 2 chain');
}
''';
        final file = File('${temp.path}/run.dart')
          ..writeAsStringSync('$source\n$driver');

        final run = Process.runSync(Platform.resolvedExecutable, [
          'run',
          file.path,
        ]);
        expect(
          run.exitCode,
          0,
          reason:
              'guard failed at runtime:\n'
              '${run.stdout}\n${run.stderr}',
        );
        expect(run.stdout, contains('rejected'));
      },
    );
  });

  group('rejects an invalid migration range (issue #2067)', () {
    test(
      'fromVersion >= toVersion throws ZfaMisuseError, not a silent downgrade',
      () {
        expect(
          () => buildUpcasterLibrary(
            entity: 'Product',
            fromVersion: 3,
            toVersion: 1,
          ),
          throwsA(isA<ZfaMisuseError>()),
        );
      },
    );

    test('fromVersion < 1 throws ZfaMisuseError', () {
      expect(
        () => buildUpcasterLibrary(
          entity: 'Product',
          fromVersion: 0,
          toVersion: 2,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('an invalid entity name throws ZfaMisuseError', () {
      expect(
        () => buildUpcasterLibrary(
          entity: '1Product',
          fromVersion: 1,
          toVersion: 2,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(
        () => buildUpcasterLibrary(
          entity: 'my-Product',
          fromVersion: 1,
          toVersion: 2,
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('a valid range still emits (negative control)', () {
      expect(
        () => buildUpcasterLibrary(
          entity: 'Product',
          fromVersion: 1,
          toVersion: 2,
        ),
        returnsNormally,
      );
    });
  });
}
