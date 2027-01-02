// dart format width=80
part of 'xray_diff.dart';

// ignore_for_file: type=lint
final class XrayTreeNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const XrayTreeNode({
    required this.id,
    required this.name,
    this.children = const [],
  });

  XrayTreeNode.fromTrusted({
    required this.id,
    required this.name,
    List<XrayTreeNode> children = const [],
  }) : children = List<XrayTreeNode>.unmodifiable(children);

  final String id;

  final String name;

  final List<XrayTreeNode> children;

  static const XrayTreeNodeLenses lenses = XrayTreeNodeLenses();

  static const ZorphyValueDescriptor<XrayTreeNode> descriptor =
      _XrayTreeNodeDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String childrenPointer = '/children';

  XrayTreeNodeCopyWith get copyWith => _XrayTreeNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is XrayTreeNode &&
        this.id == other.id &&
        this.name == other.name &&
        ZorphyCollections.equals(this.children, other.children);
  }

  @override
  int get hashCode =>
      Object.hashAll([id, name, ZorphyCollections.hash(children)]);

  @override
  String toString() =>
      'XrayTreeNode(id: ${id}, name: ${name}, children: ${children})';

  static ZorphyBoundaryResult<XrayTreeNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<XrayTreeNode>(
        targetType: 'XrayTreeNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'id', 'name', 'children'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_children = rawMap['children'];
    List<XrayTreeNode>? _children;
    if (rawMap.containsKey('children')) {
      final list_children = _boundaryList(
        raw_children,
        childrenPointer,
        violations,
      );
      if (list_children != null) {
        final decoded_children = <XrayTreeNode>[];
        for (var i = 0; i < list_children.length; i++) {
          final path_children = childrenPointer + '[$i]';
          final element_children = _boundaryObject(
            list_children[i],
            path_children,
            violations,
          );
          if (element_children != null) {
            XrayTreeNode.fromWire(
              element_children,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_children.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_children),
              ),
            );
          }
        }
        _children = decoded_children;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<XrayTreeNode>(
        targetType: 'XrayTreeNode',
        violations: violations,
      );
    }
    return BoundaryOk<XrayTreeNode>(
      XrayTreeNode.fromTrusted(
        id: _id!,
        name: _name!,
        children: rawMap.containsKey('children')
            ? _children!
            : _zorphyDefault_children(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding XrayTreeNode',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static List<XrayTreeNode> _zorphyDefault_children() {
    return const [];
  }

  static ZorphyBoundaryResult<XrayTreeNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return XrayTreeNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [XrayTreeNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<XrayTreeNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<XrayTreeNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<XrayTreeNode, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      childrenPointer => ZorphyLens<XrayTreeNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) =>
            root.copyWith(children: value as List<XrayTreeNode>),
      ),
      _ => null,
    };
  }
}

abstract interface class XrayTreeNodeCopyWith {
  XrayTreeNode call({String? id, String? name, List<XrayTreeNode>? children});
}

final class _XrayTreeNodeCopyWith implements XrayTreeNodeCopyWith {
  const _XrayTreeNodeCopyWith(this._value);

  final XrayTreeNode _value;

  @override
  XrayTreeNode call({Object? id, Object? name, Object? children}) {
    _value;
    return XrayTreeNode.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      children: children == null
          ? _value.children
          : children as List<XrayTreeNode>,
    );
  }
}

class XrayTreeNodeMockData {
  XrayTreeNodeMockData._();

  static XrayTreeNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'XrayTreeNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return XrayTreeNode.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      children: [
        ?XrayTreeNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static XrayTreeNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<XrayTreeNode> list({int count = 10}) {
    return List<XrayTreeNode>.generate(count, (index) => single(seed: index));
  }
}

class XrayTreeNodeWireFixtures {
  XrayTreeNodeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return XrayTreeNodeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['children'] = 'not-a-list');
    return maps;
  }
}

