part of 'zfa_e2e_driver.dart';

/// One rectangle in logical pixels, as the UI tree reports it.
final class ZfaE2eRect {
  const ZfaE2eRect({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  /// The left edge.
  final double left;

  /// The top edge.
  final double top;

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// Strict Zorro wire codec. Accepts the map form or the array form; the legacy zero-rectangle fallback on malformed input is preserved.
  static ZorphyBoundaryResult<ZfaE2eRect> fromWire(Object? json) {
    if (json is Map<String, Object?>) {
      return BoundaryOk<ZfaE2eRect>(
        ZfaE2eRect(
          left: _number(json['left']),
          top: _number(json['top']),
          width: _number(json['width']),
          height: _number(json['height']),
        ),
      );
    }
    if (json is List<Object?> && json.length >= 4) {
      return BoundaryOk<ZfaE2eRect>(
        ZfaE2eRect(
          left: _number(json[0]),
          top: _number(json[1]),
          width: _number(json[2]),
          height: _number(json[3]),
        ),
      );
    }
    return BoundaryOk<ZfaE2eRect>(
      const ZfaE2eRect(left: 0, top: 0, width: 0, height: 0),
    );
  }

  /// The wire form.
  Map<String, Object?> toWire() {
    return <String, Object?>{
      'left': left,
      'top': top,
      'width': width,
      'height': height,
    };
  }

  @override
  String toString() {
    return 'ZfaE2eRect($left, $top, $width x $height)';
  }
}

/// One contract-addressed node of the live UI tree.
final class ZfaE2eNode {
  const ZfaE2eNode({
    required this.contractId,
    this.text,
    this.value,
    this.enabled = true,
    this.visible = true,
    this.bounds,
    this.children = const <ZfaE2eNode>[],
  });

  /// The stable contract id the app addresses this node by.
  final String contractId;

  /// The resolved text, when the node renders one.
  final String? text;

  /// The resolved value, when the node carries one.
  final Object? value;

  /// Whether the node accepts interaction.
  final bool enabled;

  /// Whether the node is on screen.
  final bool visible;

  /// The node's bounds, when the backend reports them.
  final ZfaE2eRect? bounds;

  /// The child nodes, in tree order.
  final List<ZfaE2eNode> children;

  /// Every node of this subtree, depth first, this one included.
  Iterable<ZfaE2eNode> get flattened sync* {
    yield this;
    for (final child in children) {
      yield* child.flattened;
    }
  }

  /// The node carrying [contractId], or `null`.
  ZfaE2eNode? find(String contractId) {
    for (final node in flattened) {
      if (node.contractId == contractId) return node;
    }
    return null;
  }

  /// Strict Zorro wire codec. Decodes the recursive tree, preserving the legacy fallbacks: a child map key becomes its `fallbackId`, malformed bounds fall back to a zero rectangle, and an absent `bounds` stays `null`.
  static ZorphyBoundaryResult<ZfaE2eNode> fromWire(
    Object? json, {
    String fallbackId = '',
  }) {
    if (json is! Map<String, Object?>) {
      return BoundaryOk<ZfaE2eNode>(ZfaE2eNode(contractId: fallbackId));
    }
    final declared = json['contractId'];
    final rawChildren = json['children'];
    final children = <ZfaE2eNode>[];
    if (rawChildren is List<Object?>) {
      for (final child in rawChildren) {
        children.add(ZfaE2eNode.fromWire(child).getOrThrow());
      }
    } else if (rawChildren is Map<String, Object?>) {
      for (final entry in rawChildren.entries) {
        children.add(
          ZfaE2eNode.fromWire(entry.value, fallbackId: entry.key).getOrThrow(),
        );
      }
    }
    final rawBounds = json['bounds'];
    return BoundaryOk<ZfaE2eNode>(
      ZfaE2eNode(
        contractId: declared is String && declared.isNotEmpty
            ? declared
            : fallbackId,
        text: _textOf(json),
        value: json['value'],
        enabled: json['enabled'] != false,
        visible: json['visible'] != false,
        bounds: rawBounds == null
            ? null
            : ZfaE2eRect.fromWire(rawBounds).getOrThrow(),
        children: children,
      ),
    );
  }

  /// The wire form.
  Map<String, Object?> toWire() {
    return <String, Object?>{
      'contractId': contractId,
      if (text != null) 'text': text,
      if (value != null) 'value': value,
      'enabled': enabled,
      'visible': visible,
      if (bounds != null) 'bounds': bounds!.toWire(),
      if (children.isNotEmpty)
        'children': <Object?>[for (final child in children) child.toWire()],
    };
  }

  @override
  String toString() {
    return 'ZfaE2eNode($contractId, text: $text)';
  }
}

/// The structural difference between two UI trees, by contract id.
final class ZfaE2eTreeDiff {
  const ZfaE2eTreeDiff({
    required this.added,
    required this.removed,
    required this.changed,
  });

  factory ZfaE2eTreeDiff.between(ZfaE2eNode before, ZfaE2eNode after) {
    final beforeById = <String, ZfaE2eNode>{
      for (final node in before.flattened) node.contractId: node,
    };
    final afterById = <String, ZfaE2eNode>{
      for (final node in after.flattened) node.contractId: node,
    };
    final added = <String>[
      for (final id in afterById.keys)
        if (!beforeById.containsKey(id)) id,
    ]..sort();
    final removed = <String>[
      for (final id in beforeById.keys)
        if (!afterById.containsKey(id)) id,
    ]..sort();
    final changed = <String>[];
    for (final entry in afterById.entries) {
      final previous = beforeById[entry.key];
      if (previous == null) continue;
      if (!_sameZfaE2eNode(previous, entry.value)) {
        changed.add(entry.key);
      }
    }
    changed.sort();
    return ZfaE2eTreeDiff(added: added, removed: removed, changed: changed);
  }

  /// The contract ids present only in the newer tree.
  final List<String> added;

  /// The contract ids present only in the older tree.
  final List<String> removed;

  /// The contract ids present in both whose resolved state moved.
  final List<String> changed;

  /// Whether the two trees are structurally equal.
  bool isEmpty() {
    return added.isEmpty && removed.isEmpty && changed.isEmpty;
  }

  /// Zorro wire codec for the diff id lists. Strict ([ZorphyWireMode.strict], the default) rejects a non-map, a non-list id list, or a non-string element with a [BoundaryErr]; tolerant ([ZorphyWireMode.tolerant]) is lenient — it drops non-string elements and reads a malformed envelope as empty id lists. Well-formed input round-trips through [toWire] byte-for-byte.
  static ZorphyBoundaryResult<ZfaE2eTreeDiff> fromWire(
    Object? json, {
    ZorphyWireMode mode = ZorphyWireMode.strict,
  }) {
    if (mode == ZorphyWireMode.strict) {
      if (json is! Map<String, Object?>) {
        return BoundaryErr<ZfaE2eTreeDiff>(
          targetType: 'ZfaE2eTreeDiff',
          violations: [
            FieldViolation(
              path: '',
              expected: 'a map with added/removed/changed',
              actual: json.runtimeType.toString(),
              code: 'type_mismatch',
            ),
          ],
        );
      }
      for (final key in const <String>['added', 'removed', 'changed']) {
        final list = json[key];
        if (list is! List<Object?>) {
          return BoundaryErr<ZfaE2eTreeDiff>(
            targetType: 'ZfaE2eTreeDiff',
            violations: [
              FieldViolation(
                path: '/$key',
                expected: 'a list of strings',
                actual: 'non-list',
                code: 'type_mismatch',
              ),
            ],
          );
        }
        for (final item in list) {
          if (item is! String) {
            return BoundaryErr<ZfaE2eTreeDiff>(
              targetType: 'ZfaE2eTreeDiff',
              violations: [
                FieldViolation(
                  path: '/$key',
                  expected: 'a list of strings',
                  actual: item.runtimeType.toString(),
                  code: 'type_mismatch',
                ),
              ],
            );
          }
        }
      }
      return BoundaryOk<ZfaE2eTreeDiff>(
        ZfaE2eTreeDiff(
          added: _stringList(json['added']),
          removed: _stringList(json['removed']),
          changed: _stringList(json['changed']),
        ),
      );
    }
    // Tolerant: the pre-mode lenient policy — drop non-string elements and
    // read a malformed envelope as empty id lists instead of rejecting.
    final lenientMap = json is Map<String, Object?>
        ? json
        : const <String, Object?>{};
    return BoundaryOk<ZfaE2eTreeDiff>(
      ZfaE2eTreeDiff(
        added: _stringList(lenientMap['added']),
        removed: _stringList(lenientMap['removed']),
        changed: _stringList(lenientMap['changed']),
      ),
    );
  }

  /// The wire form.
  Map<String, Object?> toWire() {
    return <String, Object?>{
      'added': added,
      'removed': removed,
      'changed': changed,
    };
  }

  @override
  String toString() {
    return 'ZfaE2eTreeDiff(added: $added, removed: $removed, '
        'changed: $changed)';
  }
}
