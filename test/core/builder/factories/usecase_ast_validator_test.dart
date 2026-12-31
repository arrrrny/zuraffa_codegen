import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_ast_validator.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_emission_spec.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';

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

    test('a closure with its own parameter names is accepted', () {
      // The identity source is itself a closure `(order) => ...`: its
      // parameters are the identity inputs, not the wrapper's `input`
      // (issue #2212).
      final findings = validator.validate(
        durable(
          identityFields: const [],
          identityExpression: "(order) => {'id': order.id}",
        ),
      );
      expect(findings, isEmpty);
    });

    test('an empty map inside a nested lambda is not the identity return', () {
      // The nested lambda's empty map is not the outer map's value: the outer
      // map is non-empty and input-derived, so ZFA009 must not flag it
      // (issue #2212).
      final findings = validator.validate(
        durable(
          identityFields: const [],
          identityExpression:
              "{'id': input.orderId, 'x': (() => <String, int>{})()}",
        ),
      );
      expect(findings, isEmpty);
    });

    test('a named-argument label does not count as referencing input', () {
      // `helper(input: 1)` names a callee parameter, it does not read the
      // identity input, so ZFA009 must refuse it (issue #2212).
      final findings = validator.validate(
        durable(
          identityFields: const [],
          identityExpression: 'helper(input: 1)',
        ),
      );
      expect(findings, hasLength(1));
      expect(findings.single.message, contains('does not reference'));
    });

    test('a real reference beside a named-argument label still counts', () {
      // Negative control: the label is excluded, but the genuine
      // `input.id` receiver still counts as a reference.
      final findings = validator.validate(
        durable(
          identityFields: const [],
          identityExpression: "{'id': helper(input: input.id)}",
        ),
      );
      expect(findings, isEmpty);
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

    test('conflicting templates are refused (zuraffa_codegen#2167)', () {
      const streaming = UseCaseStreamingSpec(
        serviceField: '_offerService',
        sourceMethod: 'watchOffers',
        itemMethod: 'compare',
      );
      const freshness = UseCaseStoreFreshnessSpec(
        serviceField: '_pricePort',
        portMethod: 'fetch',
        keyExpression: 'intent.listingId',
        freshnessWindow: Duration(minutes: 5),
      );
      // streaming + storeFreshness
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'Both',
            inputType: 'In',
            outputType: 'Out',
            streaming: streaming,
            storeFreshness: freshness,
          ),
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'streaming + storeFreshness emitted an unused_import',
      );
      // isDurable + streaming
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'DurableStream',
            inputType: 'In',
            outputType: 'Out',
            isDurable: true,
            identityFields: <String>['id'],
            phases: <DurablePhaseSpec>[phase],
            streaming: streaming,
          ),
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'a durable use case cannot use the streaming template',
      );
      // isDurable + storeFreshness
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'DurableFresh',
            inputType: 'In',
            outputType: 'Out',
            isDurable: true,
            identityFields: <String>['id'],
            storeFreshness: freshness,
          ),
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'a durable use case cannot use the storeFreshness template',
      );
      // !isDurable + durableGuard
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'EphemeralGuard',
            inputType: 'In',
            outputType: 'Out',
            executeExpression: 'Result.ok(input)',
            durableGuard: UseCaseDurableGuardSpec(),
          ),
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'a durable guard requires a durable use case',
      );
      // phases + streaming (standard)
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'PhasedStream',
            inputType: 'In',
            outputType: 'Out',
            executeExpression: 'Result.ok(input)',
            streaming: streaming,
            phases: <DurablePhaseSpec>[phase],
          ),
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'phases cannot be combined with the streaming template',
      );
      // phases + storeFreshness (standard)
      expect(
        () => validator.validateStructural(
          const UseCaseEmissionSpec(
            name: 'PhasedFreshness',
            inputType: 'In',
            outputType: 'Out',
            executeExpression: 'Result.ok(input)',
            storeFreshness: freshness,
            phases: <DurablePhaseSpec>[phase],
          ),
        ),
        throwsA(isA<ArgumentError>()),
        reason: 'phases cannot be combined with the storeFreshness template',
      );
    });
  });
}
