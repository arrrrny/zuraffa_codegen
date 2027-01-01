// dart format width=80
part of 'search_result_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class SearchResultSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchResultSortParameter.fromTrusted({this.name, this.price});

  final SortOrder? name;

  final SortOrder? price;

  static const SearchResultSortParameterLenses lenses =
      SearchResultSortParameterLenses();

  static const ZorphyValueDescriptor<SearchResultSortParameter> descriptor =
      _SearchResultSortParameterDescriptor._();

  static const String namePointer = '/name';

  static const String pricePointer = '/price';

  SearchResultSortParameterCopyWith get copyWith =>
      _SearchResultSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResultSortParameter &&
        this.name == other.name &&
        this.price == other.price;
  }

  @override
  int get hashCode => Object.hashAll([name, price]);

  @override
  String toString() =>
      'SearchResultSortParameter(name: ${name}, price: ${price})';

  static ZorphyBoundaryResult<SearchResultSortParameter> fromWire(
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
      return BoundaryErr<SearchResultSortParameter>(
        targetType: 'SearchResultSortParameter',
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
        if (!<String>{'name', 'price'}.contains(key)) {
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
    SortOrder? _name;
    if (raw_name != null) {
      _name = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_name,
        (v) => SortOrder.fromWire(v),
        namePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_price = rawMap['price'];
    SortOrder? _price;
    if (raw_price != null) {
      _price = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_price,
        (v) => SortOrder.fromWire(v),
        pricePointer,
        violations,
        mode: mode,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchResultSortParameter>(
        targetType: 'SearchResultSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<SearchResultSortParameter>(
      SearchResultSortParameter.fromTrusted(name: _name, price: _price),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchResultSortParameter',
      );
    }
    final map = <String, Object?>{};
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire();
    }
    final _price = this.price;
    if (_price != null) {
      map['price'] = _price.toWire();
    }
    return map;
  }

  static ZorphyBoundaryResult<SearchResultSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchResultSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchResultSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchResultSortParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      namePointer => ZorphyLens<SearchResultSortParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as SortOrder?),
      ),
      pricePointer => ZorphyLens<SearchResultSortParameter, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchResultSortParameterCopyWith {
  SearchResultSortParameter call({
    Object? name = _sentinel,
    Object? price = _sentinel,
  });
}

final class _SearchResultSortParameterCopyWith
    implements SearchResultSortParameterCopyWith {
  const _SearchResultSortParameterCopyWith(this._value);

  final SearchResultSortParameter _value;

  @override
  SearchResultSortParameter call({
    Object? name = _sentinel,
    Object? price = _sentinel,
  }) {
    _value;
    return SearchResultSortParameter.fromTrusted(
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as SortOrder?,
      price: _zorphyCopyWithIdentical(price, _sentinel)
          ? _value.price
          : price as SortOrder?,
    );
  }
}

class SearchResultSortParameterMockData {
  SearchResultSortParameterMockData._();

  static SearchResultSortParameter single({int seed = 0, int depth = 0}) {
    return SearchResultSortParameter.fromTrusted(
      name: SortOrder.values[seed % SortOrder.values.length],
      price: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static SearchResultSortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchResultSortParameter> list({int count = 10}) {
    return List<SearchResultSortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchResultSortParameterWireFixtures {
  SearchResultSortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchResultSortParameterMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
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

T? _boundaryEnumFromWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T? Function(String) parse,
  String path,
  List<FieldViolation> violations, {
  T? unknownValue = null,
  ZorphyWireMode mode = ZorphyWireMode.tolerant,
}) {
  if (raw is String) {
    try {
      final parsed = parse(raw);
      if (parsed != null) {
        return parsed;
      }
    } on Object {
      return ZorphyPatchWire.enumByName<T>(
        values,
        raw,
        path,
        violations,
        unknownValue: unknownValue,
        mode: mode,
      );
    }
  }
  return ZorphyPatchWire.enumByName<T>(
    values,
    raw,
    path,
    violations,
    unknownValue: unknownValue,
    mode: mode,
  );
}

/// Typed lenses over [SearchResultSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchResultSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchResultSortParameterLenses {
  const SearchResultSortParameterLenses();

  ZorphyLens<SearchResultSortParameter, SortOrder?> get name =>
      const ZorphyLens<SearchResultSortParameter, SortOrder?>(
        path: SearchResultSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static SortOrder? _getName(SearchResultSortParameter root) => root.name;

  static SearchResultSortParameter _setName(
    SearchResultSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchResultSortParameter, SortOrder?> get price =>
      const ZorphyLens<SearchResultSortParameter, SortOrder?>(
        path: SearchResultSortParameter.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static SortOrder? _getPrice(SearchResultSortParameter root) => root.price;

  static SearchResultSortParameter _setPrice(
    SearchResultSortParameter root,
    SortOrder? value,
  ) => root.copyWith(price: value);
}

/// Typed field descriptors over [SearchResultSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchResultSortParameterFields.all`.
abstract final class SearchResultSortParameterFields {
  static const ZorphyField<SearchResultSortParameter, SortOrder?> name =
      ZorphyField<SearchResultSortParameter, SortOrder?>(
        name: 'name',
        jsonKey: 'name',
        pointer: SearchResultSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<SearchResultSortParameter, SortOrder?> price =
      ZorphyField<SearchResultSortParameter, SortOrder?>(
        name: 'price',
        jsonKey: 'price',
        pointer: SearchResultSortParameter.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static final List<ZorphyField<SearchResultSortParameter, Object?>> all =
      List.unmodifiable([name.asObject, price.asObject]);

  static SortOrder? _getName(SearchResultSortParameter root) => root.name;

  static SearchResultSortParameter _setName(
    SearchResultSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  static SortOrder? _getPrice(SearchResultSortParameter root) => root.price;

  static SearchResultSortParameter _setPrice(
    SearchResultSortParameter root,
    SortOrder? value,
  ) => root.copyWith(price: value);
}

/// The reflection-free value descriptor for [SearchResultSortParameter] (arrrrny/zorphy#1167).
final class _SearchResultSortParameterDescriptor
    implements ZorphyValueDescriptor<SearchResultSortParameter> {
  const _SearchResultSortParameterDescriptor._();

  static final List<ZorphyDescriptorField<SearchResultSortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchResultSortParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as SortOrder?),
    )),
    (ZorphyDescriptorField<SearchResultSortParameter, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchResultSortParameter.namePointer,
    SearchResultSortParameter.pricePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchResultSortParameter.namePointer,
    SearchResultSortParameter.pricePointer,
  ];

  String get typeName {
    return 'SearchResultSortParameter';
  }

  List<ZorphyDescriptorField<SearchResultSortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchResultSortParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as SortOrder?),
      ),
      ZorphyDescriptorField<SearchResultSortParameter, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchResultSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchResultSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchResultSortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchResultSortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchResultSortParameter, Object?>?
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
