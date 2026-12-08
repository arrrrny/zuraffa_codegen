import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

void main() {
  test('the canonical codes are the ratified ones', () {
    expect(ExitProtocol.success, 0);
    expect(ExitProtocol.failure, 1);
    expect(ExitProtocol.usage, 2);
    expect(ExitProtocol.drift, 3);
    expect(ExitProtocol.conflict, 4);
  });

  test('canonicalize maps the legacy EX_USAGE code onto usage', () {
    expect(
      ExitProtocol.canonicalize(ExitProtocol.legacyUsage),
      ExitProtocol.usage,
    );
  });

  test('legacyUsage is the pre-protocol EX_USAGE code, 64', () {
    // The canonicalize test above reads the symbol on both sides, so it stays
    // green for any value the constant takes. Pin the literal, and the numeric
    // input a real caller still passes.
    expect(ExitProtocol.legacyUsage, 64);
    expect(ExitProtocol.canonicalize(64), ExitProtocol.usage);
  });

  test('canonicalize passes every other code through unchanged', () {
    for (final code in [0, 1, 2, 3, 4, 137]) {
      expect(ExitProtocol.canonicalize(code), code, reason: 'code $code');
    }
  });

  test('fixLine is the machine-actionable convention', () {
    expect(ExitProtocol.fixLine('run zfa help'), '--> fix: run zfa help');
  });

  test('tableDoc documents every canonical code', () {
    for (final code in ['0', '1', '2', '3', '4']) {
      expect(
        ExitProtocol.tableDoc.split('\n').any((line) => line.startsWith(code)),
        isTrue,
        reason: 'tableDoc must document code $code',
      );
    }
  });

  test('tableDoc spells every code line out in full', () {
    // `startsWith` cannot see a character change inside a line, so the table
    // that `zfa --help` prints verbatim had no assertion on its content. A
    // mutation inside a row must fail here.
    expect(ExitProtocol.tableDoc.trim().split('\n'), const [
      '0  success   the operation ran and passed',
      '1  failure   honest negative verdict (RED, audit failure, runtime)',
      '2  usage     the operation could not run as invoked',
      '3  drift     contract, manifest or traceability drift',
      '4  conflict  state conflict - concurrent ownership, stale evidence',
    ]);
  });
}
