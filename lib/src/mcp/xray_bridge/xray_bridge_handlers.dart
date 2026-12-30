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

import 'dart:convert';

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
  const XrayBridgeHandlers({required this.bridge});

  final XrayVmBridge bridge;

  /// The live widget tree the app's [kXrayTreeProbe] reports.
  ///
  /// Throws a [ZfaMisuseError] when the answer carries no `tree` or `root`
  /// object or a node without a string id/name — never a silently-empty tree.
  Future<XrayTreeNode> tree() async {
    final answer = await bridge.evaluate(kXrayTreeProbe, const {});
    // The generated zfaXrayTreeJson answers {"tree": <UiNode tree>} with
    // zuraffa_ui node keys (contractId/nodeType/type); the legacy
    // {"root": <id/name node>} shape is still accepted.
    final raw = answer['tree'] ?? answer['root'];
    if (raw == null) {
      throw ZfaMisuseError(
        'the X-Ray tree answer carries no "tree" or "root" object: '
        '${_brief(answer)}',
        fixHint:
            'answer $kXrayTreeProbe with '
            '{"tree":{"contractId":…,"nodeType":…,"children":…}}',
      );
    }
    final Object? decoded;
    try {
      decoded = xrayTreeNodeFromJson(_normalizeTreeNode(raw));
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

  /// The structural [XrayDiff] the app's [kXrayDiffProbe] reports.
  ///
  /// Two wire shapes are accepted, because the probe's answer evolved:
  ///
  ///  * the canonical `ZfaXrayDiff` payload `zuraffa_ui` emits
  ///    (`{"enabled":…,"added":[…],"removed":[…],"changed":{…},"moved":[…]}`
  ///    with optional `before`/`after` roots), optionally wrapped in a `diff`
  ///    key as either a map or a JSON string;
  ///  * the legacy `{"before": {…}, "after": {…}}` snapshot pair, from which
  ///    the diff is computed by node id.
  ///
  /// The canonical assertion surface wins when both are present: the roots are
  /// optional captures, while `added`/`removed`/`changed`/`moved` are what the
  /// app actually asserted. A malformed payload is a [ZfaMisuseError] naming
  /// the offending field, never a silently-empty diff.
  Future<XrayDiff> diff() async {
    final raw = await bridge.evaluate(kXrayDiffProbe, const {});
    final answer = _unwrap(raw);
    if (_isCanonical(answer)) return _canonical(answer);
    final before = _node(answer, 'before');
    final after = _node(answer, 'after');
    return xrayDiffBetween(before, after);
  }

  /// [answer] with an optional `diff` envelope removed.
  ///
  /// The generated probe answers `{"diff": <ZfaXrayDiff>}`; a hook forwarding
  /// `zuraffa_ui`'s own `diffJson()` puts a JSON string there instead.
  Map<String, Object?> _unwrap(Map<String, Object?> answer) {
    final diff = answer['diff'];
    if (diff == null) return answer;
    if (diff is Map<String, Object?>) return diff;
    if (diff is String) {
      final Object? decoded;
      try {
        decoded = jsonDecode(diff);
      } on FormatException catch (error) {
        throw ZfaMisuseError(
          'the X-Ray diff answer is not JSON: ${error.message}',
          fixHint: 'answer $kXrayDiffProbe with the ZfaXrayDiff object',
        );
      }
      if (decoded is Map<String, Object?>) return decoded;
    }
    throw ZfaMisuseError(
      'the X-Ray diff answer carries a non-object "diff": ${_brief(answer)}',
      fixHint:
          'answer $kXrayDiffProbe with the ZfaXrayDiff object, not '
          '${diff.runtimeType}',
    );
  }

  /// Whether [answer] carries the canonical `ZfaXrayDiff` assertion surface.
  bool _isCanonical(Map<String, Object?> answer) =>
      answer.containsKey('added') ||
      answer.containsKey('removed') ||
      answer.containsKey('changed') ||
      answer.containsKey('moved');

  /// The canonical payload decoded into the bridge's [XrayDiff] model.
  ///
  /// `added`/`removed` are the contract ids. `changed` maps each contract id
  /// to its field-level change; the bridge keeps the node type on each side as
  /// its `before`/`after` label. `moved` has no counterpart in the id/name
  /// model, so a move is recorded once per node as its position change
  /// (`<parent>#<index>`) unless that node already has a field change.
  XrayDiff _canonical(Map<String, Object?> answer) {
    final added = _ids(answer, 'added');
    final removed = _ids(answer, 'removed');
    final changes = <String, XrayNodeChange>{};
    final changed = answer['changed'];
    if (changed != null) {
      if (changed is! Map<String, Object?>) {
        throw ZfaMisuseError(
          'the X-Ray diff "changed" is not an object: '
          '${_brief(answer)}',
          fixHint: 'changed maps each contractId to its ZfaXrayNodeChange',
        );
      }
      for (final entry in changed.entries) {
        final change = entry.value;
        if (change is! Map<String, Object?>) {
          throw ZfaMisuseError(
            'the X-Ray diff "changed" entry "${entry.key}" is not an object: '
            '${change.runtimeType}',
            fixHint: 'changed maps each contractId to its ZfaXrayNodeChange',
          );
        }
        changes[entry.key] = XrayNodeChange(
          id: entry.key,
          before: _nodeLabel(change['before']),
          after: _nodeLabel(change['after']),
        );
      }
    }
    final moved = answer['moved'];
    if (moved != null) {
      if (moved is! List) {
        throw ZfaMisuseError(
          'the X-Ray diff "moved" is not a list: ${_brief(answer)}',
          fixHint: 'moved lists one {contractId, from, to} object per move',
        );
      }
      for (final entry in moved) {
        if (entry is! Map<String, Object?>) {
          throw ZfaMisuseError(
            'the X-Ray diff "moved" entry is not an object: ${_brief(answer)}',
            fixHint: 'moved lists one {contractId, from, to} object per move',
          );
        }
        final id = entry['contractId'];
        if (id is! String || id.isEmpty) {
          throw ZfaMisuseError(
            'the X-Ray diff "moved" entry carries no contractId: '
            '${_brief(answer)}',
            fixHint: 'moved lists one {contractId, from, to} object per move',
          );
        }
        changes.putIfAbsent(
          id,
          () => XrayNodeChange(
            id: id,
            before: _position(entry['from']),
            after: _position(entry['to']),
          ),
        );
      }
    }
    final ordered = changes.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return XrayDiff(added: added, removed: removed, changed: ordered);
  }

  /// The non-empty string ids of a canonical `added`/`removed` list, sorted
  /// so the tool result is deterministic regardless of wire order.
  List<String> _ids(Map<String, Object?> answer, String key) {
    final raw = answer[key];
    if (raw == null) return const [];
    if (raw is! List) {
      throw ZfaMisuseError(
        'the X-Ray diff "$key" is not a list: ${_brief(answer)}',
        fixHint: '"$key" lists contract ids',
      );
    }
    final ids = <String>[];
    for (final entry in raw) {
      if (entry is! String || entry.isEmpty) {
        throw ZfaMisuseError(
          'the X-Ray diff "$key" entry is not a contract id: '
          '${_brief(answer)}',
          fixHint: '"$key" lists contract ids',
        );
      }
      ids.add(entry);
    }
    return ids..sort();
  }

  /// One side of a canonical change: the node type, else its text, else empty.
  String _nodeLabel(Object? node) {
    if (node is Map<String, Object?>) {
      final type = node['nodeType'];
      if (type is String && type.isNotEmpty) return type;
      final text = node['text'];
      if (text is String && text.isNotEmpty) return text;
    }
    return '';
  }

  /// One side of a canonical move as `<parent>#<index>`.
  String _position(Object? value) {
    if (value is! Map<String, Object?>) return '?#?';
    final parent = value['parent'];
    final index = value['index'];
    return '${parent is String ? parent : 'root'}#${index is int ? index : '?'}';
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
      return xrayTreeNodeFromJson(raw);
    } on FormatException catch (error) {
      throw ZfaMisuseError(
        'the X-Ray diff "$key" tree is malformed: ${error.message}',
        fixHint: 'each node needs a non-empty string "id" and a string "name"',
      );
    }
  }
}

