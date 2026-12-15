import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/entity_command.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

import '../support/file_matchers.dart';

/// `zfa entity migrate <Entity> --from <n> --to <m>` — CLI grammar and the
/// file it writes (issue #71 / ZCG-005). The emitted upcaster's shape and
/// runtime behavior are pinned in
/// `test/plugins/migrate/upcaster_emitter_test.dart`.
///
/// The emitted file is committed through the same [GenerationTransaction] +
/// `DartFormatterSeam` every other emitter uses (issue #127), so it is
/// `dart format` clean and its signature is well-formed.
void main() {
  group('entity migrate command', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;
    late Directory temp;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner(staleness: quietStaleness())..add(entityCommand());
      temp = Directory.systemTemp.createTempSync('zfa_entity_migrate_');
    });

    tearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    test('writes the upcaster library for a versioned entity', () async {
      final code = await runner.run(
        [
          'entity',
          'migrate',
          'Product',
          '--from',
          '1',
          '--to',
          '2',
          '-C',
          temp.path,
        ],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      final target = File('${temp.path}/lib/migrations/product_migrate.dart');
      expect(target, isFile);
      final source = target.readAsStringSync();
      expect(source, contains('migrateProduct('));
      expect(source, contains("current['schemaVersion'] = 2;"));
      expect(out.toString(), contains('product_migrate.dart'));
    });

    test(
      'emits a dart-format-clean file with a well-formed signature',
      () async {
        final code = await runner.run(
          [
            'entity',
            'migrate',
            'Product',
            '--from',
            '1',
            '--to',
            '2',
            '-C',
            temp.path,
          ],
          out: out,
          err: err,
        );

        expect(code, ExitProtocol.success);
        final target = File('${temp.path}/lib/migrations/product_migrate.dart');
        final source = target.readAsStringSync();

        // The signature is well-formed — no dangling `, )` generator artefact.
        expect(
          source,
          contains('migrateProduct(Map<String, Object?> raw, int fromVersion)'),
        );
        expect(source, isNot(contains(', )')));

        // The committed bytes are already formatted: a real format pass is a
        // no-op (exit 0 under --set-exit-if-changed).
        final format = Process.runSync(Platform.resolvedExecutable, [
          'format',
          '--output=none',
          '--set-exit-if-changed',
          target.path,
        ]);
        expect(
          format.exitCode,
          0,
          reason:
              'emitted migration is not dart format clean:\n'
              '${format.stdout}\n${format.stderr}',
        );
      },
    );

    test('help names the scaffolding boundary', () async {
      // `zfa entity` owns migration only: a new archetype is scaffolded by
      // the Layer 0 CLI and emitted by `zfa make`, and a reader who lands
      // here looking for `create` must be told where it lives (#734).
      final code = await runner.run(['entity', '--help'], out: out, err: err);

      expect(code, ExitProtocol.success);
      final printed = '$out$err';
      expect(printed, contains('zorphy create'));
      expect(printed, contains('zfa make'));
    });

    test('a missing entity is a usage error with a fix line', () async {
      final code = await runner.run(
        ['entity', 'migrate', '--from', '1', '--to', '2', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('--> fix:'));
    });

    test('an unknown subcommand is a usage error', () async {
      final code = await runner.run(
        ['entity', 'destroy', 'Product', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(
        err.toString(),
        contains(
          'Could not find a subcommand named "destroy" for "zfa entity"',
        ),
      );
    });

    test(
      '--from at or above --to is a usage error (migrate only upgrades)',
      () async {
        final code = await runner.run(
          [
            'entity',
            'migrate',
            'Product',
            '--from',
            '2',
            '--to',
            '2',
            '-C',
            temp.path,
          ],
          out: out,
          err: err,
        );

        expect(code, ExitProtocol.usage);
        expect(err.toString(), contains('--> fix:'));
        expect(
          File('${temp.path}/lib/migrations/product_migrate.dart'),
          isNot(isFile),
        );
      },
    );

    test('a non-positive --from is a usage error', () async {
      final code = await runner.run(
        [
          'entity',
          'migrate',
          'Product',
          '--from',
          '0',
          '--to',
          '2',
          '-C',
          temp.path,
        ],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('--> fix:'));
    });

    test('a trailing underscore in the entity name is a usage error', () async {
      final code = await runner.run(
        [
          'entity',
          'migrate',
          'Product_',
          '--from',
          '1',
          '--to',
          '2',
          '-C',
          temp.path,
        ],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('invalid entity name "Product_"'));
      expect(
        File('${temp.path}/lib/migrations/product__migrate.dart'),
        isNot(isFile),
      );
    });

    test(
      'a consecutive underscore in the entity name is a usage error',
      () async {
        final code = await runner.run(
          [
            'entity',
            'migrate',
            'Product__x',
            '--from',
            '1',
            '--to',
            '2',
            '-C',
            temp.path,
          ],
          out: out,
          err: err,
        );

        expect(code, ExitProtocol.usage);
        expect(err.toString(), contains('invalid entity name "Product__x"'));
      },
    );

    test(
      'a single internal underscore in the entity name is accepted',
      () async {
        final code = await runner.run(
          [
            'entity',
            'migrate',
            'Product_Item',
            '--from',
            '1',
            '--to',
            '2',
            '-C',
            temp.path,
          ],
          out: out,
          err: err,
        );

        expect(code, ExitProtocol.success);
        expect(
          File('${temp.path}/lib/migrations/product_item_migrate.dart'),
          isFile,
        );
      },
    );
  });
}

/// A staleness probe that never warns (mirrors `init_command_test.dart`).
class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

BinaryStaleness quietStaleness() => _QuietStaleness();
