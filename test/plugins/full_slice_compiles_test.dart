import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// **W0 — the gate that makes the v8 promise falsifiable.**
///
/// Every other test in this package matches emitted strings or AST shapes.
/// None of them can see that the emitted slice does not compile, which is how
/// `EntityPlugin` shipped an archetype with no `$` prefix, no `part` directive,
/// no imports and a `@ZorphyIntent` missing its required `replaySafe`
/// (zuraffa_codegen#121, #122, #123).
///
/// This test plans a three-plugin vertical slice, materializes it through Gate 5
/// (`zfa make --check`) and requires the analyzer to accept it. It is the
/// executable statement of the layering contract: emitted code must resolve
/// against the published `zuraffa_core` and `zorphy_annotation` alone.
///
/// Skipped, not deleted: it is red on purpose until the emitter fixes land, and
/// a red test in the default lane would block every unrelated PR. Unskip in W2.
void main() {
  test(
    'the emitted vertical slice compiles clean under --fatal-infos',
    skip:
        'W0 red gate — unskip in W2 once zuraffa_codegen#121 (imports/part), '
        '#122 (archetype shape) and #123 (ZfaUseCase base) are fixed',
    () async {
      final outcome = await runMake(
        steps: [
          parseStepToken('entity:Product'),
          parseStepToken('repository:Product'),
          parseStepToken('usecase:UpdateProduct'),
        ],
        // The repo's own resolved package_config is the app's dependency set:
        // the slice may only import zuraffa_core and zorphy_annotation.
        root: Directory.current.path,
        check: true,
      );
      expect(
        outcome.exitCode,
        0,
        reason:
            'Gate 5 rejected the emitted slice:\n${outcome.lines.join('\n')}\n'
            '${outcome.diagnostics.join('\n')}',
      );
      expect(outcome.operations, isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
