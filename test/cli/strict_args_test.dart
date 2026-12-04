import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/strict_args.dart';

/// The strict flag grammar is shared by every command so a typo cannot become a
/// false green (zuraffa_codegen#132). These pin [rejectUnknownFlags] directly.
void main() {
  group('rejectUnknownFlags', () {
    test('collects positionals and ignores allowed flags', () {
      final positionals = rejectUnknownFlags(
        ['entity:Product', '--json', 'check'],
        allowed: {'--json'},
      );
      expect(positionals, ['entity:Product', 'check']);
    });

    test('consumes the value of a valued flag', () {
      final positionals = rejectUnknownFlags(
        ['--spec', '{"a":1}', 'entity:Product'],
        valued: {'--spec'},
      );
      expect(positionals, ['entity:Product']);
    });

    test('throws when a valued flag has no value', () {
      expect(
        () => rejectUnknownFlags(['--spec'], valued: {'--spec'}),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.toString(),
            'message',
            contains('missing value after --spec'),
          ),
        ),
      );
    });

    test('throws on an unknown flag', () {
      expect(
        () => rejectUnknownFlags(['--totally-bogus-flag']),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.toString(),
            'message',
            contains('unknown flag'),
          ),
        ),
      );
    });
  });
}
