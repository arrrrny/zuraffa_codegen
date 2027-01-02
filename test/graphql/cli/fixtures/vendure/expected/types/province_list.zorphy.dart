// dart format width=80
part of 'province_list.dart';

// ignore_for_file: type=lint
final class ProvinceList
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ProvinceList.fromTrusted({
    required List<Province> items,
    required this.totalItems,
  }) : items = List<Province>.unmodifiable(items);

  final List<Province> items;

  final int totalItems;

  static const ProvinceListLenses lenses = ProvinceListLenses();

  static const ZorphyValueDescriptor<ProvinceList> descriptor =
      _ProvinceListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  ProvinceListCopyWith get copyWith => _ProvinceListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProvinceList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'ProvinceList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<ProvinceList> fromWire(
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
      return BoundaryErr<ProvinceList>(
        targetType: 'ProvinceList',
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
    List<Province>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <Province>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          Province.fromWire(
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
      return BoundaryErr<ProvinceList>(
        targetType: 'ProvinceList',
        violations: violations,
      );
    }
    return BoundaryOk<ProvinceList>(
      ProvinceList.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProvinceList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<ProvinceList> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProvinceList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProvinceList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProvinceList, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<ProvinceList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<Province>),
      ),
      totalItemsPointer => ZorphyLens<ProvinceList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class ProvinceListCopyWith {
  ProvinceList call({List<Province>? items, int? totalItems});
}

final class _ProvinceListCopyWith implements ProvinceListCopyWith {
  const _ProvinceListCopyWith(this._value);

  final ProvinceList _value;

  @override
  ProvinceList call({Object? items, Object? totalItems}) {
    _value;
    return ProvinceList.fromTrusted(
      items: items == null ? _value.items : items as List<Province>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class ProvinceListMockData {
  ProvinceListMockData._();

  static ProvinceList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProvinceListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProvinceList.fromTrusted(
      items: [?ProvinceMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static ProvinceList? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProvinceList> list({int count = 10}) {
    return List<ProvinceList>.generate(count, (index) => single(seed: index));
  }
}

class ProvinceListWireFixtures {
  ProvinceListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProvinceListMockData.single(seed: seed).toWire();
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

/// Typed lenses over [ProvinceList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProvinceList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProvinceListLenses {
  const ProvinceListLenses();

  ZorphyLens<ProvinceList, List<Province>> get items =>
      const ZorphyLens<ProvinceList, List<Province>>(
        path: ProvinceList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<Province> _getItems(ProvinceList root) => root.items;

  static ProvinceList _setItems(ProvinceList root, List<Province> value) =>
      root.copyWith(items: value);

  ZorphyLens<ProvinceList, int> get totalItems =>
      const ZorphyLens<ProvinceList, int>(
        path: ProvinceList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(ProvinceList root) => root.totalItems;

  static ProvinceList _setTotalItems(ProvinceList root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [ProvinceList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProvinceListFields.all`.
abstract final class ProvinceListFields {
  static const ZorphyField<ProvinceList, List<Province>> items =
      ZorphyField<ProvinceList, List<Province>>(
        name: 'items',
        jsonKey: 'items',
        pointer: ProvinceList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<ProvinceList, int> totalItems =
      ZorphyField<ProvinceList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: ProvinceList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<ProvinceList, Object?>> all = List.unmodifiable(
    [items.asObject, totalItems.asObject],
  );

  static List<Province> _getItems(ProvinceList root) => root.items;

  static ProvinceList _setItems(ProvinceList root, List<Province> value) =>
      root.copyWith(items: value);

  static int _getTotalItems(ProvinceList root) => root.totalItems;

  static ProvinceList _setTotalItems(ProvinceList root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [ProvinceList] (arrrrny/zorphy#1167).
final class _ProvinceListDescriptor
    implements ZorphyValueDescriptor<ProvinceList> {
  const _ProvinceListDescriptor._();

  static final List<ZorphyDescriptorField<ProvinceList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProvinceList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<Province>),
    )),
    (ZorphyDescriptorField<ProvinceList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProvinceList.itemsPointer,
    ProvinceList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProvinceList.itemsPointer,
    ProvinceList.totalItemsPointer,
  ];

  String get typeName {
    return 'ProvinceList';
  }

  List<ZorphyDescriptorField<ProvinceList, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProvinceList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<Province>),
      ),
      ZorphyDescriptorField<ProvinceList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(ProvinceList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProvinceList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProvinceList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProvinceList, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProvinceList, Object?>? _descriptorByPointer(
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
