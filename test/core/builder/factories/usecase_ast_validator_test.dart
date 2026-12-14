import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_ast_validator.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_emission_spec.dart';

/// The validation seam the emitter delegates to: the `ZFA009` identity rules
/// and the structural contract that raises `ArgumentError`.
void main() {
  const validator = UseCaseAstValidator();

  const phase = DurablePhaseSpec(
    name: 'reserve',
    inputType: 'Order',
    outputType: 'Reservation',
    executeExpression: '(phaseInput, runtime) async => Result.ok(phaseInput)',
  );

  UseCaseEmissionSpec durable({
    List<String> identityFields = const <String>['orderId'],
    String? identityExpression,
  }) => UseCaseEmissionSpec(
    name: 'Checkout',
    inputType: 'Order',
    outputType: 'Receipt',
    isDurable: true,
    identityFields: identityFields,
    identityExpression: identityExpression,
    phases: const <DurablePhaseSpec>[phase],
  );

  group('validate', () {
    test('a standard use case has no durable identity to validate', () {
      expect(
        validator.validate(
          const UseCaseEmissionSpec(
            name: 'FetchOrder',
            inputType: 'In',
            outputType: 'Out',
            executeExpression: 'Result.ok(input)',
          ),
        ),
        isEmpty,
      );
    });

    test('a durable task with no identity is one ZFA009 at the spec path', () {
      final findings = validator.validate(durable(identityFields: const []));
      expect(findings, hasLength(1));
      expect(findings.single.code, 'ZFA009');
      expect(findings.single.filePath, UseCaseAstValidator.specLocation);
    });

    test('a duplicate identity field is reported, not collapsed', () {
      expect(
        validator.validate(
          durable(identityFields: const ['orderId', 'orderId']),
        ),
        hasLength(1),
      );
    });

    test('a non-deterministic identity expression is refused', () {
      final findings = validator.validate(
        durable(
          identityFields: const [],
          identityExpression: "{'t': DateTime.now(), 'id': input.orderId}",
        ),
      );
      expect(findings, hasLength(1));
      expect(findings.single.message, contains('deterministic'));
    });

    test('an identity expression that ignores input is refused', () {
      final findings = validator.validate(
        durable(
          identityFields: const [],
          identityExpression: "{'id': 'static'}",
        ),
      );
      expect(findings, hasLength(1));
      expect(findings.single.message, contains('does not reference'));
    });
  });

  group('validateStructural', () {
    test('a non-PascalCase name is an actionable ArgumentError', () {
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'fetchOrder',
            inputType: 'In',
            outputType: 'Out',
            executeExpression: 'Result.ok(input)',
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message.toString(),
            'message',
            contains('--> fix:'),
          ),
        ),
      );
    });

    test('a durable task with no phases is refused', () {
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'Checkout',
            inputType: 'Order',
            outputType: 'Receipt',
            isDurable: true,
            identityFields: <String>['orderId'],
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
