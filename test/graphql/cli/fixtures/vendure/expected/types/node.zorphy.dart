// dart format width=80
part of 'node.dart';

// ignore_for_file: type=lint
final class Node
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Node.fromTrusted({required this.id});

  final String id;

  static const NodeLenses lenses = NodeLenses();

  static const ZorphySingleKeyDescriptor<Node> descriptor = _NodeDescriptor._();

  static const String idPointer = '/id';

  NodeCopyWith get copyWith => _NodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Node && this.id == other.id;
  }

  @override
  int get hashCode => Object.hashAll([id]);

  @override
  String toString() => 'Node(id: ${id})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Node> fromWire(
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
      return BoundaryErr<Node>(
        targetType: 'Node',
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
        if (!<String>{'id'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<Node>(targetType: 'Node', violations: violations);
    }
    return BoundaryOk<Node>(Node.fromTrusted(id: _id!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Node',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    return map;
  }

  static ZorphyBoundaryResult<Node> fromJson(Map<String, dynamic> json) {
    return Node.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Node].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Node, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<Node, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class NodeCopyWith {
  Node call({String? id});
}

final class _NodeCopyWith implements NodeCopyWith {
  const _NodeCopyWith(this._value);

  final Node _value;

  @override
  Node call({Object? id}) {
    _value;
    return Node.fromTrusted(id: id == null ? _value.id : id as String);
  }
}

final class NodePatch implements ZorphyPatch<Node> {
  NodePatch({PatchValue<String> id = const PatchValue.unchanged()}) : id = id;

  final PatchValue<String> id;

  NodePatch withId(String value) {
    return NodePatch(id: PatchValue.set(value));
  }

  @override
  bool get isEmpty {
    return id.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(pointer.isEmpty ? Node.idPointer : '${Node.idPointer}$pointer');
    }
    return paths;
  }

  @override
  Node apply(covariant Node target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
    );
  }

  @override
  NodePatch compose(ZorphyPatch<Node> next) {
    if (next.isEmpty) return this;
    if (next is! NodePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'NodePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return NodePatch(id: next.id.isUnchanged ? this.id : next.id);
  }

  @override
  NodePatch invert(Node before) {
    return NodePatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Node',
      'patchKind': 'Node',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static NodePatch diff(Node previous, Node next) {
    if (identical(previous, next)) return NodePatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    return NodePatch(id: patch_id);
  }

  static ZorphyBoundaryResult<NodePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<NodePatch>(
        targetType: 'NodePatch',
        violations: violations,
      );
    }
    return BoundaryOk<NodePatch>(
      NodePatch(id: idValue ?? const PatchValue<String>.unchanged()),
    );
  }
}

class NodeMockData {
  NodeMockData._();

  static Node single({int seed = 0, int depth = 0}) {
    return Node.fromTrusted(id: 'id-${seed}');
  }

  static Node? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Node> list({int count = 10}) {
    return List<Node>.generate(count, (index) => single(seed: index));
  }

  static NodePatch samplePatch() {
    var patch = NodePatch();
    patch = patch.withId('id-${0}');
    return patch;
  }
}

class NodeWireFixtures {
  NodeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NodeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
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

/// Typed lenses over [Node] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Node.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NodeLenses {
  const NodeLenses();

  ZorphyLens<Node, String> get id => const ZorphyLens<Node, String>(
    path: Node.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Node root) => root.id;

  static Node _setId(Node root, String value) => root.copyWith(id: value);
}

/// Typed field descriptors over [Node] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NodeFields.all`.
abstract final class NodeFields {
  static const ZorphyField<Node, String> id = ZorphyField<Node, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Node.idPointer,
    get: _getId,
    set: _setId,
  );

  static final List<ZorphyField<Node, Object?>> all = List.unmodifiable([
    id.asObject,
  ]);

  static String _getId(Node root) => root.id;

  static Node _setId(Node root, String value) => root.copyWith(id: value);
}

/// The reflection-free descriptor for [Node] (issue #251).
final class _NodeDescriptor
    implements
        ZorphySingleKeyDescriptor<Node>,
        ZorphyPatchWireDecodable<Node>,
        ZorphyKeyMapDigestible<Node>,
        ZorphySingleKeyDigestible<Node> {
  const _NodeDescriptor._();

  static final List<ZorphyDescriptorField<Node, Object?>> _descriptorAllFields =
      [
        (ZorphyDescriptorField<Node, Object?>(
          'id',
          (entity) => entity.id,
          (entity, value) => entity.copyWith(id: value as String),
        )),
      ];

  static final List<String> _descriptorPointers = [Node.idPointer];

  static final List<String> _descriptorWirePointers = [Node.idPointer];

  String get typeName {
    return 'Node';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Node, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Node, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Node, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Node entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Node entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Node',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Node entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(Node entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Node.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Node',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Node, Object?>> get fields {
    return [
      ZorphyDescriptorField<Node, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  List<ZorphyIndex<Node>> get indexes {
    return const <ZorphyIndex<Node>>[];
  }

  ZorphyPatch<Node> diff(Node previous, Node next) {
    return NodePatch.diff(previous, next);
  }

  Node applyPatch(Node entity, ZorphyPatch<Node> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Node entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Node> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Node.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Node>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return NodePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Node>>>(
          (value) => BoundaryOk<ZorphyPatch<Node>>(value),
          (error) => BoundaryErr<ZorphyPatch<Node>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Node entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Node, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Node> a, ZorphyPatch<Node> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Node> composePatches(
    ZorphyPatch<Node> base,
    ZorphyPatch<Node> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Node, Object?>? _descriptorByPointer(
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