/// The tree envelope as a normalized root node map.
///
/// [raw] is the `tree` value: a node map, or a JSON string when a hook
/// forwards zuraffa_ui's own treeJson() verbatim. Each node is normalized to
/// the [XrayTreeNode] wire — `contractId`/`nodeType`/`type` (zuraffa_ui) or
/// the legacy `id`/`name` — so both spellings describe the same tree and the
/// zuraffa_ui keys win when a node carries both.
Map<String, Object?> _normalizeTreeNode(Object? raw) {
  final Object? decoded;
  if (raw is String) {
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (error) {
      throw FormatException('the tree string is not JSON: ${error.message}');
    }
  } else {
    decoded = raw;
  }
  if (decoded is! Map<String, Object?>) {
    throw FormatException('the tree answer is not a JSON object');
  }
  return _normalizeTreeNodeNode(decoded);
}

Map<String, Object?> _normalizeTreeNodeNode(Map<String, Object?> node) {
  final id = node['contractId'] ?? node['id'];
  final name = node['nodeType'] ?? node['type'] ?? node['name'];
  final rawChildren = node['children'];
  final children = <Map<String, Object?>>[];
  if (rawChildren is List) {
    for (final entry in rawChildren) {
      if (entry is Map<String, Object?>) {
        children.add(_normalizeTreeNodeNode(entry));
      }
    }
  }
  return <String, Object?>{
    'id': id,
    'name': name,
    if (children.isNotEmpty) 'children': children,
  };
}

/// [value] on one line, at most 200 characters — an answer that must not flood
/// a tool result with a whole tree.
String _brief(Map<String, Object?> value) {
  final oneLine = value.toString().replaceAll('\n', ' ').trim();
  return oneLine.length <= 200 ? oneLine : '${oneLine.substring(0, 200)}…';
}
