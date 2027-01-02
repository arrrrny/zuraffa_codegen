// dart format width=80
part of 'asset_list.dart';

// ignore_for_file: type=lint
final class AssetList implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  AssetList.fromTrusted({required List<Asset> items, required this.totalItems})
    : items = List<Asset>.unmodifiable(items);

  final List<Asset> items;

  final int totalItems;

  static const AssetListLenses lenses = AssetListLenses();

  static const ZorphyValueDescriptor<AssetList> descriptor =
      _AssetListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  AssetListCopyWith get copyWith => _AssetListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AssetList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() => 'AssetList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<AssetList> fromWire(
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
      return BoundaryErr<AssetList>(
        targetType: 'AssetList',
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
        if (!<String>{'items', 'totalItems'}.contains(key)) {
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
    final Object? raw_items = rawMap['items'];
    List<Asset>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <Asset>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          Asset.fromWire(
            element_items,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_items.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_items),
            ),
          );
        }
      }
      _items = decoded_items;
    }
    final Object? raw_totalItems = rawMap['totalItems'];
    final int? _totalItems = _boundaryAs<int>(
      raw_totalItems,
      totalItemsPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<AssetList>(
        targetType: 'AssetList',
        violations: violations,
      );
    }
    return BoundaryOk<AssetList>(
      AssetList.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AssetList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<AssetList> fromJson(Map<String, dynamic> json) {
    return AssetList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AssetList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AssetList, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<AssetList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<Asset>),
      ),
      totalItemsPointer => ZorphyLens<AssetList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class AssetListCopyWith {
  AssetList call({List<Asset>? items, int? totalItems});
}

final class _AssetListCopyWith implements AssetListCopyWith {
  const _AssetListCopyWith(this._value);

  final AssetList _value;

  @override
  AssetList call({Object? items, Object? totalItems}) {
    _value;
    return AssetList.fromTrusted(
      items: items == null ? _value.items : items as List<Asset>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class AssetListMockData {
  AssetListMockData._();

  static AssetList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AssetListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AssetList.fromTrusted(
      items: [?AssetMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static AssetList? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AssetList> list({int count = 10}) {
    return List<AssetList>.generate(count, (index) => single(seed: index));
  }
}

class AssetListWireFixtures {
  AssetListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AssetListMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('items'));
    maps.add(Map<String, Object?>.of(base)..['items'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('totalItems'));
    maps.add(Map<String, Object?>.of(base)..['totalItems'] = 'not-an-int');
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

/// Typed lenses over [AssetList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AssetList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AssetListLenses {
  const AssetListLenses();

  ZorphyLens<AssetList, List<Asset>> get items =>
      const ZorphyLens<AssetList, List<Asset>>(
        path: AssetList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<Asset> _getItems(AssetList root) => root.items;

  static AssetList _setItems(AssetList root, List<Asset> value) =>
      root.copyWith(items: value);

  ZorphyLens<AssetList, int> get totalItems => const ZorphyLens<AssetList, int>(
    path: AssetList.totalItemsPointer,
    get: _getTotalItems,
    set: _setTotalItems,
  );

  static int _getTotalItems(AssetList root) => root.totalItems;

  static AssetList _setTotalItems(AssetList root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [AssetList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AssetListFields.all`.
abstract final class AssetListFields {
  static const ZorphyField<AssetList, List<Asset>> items =
      ZorphyField<AssetList, List<Asset>>(
        name: 'items',
        jsonKey: 'items',
        pointer: AssetList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<AssetList, int> totalItems =
      ZorphyField<AssetList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: AssetList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<AssetList, Object?>> all = List.unmodifiable([
    items.asObject,
    totalItems.asObject,
  ]);

  static List<Asset> _getItems(AssetList root) => root.items;

  static AssetList _setItems(AssetList root, List<Asset> value) =>
      root.copyWith(items: value);

  static int _getTotalItems(AssetList root) => root.totalItems;

  static AssetList _setTotalItems(AssetList root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [AssetList] (arrrrny/zorphy#1167).
final class _AssetListDescriptor implements ZorphyValueDescriptor<AssetList> {
  const _AssetListDescriptor._();

  static final List<ZorphyDescriptorField<AssetList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AssetList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<Asset>),
    )),
    (ZorphyDescriptorField<AssetList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AssetList.itemsPointer,
    AssetList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AssetList.itemsPointer,
    AssetList.totalItemsPointer,
  ];

  String get typeName {
    return 'AssetList';
  }

  List<ZorphyDescriptorField<AssetList, Object?>> get fields {
    return [
      ZorphyDescriptorField<AssetList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<Asset>),
      ),
      ZorphyDescriptorField<AssetList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(AssetList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AssetList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AssetList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AssetList, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AssetList, Object?>? _descriptorByPointer(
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