final class XrayNodeChange
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const XrayNodeChange({
    required this.id,
    required this.before,
    required this.after,
  });

  const XrayNodeChange.fromTrusted({
    required this.id,
    required this.before,
    required this.after,
  });

  final String id;

  final String before;

  final String after;

  static const XrayNodeChangeLenses lenses = XrayNodeChangeLenses();

  static const ZorphyValueDescriptor<XrayNodeChange> descriptor =
      _XrayNodeChangeDescriptor._();

  static const String idPointer = '/id';

  static const String beforePointer = '/before';

  static const String afterPointer = '/after';

  XrayNodeChangeCopyWith get copyWith => _XrayNodeChangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is XrayNodeChange &&
        this.id == other.id &&
        this.before == other.before &&
        this.after == other.after;
  }

  @override
  int get hashCode => Object.hashAll([id, before, after]);

  @override
  String toString() =>
      'XrayNodeChange(id: ${id}, before: ${before}, after: ${after})';

  static ZorphyBoundaryResult<XrayNodeChange> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<XrayNodeChange>(
        targetType: 'XrayNodeChange',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'id', 'before', 'after'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_before = rawMap['before'];
    final String? _before = _boundaryAs<String>(
      raw_before,
      beforePointer,
      violations,
    );
    final Object? raw_after = rawMap['after'];
    final String? _after = _boundaryAs<String>(
      raw_after,
      afterPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<XrayNodeChange>(
        targetType: 'XrayNodeChange',
        violations: violations,
      );
    }
    return BoundaryOk<XrayNodeChange>(
      XrayNodeChange.fromTrusted(id: _id!, before: _before!, after: _after!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding XrayNodeChange',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['before'] = this.before;
    map['after'] = this.after;
    return map;
  }

  static ZorphyBoundaryResult<XrayNodeChange> fromJson(
    Map<String, dynamic> json,
  ) {
    return XrayNodeChange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [XrayNodeChange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<XrayNodeChange, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<XrayNodeChange, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      beforePointer => ZorphyLens<XrayNodeChange, Object?>(
        path: beforePointer,
        get: (root) => root.before,
        set: (root, value) => root.copyWith(before: value as String),
      ),
      afterPointer => ZorphyLens<XrayNodeChange, Object?>(
        path: afterPointer,
        get: (root) => root.after,
        set: (root, value) => root.copyWith(after: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class XrayNodeChangeCopyWith {
  XrayNodeChange call({String? id, String? before, String? after});
}

final class _XrayNodeChangeCopyWith implements XrayNodeChangeCopyWith {
  const _XrayNodeChangeCopyWith(this._value);

  final XrayNodeChange _value;

  @override
  XrayNodeChange call({Object? id, Object? before, Object? after}) {
    _value;
    return XrayNodeChange.fromTrusted(
      id: id == null ? _value.id : id as String,
      before: before == null ? _value.before : before as String,
      after: after == null ? _value.after : after as String,
    );
  }
}

class XrayNodeChangeMockData {
  XrayNodeChangeMockData._();

  static XrayNodeChange single({int seed = 0, int depth = 0}) {
    return XrayNodeChange.fromTrusted(
      id: 'id-${seed}',
      before: 'before-${seed}',
      after: 'after-${seed}',
    );
  }

  static XrayNodeChange? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<XrayNodeChange> list({int count = 10}) {
    return List<XrayNodeChange>.generate(count, (index) => single(seed: index));
  }
}

class XrayNodeChangeWireFixtures {
  XrayNodeChangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return XrayNodeChangeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('before'));
    maps.add(Map<String, Object?>.of(base)..['before'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('after'));
    maps.add(Map<String, Object?>.of(base)..['after'] = 12345);
    return maps;
  }
}

final class XrayDiff implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const XrayDiff({
    required this.added,
    required this.removed,
    required this.changed,
  });

  XrayDiff.fromTrusted({
    required List<String> added,
    required List<String> removed,
    required List<XrayNodeChange> changed,
  }) : added = List<String>.unmodifiable(added),
       removed = List<String>.unmodifiable(removed),
       changed = List<XrayNodeChange>.unmodifiable(changed);

  final List<String> added;

  final List<String> removed;

  final List<XrayNodeChange> changed;

  static const XrayDiffLenses lenses = XrayDiffLenses();

  static const ZorphyValueDescriptor<XrayDiff> descriptor =
      _XrayDiffDescriptor._();

  static const String addedPointer = '/added';

  static const String removedPointer = '/removed';

  static const String changedPointer = '/changed';

  XrayDiffCopyWith get copyWith => _XrayDiffCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is XrayDiff &&
        ZorphyCollections.equals(this.added, other.added) &&
        ZorphyCollections.equals(this.removed, other.removed) &&
        ZorphyCollections.equals(this.changed, other.changed);
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(added),
    ZorphyCollections.hash(removed),
    ZorphyCollections.hash(changed),
  ]);

  @override
  String toString() =>
      'XrayDiff(added: ${added}, removed: ${removed}, changed: ${changed})';

  static ZorphyBoundaryResult<XrayDiff> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<XrayDiff>(
        targetType: 'XrayDiff',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'added', 'removed', 'changed'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_added = rawMap['added'];
    List<String>? _added;
    final list_added = _boundaryList(raw_added, addedPointer, violations);
    if (list_added != null) {
      final decoded_added = <String>[];
      for (var i = 0; i < list_added.length; i++) {
        final path_added = addedPointer + '[$i]';
        final element_added = _boundaryAs<String>(
          list_added[i],
          path_added,
          violations,
        );
        if (element_added != null) {
          decoded_added.add(element_added);
        }
      }
      _added = decoded_added;
    }
    final Object? raw_removed = rawMap['removed'];
    List<String>? _removed;
    final list_removed = _boundaryList(raw_removed, removedPointer, violations);
    if (list_removed != null) {
      final decoded_removed = <String>[];
      for (var i = 0; i < list_removed.length; i++) {
        final path_removed = removedPointer + '[$i]';
        final element_removed = _boundaryAs<String>(
          list_removed[i],
          path_removed,
          violations,
        );
        if (element_removed != null) {
          decoded_removed.add(element_removed);
        }
      }
      _removed = decoded_removed;
    }
    final Object? raw_changed = rawMap['changed'];
    List<XrayNodeChange>? _changed;
    final list_changed = _boundaryList(raw_changed, changedPointer, violations);
    if (list_changed != null) {
      final decoded_changed = <XrayNodeChange>[];
      for (var i = 0; i < list_changed.length; i++) {
        final path_changed = changedPointer + '[$i]';
        final element_changed = _boundaryObject(
          list_changed[i],
          path_changed,
          violations,
        );
        if (element_changed != null) {
          XrayNodeChange.fromWire(
            element_changed,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_changed.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_changed),
            ),
          );
        }
      }
      _changed = decoded_changed;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<XrayDiff>(
        targetType: 'XrayDiff',
        violations: violations,
      );
    }
    return BoundaryOk<XrayDiff>(
      XrayDiff.fromTrusted(
        added: _added!,
        removed: _removed!,
        changed: _changed!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding XrayDiff',
      );
    }
    final map = <String, Object?>{};
    map['added'] = this.added;
    map['removed'] = this.removed;
    map['changed'] = this.changed
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<XrayDiff> fromJson(Map<String, dynamic> json) {
    return XrayDiff.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [XrayDiff].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<XrayDiff, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      addedPointer => ZorphyLens<XrayDiff, Object?>(
        path: addedPointer,
        get: (root) => root.added,
        set: (root, value) => root.copyWith(added: value as List<String>),
      ),
      removedPointer => ZorphyLens<XrayDiff, Object?>(
        path: removedPointer,
        get: (root) => root.removed,
        set: (root, value) => root.copyWith(removed: value as List<String>),
      ),
      changedPointer => ZorphyLens<XrayDiff, Object?>(
        path: changedPointer,
        get: (root) => root.changed,
        set: (root, value) =>
            root.copyWith(changed: value as List<XrayNodeChange>),
      ),
      _ => null,
    };
  }
}

