import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/payload_validator.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';

/// Mirror test for `payload_validator.dart` (TDD pairing, ZCG-010 / issue #44).
void main() {
  final registry = UiNodeRegistry(
    nodes: const [UiNodeContract(contractId: 'zfa.button', kind: 'button')],
  );

  group('UiPayloadValidator', () {
    test('accepts a known scheme and balanced visibility', () {
      final outcome = UiPayloadValidator(registry: registry).validate(
        const UiPayload(
          contractId: 'zfa.button',
          binding: 'store:user.name',
          visibleWhen: 'user.isLoggedIn',
        ),
      );
      expect(outcome.valid, isTrue);
      expect(outcome.errors, isEmpty);
    });

    test('flags a closing paren with no opener (depth below zero)', () {
      final outcome = UiPayloadValidator(
        registry: registry,
      ).validate(const UiPayload(contractId: 'zfa.button', visibleWhen: 'a)'));
      expect(outcome.valid, isFalse);
      expect(outcome.errors, contains(contains('visibleWhen')));
    });

    test('flags unknown scheme, contract and unbalanced visibility', () {
      final outcome = UiPayloadValidator(registry: registry).validate(
        const UiPayload(
          contractId: 'zfa.unknown',
          binding: 'bogus:x',
          visibleWhen: 'a(',
        ),
      );
      expect(outcome.valid, isFalse);
      expect(outcome.errors, hasLength(3));
    });

    test(
      'rejects a colon-less binding (no scheme separator) — issue #2208',
      () {
        final outcome = UiPayloadValidator(
          registry: registry,
        ).validate(const UiPayload(contractId: 'zfa.button', binding: 'store'));
        expect(outcome.valid, isFalse);
        expect(outcome.errors, contains(contains('binding')));
      },
    );

    test(
      'rejects a binding with an empty or whitespace-only path — issue #2208',
      () {
        for (final binding in const ['store:', 'store:   ', 'store:\t ']) {
          final outcome = UiPayloadValidator(registry: registry)
              .validate(UiPayload(contractId: 'zfa.button', binding: binding));
          expect(outcome.valid, isFalse, reason: binding);
          expect(outcome.errors, contains(contains('binding')));
        }
      },
    );

    test(
      'accepts a non-empty path for every known scheme (negative control)',
      () {
        for (final binding in const ['store:a', 'ui:b', 'domain:c']) {
          final outcome = UiPayloadValidator(registry: registry)
              .validate(UiPayload(contractId: 'zfa.button', binding: binding));
          expect(outcome.valid, isTrue, reason: binding);
          expect(outcome.errors, isEmpty);
        }
      },
    );
  });
}
