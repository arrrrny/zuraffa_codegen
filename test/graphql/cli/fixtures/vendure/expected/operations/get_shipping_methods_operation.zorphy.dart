// dart format width=80
part of 'get_shipping_methods_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetShippingMethodsData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetShippingMethodsData.fromTrusted({
    required List<GetShippingMethodsDataEligibleShippingMethods>
    eligibleShippingMethods,
  }) : eligibleShippingMethods =
           List<GetShippingMethodsDataEligibleShippingMethods>.unmodifiable(
             eligibleShippingMethods,
           );

  final List<GetShippingMethodsDataEligibleShippingMethods>
  eligibleShippingMethods;

  static const GetShippingMethodsDataLenses lenses =
      GetShippingMethodsDataLenses();

  static const ZorphyValueDescriptor<GetShippingMethodsData> descriptor =
      _GetShippingMethodsDataDescriptor._();

  static const String eligibleShippingMethodsPointer =
      '/eligibleShippingMethods';

  GetShippingMethodsDataCopyWith get copyWith =>
      _GetShippingMethodsDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetShippingMethodsData &&
        ZorphyCollections.equals(
          this.eligibleShippingMethods,
          other.eligibleShippingMethods,
        );
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(eligibleShippingMethods)]);

  @override
  String toString() =>
      'GetShippingMethodsData(eligibleShippingMethods: ${eligibleShippingMethods})';

  static ZorphyBoundaryResult<GetShippingMethodsData> fromWire(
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
      return BoundaryErr<GetShippingMethodsData>(
        targetType: 'GetShippingMethodsData',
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
        if (!<String>{'eligibleShippingMethods'}.contains(key)) {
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
    final Object? raw_eligibleShippingMethods =
        rawMap['eligibleShippingMethods'];
    List<GetShippingMethodsDataEligibleShippingMethods>?
    _eligibleShippingMethods;
    final list_eligibleShippingMethods = _boundaryList(
      raw_eligibleShippingMethods,
      eligibleShippingMethodsPointer,
      violations,
    );
    if (list_eligibleShippingMethods != null) {
      final decoded_eligibleShippingMethods =
          <GetShippingMethodsDataEligibleShippingMethods>[];
      for (var i = 0; i < list_eligibleShippingMethods.length; i++) {
        final path_eligibleShippingMethods =
            eligibleShippingMethodsPointer + '[$i]';
        final element_eligibleShippingMethods = _boundaryObject(
          list_eligibleShippingMethods[i],
          path_eligibleShippingMethods,
          violations,
        );
        if (element_eligibleShippingMethods != null) {
          GetShippingMethodsDataEligibleShippingMethods.fromWire(
            element_eligibleShippingMethods,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_eligibleShippingMethods.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_eligibleShippingMethods),
            ),
          );
        }
      }
      _eligibleShippingMethods = decoded_eligibleShippingMethods;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetShippingMethodsData>(
        targetType: 'GetShippingMethodsData',
        violations: violations,
      );
    }
    return BoundaryOk<GetShippingMethodsData>(
      GetShippingMethodsData.fromTrusted(
        eligibleShippingMethods: _eligibleShippingMethods!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetShippingMethodsData',
      );
    }
    final map = <String, Object?>{};
    map['eligibleShippingMethods'] = this.eligibleShippingMethods
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetShippingMethodsData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetShippingMethodsData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetShippingMethodsData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetShippingMethodsData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      eligibleShippingMethodsPointer =>
        ZorphyLens<GetShippingMethodsData, Object?>(
          path: eligibleShippingMethodsPointer,
          get: (root) => root.eligibleShippingMethods,
          set: (root, value) => root.copyWith(
            eligibleShippingMethods:
                value as List<GetShippingMethodsDataEligibleShippingMethods>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetShippingMethodsDataCopyWith {
  GetShippingMethodsData call({
    List<GetShippingMethodsDataEligibleShippingMethods>?
    eligibleShippingMethods,
  });
}

final class _GetShippingMethodsDataCopyWith
    implements GetShippingMethodsDataCopyWith {
  const _GetShippingMethodsDataCopyWith(this._value);

  final GetShippingMethodsData _value;

  @override
  GetShippingMethodsData call({Object? eligibleShippingMethods}) {
    _value;
    return GetShippingMethodsData.fromTrusted(
      eligibleShippingMethods: eligibleShippingMethods == null
          ? _value.eligibleShippingMethods
          : eligibleShippingMethods
                as List<GetShippingMethodsDataEligibleShippingMethods>,
    );
  }
}

class GetShippingMethodsDataMockData {
  GetShippingMethodsDataMockData._();

  static GetShippingMethodsData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetShippingMethodsDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetShippingMethodsData.fromTrusted(
      eligibleShippingMethods: [
        ?GetShippingMethodsDataEligibleShippingMethodsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetShippingMethodsData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetShippingMethodsData> list({int count = 10}) {
    return List<GetShippingMethodsData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetShippingMethodsDataWireFixtures {
  GetShippingMethodsDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetShippingMethodsDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('eligibleShippingMethods'));
    maps.add(
      Map<String, Object?>.of(base)..['eligibleShippingMethods'] = 'not-a-list',
    );
    return maps;
  }
}

final class GetShippingMethodsDataEligibleShippingMethods
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetShippingMethodsDataEligibleShippingMethods.fromTrusted({
    required this.id,
    required this.price,
    required this.priceWithTax,
    required this.code,
    required this.name,
    required this.description,
    this.metadata,
  });

  final String id;

  final double price;

  final double priceWithTax;

  final String code;

  final String name;

  final String description;

  final Object? metadata;

  static const GetShippingMethodsDataEligibleShippingMethodsLenses lenses =
      GetShippingMethodsDataEligibleShippingMethodsLenses();

  static const ZorphyValueDescriptor<
    GetShippingMethodsDataEligibleShippingMethods
  >
  descriptor = _GetShippingMethodsDataEligibleShippingMethodsDescriptor._();

  static const String idPointer = '/id';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  static const String descriptionPointer = '/description';

  static const String metadataPointer = '/metadata';

  GetShippingMethodsDataEligibleShippingMethodsCopyWith get copyWith =>
      _GetShippingMethodsDataEligibleShippingMethodsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetShippingMethodsDataEligibleShippingMethods &&
        this.id == other.id &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax &&
        this.code == other.code &&
        this.name == other.name &&
        this.description == other.description &&
        this.metadata == other.metadata;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    price,
    priceWithTax,
    code,
    name,
    description,
    metadata,
  ]);

  @override
  String toString() =>
      'GetShippingMethodsDataEligibleShippingMethods(id: ${id}, price: ${price}, priceWithTax: ${priceWithTax}, code: ${code}, name: ${name}, description: ${description}, metadata: ${metadata})';

  static ZorphyBoundaryResult<GetShippingMethodsDataEligibleShippingMethods>
  fromWire(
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
      return BoundaryErr<GetShippingMethodsDataEligibleShippingMethods>(
        targetType: 'GetShippingMethodsDataEligibleShippingMethods',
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
          'id',
          'price',
          'priceWithTax',
          'code',
          'name',
          'description',
          'metadata',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_price = rawMap['price'];
    final double? _price = _boundaryDouble(raw_price, pricePointer, violations);
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    final double? _priceWithTax = _boundaryDouble(
      raw_priceWithTax,
      priceWithTaxPointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_metadata = rawMap['metadata'];
    Object? _metadata;
    if (raw_metadata != null) {
      _metadata = _boundaryAs<Object>(
        raw_metadata,
        metadataPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetShippingMethodsDataEligibleShippingMethods>(
        targetType: 'GetShippingMethodsDataEligibleShippingMethods',
        violations: violations,
      );
    }
    return BoundaryOk<GetShippingMethodsDataEligibleShippingMethods>(
      GetShippingMethodsDataEligibleShippingMethods.fromTrusted(
        id: _id!,
        price: _price!,
        priceWithTax: _priceWithTax!,
        code: _code!,
        name: _name!,
        description: _description!,
        metadata: _metadata,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetShippingMethodsDataEligibleShippingMethods',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['price'] = this.price;
    map['priceWithTax'] = this.priceWithTax;
    map['code'] = this.code;
    map['name'] = this.name;
    map['description'] = this.description;
    final _metadata = this.metadata;
    if (_metadata != null) {
      map['metadata'] = _metadata;
    }
    return map;
  }

  static ZorphyBoundaryResult<GetShippingMethodsDataEligibleShippingMethods>
  fromJson(Map<String, dynamic> json) {
    return GetShippingMethodsDataEligibleShippingMethods.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetShippingMethodsDataEligibleShippingMethods].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      pricePointer =>
        ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
          path: pricePointer,
          get: (root) => root.price,
          set: (root, value) => root.copyWith(price: value as double),
        ),
      priceWithTaxPointer =>
        ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
          path: priceWithTaxPointer,
          get: (root) => root.priceWithTax,
          set: (root, value) => root.copyWith(priceWithTax: value as double),
        ),
      codePointer =>
        ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      namePointer =>
        ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      descriptionPointer =>
        ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
          path: descriptionPointer,
          get: (root) => root.description,
          set: (root, value) => root.copyWith(description: value as String),
        ),
      metadataPointer =>
        ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
          path: metadataPointer,
          get: (root) => root.metadata,
          set: (root, value) => root.copyWith(metadata: value),
        ),
      _ => null,
    };
  }
}

abstract interface class GetShippingMethodsDataEligibleShippingMethodsCopyWith {
  GetShippingMethodsDataEligibleShippingMethods call({
    String? id,
    double? price,
    double? priceWithTax,
    String? code,
    String? name,
    String? description,
    Object? metadata = _sentinel,
  });
}

final class _GetShippingMethodsDataEligibleShippingMethodsCopyWith
    implements GetShippingMethodsDataEligibleShippingMethodsCopyWith {
  const _GetShippingMethodsDataEligibleShippingMethodsCopyWith(this._value);

  final GetShippingMethodsDataEligibleShippingMethods _value;

  @override
  GetShippingMethodsDataEligibleShippingMethods call({
    Object? id,
    Object? price,
    Object? priceWithTax,
    Object? code,
    Object? name,
    Object? description,
    Object? metadata = _sentinel,
  }) {
    _value;
    return GetShippingMethodsDataEligibleShippingMethods.fromTrusted(
      id: id == null ? _value.id : id as String,
      price: price == null ? _value.price : price as double,
      priceWithTax: priceWithTax == null
          ? _value.priceWithTax
          : priceWithTax as double,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
      description: description == null
          ? _value.description
          : description as String,
      metadata: _zorphyCopyWithIdentical(metadata, _sentinel)
          ? _value.metadata
          : metadata,
    );
  }
}

class GetShippingMethodsDataEligibleShippingMethodsMockData {
  GetShippingMethodsDataEligibleShippingMethodsMockData._();

  static GetShippingMethodsDataEligibleShippingMethods single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetShippingMethodsDataEligibleShippingMethods.fromTrusted(
      id: 'id-${seed}',
      price: (seed % 97 + 601).toDouble() + 0.5,
      priceWithTax: (seed % 97 + 364).toDouble() + 0.5,
      code: 'code-${seed}',
      name: 'name-${seed}',
      description: 'description-${seed}',
    );
  }

  static GetShippingMethodsDataEligibleShippingMethods? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetShippingMethodsDataEligibleShippingMethods> list({
    int count = 10,
  }) {
    return List<GetShippingMethodsDataEligibleShippingMethods>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetShippingMethodsDataEligibleShippingMethodsWireFixtures {
  GetShippingMethodsDataEligibleShippingMethodsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetShippingMethodsDataEligibleShippingMethodsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..['price'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('priceWithTax'));
    maps.add(Map<String, Object?>.of(base)..['priceWithTax'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [GetShippingMethodsData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetShippingMethodsData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetShippingMethodsDataLenses {
  const GetShippingMethodsDataLenses();

  ZorphyLens<
    GetShippingMethodsData,
    List<GetShippingMethodsDataEligibleShippingMethods>
  >
  get eligibleShippingMethods =>
      const ZorphyLens<
        GetShippingMethodsData,
        List<GetShippingMethodsDataEligibleShippingMethods>
      >(
        path: GetShippingMethodsData.eligibleShippingMethodsPointer,
        get: _getEligibleShippingMethods,
        set: _setEligibleShippingMethods,
      );

  static List<GetShippingMethodsDataEligibleShippingMethods>
  _getEligibleShippingMethods(GetShippingMethodsData root) =>
      root.eligibleShippingMethods;

  static GetShippingMethodsData _setEligibleShippingMethods(
    GetShippingMethodsData root,
    List<GetShippingMethodsDataEligibleShippingMethods> value,
  ) => root.copyWith(eligibleShippingMethods: value);
}

/// Typed lenses over [GetShippingMethodsDataEligibleShippingMethods] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetShippingMethodsDataEligibleShippingMethods.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetShippingMethodsDataEligibleShippingMethodsLenses {
  const GetShippingMethodsDataEligibleShippingMethodsLenses();

  ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String> get id =>
      const ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String>(
        path: GetShippingMethodsDataEligibleShippingMethods.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.id;

  static GetShippingMethodsDataEligibleShippingMethods _setId(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, double> get price =>
      const ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, double>(
        path: GetShippingMethodsDataEligibleShippingMethods.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static double _getPrice(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.price;

  static GetShippingMethodsDataEligibleShippingMethods _setPrice(
    GetShippingMethodsDataEligibleShippingMethods root,
    double value,
  ) => root.copyWith(price: value);

  ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, double>
  get priceWithTax =>
      const ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, double>(
        path: GetShippingMethodsDataEligibleShippingMethods.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static double _getPriceWithTax(
    GetShippingMethodsDataEligibleShippingMethods root,
  ) => root.priceWithTax;

  static GetShippingMethodsDataEligibleShippingMethods _setPriceWithTax(
    GetShippingMethodsDataEligibleShippingMethods root,
    double value,
  ) => root.copyWith(priceWithTax: value);

  ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String> get code =>
      const ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String>(
        path: GetShippingMethodsDataEligibleShippingMethods.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.code;

  static GetShippingMethodsDataEligibleShippingMethods _setCode(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String> get name =>
      const ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String>(
        path: GetShippingMethodsDataEligibleShippingMethods.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.name;

  static GetShippingMethodsDataEligibleShippingMethods _setName(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String>
  get description =>
      const ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, String>(
        path: GetShippingMethodsDataEligibleShippingMethods.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(
    GetShippingMethodsDataEligibleShippingMethods root,
  ) => root.description;

  static GetShippingMethodsDataEligibleShippingMethods _setDescription(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>
  get metadata =>
      const ZorphyLens<GetShippingMethodsDataEligibleShippingMethods, Object?>(
        path: GetShippingMethodsDataEligibleShippingMethods.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Object? _getMetadata(
    GetShippingMethodsDataEligibleShippingMethods root,
  ) => root.metadata;

  static GetShippingMethodsDataEligibleShippingMethods _setMetadata(
    GetShippingMethodsDataEligibleShippingMethods root,
    Object? value,
  ) => root.copyWith(metadata: value);
}

/// Typed field descriptors over [GetShippingMethodsData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetShippingMethodsDataFields.all`.
abstract final class GetShippingMethodsDataFields {
  static const ZorphyField<
    GetShippingMethodsData,
    List<GetShippingMethodsDataEligibleShippingMethods>
  >
  eligibleShippingMethods =
      ZorphyField<
        GetShippingMethodsData,
        List<GetShippingMethodsDataEligibleShippingMethods>
      >(
        name: 'eligibleShippingMethods',
        jsonKey: 'eligibleShippingMethods',
        pointer: GetShippingMethodsData.eligibleShippingMethodsPointer,
        get: _getEligibleShippingMethods,
        set: _setEligibleShippingMethods,
      );

  static final List<ZorphyField<GetShippingMethodsData, Object?>> all =
      List.unmodifiable([eligibleShippingMethods.asObject]);

  static List<GetShippingMethodsDataEligibleShippingMethods>
  _getEligibleShippingMethods(GetShippingMethodsData root) =>
      root.eligibleShippingMethods;

  static GetShippingMethodsData _setEligibleShippingMethods(
    GetShippingMethodsData root,
    List<GetShippingMethodsDataEligibleShippingMethods> value,
  ) => root.copyWith(eligibleShippingMethods: value);
}

/// Typed field descriptors over [GetShippingMethodsDataEligibleShippingMethods] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetShippingMethodsDataEligibleShippingMethodsFields.all`.
abstract final class GetShippingMethodsDataEligibleShippingMethodsFields {
  static const ZorphyField<
    GetShippingMethodsDataEligibleShippingMethods,
    String
  >
  id = ZorphyField<GetShippingMethodsDataEligibleShippingMethods, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetShippingMethodsDataEligibleShippingMethods.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetShippingMethodsDataEligibleShippingMethods,
    double
  >
  price = ZorphyField<GetShippingMethodsDataEligibleShippingMethods, double>(
    name: 'price',
    jsonKey: 'price',
    pointer: GetShippingMethodsDataEligibleShippingMethods.pricePointer,
    get: _getPrice,
    set: _setPrice,
  );

  static const ZorphyField<
    GetShippingMethodsDataEligibleShippingMethods,
    double
  >
  priceWithTax =
      ZorphyField<GetShippingMethodsDataEligibleShippingMethods, double>(
        name: 'priceWithTax',
        jsonKey: 'priceWithTax',
        pointer:
            GetShippingMethodsDataEligibleShippingMethods.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static const ZorphyField<
    GetShippingMethodsDataEligibleShippingMethods,
    String
  >
  code = ZorphyField<GetShippingMethodsDataEligibleShippingMethods, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetShippingMethodsDataEligibleShippingMethods.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<
    GetShippingMethodsDataEligibleShippingMethods,
    String
  >
  name = ZorphyField<GetShippingMethodsDataEligibleShippingMethods, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetShippingMethodsDataEligibleShippingMethods.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetShippingMethodsDataEligibleShippingMethods,
    String
  >
  description =
      ZorphyField<GetShippingMethodsDataEligibleShippingMethods, String>(
        name: 'description',
        jsonKey: 'description',
        pointer:
            GetShippingMethodsDataEligibleShippingMethods.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<
    GetShippingMethodsDataEligibleShippingMethods,
    Object?
  >
  metadata =
      ZorphyField<GetShippingMethodsDataEligibleShippingMethods, Object?>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: GetShippingMethodsDataEligibleShippingMethods.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static final List<
    ZorphyField<GetShippingMethodsDataEligibleShippingMethods, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    price.asObject,
    priceWithTax.asObject,
    code.asObject,
    name.asObject,
    description.asObject,
    metadata.asObject,
  ]);

  static String _getId(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.id;

  static GetShippingMethodsDataEligibleShippingMethods _setId(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(id: value);

  static double _getPrice(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.price;

  static GetShippingMethodsDataEligibleShippingMethods _setPrice(
    GetShippingMethodsDataEligibleShippingMethods root,
    double value,
  ) => root.copyWith(price: value);

  static double _getPriceWithTax(
    GetShippingMethodsDataEligibleShippingMethods root,
  ) => root.priceWithTax;

  static GetShippingMethodsDataEligibleShippingMethods _setPriceWithTax(
    GetShippingMethodsDataEligibleShippingMethods root,
    double value,
  ) => root.copyWith(priceWithTax: value);

  static String _getCode(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.code;

  static GetShippingMethodsDataEligibleShippingMethods _setCode(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetShippingMethodsDataEligibleShippingMethods root) =>
      root.name;

  static GetShippingMethodsDataEligibleShippingMethods _setName(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(name: value);

  static String _getDescription(
    GetShippingMethodsDataEligibleShippingMethods root,
  ) => root.description;

  static GetShippingMethodsDataEligibleShippingMethods _setDescription(
    GetShippingMethodsDataEligibleShippingMethods root,
    String value,
  ) => root.copyWith(description: value);

  static Object? _getMetadata(
    GetShippingMethodsDataEligibleShippingMethods root,
  ) => root.metadata;

  static GetShippingMethodsDataEligibleShippingMethods _setMetadata(
    GetShippingMethodsDataEligibleShippingMethods root,
    Object? value,
  ) => root.copyWith(metadata: value);
}

/// The reflection-free value descriptor for [GetShippingMethodsData] (arrrrny/zorphy#1167).
final class _GetShippingMethodsDataDescriptor
    implements ZorphyValueDescriptor<GetShippingMethodsData> {
  const _GetShippingMethodsDataDescriptor._();

  static final List<ZorphyDescriptorField<GetShippingMethodsData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetShippingMethodsData, Object?>(
      'eligibleShippingMethods',
      (entity) => entity.eligibleShippingMethods,
      (entity, value) => entity.copyWith(
        eligibleShippingMethods:
            value as List<GetShippingMethodsDataEligibleShippingMethods>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetShippingMethodsData.eligibleShippingMethodsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetShippingMethodsData.eligibleShippingMethodsPointer,
  ];

  String get typeName {
    return 'GetShippingMethodsData';
  }

  List<ZorphyDescriptorField<GetShippingMethodsData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetShippingMethodsData, Object?>(
        'eligibleShippingMethods',
        (entity) => entity.eligibleShippingMethods,
        (entity, value) => entity.copyWith(
          eligibleShippingMethods:
              value as List<GetShippingMethodsDataEligibleShippingMethods>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetShippingMethodsData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetShippingMethodsData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetShippingMethodsData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetShippingMethodsData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetShippingMethodsData, Object?>?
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

/// The reflection-free value descriptor for [GetShippingMethodsDataEligibleShippingMethods] (arrrrny/zorphy#1167).
final class _GetShippingMethodsDataEligibleShippingMethodsDescriptor
    implements
        ZorphyValueDescriptor<GetShippingMethodsDataEligibleShippingMethods> {
  const _GetShippingMethodsDataEligibleShippingMethodsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as double),
    )),
    (ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) => entity.copyWith(priceWithTax: value as double),
    )),
    (ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >(
      'metadata',
      (entity) => entity.metadata,
      (entity, value) => entity.copyWith(metadata: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetShippingMethodsDataEligibleShippingMethods.idPointer,
    GetShippingMethodsDataEligibleShippingMethods.pricePointer,
    GetShippingMethodsDataEligibleShippingMethods.priceWithTaxPointer,
    GetShippingMethodsDataEligibleShippingMethods.codePointer,
    GetShippingMethodsDataEligibleShippingMethods.namePointer,
    GetShippingMethodsDataEligibleShippingMethods.descriptionPointer,
    GetShippingMethodsDataEligibleShippingMethods.metadataPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetShippingMethodsDataEligibleShippingMethods.idPointer,
    GetShippingMethodsDataEligibleShippingMethods.pricePointer,
    GetShippingMethodsDataEligibleShippingMethods.priceWithTaxPointer,
    GetShippingMethodsDataEligibleShippingMethods.codePointer,
    GetShippingMethodsDataEligibleShippingMethods.namePointer,
    GetShippingMethodsDataEligibleShippingMethods.descriptionPointer,
    GetShippingMethodsDataEligibleShippingMethods.metadataPointer,
  ];

  String get typeName {
    return 'GetShippingMethodsDataEligibleShippingMethods';
  }

  List<
    ZorphyDescriptorField<
      GetShippingMethodsDataEligibleShippingMethods,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetShippingMethodsDataEligibleShippingMethods,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetShippingMethodsDataEligibleShippingMethods,
        Object?
      >(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as double),
      ),
      ZorphyDescriptorField<
        GetShippingMethodsDataEligibleShippingMethods,
        Object?
      >(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) => entity.copyWith(priceWithTax: value as double),
      ),
      ZorphyDescriptorField<
        GetShippingMethodsDataEligibleShippingMethods,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        GetShippingMethodsDataEligibleShippingMethods,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetShippingMethodsDataEligibleShippingMethods,
        Object?
      >(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<
        GetShippingMethodsDataEligibleShippingMethods,
        Object?
      >(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetShippingMethodsDataEligibleShippingMethods entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetShippingMethodsDataEligibleShippingMethods> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetShippingMethodsDataEligibleShippingMethods.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetShippingMethodsDataEligibleShippingMethods, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetShippingMethodsDataEligibleShippingMethods,
    Object?
  >?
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
