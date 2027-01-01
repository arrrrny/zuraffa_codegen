/// The ZFA_A11Y_LABEL semantics audit: interactive nodes must be labelled
/// (ZCG-010 / issue #66).
///
/// Accessibility is emitted, not optional, so a generation run that meets an
/// interactive [UiNode] with no `semanticsLabel` reports one [ZfaDiagnostic]
/// per offending node instead of emitting an unlabelled control. The audit is a
/// pure function of the tree — no analyzer, no I/O — so the same input always
/// yields byte-identical diagnostics.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';

part 'semantics_audit.zorphy.dart';

/// A stable diagnostic code; an audit code need not be a `ZFA0NN` boundary code.
///
/// The code is an API: agents parse it, so it is never derived from prose.
enum ZfaDiagnosticCode {
  /// An interactive node omitted `semanticsLabel` (ZCG-010).
  zfa008('ZFA_A11Y_LABEL', 'interactive node omits semanticsLabel');

  /// Creates a code with its wire [code] and one-line [summary].
  const ZfaDiagnosticCode(this.code, this.summary);

  /// The wire token, e.g. `'ZFA_A11Y_LABEL'`.
  final String code;

  /// What the code means, in one line.
  final String summary;

  /// The remediation hint every diagnostic of this code carries.
  String get fixHint => switch (this) {
    zfa008 =>
      'set semanticsLabel on the '
          '${UiNodeKind.interactiveKinds.map((k) => k.name).join(', ')} '
          'interactive kinds, pass excludeFromSemantics: true for a node '
          'hidden from the a11y tree, or register a custom widget with '
          '@ZfaWidgetComponent(contractId: ...)',
  };
}

/// One diagnostic a generation run surfaced.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ZfaDiagnostic`
/// owns equality, `hashCode`, `copyWith`, the wire codec and the field
/// rendering of the three values the audit reports.
@ZorphyValue()
@immutable
class $ZfaDiagnostic {
  /// A diagnostic of [code] at [nodePath].
  const $ZfaDiagnostic({
    required this.code,
    required this.nodePath,
    required this.message,
  });

  /// The stable code, e.g. `ZFA_A11Y_LABEL`.
  final ZfaDiagnosticCode code;

  /// The dotted path of the offending node, e.g. `'form.submit'`.
  final String nodePath;

  /// What is wrong with the node, in one line.
  final String message;
}

/// The operator-facing rendering of a [ZfaDiagnostic].
///
/// The generated archetype owns `toString()` (its field rendering), so the
/// report form the audit writes lives on an extension over the generated type
/// in the same library: behavior stays out of the state record.
extension ZfaDiagnosticReport on ZfaDiagnostic {
  /// `ZFA_A11Y_LABEL form.submit: <message>` followed by the code's `--> fix:` line.
  String get reportLine =>
      '${code.code} $nodePath: $message\n--> fix: ${code.fixHint}';
}

/// Audits a [UiNode] tree for the a11y rules the skin emitters enforce.
abstract final class SemanticsAudit {
  /// Every ZFA_A11Y_LABEL diagnostic in [root], in declaration order.
  ///
  /// The walk is depth-first over [UiNode.children], so a parent's own
  /// diagnostic precedes its children's and siblings keep declaration order —
  /// the order an operator reads the report in.
  ///
  /// [registeredContractIds] is the set of `contractId`s the skin vocabulary
  /// authority has registered (a `@ZfaWidgetComponent(contractId: ...)`
  /// custom widget). A [UiNodeKind.custom] node passes ZFA_A11Y_LABEL exactly when its
  /// [UiNode.contractId] is in that set; an unregistered custom widget is an
  /// unknown widget and fails (issue #70).
  static List<ZfaDiagnostic> audit(
    UiNode root, {
    Set<String> registeredContractIds = const {},
  }) {
    final diagnostics = <ZfaDiagnostic>[];
    _visit(root, '', registeredContractIds, diagnostics);
    return List.unmodifiable(diagnostics);
  }

  static void _visit(
    UiNode node,
    String parentPath,
    Set<String> registeredContractIds,
    List<ZfaDiagnostic> out,
  ) {
    final path = parentPath.isEmpty ? node.name : '$parentPath.${node.name}';
    if (_needsLabel(node, registeredContractIds)) {
      out.add(
        ZfaDiagnostic.fromTrusted(
          code: ZfaDiagnosticCode.zfa008,
          nodePath: path,
          message:
              '${node.kind.name} "${node.name}" has no semanticsLabel '
              '(${ZfaDiagnosticCode.zfa008.summary})',
        ),
      );
    }
    for (final child in node.children) {
      _visit(child, path, registeredContractIds, out);
    }
  }

  /// Whether [node] fails ZFA_A11Y_LABEL.
  ///
  /// A node excluded from the a11y tree is out of it by construction and never
  /// fails, whatever its kind. A built-in node otherwise fails exactly when
  /// [UiNode.needsSemanticsLabel] is true. A [UiNodeKind.custom] node is opaque
  /// and non-interactive, so it fails only when its [UiNode.contractId] is
  /// missing or not in [registeredContractIds] — an unknown widget the skin
  /// never registered.
  static bool _needsLabel(UiNode node, Set<String> registeredContractIds) {
    if (node.excludeFromSemantics) return false;
    if (node.kind == UiNodeKind.custom) {
      final contractId = node.contractId;
      return contractId == null || !registeredContractIds.contains(contractId);
    }
    return node.needsSemanticsLabel;
  }
}
