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
}
