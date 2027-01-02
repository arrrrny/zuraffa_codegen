// dart format width=80
part of 'skin_patterns.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UiNode implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const UiNode({
    required this.name,
    required this.kind,
    this.semanticsLabel,
    this.semanticsRole,
    this.excludeFromSemantics = false,
    this.contractId,
    this.children = const [],
  });

  UiNode.fromTrusted({
    required this.name,
    required this.kind,
    this.contractId,
    this.semanticsLabel,
    this.semanticsRole,
    this.excludeFromSemantics = false,
    List<UiNode> children = const [],
  }) : children = List<UiNode>.unmodifiable(children);

  final String name;

  final UiNodeKind kind;

  final String? contractId;

  final String? semanticsLabel;

  final UiSemanticsRole? semanticsRole;

  final bool excludeFromSemantics;

  final List<UiNode> children;

  static const UiNodeLenses lenses = UiNodeLenses();

  static const ZorphyValueDescriptor<UiNode> descriptor = _UiNodeDescriptor._();

  static const String namePointer = '/name';

  static const String kindPointer = '/kind';

  static const String contractIdPointer = '/contractId';

  static const String semanticsLabelPointer = '/semanticsLabel';

  static const String semanticsRolePointer = '/semanticsRole';

  static const String excludeFromSemanticsPointer = '/excludeFromSemantics';

  static const String childrenPointer = '/children';

  UiNodeCopyWith get copyWith => _UiNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiNode &&
        this.name == other.name &&
        this.kind == other.kind &&
        this.contractId == other.contractId &&
        this.semanticsLabel == other.semanticsLabel &&
        this.semanticsRole == other.semanticsRole &&
        this.excludeFromSemantics == other.excludeFromSemantics &&
        ZorphyCollections.equals(this.children, other.children);
  }

  @override
  int get hashCode => Object.hashAll([
    name,
    kind,
    contractId,
    semanticsLabel,
    semanticsRole,
    excludeFromSemantics,
    ZorphyCollections.hash(children),
  ]);

  @override
  String toString() =>
      'UiNode(name: ${name}, kind: ${kind}, contractId: ${contractId}, semanticsLabel: ${semanticsLabel}, semanticsRole: ${semanticsRole}, excludeFromSemantics: ${excludeFromSemantics}, children: ${children})';

  static ZorphyBoundaryResult<UiNode> fromWire(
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
      return BoundaryErr<UiNode>(
        targetType: 'UiNode',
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
        if (!<String>{
          'name',
          'kind',
          'contractId',
          'semanticsLabel',
          'semanticsRole',
          'excludeFromSemantics',
          'children',
        }.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_kind = rawMap['kind'];
    final UiNodeKind? _kind = ZorphyPatchWire.enumByName<UiNodeKind>(
      UiNodeKind.values,
      raw_kind,
      kindPointer,
      violations,
    );
    final Object? raw_contractId = rawMap['contractId'];
    String? _contractId;
    if (raw_contractId != null) {
      _contractId = _boundaryAs<String>(
        raw_contractId,
        contractIdPointer,
        violations,
      );
    }
    final Object? raw_semanticsLabel = rawMap['semanticsLabel'];
    String? _semanticsLabel;
    if (raw_semanticsLabel != null) {
      _semanticsLabel = _boundaryAs<String>(
        raw_semanticsLabel,
        semanticsLabelPointer,
        violations,
      );
    }
    final Object? raw_semanticsRole = rawMap['semanticsRole'];
    UiSemanticsRole? _semanticsRole;
    if (raw_semanticsRole != null) {
      _semanticsRole = ZorphyPatchWire.enumByName<UiSemanticsRole>(
        UiSemanticsRole.values,
        raw_semanticsRole,
        semanticsRolePointer,
        violations,
      );
    }
    final Object? raw_excludeFromSemantics = rawMap['excludeFromSemantics'];
    bool? _excludeFromSemantics;
    if (rawMap.containsKey('excludeFromSemantics')) {
      _excludeFromSemantics = _boundaryAs<bool>(
        raw_excludeFromSemantics,
        excludeFromSemanticsPointer,
        violations,
      );
    }
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    if (rawMap.containsKey('children')) {
      final list_children = _boundaryList(
        raw_children,
        childrenPointer,
        violations,
      );
      if (list_children != null) {
        final decoded_children = <UiNode>[];
        for (var i = 0; i < list_children.length; i++) {
          final path_children = childrenPointer + '[$i]';
          final element_children = _boundaryObject(
            list_children[i],
            path_children,
            violations,
          );
          if (element_children != null) {
            UiNode.fromWire(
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
      return BoundaryErr<UiNode>(targetType: 'UiNode', violations: violations);
    }
    return BoundaryOk<UiNode>(
      UiNode.fromTrusted(
        name: _name!,
        kind: _kind!,
        contractId: _contractId,
        semanticsLabel: _semanticsLabel,
        semanticsRole: _semanticsRole,
        excludeFromSemantics: rawMap.containsKey('excludeFromSemantics')
            ? _excludeFromSemantics!
            : _zorphyDefault_excludeFromSemantics(),
        children: rawMap.containsKey('children')
            ? _children!
            : _zorphyDefault_children(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiNode',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['kind'] = EnumName(this.kind).name;
    final _contractId = this.contractId;
    if (_contractId != null) {
      map['contractId'] = _contractId;
    }
    final _semanticsLabel = this.semanticsLabel;
    if (_semanticsLabel != null) {
      map['semanticsLabel'] = _semanticsLabel;
    }
    final _semanticsRole = this.semanticsRole;
    if (_semanticsRole != null) {
      map['semanticsRole'] = EnumName(_semanticsRole).name;
    }
    map['excludeFromSemantics'] = this.excludeFromSemantics;
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static bool _zorphyDefault_excludeFromSemantics() {
    return false;
  }

  static List<UiNode> _zorphyDefault_children() {
    return const [];
  }

  static ZorphyBoundaryResult<UiNode> fromJson(Map<String, dynamic> json) {
    return UiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<UiNode, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      kindPointer => ZorphyLens<UiNode, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) => root.copyWith(kind: value as UiNodeKind),
      ),
      contractIdPointer => ZorphyLens<UiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String?),
      ),
      semanticsLabelPointer => ZorphyLens<UiNode, Object?>(
        path: semanticsLabelPointer,
        get: (root) => root.semanticsLabel,
        set: (root, value) => root.copyWith(semanticsLabel: value as String?),
      ),
      semanticsRolePointer => ZorphyLens<UiNode, Object?>(
        path: semanticsRolePointer,
        get: (root) => root.semanticsRole,
        set: (root, value) =>
            root.copyWith(semanticsRole: value as UiSemanticsRole?),
      ),
      excludeFromSemanticsPointer => ZorphyLens<UiNode, Object?>(
        path: excludeFromSemanticsPointer,
        get: (root) => root.excludeFromSemantics,
        set: (root, value) =>
            root.copyWith(excludeFromSemantics: value as bool),
      ),
      childrenPointer => ZorphyLens<UiNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      _ => null,
    };
  }
}

abstract interface class UiNodeCopyWith {
  UiNode call({
    String? name,
    UiNodeKind? kind,
    Object? contractId = _sentinel,
    Object? semanticsLabel = _sentinel,
    Object? semanticsRole = _sentinel,
    bool? excludeFromSemantics,
    List<UiNode>? children,
  });
}

final class _UiNodeCopyWith implements UiNodeCopyWith {
  const _UiNodeCopyWith(this._value);

  final UiNode _value;

  @override
  UiNode call({
    Object? name,
    Object? kind,
    Object? contractId = _sentinel,
    Object? semanticsLabel = _sentinel,
    Object? semanticsRole = _sentinel,
    Object? excludeFromSemantics,
    Object? children,
  }) {
    _value;
    return UiNode.fromTrusted(
      name: name == null ? _value.name : name as String,
      kind: kind == null ? _value.kind : kind as UiNodeKind,
      contractId: _zorphyCopyWithIdentical(contractId, _sentinel)
          ? _value.contractId
          : contractId as String?,
      semanticsLabel: _zorphyCopyWithIdentical(semanticsLabel, _sentinel)
          ? _value.semanticsLabel
          : semanticsLabel as String?,
      semanticsRole: _zorphyCopyWithIdentical(semanticsRole, _sentinel)
          ? _value.semanticsRole
          : semanticsRole as UiSemanticsRole?,
      excludeFromSemantics: excludeFromSemantics == null
          ? _value.excludeFromSemantics
          : excludeFromSemantics as bool,
      children: children == null ? _value.children : children as List<UiNode>,
    );
  }
}

class UiNodeMockData {
  UiNodeMockData._();

  static UiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UiNode.fromTrusted(
      name: 'name-${seed}',
      kind: UiNodeKind.values[seed % UiNodeKind.values.length],
      contractId: 'contractid-${seed}',
      semanticsLabel: 'semanticslabel-${seed}',
      semanticsRole:
          UiSemanticsRole.values[seed % UiSemanticsRole.values.length],
      excludeFromSemantics: (seed + 585) % 2 == 0,
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
    );
  }

  static UiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiNode> list({int count = 10}) {
    return List<UiNode>.generate(count, (index) => single(seed: index));
  }
}

class UiNodeWireFixtures {
  UiNodeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UiNodeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('kind'));
    maps.add(Map<String, Object?>.of(base)..['contractId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['semanticsLabel'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['excludeFromSemantics'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..['children'] = 'not-a-list');
    return maps;
  }
}

final class SkinAssetDeclaration
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SkinAssetDeclaration({required this.path, required this.isDirectory});

  const SkinAssetDeclaration.fromTrusted({
    required this.path,
    required this.isDirectory,
  });

  final String path;

  final bool isDirectory;

  static const SkinAssetDeclarationLenses lenses = SkinAssetDeclarationLenses();

  static const ZorphyValueDescriptor<SkinAssetDeclaration> descriptor =
      _SkinAssetDeclarationDescriptor._();

  static const String pathPointer = '/path';

  static const String isDirectoryPointer = '/isDirectory';

  SkinAssetDeclarationCopyWith get copyWith =>
      _SkinAssetDeclarationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkinAssetDeclaration &&
        this.path == other.path &&
        this.isDirectory == other.isDirectory;
  }

  @override
  int get hashCode => Object.hashAll([path, isDirectory]);

  @override
  String toString() =>
      'SkinAssetDeclaration(path: ${path}, isDirectory: ${isDirectory})';

  static ZorphyBoundaryResult<SkinAssetDeclaration> fromWire(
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
      return BoundaryErr<SkinAssetDeclaration>(
        targetType: 'SkinAssetDeclaration',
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
        if (!<String>{'path', 'isDirectory'}.contains(key)) {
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
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    final Object? raw_isDirectory = rawMap['isDirectory'];
    final bool? _isDirectory = _boundaryAs<bool>(
      raw_isDirectory,
      isDirectoryPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SkinAssetDeclaration>(
        targetType: 'SkinAssetDeclaration',
        violations: violations,
      );
    }
    return BoundaryOk<SkinAssetDeclaration>(
      SkinAssetDeclaration.fromTrusted(
        path: _path!,
        isDirectory: _isDirectory!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SkinAssetDeclaration',
      );
    }
    final map = <String, Object?>{};
    map['path'] = this.path;
    map['isDirectory'] = this.isDirectory;
    return map;
  }

  static ZorphyBoundaryResult<SkinAssetDeclaration> fromJson(
    Map<String, dynamic> json,
  ) {
    return SkinAssetDeclaration.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SkinAssetDeclaration].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SkinAssetDeclaration, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      pathPointer => ZorphyLens<SkinAssetDeclaration, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      isDirectoryPointer => ZorphyLens<SkinAssetDeclaration, Object?>(
        path: isDirectoryPointer,
        get: (root) => root.isDirectory,
        set: (root, value) => root.copyWith(isDirectory: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class SkinAssetDeclarationCopyWith {
  SkinAssetDeclaration call({String? path, bool? isDirectory});
}

final class _SkinAssetDeclarationCopyWith
    implements SkinAssetDeclarationCopyWith {
  const _SkinAssetDeclarationCopyWith(this._value);

  final SkinAssetDeclaration _value;

  @override
  SkinAssetDeclaration call({Object? path, Object? isDirectory}) {
    _value;
    return SkinAssetDeclaration.fromTrusted(
      path: path == null ? _value.path : path as String,
      isDirectory: isDirectory == null
          ? _value.isDirectory
          : isDirectory as bool,
    );
  }
}

class SkinAssetDeclarationMockData {
  SkinAssetDeclarationMockData._();

  static SkinAssetDeclaration single({int seed = 0, int depth = 0}) {
    return SkinAssetDeclaration.fromTrusted(
      path: 'path-${seed}',
      isDirectory: (seed + 459) % 2 == 0,
    );
  }

  static SkinAssetDeclaration? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SkinAssetDeclaration> list({int count = 10}) {
    return List<SkinAssetDeclaration>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SkinAssetDeclarationWireFixtures {
  SkinAssetDeclarationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SkinAssetDeclarationMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('isDirectory'));
    maps.add(Map<String, Object?>.of(base)..['isDirectory'] = 'not-a-bool');
    return maps;
  }
}

final class SkinAsset implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SkinAsset({required this.name, required this.path});

  const SkinAsset.fromTrusted({required this.name, required this.path});

  final String name;

  final String path;

  static const SkinAssetLenses lenses = SkinAssetLenses();

  static const ZorphyValueDescriptor<SkinAsset> descriptor =
      _SkinAssetDescriptor._();

  static const String namePointer = '/name';

  static const String pathPointer = '/path';

  SkinAssetCopyWith get copyWith => _SkinAssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkinAsset &&
        this.name == other.name &&
        this.path == other.path;
  }

  @override
  int get hashCode => Object.hashAll([name, path]);

  @override
  String toString() => 'SkinAsset(name: ${name}, path: ${path})';

  static ZorphyBoundaryResult<SkinAsset> fromWire(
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
      return BoundaryErr<SkinAsset>(
        targetType: 'SkinAsset',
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
        if (!<String>{'name', 'path'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SkinAsset>(
        targetType: 'SkinAsset',
        violations: violations,
      );
    }
    return BoundaryOk<SkinAsset>(
      SkinAsset.fromTrusted(name: _name!, path: _path!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SkinAsset',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['path'] = this.path;
    return map;
  }

  static ZorphyBoundaryResult<SkinAsset> fromJson(Map<String, dynamic> json) {
    return SkinAsset.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SkinAsset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SkinAsset, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<SkinAsset, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      pathPointer => ZorphyLens<SkinAsset, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SkinAssetCopyWith {
  SkinAsset call({String? name, String? path});
}

final class _SkinAssetCopyWith implements SkinAssetCopyWith {
  const _SkinAssetCopyWith(this._value);

  final SkinAsset _value;

  @override
  SkinAsset call({Object? name, Object? path}) {
    _value;
    return SkinAsset.fromTrusted(
      name: name == null ? _value.name : name as String,
      path: path == null ? _value.path : path as String,
    );
  }
}

class SkinAssetMockData {
  SkinAssetMockData._();

  static SkinAsset single({int seed = 0, int depth = 0}) {
    return SkinAsset.fromTrusted(name: 'name-${seed}', path: 'path-${seed}');
  }

  static SkinAsset? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SkinAsset> list({int count = 10}) {
    return List<SkinAsset>.generate(count, (index) => single(seed: index));
  }
}

class SkinAssetWireFixtures {
  SkinAssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SkinAssetMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    return maps;
  }
}

final class SkinFont implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SkinFont({
    required this.name,
    required this.family,
    required this.assets,
  });

  SkinFont.fromTrusted({
    required this.name,
    required this.family,
    required List<String> assets,
  }) : assets = List<String>.unmodifiable(assets);

  final String name;

  final String family;

  final List<String> assets;

  static const SkinFontLenses lenses = SkinFontLenses();

  static const ZorphyValueDescriptor<SkinFont> descriptor =
      _SkinFontDescriptor._();

  static const String namePointer = '/name';

  static const String familyPointer = '/family';

  static const String assetsPointer = '/assets';

  SkinFontCopyWith get copyWith => _SkinFontCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkinFont &&
        this.name == other.name &&
        this.family == other.family &&
        ZorphyCollections.equals(this.assets, other.assets);
  }

  @override
  int get hashCode =>
      Object.hashAll([name, family, ZorphyCollections.hash(assets)]);

  @override
  String toString() =>
      'SkinFont(name: ${name}, family: ${family}, assets: ${assets})';

  static ZorphyBoundaryResult<SkinFont> fromWire(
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
      return BoundaryErr<SkinFont>(
        targetType: 'SkinFont',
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
        if (!<String>{'name', 'family', 'assets'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_family = rawMap['family'];
    final String? _family = _boundaryAs<String>(
      raw_family,
      familyPointer,
      violations,
    );
    final Object? raw_assets = rawMap['assets'];
    List<String>? _assets;
    final list_assets = _boundaryList(raw_assets, assetsPointer, violations);
    if (list_assets != null) {
      final decoded_assets = <String>[];
      for (var i = 0; i < list_assets.length; i++) {
        final path_assets = assetsPointer + '[$i]';
        final element_assets = _boundaryAs<String>(
          list_assets[i],
          path_assets,
          violations,
        );
        if (element_assets != null) {
          decoded_assets.add(element_assets);
        }
      }
      _assets = decoded_assets;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SkinFont>(
        targetType: 'SkinFont',
        violations: violations,
      );
    }
    return BoundaryOk<SkinFont>(
      SkinFont.fromTrusted(name: _name!, family: _family!, assets: _assets!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SkinFont',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['family'] = this.family;
    map['assets'] = this.assets;
    return map;
  }

  static ZorphyBoundaryResult<SkinFont> fromJson(Map<String, dynamic> json) {
    return SkinFont.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SkinFont].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SkinFont, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<SkinFont, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      familyPointer => ZorphyLens<SkinFont, Object?>(
        path: familyPointer,
        get: (root) => root.family,
        set: (root, value) => root.copyWith(family: value as String),
      ),
      assetsPointer => ZorphyLens<SkinFont, Object?>(
        path: assetsPointer,
        get: (root) => root.assets,
        set: (root, value) => root.copyWith(assets: value as List<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class SkinFontCopyWith {
  SkinFont call({String? name, String? family, List<String>? assets});
}

final class _SkinFontCopyWith implements SkinFontCopyWith {
  const _SkinFontCopyWith(this._value);

  final SkinFont _value;

  @override
  SkinFont call({Object? name, Object? family, Object? assets}) {
    _value;
    return SkinFont.fromTrusted(
      name: name == null ? _value.name : name as String,
      family: family == null ? _value.family : family as String,
      assets: assets == null ? _value.assets : assets as List<String>,
    );
  }
}

class SkinFontMockData {
  SkinFontMockData._();

  static SkinFont single({int seed = 0, int depth = 0}) {
    return SkinFont.fromTrusted(
      name: 'name-${seed}',
      family: 'family-${seed}',
      assets: ['assets-${seed}'],
    );
  }

  static SkinFont? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SkinFont> list({int count = 10}) {
    return List<SkinFont>.generate(count, (index) => single(seed: index));
  }
}

class SkinFontWireFixtures {
  SkinFontWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SkinFontMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('family'));
    maps.add(Map<String, Object?>.of(base)..['family'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('assets'));
    maps.add(Map<String, Object?>.of(base)..['assets'] = 'not-a-list');
    return maps;
  }
}

final class SkinSpec implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SkinSpec({
    required this.declared,
    required this.assets,
    required this.fonts,
  });

  SkinSpec.fromTrusted({
    required List<SkinAssetDeclaration> declared,
    required List<SkinAsset> assets,
    required List<SkinFont> fonts,
  }) : declared = List<SkinAssetDeclaration>.unmodifiable(declared),
       assets = List<SkinAsset>.unmodifiable(assets),
       fonts = List<SkinFont>.unmodifiable(fonts);

  final List<SkinAssetDeclaration> declared;

  final List<SkinAsset> assets;

  final List<SkinFont> fonts;

  static const SkinSpecLenses lenses = SkinSpecLenses();

  static const ZorphyValueDescriptor<SkinSpec> descriptor =
      _SkinSpecDescriptor._();

  static const String declaredPointer = '/declared';

  static const String assetsPointer = '/assets';

  static const String fontsPointer = '/fonts';

  SkinSpecCopyWith get copyWith => _SkinSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkinSpec &&
        ZorphyCollections.equals(this.declared, other.declared) &&
        ZorphyCollections.equals(this.assets, other.assets) &&
        ZorphyCollections.equals(this.fonts, other.fonts);
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(declared),
    ZorphyCollections.hash(assets),
    ZorphyCollections.hash(fonts),
  ]);

  @override
  String toString() =>
      'SkinSpec(declared: ${declared}, assets: ${assets}, fonts: ${fonts})';

  static ZorphyBoundaryResult<SkinSpec> fromWire(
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
      return BoundaryErr<SkinSpec>(
        targetType: 'SkinSpec',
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
        if (!<String>{'declared', 'assets', 'fonts'}.contains(key)) {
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
    final Object? raw_declared = rawMap['declared'];
    List<SkinAssetDeclaration>? _declared;
    final list_declared = _boundaryList(
      raw_declared,
      declaredPointer,
      violations,
    );
    if (list_declared != null) {
      final decoded_declared = <SkinAssetDeclaration>[];
      for (var i = 0; i < list_declared.length; i++) {
        final path_declared = declaredPointer + '[$i]';
        final element_declared = _boundaryObject(
          list_declared[i],
          path_declared,
          violations,
        );
        if (element_declared != null) {
          SkinAssetDeclaration.fromWire(
            element_declared,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_declared.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_declared),
            ),
          );
        }
      }
      _declared = decoded_declared;
    }
    final Object? raw_assets = rawMap['assets'];
    List<SkinAsset>? _assets;
    final list_assets = _boundaryList(raw_assets, assetsPointer, violations);
    if (list_assets != null) {
      final decoded_assets = <SkinAsset>[];
      for (var i = 0; i < list_assets.length; i++) {
        final path_assets = assetsPointer + '[$i]';
        final element_assets = _boundaryObject(
          list_assets[i],
          path_assets,
          violations,
        );
        if (element_assets != null) {
          SkinAsset.fromWire(
            element_assets,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_assets.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_assets),
            ),
          );
        }
      }
      _assets = decoded_assets;
    }
    final Object? raw_fonts = rawMap['fonts'];
    List<SkinFont>? _fonts;
    final list_fonts = _boundaryList(raw_fonts, fontsPointer, violations);
    if (list_fonts != null) {
      final decoded_fonts = <SkinFont>[];
      for (var i = 0; i < list_fonts.length; i++) {
        final path_fonts = fontsPointer + '[$i]';
        final element_fonts = _boundaryObject(
          list_fonts[i],
          path_fonts,
          violations,
        );
        if (element_fonts != null) {
          SkinFont.fromWire(
            element_fonts,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_fonts.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_fonts),
            ),
          );
        }
      }
      _fonts = decoded_fonts;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SkinSpec>(
        targetType: 'SkinSpec',
        violations: violations,
      );
    }
    return BoundaryOk<SkinSpec>(
      SkinSpec.fromTrusted(
        declared: _declared!,
        assets: _assets!,
        fonts: _fonts!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SkinSpec',
      );
    }
    final map = <String, Object?>{};
    map['declared'] = this.declared
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['assets'] = this.assets
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['fonts'] = this.fonts
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<SkinSpec> fromJson(Map<String, dynamic> json) {
    return SkinSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SkinSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SkinSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      declaredPointer => ZorphyLens<SkinSpec, Object?>(
        path: declaredPointer,
        get: (root) => root.declared,
        set: (root, value) =>
            root.copyWith(declared: value as List<SkinAssetDeclaration>),
      ),
      assetsPointer => ZorphyLens<SkinSpec, Object?>(
        path: assetsPointer,
        get: (root) => root.assets,
        set: (root, value) => root.copyWith(assets: value as List<SkinAsset>),
      ),
      fontsPointer => ZorphyLens<SkinSpec, Object?>(
        path: fontsPointer,
        get: (root) => root.fonts,
        set: (root, value) => root.copyWith(fonts: value as List<SkinFont>),
      ),
      _ => null,
    };
  }
}

abstract interface class SkinSpecCopyWith {
  SkinSpec call({
    List<SkinAssetDeclaration>? declared,
    List<SkinAsset>? assets,
    List<SkinFont>? fonts,
  });
}

final class _SkinSpecCopyWith implements SkinSpecCopyWith {
  const _SkinSpecCopyWith(this._value);

  final SkinSpec _value;

  @override
  SkinSpec call({Object? declared, Object? assets, Object? fonts}) {
    _value;
    return SkinSpec.fromTrusted(
      declared: declared == null
          ? _value.declared
          : declared as List<SkinAssetDeclaration>,
      assets: assets == null ? _value.assets : assets as List<SkinAsset>,
      fonts: fonts == null ? _value.fonts : fonts as List<SkinFont>,
    );
  }
}

class SkinSpecMockData {
  SkinSpecMockData._();

  static SkinSpec single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SkinSpecMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SkinSpec.fromTrusted(
      declared: [
        ?SkinAssetDeclarationMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      assets: [?SkinAssetMockData.maybeSingle(seed: seed, depth: depth + 1)],
      fonts: [?SkinFontMockData.maybeSingle(seed: seed, depth: depth + 1)],
    );
  }

  static SkinSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SkinSpec> list({int count = 10}) {
    return List<SkinSpec>.generate(count, (index) => single(seed: index));
  }
}

class SkinSpecWireFixtures {
  SkinSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SkinSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('declared'));
    maps.add(Map<String, Object?>.of(base)..['declared'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('assets'));
    maps.add(Map<String, Object?>.of(base)..['assets'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('fonts'));
    maps.add(Map<String, Object?>.of(base)..['fonts'] = 'not-a-list');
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

/// Typed lenses over [UiNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiNodeLenses {
  const UiNodeLenses();

  ZorphyLens<UiNode, String> get name => const ZorphyLens<UiNode, String>(
    path: UiNode.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(UiNode root) => root.name;

  static UiNode _setName(UiNode root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<UiNode, UiNodeKind> get kind =>
      const ZorphyLens<UiNode, UiNodeKind>(
        path: UiNode.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static UiNodeKind _getKind(UiNode root) => root.kind;

  static UiNode _setKind(UiNode root, UiNodeKind value) =>
      root.copyWith(kind: value);

  ZorphyLens<UiNode, String?> get contractId =>
      const ZorphyLens<UiNode, String?>(
        path: UiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String? _getContractId(UiNode root) => root.contractId;

  static UiNode _setContractId(UiNode root, String? value) =>
      root.copyWith(contractId: value);

  ZorphyLens<UiNode, String?> get semanticsLabel =>
      const ZorphyLens<UiNode, String?>(
        path: UiNode.semanticsLabelPointer,
        get: _getSemanticsLabel,
        set: _setSemanticsLabel,
      );

  static String? _getSemanticsLabel(UiNode root) => root.semanticsLabel;

  static UiNode _setSemanticsLabel(UiNode root, String? value) =>
      root.copyWith(semanticsLabel: value);

  ZorphyLens<UiNode, UiSemanticsRole?> get semanticsRole =>
      const ZorphyLens<UiNode, UiSemanticsRole?>(
        path: UiNode.semanticsRolePointer,
        get: _getSemanticsRole,
        set: _setSemanticsRole,
      );

  static UiSemanticsRole? _getSemanticsRole(UiNode root) => root.semanticsRole;

  static UiNode _setSemanticsRole(UiNode root, UiSemanticsRole? value) =>
      root.copyWith(semanticsRole: value);

  ZorphyLens<UiNode, bool> get excludeFromSemantics =>
      const ZorphyLens<UiNode, bool>(
        path: UiNode.excludeFromSemanticsPointer,
        get: _getExcludeFromSemantics,
        set: _setExcludeFromSemantics,
      );

  static bool _getExcludeFromSemantics(UiNode root) =>
      root.excludeFromSemantics;

  static UiNode _setExcludeFromSemantics(UiNode root, bool value) =>
      root.copyWith(excludeFromSemantics: value);

  ZorphyLens<UiNode, List<UiNode>> get children =>
      const ZorphyLens<UiNode, List<UiNode>>(
        path: UiNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(UiNode root) => root.children;

  static UiNode _setChildren(UiNode root, List<UiNode> value) =>
      root.copyWith(children: value);
}

/// Typed lenses over [SkinAssetDeclaration] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SkinAssetDeclaration.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SkinAssetDeclarationLenses {
  const SkinAssetDeclarationLenses();

  ZorphyLens<SkinAssetDeclaration, String> get path =>
      const ZorphyLens<SkinAssetDeclaration, String>(
        path: SkinAssetDeclaration.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(SkinAssetDeclaration root) => root.path;

  static SkinAssetDeclaration _setPath(
    SkinAssetDeclaration root,
    String value,
  ) => root.copyWith(path: value);

  ZorphyLens<SkinAssetDeclaration, bool> get isDirectory =>
      const ZorphyLens<SkinAssetDeclaration, bool>(
        path: SkinAssetDeclaration.isDirectoryPointer,
        get: _getIsDirectory,
        set: _setIsDirectory,
      );

  static bool _getIsDirectory(SkinAssetDeclaration root) => root.isDirectory;

  static SkinAssetDeclaration _setIsDirectory(
    SkinAssetDeclaration root,
    bool value,
  ) => root.copyWith(isDirectory: value);
}

/// Typed lenses over [SkinAsset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SkinAsset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SkinAssetLenses {
  const SkinAssetLenses();

  ZorphyLens<SkinAsset, String> get name => const ZorphyLens<SkinAsset, String>(
    path: SkinAsset.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(SkinAsset root) => root.name;

  static SkinAsset _setName(SkinAsset root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<SkinAsset, String> get path => const ZorphyLens<SkinAsset, String>(
    path: SkinAsset.pathPointer,
    get: _getPath,
    set: _setPath,
  );

  static String _getPath(SkinAsset root) => root.path;

  static SkinAsset _setPath(SkinAsset root, String value) =>
      root.copyWith(path: value);
}

/// Typed lenses over [SkinFont] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SkinFont.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SkinFontLenses {
  const SkinFontLenses();

  ZorphyLens<SkinFont, String> get name => const ZorphyLens<SkinFont, String>(
    path: SkinFont.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(SkinFont root) => root.name;

  static SkinFont _setName(SkinFont root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<SkinFont, String> get family => const ZorphyLens<SkinFont, String>(
    path: SkinFont.familyPointer,
    get: _getFamily,
    set: _setFamily,
  );

  static String _getFamily(SkinFont root) => root.family;

  static SkinFont _setFamily(SkinFont root, String value) =>
      root.copyWith(family: value);

  ZorphyLens<SkinFont, List<String>> get assets =>
      const ZorphyLens<SkinFont, List<String>>(
        path: SkinFont.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static List<String> _getAssets(SkinFont root) => root.assets;

  static SkinFont _setAssets(SkinFont root, List<String> value) =>
      root.copyWith(assets: value);
}

/// Typed lenses over [SkinSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SkinSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SkinSpecLenses {
  const SkinSpecLenses();

  ZorphyLens<SkinSpec, List<SkinAssetDeclaration>> get declared =>
      const ZorphyLens<SkinSpec, List<SkinAssetDeclaration>>(
        path: SkinSpec.declaredPointer,
        get: _getDeclared,
        set: _setDeclared,
      );

  static List<SkinAssetDeclaration> _getDeclared(SkinSpec root) =>
      root.declared;

  static SkinSpec _setDeclared(
    SkinSpec root,
    List<SkinAssetDeclaration> value,
  ) => root.copyWith(declared: value);

  ZorphyLens<SkinSpec, List<SkinAsset>> get assets =>
      const ZorphyLens<SkinSpec, List<SkinAsset>>(
        path: SkinSpec.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static List<SkinAsset> _getAssets(SkinSpec root) => root.assets;

  static SkinSpec _setAssets(SkinSpec root, List<SkinAsset> value) =>
      root.copyWith(assets: value);

  ZorphyLens<SkinSpec, List<SkinFont>> get fonts =>
      const ZorphyLens<SkinSpec, List<SkinFont>>(
        path: SkinSpec.fontsPointer,
        get: _getFonts,
        set: _setFonts,
      );

  static List<SkinFont> _getFonts(SkinSpec root) => root.fonts;

  static SkinSpec _setFonts(SkinSpec root, List<SkinFont> value) =>
      root.copyWith(fonts: value);
}

/// Typed field descriptors over [UiNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiNodeFields.all`.
abstract final class UiNodeFields {
  static const ZorphyField<UiNode, String> name = ZorphyField<UiNode, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: UiNode.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<UiNode, UiNodeKind> kind =
      ZorphyField<UiNode, UiNodeKind>(
        name: 'kind',
        jsonKey: 'kind',
        pointer: UiNode.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static const ZorphyField<UiNode, String?> contractId =
      ZorphyField<UiNode, String?>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: UiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<UiNode, String?> semanticsLabel =
      ZorphyField<UiNode, String?>(
        name: 'semanticsLabel',
        jsonKey: 'semanticsLabel',
        pointer: UiNode.semanticsLabelPointer,
        get: _getSemanticsLabel,
        set: _setSemanticsLabel,
      );

  static const ZorphyField<UiNode, UiSemanticsRole?> semanticsRole =
      ZorphyField<UiNode, UiSemanticsRole?>(
        name: 'semanticsRole',
        jsonKey: 'semanticsRole',
        pointer: UiNode.semanticsRolePointer,
        get: _getSemanticsRole,
        set: _setSemanticsRole,
      );

  static const ZorphyField<UiNode, bool> excludeFromSemantics =
      ZorphyField<UiNode, bool>(
        name: 'excludeFromSemantics',
        jsonKey: 'excludeFromSemantics',
        pointer: UiNode.excludeFromSemanticsPointer,
        get: _getExcludeFromSemantics,
        set: _setExcludeFromSemantics,
      );

  static const ZorphyField<UiNode, List<UiNode>> children =
      ZorphyField<UiNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: UiNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static final List<ZorphyField<UiNode, Object?>> all = List.unmodifiable([
    name.asObject,
    kind.asObject,
    contractId.asObject,
    semanticsLabel.asObject,
    semanticsRole.asObject,
    excludeFromSemantics.asObject,
    children.asObject,
  ]);

  static String _getName(UiNode root) => root.name;

  static UiNode _setName(UiNode root, String value) =>
      root.copyWith(name: value);

  static UiNodeKind _getKind(UiNode root) => root.kind;

  static UiNode _setKind(UiNode root, UiNodeKind value) =>
      root.copyWith(kind: value);

  static String? _getContractId(UiNode root) => root.contractId;

  static UiNode _setContractId(UiNode root, String? value) =>
      root.copyWith(contractId: value);

  static String? _getSemanticsLabel(UiNode root) => root.semanticsLabel;

  static UiNode _setSemanticsLabel(UiNode root, String? value) =>
      root.copyWith(semanticsLabel: value);

  static UiSemanticsRole? _getSemanticsRole(UiNode root) => root.semanticsRole;

  static UiNode _setSemanticsRole(UiNode root, UiSemanticsRole? value) =>
      root.copyWith(semanticsRole: value);

  static bool _getExcludeFromSemantics(UiNode root) =>
      root.excludeFromSemantics;

  static UiNode _setExcludeFromSemantics(UiNode root, bool value) =>
      root.copyWith(excludeFromSemantics: value);

  static List<UiNode> _getChildren(UiNode root) => root.children;

  static UiNode _setChildren(UiNode root, List<UiNode> value) =>
      root.copyWith(children: value);
}

/// Typed field descriptors over [SkinAssetDeclaration] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SkinAssetDeclarationFields.all`.
abstract final class SkinAssetDeclarationFields {
  static const ZorphyField<SkinAssetDeclaration, String> path =
      ZorphyField<SkinAssetDeclaration, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: SkinAssetDeclaration.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<SkinAssetDeclaration, bool> isDirectory =
      ZorphyField<SkinAssetDeclaration, bool>(
        name: 'isDirectory',
        jsonKey: 'isDirectory',
        pointer: SkinAssetDeclaration.isDirectoryPointer,
        get: _getIsDirectory,
        set: _setIsDirectory,
      );

  static final List<ZorphyField<SkinAssetDeclaration, Object?>> all =
      List.unmodifiable([path.asObject, isDirectory.asObject]);

  static String _getPath(SkinAssetDeclaration root) => root.path;

  static SkinAssetDeclaration _setPath(
    SkinAssetDeclaration root,
    String value,
  ) => root.copyWith(path: value);

  static bool _getIsDirectory(SkinAssetDeclaration root) => root.isDirectory;

  static SkinAssetDeclaration _setIsDirectory(
    SkinAssetDeclaration root,
    bool value,
  ) => root.copyWith(isDirectory: value);
}

/// Typed field descriptors over [SkinAsset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SkinAssetFields.all`.
abstract final class SkinAssetFields {
  static const ZorphyField<SkinAsset, String> name =
      ZorphyField<SkinAsset, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: SkinAsset.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<SkinAsset, String> path =
      ZorphyField<SkinAsset, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: SkinAsset.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static final List<ZorphyField<SkinAsset, Object?>> all = List.unmodifiable([
    name.asObject,
    path.asObject,
  ]);

  static String _getName(SkinAsset root) => root.name;

  static SkinAsset _setName(SkinAsset root, String value) =>
      root.copyWith(name: value);

  static String _getPath(SkinAsset root) => root.path;

  static SkinAsset _setPath(SkinAsset root, String value) =>
      root.copyWith(path: value);
}

/// Typed field descriptors over [SkinFont] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SkinFontFields.all`.
abstract final class SkinFontFields {
  static const ZorphyField<SkinFont, String> name =
      ZorphyField<SkinFont, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: SkinFont.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<SkinFont, String> family =
      ZorphyField<SkinFont, String>(
        name: 'family',
        jsonKey: 'family',
        pointer: SkinFont.familyPointer,
        get: _getFamily,
        set: _setFamily,
      );

  static const ZorphyField<SkinFont, List<String>> assets =
      ZorphyField<SkinFont, List<String>>(
        name: 'assets',
        jsonKey: 'assets',
        pointer: SkinFont.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static final List<ZorphyField<SkinFont, Object?>> all = List.unmodifiable([
    name.asObject,
    family.asObject,
    assets.asObject,
  ]);

  static String _getName(SkinFont root) => root.name;

  static SkinFont _setName(SkinFont root, String value) =>
      root.copyWith(name: value);

  static String _getFamily(SkinFont root) => root.family;

  static SkinFont _setFamily(SkinFont root, String value) =>
      root.copyWith(family: value);

  static List<String> _getAssets(SkinFont root) => root.assets;

  static SkinFont _setAssets(SkinFont root, List<String> value) =>
      root.copyWith(assets: value);
}

/// Typed field descriptors over [SkinSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SkinSpecFields.all`.
abstract final class SkinSpecFields {
  static const ZorphyField<SkinSpec, List<SkinAssetDeclaration>> declared =
      ZorphyField<SkinSpec, List<SkinAssetDeclaration>>(
        name: 'declared',
        jsonKey: 'declared',
        pointer: SkinSpec.declaredPointer,
        get: _getDeclared,
        set: _setDeclared,
      );

  static const ZorphyField<SkinSpec, List<SkinAsset>> assets =
      ZorphyField<SkinSpec, List<SkinAsset>>(
        name: 'assets',
        jsonKey: 'assets',
        pointer: SkinSpec.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static const ZorphyField<SkinSpec, List<SkinFont>> fonts =
      ZorphyField<SkinSpec, List<SkinFont>>(
        name: 'fonts',
        jsonKey: 'fonts',
        pointer: SkinSpec.fontsPointer,
        get: _getFonts,
        set: _setFonts,
      );

  static final List<ZorphyField<SkinSpec, Object?>> all = List.unmodifiable([
    declared.asObject,
    assets.asObject,
    fonts.asObject,
  ]);

  static List<SkinAssetDeclaration> _getDeclared(SkinSpec root) =>
      root.declared;

  static SkinSpec _setDeclared(
    SkinSpec root,
    List<SkinAssetDeclaration> value,
  ) => root.copyWith(declared: value);

  static List<SkinAsset> _getAssets(SkinSpec root) => root.assets;

  static SkinSpec _setAssets(SkinSpec root, List<SkinAsset> value) =>
      root.copyWith(assets: value);

  static List<SkinFont> _getFonts(SkinSpec root) => root.fonts;

  static SkinSpec _setFonts(SkinSpec root, List<SkinFont> value) =>
      root.copyWith(fonts: value);
}

/// The reflection-free value descriptor for [UiNode] (arrrrny/zorphy#1167).
final class _UiNodeDescriptor implements ZorphyValueDescriptor<UiNode> {
  const _UiNodeDescriptor._();

  static final List<ZorphyDescriptorField<UiNode, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UiNode, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<UiNode, Object?>(
      'kind',
      (entity) => entity.kind,
      (entity, value) => entity.copyWith(kind: value as UiNodeKind),
    )),
    (ZorphyDescriptorField<UiNode, Object?>(
      'contractId',
      (entity) => entity.contractId,
      (entity, value) => entity.copyWith(contractId: value as String?),
    )),
    (ZorphyDescriptorField<UiNode, Object?>(
      'semanticsLabel',
      (entity) => entity.semanticsLabel,
      (entity, value) => entity.copyWith(semanticsLabel: value as String?),
    )),
    (ZorphyDescriptorField<UiNode, Object?>(
      'semanticsRole',
      (entity) => entity.semanticsRole,
      (entity, value) =>
          entity.copyWith(semanticsRole: value as UiSemanticsRole?),
    )),
    (ZorphyDescriptorField<UiNode, Object?>(
      'excludeFromSemantics',
      (entity) => entity.excludeFromSemantics,
      (entity, value) => entity.copyWith(excludeFromSemantics: value as bool),
    )),
    (ZorphyDescriptorField<UiNode, Object?>(
      'children',
      (entity) => entity.children,
      (entity, value) => entity.copyWith(children: value as List<UiNode>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UiNode.namePointer,
    UiNode.kindPointer,
    UiNode.contractIdPointer,
    UiNode.semanticsLabelPointer,
    UiNode.semanticsRolePointer,
    UiNode.excludeFromSemanticsPointer,
    UiNode.childrenPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UiNode.namePointer,
    UiNode.kindPointer,
    UiNode.contractIdPointer,
    UiNode.semanticsLabelPointer,
    UiNode.semanticsRolePointer,
    UiNode.excludeFromSemanticsPointer,
    UiNode.childrenPointer,
  ];

  String get typeName {
    return 'UiNode';
  }

  List<ZorphyDescriptorField<UiNode, Object?>> get fields {
    return [
      ZorphyDescriptorField<UiNode, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<UiNode, Object?>(
        'kind',
        (entity) => entity.kind,
        (entity, value) => entity.copyWith(kind: value as UiNodeKind),
      ),
      ZorphyDescriptorField<UiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String?),
      ),
      ZorphyDescriptorField<UiNode, Object?>(
        'semanticsLabel',
        (entity) => entity.semanticsLabel,
        (entity, value) => entity.copyWith(semanticsLabel: value as String?),
      ),
      ZorphyDescriptorField<UiNode, Object?>(
        'semanticsRole',
        (entity) => entity.semanticsRole,
        (entity, value) =>
            entity.copyWith(semanticsRole: value as UiSemanticsRole?),
      ),
      ZorphyDescriptorField<UiNode, Object?>(
        'excludeFromSemantics',
        (entity) => entity.excludeFromSemantics,
        (entity, value) => entity.copyWith(excludeFromSemantics: value as bool),
      ),
      ZorphyDescriptorField<UiNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
    ];
  }

  Map<String, Object?> toWire(UiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiNode.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UiNode, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UiNode, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [SkinAssetDeclaration] (arrrrny/zorphy#1167).
final class _SkinAssetDeclarationDescriptor
    implements ZorphyValueDescriptor<SkinAssetDeclaration> {
  const _SkinAssetDeclarationDescriptor._();

  static final List<ZorphyDescriptorField<SkinAssetDeclaration, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SkinAssetDeclaration, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
    (ZorphyDescriptorField<SkinAssetDeclaration, Object?>(
      'isDirectory',
      (entity) => entity.isDirectory,
      (entity, value) => entity.copyWith(isDirectory: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SkinAssetDeclaration.pathPointer,
    SkinAssetDeclaration.isDirectoryPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SkinAssetDeclaration.pathPointer,
    SkinAssetDeclaration.isDirectoryPointer,
  ];

  String get typeName {
    return 'SkinAssetDeclaration';
  }

  List<ZorphyDescriptorField<SkinAssetDeclaration, Object?>> get fields {
    return [
      ZorphyDescriptorField<SkinAssetDeclaration, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
      ZorphyDescriptorField<SkinAssetDeclaration, Object?>(
        'isDirectory',
        (entity) => entity.isDirectory,
        (entity, value) => entity.copyWith(isDirectory: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(SkinAssetDeclaration entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SkinAssetDeclaration> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SkinAssetDeclaration.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SkinAssetDeclaration, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SkinAssetDeclaration, Object?>?
  _descriptorByPointer(String pointer) {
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

/// The reflection-free value descriptor for [SkinAsset] (arrrrny/zorphy#1167).
final class _SkinAssetDescriptor implements ZorphyValueDescriptor<SkinAsset> {
  const _SkinAssetDescriptor._();

  static final List<ZorphyDescriptorField<SkinAsset, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SkinAsset, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<SkinAsset, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SkinAsset.namePointer,
    SkinAsset.pathPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SkinAsset.namePointer,
    SkinAsset.pathPointer,
  ];

  String get typeName {
    return 'SkinAsset';
  }

  List<ZorphyDescriptorField<SkinAsset, Object?>> get fields {
    return [
      ZorphyDescriptorField<SkinAsset, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<SkinAsset, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(SkinAsset entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SkinAsset> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SkinAsset.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SkinAsset, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SkinAsset, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [SkinFont] (arrrrny/zorphy#1167).
final class _SkinFontDescriptor implements ZorphyValueDescriptor<SkinFont> {
  const _SkinFontDescriptor._();

  static final List<ZorphyDescriptorField<SkinFont, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SkinFont, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<SkinFont, Object?>(
      'family',
      (entity) => entity.family,
      (entity, value) => entity.copyWith(family: value as String),
    )),
    (ZorphyDescriptorField<SkinFont, Object?>(
      'assets',
      (entity) => entity.assets,
      (entity, value) => entity.copyWith(assets: value as List<String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SkinFont.namePointer,
    SkinFont.familyPointer,
    SkinFont.assetsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SkinFont.namePointer,
    SkinFont.familyPointer,
    SkinFont.assetsPointer,
  ];

  String get typeName {
    return 'SkinFont';
  }

  List<ZorphyDescriptorField<SkinFont, Object?>> get fields {
    return [
      ZorphyDescriptorField<SkinFont, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<SkinFont, Object?>(
        'family',
        (entity) => entity.family,
        (entity, value) => entity.copyWith(family: value as String),
      ),
      ZorphyDescriptorField<SkinFont, Object?>(
        'assets',
        (entity) => entity.assets,
        (entity, value) => entity.copyWith(assets: value as List<String>),
      ),
    ];
  }

  Map<String, Object?> toWire(SkinFont entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SkinFont> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SkinFont.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SkinFont, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SkinFont, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [SkinSpec] (arrrrny/zorphy#1167).
final class _SkinSpecDescriptor implements ZorphyValueDescriptor<SkinSpec> {
  const _SkinSpecDescriptor._();

  static final List<ZorphyDescriptorField<SkinSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SkinSpec, Object?>(
      'declared',
      (entity) => entity.declared,
      (entity, value) =>
          entity.copyWith(declared: value as List<SkinAssetDeclaration>),
    )),
    (ZorphyDescriptorField<SkinSpec, Object?>(
      'assets',
      (entity) => entity.assets,
      (entity, value) => entity.copyWith(assets: value as List<SkinAsset>),
    )),
    (ZorphyDescriptorField<SkinSpec, Object?>(
      'fonts',
      (entity) => entity.fonts,
      (entity, value) => entity.copyWith(fonts: value as List<SkinFont>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SkinSpec.declaredPointer,
    SkinSpec.assetsPointer,
    SkinSpec.fontsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SkinSpec.declaredPointer,
    SkinSpec.assetsPointer,
    SkinSpec.fontsPointer,
  ];

  String get typeName {
    return 'SkinSpec';
  }

  List<ZorphyDescriptorField<SkinSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<SkinSpec, Object?>(
        'declared',
        (entity) => entity.declared,
        (entity, value) =>
            entity.copyWith(declared: value as List<SkinAssetDeclaration>),
      ),
      ZorphyDescriptorField<SkinSpec, Object?>(
        'assets',
        (entity) => entity.assets,
        (entity, value) => entity.copyWith(assets: value as List<SkinAsset>),
      ),
      ZorphyDescriptorField<SkinSpec, Object?>(
        'fonts',
        (entity) => entity.fonts,
        (entity, value) => entity.copyWith(fonts: value as List<SkinFont>),
      ),
    ];
  }

  Map<String, Object?> toWire(SkinSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SkinSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SkinSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SkinSpec, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SkinSpec, Object?>? _descriptorByPointer(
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
