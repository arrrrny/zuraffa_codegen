// dart format width=80
part of 'customer_list.dart';

// ignore_for_file: type=lint
final class CustomerList
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  CustomerList.fromTrusted({
    required List<Customer> items,
    required this.totalItems,
  }) : items = List<Customer>.unmodifiable(items);

  final List<Customer> items;

  final int totalItems;

  static const CustomerListLenses lenses = CustomerListLenses();

  static const ZorphyValueDescriptor<CustomerList> descriptor =
      _CustomerListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  CustomerListCopyWith get copyWith => _CustomerListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'CustomerList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<CustomerList> fromWire(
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
      return BoundaryErr<CustomerList>(
        targetType: 'CustomerList',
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
    List<Customer>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <Customer>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          Customer.fromWire(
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
      return BoundaryErr<CustomerList>(
        targetType: 'CustomerList',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerList>(
      CustomerList.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomerList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<CustomerList> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomerList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomerList, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<CustomerList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<Customer>),
      ),
      totalItemsPointer => ZorphyLens<CustomerList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomerListCopyWith {
  CustomerList call({List<Customer>? items, int? totalItems});
}

final class _CustomerListCopyWith implements CustomerListCopyWith {
  const _CustomerListCopyWith(this._value);

  final CustomerList _value;

  @override
  CustomerList call({Object? items, Object? totalItems}) {
    _value;
    return CustomerList.fromTrusted(
      items: items == null ? _value.items : items as List<Customer>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class CustomerListMockData {
  CustomerListMockData._();

  static CustomerList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomerListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomerList.fromTrusted(
      items: [?CustomerMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static CustomerList? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomerList> list({int count = 10}) {
    return List<CustomerList>.generate(count, (index) => single(seed: index));
  }
}

class CustomerListWireFixtures {
  CustomerListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomerListMockData.single(seed: seed).toWire();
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

/// Typed lenses over [CustomerList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomerList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomerListLenses {
  const CustomerListLenses();

  ZorphyLens<CustomerList, List<Customer>> get items =>
      const ZorphyLens<CustomerList, List<Customer>>(
        path: CustomerList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<Customer> _getItems(CustomerList root) => root.items;

  static CustomerList _setItems(CustomerList root, List<Customer> value) =>
      root.copyWith(items: value);

  ZorphyLens<CustomerList, int> get totalItems =>
      const ZorphyLens<CustomerList, int>(
        path: CustomerList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(CustomerList root) => root.totalItems;

  static CustomerList _setTotalItems(CustomerList root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [CustomerList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomerListFields.all`.
abstract final class CustomerListFields {
  static const ZorphyField<CustomerList, List<Customer>> items =
      ZorphyField<CustomerList, List<Customer>>(
        name: 'items',
        jsonKey: 'items',
        pointer: CustomerList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<CustomerList, int> totalItems =
      ZorphyField<CustomerList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: CustomerList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<CustomerList, Object?>> all = List.unmodifiable(
    [items.asObject, totalItems.asObject],
  );

  static List<Customer> _getItems(CustomerList root) => root.items;

  static CustomerList _setItems(CustomerList root, List<Customer> value) =>
      root.copyWith(items: value);

  static int _getTotalItems(CustomerList root) => root.totalItems;

  static CustomerList _setTotalItems(CustomerList root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [CustomerList] (arrrrny/zorphy#1167).
final class _CustomerListDescriptor
    implements ZorphyValueDescriptor<CustomerList> {
  const _CustomerListDescriptor._();

  static final List<ZorphyDescriptorField<CustomerList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomerList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<Customer>),
    )),
    (ZorphyDescriptorField<CustomerList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomerList.itemsPointer,
    CustomerList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomerList.itemsPointer,
    CustomerList.totalItemsPointer,
  ];

  String get typeName {
    return 'CustomerList';
  }

  List<ZorphyDescriptorField<CustomerList, Object?>> get fields {
    return [
      ZorphyDescriptorField<CustomerList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<Customer>),
      ),
      ZorphyDescriptorField<CustomerList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomerList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomerList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomerList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomerList, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CustomerList, Object?>? _descriptorByPointer(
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
