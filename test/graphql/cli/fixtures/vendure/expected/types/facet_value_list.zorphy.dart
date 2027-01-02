// dart format width=80
part of 'facet_value_list.dart';

// ignore_for_file: type=lint
final class FacetValueList
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  FacetValueList.fromTrusted({
    required List<FacetValue> items,
    required this.totalItems,
  }) : items = List<FacetValue>.unmodifiable(items);

  final List<FacetValue> items;

  final int totalItems;

  static const FacetValueListLenses lenses = FacetValueListLenses();

  static const ZorphyValueDescriptor<FacetValueList> descriptor =
      _FacetValueListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  FacetValueListCopyWith get copyWith => _FacetValueListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValueList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'FacetValueList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<FacetValueList> fromWire(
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
      return BoundaryErr<FacetValueList>(
        targetType: 'FacetValueList',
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
    List<FacetValue>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <FacetValue>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          FacetValue.fromWire(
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
      return BoundaryErr<FacetValueList>(
        targetType: 'FacetValueList',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueList>(
      FacetValueList.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValueList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<FacetValueList> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetValueList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValueList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValueList, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<FacetValueList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<FacetValue>),
      ),
      totalItemsPointer => ZorphyLens<FacetValueList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueListCopyWith {
  FacetValueList call({List<FacetValue>? items, int? totalItems});
}

final class _FacetValueListCopyWith implements FacetValueListCopyWith {
  const _FacetValueListCopyWith(this._value);

  final FacetValueList _value;

  @override
  FacetValueList call({Object? items, Object? totalItems}) {
    _value;
    return FacetValueList.fromTrusted(
      items: items == null ? _value.items : items as List<FacetValue>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class FacetValueListMockData {
  FacetValueListMockData._();

  static FacetValueList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetValueListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FacetValueList.fromTrusted(
      items: [?FacetValueMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static FacetValueList? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValueList> list({int count = 10}) {
    return List<FacetValueList>.generate(count, (index) => single(seed: index));
  }
}

class FacetValueListWireFixtures {
  FacetValueListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueListMockData.single(seed: seed).toWire();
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

/// Typed lenses over [FacetValueList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValueList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueListLenses {
  const FacetValueListLenses();

  ZorphyLens<FacetValueList, List<FacetValue>> get items =>
      const ZorphyLens<FacetValueList, List<FacetValue>>(
        path: FacetValueList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<FacetValue> _getItems(FacetValueList root) => root.items;

  static FacetValueList _setItems(
    FacetValueList root,
    List<FacetValue> value,
  ) => root.copyWith(items: value);

  ZorphyLens<FacetValueList, int> get totalItems =>
      const ZorphyLens<FacetValueList, int>(
        path: FacetValueList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(FacetValueList root) => root.totalItems;

  static FacetValueList _setTotalItems(FacetValueList root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [FacetValueList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueListFields.all`.
abstract final class FacetValueListFields {
  static const ZorphyField<FacetValueList, List<FacetValue>> items =
      ZorphyField<FacetValueList, List<FacetValue>>(
        name: 'items',
        jsonKey: 'items',
        pointer: FacetValueList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<FacetValueList, int> totalItems =
      ZorphyField<FacetValueList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: FacetValueList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<FacetValueList, Object?>> all =
      List.unmodifiable([items.asObject, totalItems.asObject]);

  static List<FacetValue> _getItems(FacetValueList root) => root.items;

  static FacetValueList _setItems(
    FacetValueList root,
    List<FacetValue> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(FacetValueList root) => root.totalItems;

  static FacetValueList _setTotalItems(FacetValueList root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [FacetValueList] (arrrrny/zorphy#1167).
final class _FacetValueListDescriptor
    implements ZorphyValueDescriptor<FacetValueList> {
  const _FacetValueListDescriptor._();

  static final List<ZorphyDescriptorField<FacetValueList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValueList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<FacetValue>),
    )),
    (ZorphyDescriptorField<FacetValueList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValueList.itemsPointer,
    FacetValueList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValueList.itemsPointer,
    FacetValueList.totalItemsPointer,
  ];

  String get typeName {
    return 'FacetValueList';
  }

  List<ZorphyDescriptorField<FacetValueList, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValueList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<FacetValue>),
      ),
      ZorphyDescriptorField<FacetValueList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetValueList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValueList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValueList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetValueList, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetValueList, Object?>? _descriptorByPointer(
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
