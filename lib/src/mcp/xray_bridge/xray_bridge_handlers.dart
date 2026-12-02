/// The live widget-tree X-Ray handlers (ZCG-012, #46).
///
/// The store/intent probes of [XrayVmBridge] answer "what is the app holding?"
/// and "what does the app do with this intent?". [XrayBridgeHandlers] adds the
/// structural pair an agent needs to SEE and DIFF a running app:
///
///   * [XrayBridgeHandlers.tree] — the live `UiNode`/widget tree the app's probe
///     reports, parsed into an [XrayTreeNode];
///   * [XrayBridgeHandlers.diff] — the structural [XrayDiff] between the two
///     snapshots the app's probe reports.
///
/// Both travel over the same generic [XrayVmBridge.evaluate] seam — one JSON
/// payload in, one JSON payload out, evaluated inside the running isolate — so
/// a malformed answer is a [ZfaMisuseError] carrying the app's own remediation
/// instead of a stack frame. The module is pure Dart and emits no code, so it
/// holds no `StringBuffer`: the no_string_buffer conformance gate scans all of
/// `lib/`.
library;

import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

/// The widget-tree probe a live app exposes for [XrayBridgeHandlers.tree].
const String kXrayTreeProbe = 'zfaXrayTreeJson';

/// The tree-diff probe a live app exposes for [XrayBridgeHandlers.diff].
const String kXrayDiffProbe = 'zfaXrayDiffJson';

/// Reads the live widget tree and its structural diff over [bridge] (ZCG-012).
final class XrayBridgeHandlers {
  /// Handlers over [bridge], the live-app seam the probes are evaluated on.
  const XrayBridgeHandlers({required XrayVmBridge bridge}) : _bridge = bridge;

  final XrayVmBridge _bridge;

  /// The live widget tree the app's [kXrayTreeProbe] reports.
  ///
  /// Throws a [ZfaMisuseError] when the answer carries no `root` object or a
  /// node without a string id/name — never a silently-empty tree.
  Future<XrayTreeNode> tree() async {
    final answer = await _bridge.evaluate(kXrayTreeProbe, const {});
    final root = answer['root'];
    if (root is! Map<String, Object?>) {
      throw ZfaMisuseError(
        'the X-Ray tree answer carries no "root" object: ${_brief(answer)}',
        fixHint:
            'answer $kXrayTreeProbe with {"root":{"id":…,"name":…,"children":…}}',
      );
    }
    final Object? decoded;
    try {
      decoded = XrayTreeNode.fromJson(root);
    } on FormatException catch (error) {
      throw ZfaMisuseError(
        'the X-Ray tree answer is malformed: ${error.message}',
        fixHint:
            'each node needs a non-empty string "id" and a string "name", e.g. '
            '{"id":"n1","name":"Scaffold","children":[]}',
      );
    }
    return decoded as XrayTreeNode;
  }

  /// The structural [XrayDiff] between the `before`/`after` trees the app's
  /// [kXrayDiffProbe] reports.
  ///
  /// Throws a [ZfaMisuseError] when either snapshot is missing or malformed,
  /// so a diff is never computed against an empty tree by accident.
  Future<XrayDiff> diff() async {
    final answer = await _bridge.evaluate(kXrayDiffProbe, const {});
    final before = _node(answer, 'before');
    final after = _node(answer, 'after');
    return XrayDiff.between(before, after);
  }

  XrayTreeNode _node(Map<String, Object?> answer, String key) {
    final raw = answer[key];
    if (raw is! Map<String, Object?>) {
      throw ZfaMisuseError(
        'the X-Ray diff answer carries no "$key" object: ${_brief(answer)}',
        fixHint:
            'answer $kXrayDiffProbe with {"before":{…},"after":{…}} — each a '
            'tree of {"id":…,"name":…,"children":…} nodes',
      );
    }
    try {
      return XrayTreeNode.fromJson(raw);
    } on FormatException catch (error) {
      throw ZfaMisuseError(
        'the X-Ray diff "$key" tree is malformed: ${error.message}',
        fixHint: 'each node needs a non-empty string "id" and a string "name"',
      );
    }
  }
}

/// [value] on one line, at most 200 characters — an answer that must not flood
/// a tool result with a whole tree.
String _brief(Map<String, Object?> value) {
  final oneLine = value.toString().replaceAll('\n', ' ').trim();
  return oneLine.length <= 200 ? oneLine : '${oneLine.substring(0, 200)}…';
}
