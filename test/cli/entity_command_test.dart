import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/entity_command.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

/// `zfa entity migrate <Entity> --from <n> --to <m>` — CLI grammar and the
/// file it writes (issue #71 / ZCG-005). The emitted upcaster's shape and
/// runtime behavior are pinned in
/// `test/plugins/migrate/upcaster_emitter_test.dart`.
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
      expect(target.existsSync(), isTrue);
      final source = target.readAsStringSync();
      expect(source, contains('migrateProduct('));
      expect(source, contains("current['schemaVersion'] = 2;"));
      expect(out.toString(), contains('product_migrate.dart'));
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
      expect(err.toString(), contains('unknown entity subcommand "destroy"'));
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
          File('${temp.path}/lib/migrations/product_migrate.dart').existsSync(),
          isFalse,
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
        File('${temp.path}/lib/migrations/product__migrate.dart').existsSync(),
        isFalse,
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
          File(
            '${temp.path}/lib/migrations/product_item_migrate.dart',
          ).existsSync(),
          isTrue,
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
