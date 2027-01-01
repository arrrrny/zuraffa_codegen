import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';
import 'package:zuraffa_codegen/src/core/diagnostics/semantics_audit.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// The ZFA_A11Y_LABEL semantics audit (ZCG-010 / issue #66).
///
/// The contract under test: an interactive `UiNode` (button / iconButton /
/// textField) that omits `semanticsLabel` fails ZFA_A11Y_LABEL, one
/// diagnostic per offending node, each naming the node path and carrying the
/// `--> fix:` line the `zfa` exit protocol requires. A node that is labelled,
/// excluded from semantics, or merely presentational never produces one.
void main() {
  const labelledButton = UiNode(
    name: 'submit',
    kind: UiNodeKind.button,
    semanticsLabel: 'Submit order',
    semanticsRole: UiSemanticsRole.button,
  );
  const bareButton = UiNode(name: 'submit', kind: UiNodeKind.button);
  const bareIconButton = UiNode(name: 'close', kind: UiNodeKind.iconButton);
  const bareTextField = UiNode(name: 'email', kind: UiNodeKind.textField);
  const excludedButton = UiNode(
    name: 'submit',
    kind: UiNodeKind.button,
    excludeFromSemantics: true,
  );
  const title = UiNode(name: 'title', kind: UiNodeKind.text);

  group('ZfaDiagnosticCode.zfa008', () {
    test('carries a dedicated a11y wire code outside the ZFA0NN range', () {
      expect(ZfaDiagnosticCode.zfa008.code, 'ZFA_A11Y_LABEL');
      expect(ZfaDiagnosticCode.zfa008.code, isNot('ZFA008'));
    });

    test('carries a remediation hint', () {
      expect(ZfaDiagnosticCode.zfa008.fixHint, isNotEmpty);
    });

    test('fixHint derives the interactive-kind names from '
        'UiNodeKind.interactiveKinds', () {
      final derived = UiNodeKind.interactiveKinds.map((k) => k.name).join(', ');
      expect(
        ZfaDiagnosticCode.zfa008.fixHint,
        contains('$derived interactive kinds'),
        reason:
            'the hint must list the kinds from the set, not a hardcoded '
            'copy that drifts when a kind is added',
      );
    });
  });

  group('ZfaDiagnosticCode vs BoundaryRule wire codes', () {
    test('no ZfaDiagnosticCode.code collides with any BoundaryRule.code', () {
      final diagnosticCodes = ZfaDiagnosticCode.values
          .map((c) => c.code)
          .toSet();
      final boundaryCodes = BoundaryRule.values.map((r) => r.code).toSet();
      expect(
        diagnosticCodes.intersection(boundaryCodes),
        isEmpty,
        reason:
            'a shared wire token makes an a11y finding indistinguishable '
            'from a contract-skew finding',
      );
    });
  });

  group('SemanticsAudit — ZFA_A11Y_LABEL', () {
    test('fails a button with no semanticsLabel', () {
      final diagnostics = SemanticsAudit.audit(bareButton);

      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.code, ZfaDiagnosticCode.zfa008);
      expect(diagnostics.single.nodePath, 'submit');
    });

    test('fails an iconButton with no semanticsLabel', () {
      expect(
        SemanticsAudit.audit(bareIconButton).single.code,
        ZfaDiagnosticCode.zfa008,
      );
    });

    test('fails a textField with no semanticsLabel', () {
      expect(
        SemanticsAudit.audit(bareTextField).single.code,
        ZfaDiagnosticCode.zfa008,
      );
    });

    test('passes an interactive node that carries a label', () {
      expect(SemanticsAudit.audit(labelledButton), isEmpty);
    });

    test('passes an interactive node excluded from semantics', () {
      expect(SemanticsAudit.audit(excludedButton), isEmpty);
    });

    test('passes a presentational node with no label', () {
      expect(SemanticsAudit.audit(title), isEmpty);
    });

    test('passes a registered custom widget with no label', () {
      // A `@ZfaWidgetComponent(contractId: ...)` custom widget registered in
      // the skin vocabulary compiles and passes ZFA_A11Y_LABEL (issue #70): the
      // generator treats it as an opaque, non-interactive kind.
      const custom = UiNode(
        name: 'chart',
        kind: UiNodeKind.custom,
        contractId: 'myapp.chart',
      );

      expect(
        SemanticsAudit.audit(custom, registeredContractIds: {'myapp.chart'}),
        isEmpty,
      );
    });

    test('fails a custom widget whose contractId is not registered', () {
      const custom = UiNode(
        name: 'chart',
        kind: UiNodeKind.custom,
        contractId: 'myapp.chart',
      );

      final diagnostics = SemanticsAudit.audit(custom);

      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.code, ZfaDiagnosticCode.zfa008);
      expect(diagnostics.single.nodePath, 'chart');
    });

    test('fails a custom widget with no contractId', () {
      const custom = UiNode(name: 'chart', kind: UiNodeKind.custom);

      final diagnostics = SemanticsAudit.audit(custom);

      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.code, ZfaDiagnosticCode.zfa008);
      expect(diagnostics.single.nodePath, 'chart');
    });

    test('passes a custom widget excluded from semantics', () {
      // An excluded node is out of the a11y tree by construction, so an
      // unregistered custom widget with `excludeFromSemantics: true` passes
      // ZFA_A11Y_LABEL — the fixHint's "excludeFromSemantics: true" escape applies to
      // custom nodes too.
      const custom = UiNode(
        name: 'chart',
        kind: UiNodeKind.custom,
        contractId: 'myapp.chart',
        excludeFromSemantics: true,
      );

      expect(SemanticsAudit.audit(custom), isEmpty);
    });

    test('reports one diagnostic per offending node, in declaration order', () {
      const tree = UiNode(
        name: 'form',
        kind: UiNodeKind.container,
        children: [bareButton, labelledButton, bareTextField],
      );

      final diagnostics = SemanticsAudit.audit(tree);

      expect(diagnostics.map((d) => d.nodePath).toList(), [
        'form.submit',
        'form.email',
      ]);
    });

    test('is deterministic — same tree, same diagnostics', () {
      const tree = UiNode(
        name: 'form',
        kind: UiNodeKind.container,
        children: [bareButton, bareIconButton],
      );

      expect(
        SemanticsAudit.audit(tree).map((d) => d.toString()).toList(),
        SemanticsAudit.audit(tree).map((d) => d.toString()).toList(),
      );
    });
  });

  group('ZfaDiagnostic', () {
    // The generated value archetype owns `toString` (its field rendering), so
    // the operator-facing report form is the extension's `reportLine`.
    test('reportLine renders the code, the node path and the fix line', () {
      final rendered = SemanticsAudit.audit(bareButton).single.reportLine;

      expect(rendered, contains('ZFA_A11Y_LABEL'));
      expect(rendered, contains('submit'));
      expect(rendered, contains('--> fix: '));
    });

    test('toString renders every field', () {
      final rendered = SemanticsAudit.audit(bareButton).single.toString();

      expect(rendered, startsWith('ZfaDiagnostic('));
      expect(rendered, contains('nodePath: submit'));
      expect(rendered, contains('message: '));
    });

    test('compares structurally', () {
      final first = SemanticsAudit.audit(bareButton).single;
      final second = SemanticsAudit.audit(bareButton).single;

      expect(first, equals(second));
      expect(first.hashCode, equals(second.hashCode));
    });
  });
}
