import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/zfa_cli.dart';

void main() {
  group('zfa_cli barrel', () {
    test('exports the exit protocol', () {
      expect(ExitProtocol.success, 0);
      expect(
        ExitProtocol.canonicalize(ExitProtocol.legacyUsage),
        ExitProtocol.usage,
      );
      expect(ExitProtocol.fixLine('do it'), '--> fix: do it');
    });

    test('exports the staleness probe', () {
      expect(isVmExecutableName('dart'), isTrue);
      expect(isVmExecutableName('zfa'), isFalse);
      expect(StalenessSkipReason.values, isNotEmpty);
    });

    test('exports the compiled-child contract', () {
      expect(kZfaAllowJitEnv, 'ZFA_ALLOW_JIT');
      expect(kZfaBinaryName, isNotEmpty);
      expect(ZfaExecutable, isNotNull);
    });

    test('exports the CLI runner', () {
      expect(CliRunner, isNotNull);
      expect(CausalFailureFormatter, isNotNull);
    });
  });
}
