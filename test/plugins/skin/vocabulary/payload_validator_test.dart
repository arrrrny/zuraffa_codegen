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
  });
}
