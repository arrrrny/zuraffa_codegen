// dart format width=80
part of 'collection_result.dart';

// ignore_for_file: type=lint
final class CollectionResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CollectionResult.fromTrusted({
    required this.collection,
    required this.count,
  });

  final Collection collection;

  final int count;

  static const CollectionResultLenses lenses = CollectionResultLenses();

  static const ZorphyValueDescriptor<CollectionResult> descriptor =
      _CollectionResultDescriptor._();

  static const String collectionPointer = '/collection';

  static const String countPointer = '/count';

  CollectionResultCopyWith get copyWith => _CollectionResultCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionResult &&
        this.collection == other.collection &&
        this.count == other.count;
  }

  @override
  int get hashCode => Object.hashAll([collection, count]);

  @override
  String toString() =>
      'CollectionResult(collection: ${collection}, count: ${count})';

  static ZorphyBoundaryResult<CollectionResult> fromWire(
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
      return BoundaryErr<CollectionResult>(
        targetType: 'CollectionResult',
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
        if (!<String>{'collection', 'count'}.contains(key)) {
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
    final Object? raw_collection = rawMap['collection'];
    Collection? _collection;
    final map_collection = _boundaryObject(
      raw_collection,
      collectionPointer,
      violations,
    );
    if (map_collection != null) {
      Collection.fromWire(
        map_collection,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _collection = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, collectionPointer),
        ),
      );
    }
    final Object? raw_count = rawMap['count'];
    final int? _count = _boundaryAs<int>(raw_count, countPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<CollectionResult>(
        targetType: 'CollectionResult',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionResult>(
      CollectionResult.fromTrusted(collection: _collection!, count: _count!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CollectionResult',
      );
    }
    final map = <String, Object?>{};
    map['collection'] = this.collection.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['count'] = this.count;
    return map;
  }

  static ZorphyBoundaryResult<CollectionResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return CollectionResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CollectionResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CollectionResult, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      collectionPointer => ZorphyLens<CollectionResult, Object?>(
        path: collectionPointer,
        get: (root) => root.collection,
        set: (root, value) => root.copyWith(collection: value as Collection),
      ),
      countPointer => ZorphyLens<CollectionResult, Object?>(
        path: countPointer,
        get: (root) => root.count,
        set: (root, value) => root.copyWith(count: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionResultCopyWith {
  CollectionResult call({Collection? collection, int? count});
}

final class _CollectionResultCopyWith implements CollectionResultCopyWith {
  const _CollectionResultCopyWith(this._value);

  final CollectionResult _value;

  @override
  CollectionResult call({Object? collection, Object? count}) {
    _value;
    return CollectionResult.fromTrusted(
      collection: collection == null
          ? _value.collection
          : collection as Collection,
      count: count == null ? _value.count : count as int,
    );
  }
}

class CollectionResultMockData {
  CollectionResultMockData._();

  static CollectionResult single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CollectionResultMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CollectionResult.fromTrusted(
      collection: CollectionMockData.single(seed: seed, depth: depth + 1),
      count: seed % 97 + 343,
    );
  }

  static CollectionResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CollectionResult> list({int count = 10}) {
    return List<CollectionResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CollectionResultWireFixtures {
  CollectionResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CollectionResultMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('collection'));
    maps.add(Map<String, Object?>.of(base)..remove('count'));
    maps.add(Map<String, Object?>.of(base)..['count'] = 'not-an-int');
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

/// Typed lenses over [CollectionResult] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CollectionResult.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionResultLenses {
  const CollectionResultLenses();

  ZorphyLens<CollectionResult, Collection> get collection =>
      const ZorphyLens<CollectionResult, Collection>(
        path: CollectionResult.collectionPointer,
        get: _getCollection,
        set: _setCollection,
      );

  static Collection _getCollection(CollectionResult root) => root.collection;

  static CollectionResult _setCollection(
    CollectionResult root,
    Collection value,
  ) => root.copyWith(collection: value);

  ZorphyLens<CollectionResult, int> get count =>
      const ZorphyLens<CollectionResult, int>(
        path: CollectionResult.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static int _getCount(CollectionResult root) => root.count;

  static CollectionResult _setCount(CollectionResult root, int value) =>
      root.copyWith(count: value);
}

/// Typed field descriptors over [CollectionResult] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionResultFields.all`.
abstract final class CollectionResultFields {
  static const ZorphyField<CollectionResult, Collection> collection =
      ZorphyField<CollectionResult, Collection>(
        name: 'collection',
        jsonKey: 'collection',
        pointer: CollectionResult.collectionPointer,
        get: _getCollection,
        set: _setCollection,
      );

  static const ZorphyField<CollectionResult, int> count =
      ZorphyField<CollectionResult, int>(
        name: 'count',
        jsonKey: 'count',
        pointer: CollectionResult.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static final List<ZorphyField<CollectionResult, Object?>> all =
      List.unmodifiable([collection.asObject, count.asObject]);

  static Collection _getCollection(CollectionResult root) => root.collection;

  static CollectionResult _setCollection(
    CollectionResult root,
    Collection value,
  ) => root.copyWith(collection: value);

  static int _getCount(CollectionResult root) => root.count;

  static CollectionResult _setCount(CollectionResult root, int value) =>
      root.copyWith(count: value);
}

/// The reflection-free value descriptor for [CollectionResult] (arrrrny/zorphy#1167).
final class _CollectionResultDescriptor
    implements ZorphyValueDescriptor<CollectionResult> {
  const _CollectionResultDescriptor._();

  static final List<ZorphyDescriptorField<CollectionResult, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CollectionResult, Object?>(
      'collection',
      (entity) => entity.collection,
      (entity, value) => entity.copyWith(collection: value as Collection),
    )),
    (ZorphyDescriptorField<CollectionResult, Object?>(
      'count',
      (entity) => entity.count,
      (entity, value) => entity.copyWith(count: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CollectionResult.collectionPointer,
    CollectionResult.countPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CollectionResult.collectionPointer,
    CollectionResult.countPointer,
  ];

  String get typeName {
    return 'CollectionResult';
  }

  List<ZorphyDescriptorField<CollectionResult, Object?>> get fields {
    return [
      ZorphyDescriptorField<CollectionResult, Object?>(
        'collection',
        (entity) => entity.collection,
        (entity, value) => entity.copyWith(collection: value as Collection),
      ),
      ZorphyDescriptorField<CollectionResult, Object?>(
        'count',
        (entity) => entity.count,
        (entity, value) => entity.copyWith(count: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(CollectionResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CollectionResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CollectionResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CollectionResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CollectionResult, Object?>? _descriptorByPointer(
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
