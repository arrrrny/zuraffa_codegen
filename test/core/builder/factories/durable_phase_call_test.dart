import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_phase_call.dart';

void main() {
  group('DurablePhaseCall hints', () {
    Set<String> named(String hint) => hint
        .split(RegExp(r',| or '))
        .map((name) => name.replaceAll('"', '').trim())
        .toSet();

    test('the ephemeral hint names exactly the non-runtime conventions', () {
      expect(named(DurablePhaseCall.ephemeralHint), {
        for (final call in DurablePhaseCall.values)
          if (call != DurablePhaseCall.phaseRuntime) call.name,
      });
    });

    test('the grammar hint names every convention', () {
      expect(named(DurablePhaseCall.grammarHint), {
        for (final call in DurablePhaseCall.values) call.name,
      });
    });
  });
}
