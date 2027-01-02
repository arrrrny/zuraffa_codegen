// dart format width=80
part of 'get_countries_operation.dart';

// ignore_for_file: type=lint
final class GetCountriesData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetCountriesData.fromTrusted({
    required List<GetCountriesDataAvailableCountries> availableCountries,
  }) : availableCountries =
           List<GetCountriesDataAvailableCountries>.unmodifiable(
             availableCountries,
           );

  final List<GetCountriesDataAvailableCountries> availableCountries;

  static const GetCountriesDataLenses lenses = GetCountriesDataLenses();

  static const ZorphyValueDescriptor<GetCountriesData> descriptor =
      _GetCountriesDataDescriptor._();

  static const String availableCountriesPointer = '/availableCountries';

  GetCountriesDataCopyWith get copyWith => _GetCountriesDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCountriesData &&
        ZorphyCollections.equals(
          this.availableCountries,
          other.availableCountries,
        );
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(availableCountries)]);

  @override
  String toString() =>
      'GetCountriesData(availableCountries: ${availableCountries})';

  static ZorphyBoundaryResult<GetCountriesData> fromWire(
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
      return BoundaryErr<GetCountriesData>(
        targetType: 'GetCountriesData',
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
        if (!<String>{'availableCountries'}.contains(key)) {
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
    final Object? raw_availableCountries = rawMap['availableCountries'];
    List<GetCountriesDataAvailableCountries>? _availableCountries;
    final list_availableCountries = _boundaryList(
      raw_availableCountries,
      availableCountriesPointer,
      violations,
    );
    if (list_availableCountries != null) {
      final decoded_availableCountries = <GetCountriesDataAvailableCountries>[];
      for (var i = 0; i < list_availableCountries.length; i++) {
        final path_availableCountries = availableCountriesPointer + '[$i]';
        final element_availableCountries = _boundaryObject(
          list_availableCountries[i],
          path_availableCountries,
          violations,
        );
        if (element_availableCountries != null) {
          GetCountriesDataAvailableCountries.fromWire(
            element_availableCountries,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_availableCountries.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_availableCountries),
            ),
          );
        }
      }
      _availableCountries = decoded_availableCountries;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetCountriesData>(
        targetType: 'GetCountriesData',
        violations: violations,
      );
    }
    return BoundaryOk<GetCountriesData>(
      GetCountriesData.fromTrusted(availableCountries: _availableCountries!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCountriesData',
      );
    }
    final map = <String, Object?>{};
    map['availableCountries'] = this.availableCountries
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetCountriesData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCountriesData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCountriesData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCountriesData, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      availableCountriesPointer => ZorphyLens<GetCountriesData, Object?>(
        path: availableCountriesPointer,
        get: (root) => root.availableCountries,
        set: (root, value) => root.copyWith(
          availableCountries: value as List<GetCountriesDataAvailableCountries>,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCountriesDataCopyWith {
  GetCountriesData call({
    List<GetCountriesDataAvailableCountries>? availableCountries,
  });
}

final class _GetCountriesDataCopyWith implements GetCountriesDataCopyWith {
  const _GetCountriesDataCopyWith(this._value);

  final GetCountriesData _value;

  @override
  GetCountriesData call({Object? availableCountries}) {
    _value;
    return GetCountriesData.fromTrusted(
      availableCountries: availableCountries == null
          ? _value.availableCountries
          : availableCountries as List<GetCountriesDataAvailableCountries>,
    );
  }
}

class GetCountriesDataMockData {
  GetCountriesDataMockData._();

  static GetCountriesData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCountriesDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCountriesData.fromTrusted(
      availableCountries: [
        ?GetCountriesDataAvailableCountriesMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetCountriesData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCountriesData> list({int count = 10}) {
    return List<GetCountriesData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCountriesDataWireFixtures {
  GetCountriesDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCountriesDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('availableCountries'));
    maps.add(
      Map<String, Object?>.of(base)..['availableCountries'] = 'not-a-list',
    );
    return maps;
  }
}

final class GetCountriesDataAvailableCountries
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCountriesDataAvailableCountries.fromTrusted({
    required this.id,
    required this.code,
    required this.name,
  });

  final String id;

  final String code;

  final String name;

  static const GetCountriesDataAvailableCountriesLenses lenses =
      GetCountriesDataAvailableCountriesLenses();

  static const ZorphyValueDescriptor<GetCountriesDataAvailableCountries>
  descriptor = _GetCountriesDataAvailableCountriesDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  GetCountriesDataAvailableCountriesCopyWith get copyWith =>
      _GetCountriesDataAvailableCountriesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCountriesDataAvailableCountries &&
        this.id == other.id &&
        this.code == other.code &&
        this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([id, code, name]);

  @override
  String toString() =>
      'GetCountriesDataAvailableCountries(id: ${id}, code: ${code}, name: ${name})';

  static ZorphyBoundaryResult<GetCountriesDataAvailableCountries> fromWire(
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
      return BoundaryErr<GetCountriesDataAvailableCountries>(
        targetType: 'GetCountriesDataAvailableCountries',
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
        if (!<String>{'id', 'code', 'name'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetCountriesDataAvailableCountries>(
        targetType: 'GetCountriesDataAvailableCountries',
        violations: violations,
      );
    }
    return BoundaryOk<GetCountriesDataAvailableCountries>(
      GetCountriesDataAvailableCountries.fromTrusted(
        id: _id!,
        code: _code!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCountriesDataAvailableCountries',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<GetCountriesDataAvailableCountries> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCountriesDataAvailableCountries.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCountriesDataAvailableCountries].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCountriesDataAvailableCountries, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetCountriesDataAvailableCountries, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      codePointer => ZorphyLens<GetCountriesDataAvailableCountries, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      namePointer => ZorphyLens<GetCountriesDataAvailableCountries, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCountriesDataAvailableCountriesCopyWith {
  GetCountriesDataAvailableCountries call({
    String? id,
    String? code,
    String? name,
  });
}

final class _GetCountriesDataAvailableCountriesCopyWith
    implements GetCountriesDataAvailableCountriesCopyWith {
  const _GetCountriesDataAvailableCountriesCopyWith(this._value);

  final GetCountriesDataAvailableCountries _value;

  @override
  GetCountriesDataAvailableCountries call({
    Object? id,
    Object? code,
    Object? name,
  }) {
    _value;
    return GetCountriesDataAvailableCountries.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetCountriesDataAvailableCountriesMockData {
  GetCountriesDataAvailableCountriesMockData._();

  static GetCountriesDataAvailableCountries single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCountriesDataAvailableCountries.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetCountriesDataAvailableCountries? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCountriesDataAvailableCountries> list({int count = 10}) {
    return List<GetCountriesDataAvailableCountries>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCountriesDataAvailableCountriesWireFixtures {
  GetCountriesDataAvailableCountriesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCountriesDataAvailableCountriesMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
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

/// Typed lenses over [GetCountriesData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCountriesData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCountriesDataLenses {
  const GetCountriesDataLenses();

  ZorphyLens<GetCountriesData, List<GetCountriesDataAvailableCountries>>
  get availableCountries =>
      const ZorphyLens<
        GetCountriesData,
        List<GetCountriesDataAvailableCountries>
      >(
        path: GetCountriesData.availableCountriesPointer,
        get: _getAvailableCountries,
        set: _setAvailableCountries,
      );

  static List<GetCountriesDataAvailableCountries> _getAvailableCountries(
    GetCountriesData root,
  ) => root.availableCountries;

  static GetCountriesData _setAvailableCountries(
    GetCountriesData root,
    List<GetCountriesDataAvailableCountries> value,
  ) => root.copyWith(availableCountries: value);
}

/// Typed lenses over [GetCountriesDataAvailableCountries] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCountriesDataAvailableCountries.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCountriesDataAvailableCountriesLenses {
  const GetCountriesDataAvailableCountriesLenses();

  ZorphyLens<GetCountriesDataAvailableCountries, String> get id =>
      const ZorphyLens<GetCountriesDataAvailableCountries, String>(
        path: GetCountriesDataAvailableCountries.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCountriesDataAvailableCountries root) => root.id;

  static GetCountriesDataAvailableCountries _setId(
    GetCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCountriesDataAvailableCountries, String> get code =>
      const ZorphyLens<GetCountriesDataAvailableCountries, String>(
        path: GetCountriesDataAvailableCountries.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetCountriesDataAvailableCountries root) => root.code;

  static GetCountriesDataAvailableCountries _setCode(
    GetCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetCountriesDataAvailableCountries, String> get name =>
      const ZorphyLens<GetCountriesDataAvailableCountries, String>(
        path: GetCountriesDataAvailableCountries.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetCountriesDataAvailableCountries root) => root.name;

  static GetCountriesDataAvailableCountries _setName(
    GetCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetCountriesData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCountriesDataFields.all`.
abstract final class GetCountriesDataFields {
  static const ZorphyField<
    GetCountriesData,
    List<GetCountriesDataAvailableCountries>
  >
  availableCountries =
      ZorphyField<GetCountriesData, List<GetCountriesDataAvailableCountries>>(
        name: 'availableCountries',
        jsonKey: 'availableCountries',
        pointer: GetCountriesData.availableCountriesPointer,
        get: _getAvailableCountries,
        set: _setAvailableCountries,
      );

  static final List<ZorphyField<GetCountriesData, Object?>> all =
      List.unmodifiable([availableCountries.asObject]);

  static List<GetCountriesDataAvailableCountries> _getAvailableCountries(
    GetCountriesData root,
  ) => root.availableCountries;

  static GetCountriesData _setAvailableCountries(
    GetCountriesData root,
    List<GetCountriesDataAvailableCountries> value,
  ) => root.copyWith(availableCountries: value);
}

/// Typed field descriptors over [GetCountriesDataAvailableCountries] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCountriesDataAvailableCountriesFields.all`.
abstract final class GetCountriesDataAvailableCountriesFields {
  static const ZorphyField<GetCountriesDataAvailableCountries, String> id =
      ZorphyField<GetCountriesDataAvailableCountries, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetCountriesDataAvailableCountries.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetCountriesDataAvailableCountries, String> code =
      ZorphyField<GetCountriesDataAvailableCountries, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetCountriesDataAvailableCountries.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetCountriesDataAvailableCountries, String> name =
      ZorphyField<GetCountriesDataAvailableCountries, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetCountriesDataAvailableCountries.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<GetCountriesDataAvailableCountries, Object?>>
  all = List.unmodifiable([id.asObject, code.asObject, name.asObject]);

  static String _getId(GetCountriesDataAvailableCountries root) => root.id;

  static GetCountriesDataAvailableCountries _setId(
    GetCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(GetCountriesDataAvailableCountries root) => root.code;

  static GetCountriesDataAvailableCountries _setCode(
    GetCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetCountriesDataAvailableCountries root) => root.name;

  static GetCountriesDataAvailableCountries _setName(
    GetCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(name: value);
}

/// The reflection-free value descriptor for [GetCountriesData] (arrrrny/zorphy#1167).
final class _GetCountriesDataDescriptor
    implements ZorphyValueDescriptor<GetCountriesData> {
  const _GetCountriesDataDescriptor._();

  static final List<ZorphyDescriptorField<GetCountriesData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCountriesData, Object?>(
      'availableCountries',
      (entity) => entity.availableCountries,
      (entity, value) => entity.copyWith(
        availableCountries: value as List<GetCountriesDataAvailableCountries>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCountriesData.availableCountriesPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCountriesData.availableCountriesPointer,
  ];

  String get typeName {
    return 'GetCountriesData';
  }

  List<ZorphyDescriptorField<GetCountriesData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetCountriesData, Object?>(
        'availableCountries',
        (entity) => entity.availableCountries,
        (entity, value) => entity.copyWith(
          availableCountries: value as List<GetCountriesDataAvailableCountries>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCountriesData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCountriesData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCountriesData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCountriesData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCountriesData, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [GetCountriesDataAvailableCountries] (arrrrny/zorphy#1167).
final class _GetCountriesDataAvailableCountriesDescriptor
    implements ZorphyValueDescriptor<GetCountriesDataAvailableCountries> {
  const _GetCountriesDataAvailableCountriesDescriptor._();

  static final List<
    ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCountriesDataAvailableCountries.idPointer,
    GetCountriesDataAvailableCountries.codePointer,
    GetCountriesDataAvailableCountries.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCountriesDataAvailableCountries.idPointer,
    GetCountriesDataAvailableCountries.codePointer,
    GetCountriesDataAvailableCountries.namePointer,
  ];

  String get typeName {
    return 'GetCountriesDataAvailableCountries';
  }

  List<ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCountriesDataAvailableCountries entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCountriesDataAvailableCountries> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCountriesDataAvailableCountries.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCountriesDataAvailableCountries, Object?>?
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
