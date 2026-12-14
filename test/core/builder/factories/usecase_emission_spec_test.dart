import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_emission_spec.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

UseCaseEmissionSpec spec({
  String name = 'FetchOrder',
  String? registryHelperName,
}) => UseCaseEmissionSpec(
  name: name,
  inputType: 'FetchOrderInput',
  outputType: 'Order',
  executeExpression: 'repository.fetch(input)',
  registryHelperName: registryHelperName,
);

void main() {
  group('UseCaseEmissionSpec resolved names', () {
    test('resolves the class name with exactly one UseCase suffix', () {
      expect(spec(name: 'FetchOrder').resolvedClassName, 'FetchOrderUseCase');
      expect(
        spec(name: 'FetchOrderUseCase').resolvedClassName,
        'FetchOrderUseCase',
      );
    });

    test('resolves the durable task name without the suffix', () {
      expect(spec(name: 'FetchOrder').resolvedTaskName, 'FetchOrder');
    });

    test('defaults the registry helper name from the task name', () {
      expect(
        spec(name: 'FetchOrder').resolvedRegistryHelperName,
        'registerFetchOrderDurableTask',
      );
    });

    test('an explicit registry helper name wins, a blank one falls back', () {
      expect(
        spec(
          name: 'FetchOrder',
          registryHelperName: 'registerCustom',
        ).resolvedRegistryHelperName,
        'registerCustom',
      );
      expect(
        spec(
          name: 'FetchOrder',
          registryHelperName: '   ',
        ).resolvedRegistryHelperName,
        'registerFetchOrderDurableTask',
      );
    });
  });

  group('UseCaseEmissionException', () {
    ProofDiagnostic diagnostic(String code, String message) =>
        ProofDiagnostic.fromTrusted(
          code: code,
          severity: ProofSeverity.error,
          filePath: '<usecase_spec>',
          line: 1,
          column: 1,
          message: message,
          fixHint: '--> fix: $message',
        );

    test('carries the first diagnostic and every diagnostic', () {
      final exception = UseCaseEmissionException([
        diagnostic('ZFA009', 'first'),
        diagnostic('ZFA009', 'second'),
      ]);
      expect(exception.code, 'ZFA009');
      expect(exception.message, 'first');
      expect(exception.fixHint, '--> fix: first');
      expect(exception.diagnostics, hasLength(2));
    });

    test('toString renders one line per diagnostic', () {
      final exception = UseCaseEmissionException([
        diagnostic('ZFA009', 'first'),
        diagnostic('ZFA009', 'second'),
      ]);
      expect(exception.toString().split('\n'), hasLength(2));
    });

    test('refuses an empty diagnostic list', () {
      expect(
        () => UseCaseEmissionException(const <ProofDiagnostic>[]),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
