/// The ZFA008 semantics audit: interactive nodes must be labelled
/// (ZCG-010 / issue #66).
///
/// Accessibility is emitted, not optional, so a generation run that meets an
/// interactive [UiNode] with no `semanticsLabel` reports one [ZfaDiagnostic]
/// per offending node instead of emitting an unlabelled control. The audit is a
/// pure function of the tree — no analyzer, no I/O — so the same input always
/// yields byte-identical diagnostics.
library;

import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';

/// A stable `ZFA0NN` diagnostic code.
///
/// The code is an API: agents parse it, so it is never derived from prose.
enum ZfaDiagnosticCode {
  /// An interactive node omitted `semanticsLabel` (ZCG-010).
  zfa008('ZFA008', 'interactive node omits semanticsLabel');

  /// Creates a code with its wire [code] and one-line [summary].
  const ZfaDiagnosticCode(this.code, this.summary);

  /// The wire token, e.g. `'ZFA008'`.
  final String code;

  /// What the code means, in one line.
  final String summary;

  /// The remediation hint every diagnostic of this code carries.
  String get fixHint => switch (this) {
    zfa008 =>
      'set semanticsLabel on the ${UiNodeKind.interactiveKinds.length} '
          'interactive kinds (button, iconButton, textField), or pass '
          'excludeFromSemantics: true for a node that is intentionally hidden '
          'from the a11y tree',
  };
}

/// One diagnostic a generation run surfaced.
class ZfaDiagnostic {
  /// A diagnostic of [code] at [nodePath].
  const ZfaDiagnostic({
    required this.code,
    required this.nodePath,
    required this.message,
  });

  /// The stable code, e.g. `ZFA008`.
  final ZfaDiagnosticCode code;

  /// The dotted path of the offending node, e.g. `'form.submit'`.
  final String nodePath;

  /// What is wrong with the node, in one line.
  final String message;

  @override
  String toString() =>
      '${code.code} $nodePath: $message\n--> fix: ${code.fixHint}';
}

/// Audits a [UiNode] tree for the a11y rules the skin emitters enforce.
abstract final class SemanticsAudit {
  /// Every ZFA008 diagnostic in [root], in declaration order.
  ///
  /// The walk is depth-first over [UiNode.children], so a parent's own
  /// diagnostic precedes its children's and siblings keep declaration order —
  /// the order an operator reads the report in.
  static List<ZfaDiagnostic> audit(UiNode root) {
    final diagnostics = <ZfaDiagnostic>[];
    _visit(root, '', diagnostics);
    return List.unmodifiable(diagnostics);
  }

  static void _visit(UiNode node, String parentPath, List<ZfaDiagnostic> out) {
    final path = parentPath.isEmpty ? node.name : '$parentPath.${node.name}';
    if (node.needsSemanticsLabel) {
      out.add(
        ZfaDiagnostic(
          code: ZfaDiagnosticCode.zfa008,
          nodePath: path,
          message:
              '${node.kind.name} "${node.name}" has no semanticsLabel '
              '(${ZfaDiagnosticCode.zfa008.summary})',
        ),
      );
    }
    for (final child in node.children) {
      _visit(child, path, out);
    }
  }
}
