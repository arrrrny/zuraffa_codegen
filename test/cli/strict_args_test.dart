import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/strict_args.dart';

/// The shared strict flag grammar (zuraffa_codegen#132).
///
/// Every command routes its argv through [rejectUnknownFlags] so a misspelled
/// flag is a usage error (exit `2` via [CliUsageException]) instead of a silent
/// no-op — the false-green defect a CI gate could not catch.
void main() {
  group('rejectUnknownFlags', () {
    test('returns positionals and ignores allowed flags', () {
      final positionals = rejectUnknownFlags(
        ['entity:Product', '--json', 'extra'],
        allowed: {'--json'},
      );
      expect(positionals, ['entity:Product', 'extra']);
    });

    test('consumes the value of a valued flag', () {
      final positionals = rejectUnknownFlags(
        ['--spec', '{"a":1}', 'entity:Product'],
        valued: {'--spec'},
      );
      expect(positionals, ['entity:Product']);
    });

    test('throws on an unknown flag', () {
      expect(
        () => rejectUnknownFlags(['--bogus'], allowed: {'--json'}),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('unknown flag "--bogus"'),
          ),
        ),
      );
    });

    test('throws when a valued flag has no value after it', () {
      expect(
        () => rejectUnknownFlags(['--spec'], valued: {'--spec'}),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('missing value after --spec'),
          ),
        ),
      );
    });

    test('a bare positional list passes through unchanged', () {
      expect(rejectUnknownFlags(['a', 'b']), ['a', 'b']);
    });
  });
}