abstract interface class XrayDiffCopyWith {
  XrayDiff call({
    List<String>? added,
    List<String>? removed,
    List<XrayNodeChange>? changed,
  });
}

final class _XrayDiffCopyWith implements XrayDiffCopyWith {
  const _XrayDiffCopyWith(this._value);

  final XrayDiff _value;

  @override
  XrayDiff call({Object? added, Object? removed, Object? changed}) {
    _value;
    return XrayDiff.fromTrusted(
      added: added == null ? _value.added : added as List<String>,
      removed: removed == null ? _value.removed : removed as List<String>,
      changed: changed == null
          ? _value.changed
          : changed as List<XrayNodeChange>,
    );
  }
}

class XrayDiffMockData {
  XrayDiffMockData._();

  static XrayDiff single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'XrayDiffMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return XrayDiff.fromTrusted(
      added: ['added-${seed}'],
      removed: ['removed-${seed}'],
      changed: [
        ?XrayNodeChangeMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static XrayDiff? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<XrayDiff> list({int count = 10}) {
    return List<XrayDiff>.generate(count, (index) => single(seed: index));
  }
}

class XrayDiffWireFixtures {
  XrayDiffWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return XrayDiffMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('added'));
    maps.add(Map<String, Object?>.of(base)..['added'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('removed'));
    maps.add(Map<String, Object?>.of(base)..['removed'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('changed'));
    maps.add(Map<String, Object?>.of(base)..['changed'] = 'not-a-list');
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [XrayTreeNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `XrayTreeNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class XrayTreeNodeLenses {
  const XrayTreeNodeLenses();

  ZorphyLens<XrayTreeNode, String> get id =>
      const ZorphyLens<XrayTreeNode, String>(
        path: XrayTreeNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(XrayTreeNode root) => root.id;

  static XrayTreeNode _setId(XrayTreeNode root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<XrayTreeNode, String> get name =>
      const ZorphyLens<XrayTreeNode, String>(
        path: XrayTreeNode.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(XrayTreeNode root) => root.name;

  static XrayTreeNode _setName(XrayTreeNode root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<XrayTreeNode, List<XrayTreeNode>> get children =>
      const ZorphyLens<XrayTreeNode, List<XrayTreeNode>>(
        path: XrayTreeNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<XrayTreeNode> _getChildren(XrayTreeNode root) => root.children;

  static XrayTreeNode _setChildren(
    XrayTreeNode root,
    List<XrayTreeNode> value,
  ) => root.copyWith(children: value);
}

/// Typed lenses over [XrayNodeChange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `XrayNodeChange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class XrayNodeChangeLenses {
  const XrayNodeChangeLenses();

  ZorphyLens<XrayNodeChange, String> get id =>
      const ZorphyLens<XrayNodeChange, String>(
        path: XrayNodeChange.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(XrayNodeChange root) => root.id;

  static XrayNodeChange _setId(XrayNodeChange root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<XrayNodeChange, String> get before =>
      const ZorphyLens<XrayNodeChange, String>(
        path: XrayNodeChange.beforePointer,
        get: _getBefore,
        set: _setBefore,
      );

  static String _getBefore(XrayNodeChange root) => root.before;

  static XrayNodeChange _setBefore(XrayNodeChange root, String value) =>
      root.copyWith(before: value);

  ZorphyLens<XrayNodeChange, String> get after =>
      const ZorphyLens<XrayNodeChange, String>(
        path: XrayNodeChange.afterPointer,
        get: _getAfter,
        set: _setAfter,
      );

  static String _getAfter(XrayNodeChange root) => root.after;

  static XrayNodeChange _setAfter(XrayNodeChange root, String value) =>
      root.copyWith(after: value);
}

/// Typed lenses over [XrayDiff] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `XrayDiff.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class XrayDiffLenses {
  const XrayDiffLenses();

  ZorphyLens<XrayDiff, List<String>> get added =>
      const ZorphyLens<XrayDiff, List<String>>(
        path: XrayDiff.addedPointer,
        get: _getAdded,
        set: _setAdded,
      );

  static List<String> _getAdded(XrayDiff root) => root.added;

  static XrayDiff _setAdded(XrayDiff root, List<String> value) =>
      root.copyWith(added: value);

  ZorphyLens<XrayDiff, List<String>> get removed =>
      const ZorphyLens<XrayDiff, List<String>>(
        path: XrayDiff.removedPointer,
        get: _getRemoved,
        set: _setRemoved,
      );

  static List<String> _getRemoved(XrayDiff root) => root.removed;

  static XrayDiff _setRemoved(XrayDiff root, List<String> value) =>
      root.copyWith(removed: value);

  ZorphyLens<XrayDiff, List<XrayNodeChange>> get changed =>
      const ZorphyLens<XrayDiff, List<XrayNodeChange>>(
        path: XrayDiff.changedPointer,
        get: _getChanged,
        set: _setChanged,
      );

  static List<XrayNodeChange> _getChanged(XrayDiff root) => root.changed;

  static XrayDiff _setChanged(XrayDiff root, List<XrayNodeChange> value) =>
      root.copyWith(changed: value);
}

/// Typed field descriptors over [XrayTreeNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `XrayTreeNodeFields.all`.
abstract final class XrayTreeNodeFields {
  static const ZorphyField<XrayTreeNode, String> id =
      ZorphyField<XrayTreeNode, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: XrayTreeNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<XrayTreeNode, String> name =
      ZorphyField<XrayTreeNode, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: XrayTreeNode.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<XrayTreeNode, List<XrayTreeNode>> children =
      ZorphyField<XrayTreeNode, List<XrayTreeNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: XrayTreeNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static final List<ZorphyField<XrayTreeNode, Object?>> all = List.unmodifiable(
    [id.asObject, name.asObject, children.asObject],
  );

  static String _getId(XrayTreeNode root) => root.id;

  static XrayTreeNode _setId(XrayTreeNode root, String value) =>
      root.copyWith(id: value);

  static String _getName(XrayTreeNode root) => root.name;

  static XrayTreeNode _setName(XrayTreeNode root, String value) =>
      root.copyWith(name: value);

  static List<XrayTreeNode> _getChildren(XrayTreeNode root) => root.children;

  static XrayTreeNode _setChildren(
    XrayTreeNode root,
    List<XrayTreeNode> value,
  ) => root.copyWith(children: value);
}

/// Typed field descriptors over [XrayNodeChange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `XrayNodeChangeFields.all`.
abstract final class XrayNodeChangeFields {
  static const ZorphyField<XrayNodeChange, String> id =
      ZorphyField<XrayNodeChange, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: XrayNodeChange.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<XrayNodeChange, String> before =
      ZorphyField<XrayNodeChange, String>(
        name: 'before',
        jsonKey: 'before',
        pointer: XrayNodeChange.beforePointer,
        get: _getBefore,
        set: _setBefore,
      );

  static const ZorphyField<XrayNodeChange, String> after =
      ZorphyField<XrayNodeChange, String>(
        name: 'after',
        jsonKey: 'after',
        pointer: XrayNodeChange.afterPointer,
        get: _getAfter,
        set: _setAfter,
      );

  static final List<ZorphyField<XrayNodeChange, Object?>> all =
      List.unmodifiable([id.asObject, before.asObject, after.asObject]);

  static String _getId(XrayNodeChange root) => root.id;

  static XrayNodeChange _setId(XrayNodeChange root, String value) =>
      root.copyWith(id: value);

  static String _getBefore(XrayNodeChange root) => root.before;

  static XrayNodeChange _setBefore(XrayNodeChange root, String value) =>
      root.copyWith(before: value);

  static String _getAfter(XrayNodeChange root) => root.after;

  static XrayNodeChange _setAfter(XrayNodeChange root, String value) =>
      root.copyWith(after: value);
}

/// Typed field descriptors over [XrayDiff] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `XrayDiffFields.all`.
abstract final class XrayDiffFields {
  static const ZorphyField<XrayDiff, List<String>> added =
      ZorphyField<XrayDiff, List<String>>(
        name: 'added',
        jsonKey: 'added',
        pointer: XrayDiff.addedPointer,
        get: _getAdded,
        set: _setAdded,
      );

  static const ZorphyField<XrayDiff, List<String>> removed =
      ZorphyField<XrayDiff, List<String>>(
        name: 'removed',
        jsonKey: 'removed',
        pointer: XrayDiff.removedPointer,
        get: _getRemoved,
        set: _setRemoved,
      );

  static const ZorphyField<XrayDiff, List<XrayNodeChange>> changed =
      ZorphyField<XrayDiff, List<XrayNodeChange>>(
        name: 'changed',
        jsonKey: 'changed',
        pointer: XrayDiff.changedPointer,
        get: _getChanged,
        set: _setChanged,
      );

  static final List<ZorphyField<XrayDiff, Object?>> all = List.unmodifiable([
    added.asObject,
    removed.asObject,
    changed.asObject,
  ]);

  static List<String> _getAdded(XrayDiff root) => root.added;

  static XrayDiff _setAdded(XrayDiff root, List<String> value) =>
      root.copyWith(added: value);

  static List<String> _getRemoved(XrayDiff root) => root.removed;

  static XrayDiff _setRemoved(XrayDiff root, List<String> value) =>
      root.copyWith(removed: value);

  static List<XrayNodeChange> _getChanged(XrayDiff root) => root.changed;

  static XrayDiff _setChanged(XrayDiff root, List<XrayNodeChange> value) =>
      root.copyWith(changed: value);
}

/// The reflection-free value descriptor for [XrayTreeNode] (arrrrny/zorphy#1167).
final class _XrayTreeNodeDescriptor
    implements ZorphyValueDescriptor<XrayTreeNode> {
  const _XrayTreeNodeDescriptor._();

  static final List<ZorphyDescriptorField<XrayTreeNode, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<XrayTreeNode, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<XrayTreeNode, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<XrayTreeNode, Object?>(
      'children',
      (entity) => entity.children,
      (entity, value) => entity.copyWith(children: value as List<XrayTreeNode>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    XrayTreeNode.idPointer,
    XrayTreeNode.namePointer,
    XrayTreeNode.childrenPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    XrayTreeNode.idPointer,
    XrayTreeNode.namePointer,
    XrayTreeNode.childrenPointer,
  ];

  String get typeName {
    return 'XrayTreeNode';
  }

  List<ZorphyDescriptorField<XrayTreeNode, Object?>> get fields {
    return [
      ZorphyDescriptorField<XrayTreeNode, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<XrayTreeNode, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<XrayTreeNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) =>
            entity.copyWith(children: value as List<XrayTreeNode>),
      ),
    ];
  }

  Map<String, Object?> toWire(XrayTreeNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<XrayTreeNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return XrayTreeNode.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<XrayTreeNode, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<XrayTreeNode, Object?>? _descriptorByPointer(
    String pointer,
  ) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}

/// The reflection-free value descriptor for [XrayNodeChange] (arrrrny/zorphy#1167).
final class _XrayNodeChangeDescriptor
    implements ZorphyValueDescriptor<XrayNodeChange> {
  const _XrayNodeChangeDescriptor._();

  static final List<ZorphyDescriptorField<XrayNodeChange, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<XrayNodeChange, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<XrayNodeChange, Object?>(
      'before',
      (entity) => entity.before,
      (entity, value) => entity.copyWith(before: value as String),
    )),
    (ZorphyDescriptorField<XrayNodeChange, Object?>(
      'after',
      (entity) => entity.after,
      (entity, value) => entity.copyWith(after: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    XrayNodeChange.idPointer,
    XrayNodeChange.beforePointer,
    XrayNodeChange.afterPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    XrayNodeChange.idPointer,
    XrayNodeChange.beforePointer,
    XrayNodeChange.afterPointer,
  ];

  String get typeName {
    return 'XrayNodeChange';
  }

  List<ZorphyDescriptorField<XrayNodeChange, Object?>> get fields {
    return [
      ZorphyDescriptorField<XrayNodeChange, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<XrayNodeChange, Object?>(
        'before',
        (entity) => entity.before,
        (entity, value) => entity.copyWith(before: value as String),
      ),
      ZorphyDescriptorField<XrayNodeChange, Object?>(
        'after',
        (entity) => entity.after,
        (entity, value) => entity.copyWith(after: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(XrayNodeChange entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<XrayNodeChange> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return XrayNodeChange.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<XrayNodeChange, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<XrayNodeChange, Object?>? _descriptorByPointer(
    String pointer,
  ) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}

/// The reflection-free value descriptor for [XrayDiff] (arrrrny/zorphy#1167).
final class _XrayDiffDescriptor implements ZorphyValueDescriptor<XrayDiff> {
  const _XrayDiffDescriptor._();

  static final List<ZorphyDescriptorField<XrayDiff, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<XrayDiff, Object?>(
      'added',
      (entity) => entity.added,
      (entity, value) => entity.copyWith(added: value as List<String>),
    )),
    (ZorphyDescriptorField<XrayDiff, Object?>(
      'removed',
      (entity) => entity.removed,
      (entity, value) => entity.copyWith(removed: value as List<String>),
    )),
    (ZorphyDescriptorField<XrayDiff, Object?>(
      'changed',
      (entity) => entity.changed,
      (entity, value) =>
          entity.copyWith(changed: value as List<XrayNodeChange>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    XrayDiff.addedPointer,
    XrayDiff.removedPointer,
    XrayDiff.changedPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    XrayDiff.addedPointer,
    XrayDiff.removedPointer,
    XrayDiff.changedPointer,
  ];

  String get typeName {
    return 'XrayDiff';
  }

  List<ZorphyDescriptorField<XrayDiff, Object?>> get fields {
    return [
      ZorphyDescriptorField<XrayDiff, Object?>(
        'added',
        (entity) => entity.added,
        (entity, value) => entity.copyWith(added: value as List<String>),
      ),
      ZorphyDescriptorField<XrayDiff, Object?>(
        'removed',
        (entity) => entity.removed,
        (entity, value) => entity.copyWith(removed: value as List<String>),
      ),
      ZorphyDescriptorField<XrayDiff, Object?>(
        'changed',
        (entity) => entity.changed,
        (entity, value) =>
            entity.copyWith(changed: value as List<XrayNodeChange>),
      ),
    ];
  }

  Map<String, Object?> toWire(XrayDiff entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<XrayDiff> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return XrayDiff.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<XrayDiff, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<XrayDiff, Object?>? _descriptorByPointer(
    String pointer,
  ) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}
