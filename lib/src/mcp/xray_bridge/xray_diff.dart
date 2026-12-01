/// The structural diff between two live X-Ray widget trees (ZCG-012, #46).
///
/// X-Ray answers "what is the running app actually rendering?" — a tree of
/// [XrayTreeNode]s the app's probe reports. [XrayDiff] answers the follow-up:
/// "what changed between two snapshots of that tree?" — the added and removed
/// node ids and the nodes whose [XrayTreeNode.name] differs, each keyed by the
/// stable [XrayTreeNode.id] the app assigns.
///
/// The diff is computed by id, not by position, so a reordering that keeps the
/// same nodes is not a change and a single renamed leaf is one change rather
/// than a wholesale subtree replacement. The module is pure Dart and emits no
/// code, so it holds no `StringBuffer`: the no_string_buffer conformance gate
/// scans all of `lib/`.
library;

/// One node of a live X-Ray widget tree: the [id] the app assigns, the widget
/// [name] it renders, and its ordered [children].
final class XrayTreeNode {
  /// A tree node with the given [id], [name] and [children].
  const XrayTreeNode({
    required this.id,
    required this.name,
    this.children = const [],
  });

  /// The stable id the app assigns this node.
  final String id;

  /// The widget name this node renders (e.g. `Scaffold`, `Column`).
  final String name;

  /// This node's ordered child nodes.
  final List<XrayTreeNode> children;

  /// Parses an untrusted probe node map into a tree.
  ///
  /// A node without a string [id] or [name] is a
  /// [FormatException] naming the field, so a malformed probe answer fails
  /// here instead of silently diffing an empty tree.
  factory XrayTreeNode.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('X-Ray node needs a non-empty string "id"');
    }
    final name = json['name'];
    if (name is! String) {
      throw FormatException('X-Ray node "$id" needs a string "name"');
    }
    final rawChildren = json['children'];
    final children = <XrayTreeNode>[];
    if (rawChildren is List) {
      for (final entry in rawChildren) {
        if (entry is Map<String, Object?>) {
          children.add(XrayTreeNode.fromJson(entry));
        }
      }
    }
    return XrayTreeNode(id: id, name: name, children: children);
  }

  /// This node as the probe/tool JSON object.
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (children.isNotEmpty)
      'children': [for (final child in children) child.toJson()],
  };
}

/// One node whose widget [name] changed between two trees, keyed by [id].
final class XrayNodeChange {
  /// A rename of the node [id] from [before] to [after].
  const XrayNodeChange({
    required this.id,
    required this.before,
    required this.after,
  });

  /// The stable id of the changed node.
  final String id;

  /// The widget name before the change.
  final String before;

  /// The widget name after the change.
  final String after;

  /// The change as the tool JSON object.
  Map<String, Object?> toJson() => {'id': id, 'before': before, 'after': after};
}

/// The structural diff between two [XrayTreeNode] snapshots (ZCG-012, #46).
///
/// [added] and [removed] hold node ids, each sorted for a deterministic
/// result; [changed] holds one [XrayNodeChange] per renamed node, sorted by
/// id. A tree with no differences is [isEmpty].
final class XrayDiff {
  /// A diff over the given [added], [removed] and [changed] sets.
  const XrayDiff({
    required this.added,
    required this.removed,
    required this.changed,
  });

  /// Computes the diff from [before] to [after] by node id.
  ///
  /// Every node of both trees is flattened and keyed by id; an id only in
  /// [after] is added, only in [before] is removed, and in both with a
  /// different name is changed. Children are compared by id regardless of
  /// position, so a reorder is not a change.
  factory XrayDiff.between(XrayTreeNode before, XrayTreeNode after) {
    final beforeNodes = _flatten(before);
    final afterNodes = _flatten(after);

    final added =
        afterNodes.keys.where((id) => !beforeNodes.containsKey(id)).toList()
          ..sort();
    final removed =
        beforeNodes.keys.where((id) => !afterNodes.containsKey(id)).toList()
          ..sort();
    final changed = <XrayNodeChange>[];
    for (final id in beforeNodes.keys) {
      final afterNode = afterNodes[id];
      if (afterNode == null) continue;
      final beforeName = beforeNodes[id]!.name;
      if (beforeName != afterNode.name) {
        changed.add(
          XrayNodeChange(id: id, before: beforeName, after: afterNode.name),
        );
      }
    }
    changed.sort((a, b) => a.id.compareTo(b.id));

    return XrayDiff(added: added, removed: removed, changed: changed);
  }

  /// The node ids present only in the after tree, sorted.
  final List<String> added;

  /// The node ids present only in the before tree, sorted.
  final List<String> removed;

  /// The renamed nodes, sorted by id.
  final List<XrayNodeChange> changed;

  /// Whether the two trees are structurally identical.
  bool get isEmpty => added.isEmpty && removed.isEmpty && changed.isEmpty;

  /// The diff as the tool JSON object.
  Map<String, Object?> toJson() => {
    'added': added,
    'removed': removed,
    'changed': [for (final change in changed) change.toJson()],
    'isEmpty': isEmpty,
  };

  /// Flattens [root] into an id-keyed map of every node in the tree.
  static Map<String, XrayTreeNode> _flatten(XrayTreeNode root) {
    final nodes = <String, XrayTreeNode>{};
    void visit(XrayTreeNode node) {
      nodes[node.id] = node;
      for (final child in node.children) {
        visit(child);
      }
    }

    visit(root);
    return nodes;
  }
}
