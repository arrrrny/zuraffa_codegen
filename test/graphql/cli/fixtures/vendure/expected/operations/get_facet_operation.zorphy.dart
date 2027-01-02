// dart format width=80
part of 'get_facet_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetFacetVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetVariables.fromTrusted({required this.id});

  final String id;

  static const GetFacetVariablesLenses lenses = GetFacetVariablesLenses();

  static const ZorphyValueDescriptor<GetFacetVariables> descriptor =
      _GetFacetVariablesDescriptor._();

  static const String idPointer = '/id';

  GetFacetVariablesCopyWith get copyWith => _GetFacetVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetVariables && this.id == other.id;
  }

  @override
  int get hashCode => Object.hashAll([id]);

  @override
  String toString() => 'GetFacetVariables(id: ${id})';

  static ZorphyBoundaryResult<GetFacetVariables> fromWire(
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
      return BoundaryErr<GetFacetVariables>(
        targetType: 'GetFacetVariables',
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
      return BoundaryErr<GetFacetVariables>(
        targetType: 'GetFacetVariables',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetVariables>(
      GetFacetVariables.fromTrusted(id: _id!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetVariables',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    return map;
  }

  static ZorphyBoundaryResult<GetFacetVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetVariables, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetVariables, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetVariablesCopyWith {
  GetFacetVariables call({String? id});
}

final class _GetFacetVariablesCopyWith implements GetFacetVariablesCopyWith {
  const _GetFacetVariablesCopyWith(this._value);

  final GetFacetVariables _value;

  @override
  GetFacetVariables call({Object? id}) {
    _value;
    return GetFacetVariables.fromTrusted(
      id: id == null ? _value.id : id as String,
    );
  }
}

class GetFacetVariablesMockData {
  GetFacetVariablesMockData._();

  static GetFacetVariables single({int seed = 0, int depth = 0}) {
    return GetFacetVariables.fromTrusted(id: 'id-${seed}');
  }

  static GetFacetVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetVariables> list({int count = 10}) {
    return List<GetFacetVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetVariablesWireFixtures {
  GetFacetVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    return maps;
  }
}

final class GetFacetData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetData.fromTrusted({this.facet});

  final GetFacetDataFacet? facet;

  static const GetFacetDataLenses lenses = GetFacetDataLenses();

  static const ZorphyValueDescriptor<GetFacetData> descriptor =
      _GetFacetDataDescriptor._();

  static const String facetPointer = '/facet';

  GetFacetDataCopyWith get copyWith => _GetFacetDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetData && this.facet == other.facet;
  }

  @override
  int get hashCode => Object.hashAll([facet]);

  @override
  String toString() => 'GetFacetData(facet: ${facet})';

  static ZorphyBoundaryResult<GetFacetData> fromWire(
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
      return BoundaryErr<GetFacetData>(
        targetType: 'GetFacetData',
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
        if (!<String>{'facet'}.contains(key)) {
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
    final Object? raw_facet = rawMap['facet'];
    GetFacetDataFacet? _facet;
    if (raw_facet != null) {
      final map_facet = _boundaryObject(raw_facet, facetPointer, violations);
      if (map_facet != null) {
        GetFacetDataFacet.fromWire(
          map_facet,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _facet = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, facetPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetData>(
        targetType: 'GetFacetData',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetData>(GetFacetData.fromTrusted(facet: _facet));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetData',
      );
    }
    final map = <String, Object?>{};
    final _facet = this.facet;
    if (_facet != null) {
      map['facet'] = _facet.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<GetFacetData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facet/')) {
        final nested = GetFacetDataFacet.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetFacetData, Object?>(
          path: facetPointer + nested.path,
          get: (root) {
            final facet = root.facet;
            return facet == null ? null : nested.get(facet);
          },
          set: (root, value) {
            final facet = root.facet;
            if (facet == null) return root;
            if (value == null) return root;
            return root.copyWith(facet: nested.set(facet, value));
          },
        );
      }
    }
    return switch (pointer) {
      facetPointer => ZorphyLens<GetFacetData, Object?>(
        path: facetPointer,
        get: (root) => root.facet,
        set: (root, value) => root.copyWith(facet: value as GetFacetDataFacet?),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataCopyWith {
  GetFacetData call({Object? facet = _sentinel});
}

final class _GetFacetDataCopyWith implements GetFacetDataCopyWith {
  const _GetFacetDataCopyWith(this._value);

  final GetFacetData _value;

  @override
  GetFacetData call({Object? facet = _sentinel}) {
    _value;
    return GetFacetData.fromTrusted(
      facet: _zorphyCopyWithIdentical(facet, _sentinel)
          ? _value.facet
          : facet as GetFacetDataFacet?,
    );
  }
}

class GetFacetDataMockData {
  GetFacetDataMockData._();

  static GetFacetData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetData.fromTrusted(
      facet: GetFacetDataFacetMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetFacetData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetData> list({int count = 10}) {
    return List<GetFacetData>.generate(count, (index) => single(seed: index));
  }
}

class GetFacetDataWireFixtures {
  GetFacetDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
    return maps;
  }
}

final class GetFacetDataFacet
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetDataFacet.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.code,
    required this.name,
    required List<GetFacetDataFacetValues> values,
    this.valueList,
    required List<GetFacetDataFacetTranslations> translations,
  }) : values = List<GetFacetDataFacetValues>.unmodifiable(values),
       translations = List<GetFacetDataFacetTranslations>.unmodifiable(
         translations,
       );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String name;

  final List<GetFacetDataFacetValues> values;

  final GetFacetDataFacetValueList? valueList;

  final List<GetFacetDataFacetTranslations> translations;

  static const GetFacetDataFacetLenses lenses = GetFacetDataFacetLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacet> descriptor =
      _GetFacetDataFacetDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  static const String valuesPointer = '/values';

  static const String valueListPointer = '/valueList';

  static const String translationsPointer = '/translations';

  GetFacetDataFacetCopyWith get copyWith => _GetFacetDataFacetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacet &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.code == other.code &&
        this.name == other.name &&
        ZorphyCollections.equals(this.values, other.values) &&
        this.valueList == other.valueList &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    code,
    name,
    ZorphyCollections.hash(values),
    valueList,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'GetFacetDataFacet(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, name: ${name}, values: ${values}, valueList: ${valueList}, translations: ${translations})';

  static ZorphyBoundaryResult<GetFacetDataFacet> fromWire(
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
      return BoundaryErr<GetFacetDataFacet>(
        targetType: 'GetFacetDataFacet',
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
          'createdAt',
          'updatedAt',
          'languageCode',
          'code',
          'name',
          'values',
          'valueList',
          'translations',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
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
    final Object? raw_values = rawMap['values'];
    List<GetFacetDataFacetValues>? _values;
    final list_values = _boundaryList(raw_values, valuesPointer, violations);
    if (list_values != null) {
      final decoded_values = <GetFacetDataFacetValues>[];
      for (var i = 0; i < list_values.length; i++) {
        final path_values = valuesPointer + '[$i]';
        final element_values = _boundaryObject(
          list_values[i],
          path_values,
          violations,
        );
        if (element_values != null) {
          GetFacetDataFacetValues.fromWire(
            element_values,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_values.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_values),
            ),
          );
        }
      }
      _values = decoded_values;
    }
    final Object? raw_valueList = rawMap['valueList'];
    GetFacetDataFacetValueList? _valueList;
    if (raw_valueList != null) {
      final map_valueList = _boundaryObject(
        raw_valueList,
        valueListPointer,
        violations,
      );
      if (map_valueList != null) {
        GetFacetDataFacetValueList.fromWire(
          map_valueList,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _valueList = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, valueListPointer),
          ),
        );
      }
    }
    final Object? raw_translations = rawMap['translations'];
    List<GetFacetDataFacetTranslations>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <GetFacetDataFacetTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetFacetDataFacetTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacet>(
        targetType: 'GetFacetDataFacet',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacet>(
      GetFacetDataFacet.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        code: _code!,
        name: _name!,
        values: _values!,
        valueList: _valueList,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacet',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['code'] = this.code;
    map['name'] = this.name;
    map['values'] = this.values
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _valueList = this.valueList;
    if (_valueList != null) {
      map['valueList'] = _valueList.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacet> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacet.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacet].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacet, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/valueList/')) {
        final nested = GetFacetDataFacetValueList.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetFacetDataFacet, Object?>(
          path: valueListPointer + nested.path,
          get: (root) {
            final valueList = root.valueList;
            return valueList == null ? null : nested.get(valueList);
          },
          set: (root, value) {
            final valueList = root.valueList;
            if (valueList == null) return root;
            if (value == null) return root;
            return root.copyWith(valueList: nested.set(valueList, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      languageCodePointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      codePointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      namePointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      valuesPointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: valuesPointer,
        get: (root) => root.values,
        set: (root, value) =>
            root.copyWith(values: value as List<GetFacetDataFacetValues>),
      ),
      valueListPointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: valueListPointer,
        get: (root) => root.valueList,
        set: (root, value) =>
            root.copyWith(valueList: value as GetFacetDataFacetValueList?),
      ),
      translationsPointer => ZorphyLens<GetFacetDataFacet, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<GetFacetDataFacetTranslations>,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetCopyWith {
  GetFacetDataFacet call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? name,
    List<GetFacetDataFacetValues>? values,
    Object? valueList = _sentinel,
    List<GetFacetDataFacetTranslations>? translations,
  });
}

final class _GetFacetDataFacetCopyWith implements GetFacetDataFacetCopyWith {
  const _GetFacetDataFacetCopyWith(this._value);

  final GetFacetDataFacet _value;

  @override
  GetFacetDataFacet call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? name,
    Object? values,
    Object? valueList = _sentinel,
    Object? translations,
  }) {
    _value;
    return GetFacetDataFacet.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
      values: values == null
          ? _value.values
          : values as List<GetFacetDataFacetValues>,
      valueList: _zorphyCopyWithIdentical(valueList, _sentinel)
          ? _value.valueList
          : valueList as GetFacetDataFacetValueList?,
      translations: translations == null
          ? _value.translations
          : translations as List<GetFacetDataFacetTranslations>,
    );
  }
}

class GetFacetDataFacetMockData {
  GetFacetDataFacetMockData._();

  static GetFacetDataFacet single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetDataFacetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetDataFacet.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      name: 'name-${seed}',
      values: [
        ?GetFacetDataFacetValuesMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      valueList: GetFacetDataFacetValueListMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      translations: [
        ?GetFacetDataFacetTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetFacetDataFacet? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacet> list({int count = 10}) {
    return List<GetFacetDataFacet>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetWireFixtures {
  GetFacetDataFacetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('values'));
    maps.add(Map<String, Object?>.of(base)..['values'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class GetFacetDataFacetValues
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetDataFacetValues.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.facet,
    required this.facetId,
    required this.name,
    required this.code,
    required List<GetFacetDataFacetValuesTranslations> translations,
  }) : translations = List<GetFacetDataFacetValuesTranslations>.unmodifiable(
         translations,
       );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final GetFacetDataFacetValuesFacet facet;

  final String facetId;

  final String name;

  final String code;

  final List<GetFacetDataFacetValuesTranslations> translations;

  static const GetFacetDataFacetValuesLenses lenses =
      GetFacetDataFacetValuesLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacetValues> descriptor =
      _GetFacetDataFacetValuesDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String facetPointer = '/facet';

  static const String facetIdPointer = '/facetId';

  static const String namePointer = '/name';

  static const String codePointer = '/code';

  static const String translationsPointer = '/translations';

  GetFacetDataFacetValuesCopyWith get copyWith =>
      _GetFacetDataFacetValuesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetValues &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.facet == other.facet &&
        this.facetId == other.facetId &&
        this.name == other.name &&
        this.code == other.code &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    facet,
    facetId,
    name,
    code,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'GetFacetDataFacetValues(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, facet: ${facet}, facetId: ${facetId}, name: ${name}, code: ${code}, translations: ${translations})';

  static ZorphyBoundaryResult<GetFacetDataFacetValues> fromWire(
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
      return BoundaryErr<GetFacetDataFacetValues>(
        targetType: 'GetFacetDataFacetValues',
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
          'createdAt',
          'updatedAt',
          'languageCode',
          'facet',
          'facetId',
          'name',
          'code',
          'translations',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_facet = rawMap['facet'];
    GetFacetDataFacetValuesFacet? _facet;
    final map_facet = _boundaryObject(raw_facet, facetPointer, violations);
    if (map_facet != null) {
      GetFacetDataFacetValuesFacet.fromWire(
        map_facet,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _facet = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, facetPointer)),
      );
    }
    final Object? raw_facetId = rawMap['facetId'];
    final String? _facetId = _boundaryAs<String>(
      raw_facetId,
      facetIdPointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_translations = rawMap['translations'];
    List<GetFacetDataFacetValuesTranslations>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <GetFacetDataFacetValuesTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetFacetDataFacetValuesTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacetValues>(
        targetType: 'GetFacetDataFacetValues',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetValues>(
      GetFacetDataFacetValues.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        facet: _facet!,
        facetId: _facetId!,
        name: _name!,
        code: _code!,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetValues',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['facet'] = this.facet.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['facetId'] = this.facetId;
    map['name'] = this.name;
    map['code'] = this.code;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetValues> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacetValues.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetValues].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetValues, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facet/')) {
        final nested = GetFacetDataFacetValuesFacet.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<
              GetFacetDataFacetValues,
              GetFacetDataFacetValuesFacet
            >(
              path: facetPointer,
              get: (root) => root.facet,
              set: (root, value) => root.copyWith(facet: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      languageCodePointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      facetPointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: facetPointer,
        get: (root) => root.facet,
        set: (root, value) =>
            root.copyWith(facet: value as GetFacetDataFacetValuesFacet),
      ),
      facetIdPointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: facetIdPointer,
        get: (root) => root.facetId,
        set: (root, value) => root.copyWith(facetId: value as String),
      ),
      namePointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      codePointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      translationsPointer => ZorphyLens<GetFacetDataFacetValues, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<GetFacetDataFacetValuesTranslations>,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetValuesCopyWith {
  GetFacetDataFacetValues call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    GetFacetDataFacetValuesFacet? facet,
    String? facetId,
    String? name,
    String? code,
    List<GetFacetDataFacetValuesTranslations>? translations,
  });
}

final class _GetFacetDataFacetValuesCopyWith
    implements GetFacetDataFacetValuesCopyWith {
  const _GetFacetDataFacetValuesCopyWith(this._value);

  final GetFacetDataFacetValues _value;

  @override
  GetFacetDataFacetValues call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? facet,
    Object? facetId,
    Object? name,
    Object? code,
    Object? translations,
  }) {
    _value;
    return GetFacetDataFacetValues.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      facet: facet == null
          ? _value.facet
          : facet as GetFacetDataFacetValuesFacet,
      facetId: facetId == null ? _value.facetId : facetId as String,
      name: name == null ? _value.name : name as String,
      code: code == null ? _value.code : code as String,
      translations: translations == null
          ? _value.translations
          : translations as List<GetFacetDataFacetValuesTranslations>,
    );
  }
}

class GetFacetDataFacetValuesMockData {
  GetFacetDataFacetValuesMockData._();

  static GetFacetDataFacetValues single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetDataFacetValuesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetDataFacetValues.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      facet: GetFacetDataFacetValuesFacetMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      facetId: 'facetid-${seed}',
      name: 'name-${seed}',
      code: 'code-${seed}',
      translations: [
        ?GetFacetDataFacetValuesTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetFacetDataFacetValues? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetValues> list({int count = 10}) {
    return List<GetFacetDataFacetValues>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetValuesWireFixtures {
  GetFacetDataFacetValuesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetValuesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('facet'));
    maps.add(Map<String, Object?>.of(base)..remove('facetId'));
    maps.add(Map<String, Object?>.of(base)..['facetId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class GetFacetDataFacetValuesFacet
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetDataFacetValuesFacet.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.code,
    required this.name,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String name;

  static const GetFacetDataFacetValuesFacetLenses lenses =
      GetFacetDataFacetValuesFacetLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacetValuesFacet> descriptor =
      _GetFacetDataFacetValuesFacetDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  GetFacetDataFacetValuesFacetCopyWith get copyWith =>
      _GetFacetDataFacetValuesFacetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetValuesFacet &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.code == other.code &&
        this.name == other.name;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, createdAt, updatedAt, languageCode, code, name]);

  @override
  String toString() =>
      'GetFacetDataFacetValuesFacet(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, name: ${name})';

  static ZorphyBoundaryResult<GetFacetDataFacetValuesFacet> fromWire(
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
      return BoundaryErr<GetFacetDataFacetValuesFacet>(
        targetType: 'GetFacetDataFacetValuesFacet',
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
          'createdAt',
          'updatedAt',
          'languageCode',
          'code',
          'name',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacetValuesFacet>(
        targetType: 'GetFacetDataFacetValuesFacet',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetValuesFacet>(
      GetFacetDataFacetValuesFacet.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        code: _code!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetValuesFacet',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['code'] = this.code;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetValuesFacet> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacetValuesFacet.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetValuesFacet].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetValuesFacet, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetDataFacetValuesFacet, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<GetFacetDataFacetValuesFacet, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetFacetDataFacetValuesFacet, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      languageCodePointer => ZorphyLens<GetFacetDataFacetValuesFacet, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      codePointer => ZorphyLens<GetFacetDataFacetValuesFacet, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      namePointer => ZorphyLens<GetFacetDataFacetValuesFacet, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetValuesFacetCopyWith {
  GetFacetDataFacetValuesFacet call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? name,
  });
}

final class _GetFacetDataFacetValuesFacetCopyWith
    implements GetFacetDataFacetValuesFacetCopyWith {
  const _GetFacetDataFacetValuesFacetCopyWith(this._value);

  final GetFacetDataFacetValuesFacet _value;

  @override
  GetFacetDataFacetValuesFacet call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? name,
  }) {
    _value;
    return GetFacetDataFacetValuesFacet.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetFacetDataFacetValuesFacetMockData {
  GetFacetDataFacetValuesFacetMockData._();

  static GetFacetDataFacetValuesFacet single({int seed = 0, int depth = 0}) {
    return GetFacetDataFacetValuesFacet.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetFacetDataFacetValuesFacet? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetValuesFacet> list({int count = 10}) {
    return List<GetFacetDataFacetValuesFacet>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetValuesFacetWireFixtures {
  GetFacetDataFacetValuesFacetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetValuesFacetMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    return maps;
  }
}

final class GetFacetDataFacetValuesTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetDataFacetValuesTranslations.fromTrusted({
    required this.id,
    required this.languageCode,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetFacetDataFacetValuesTranslationsLenses lenses =
      GetFacetDataFacetValuesTranslationsLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacetValuesTranslations>
  descriptor = _GetFacetDataFacetValuesTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetFacetDataFacetValuesTranslationsCopyWith get copyWith =>
      _GetFacetDataFacetValuesTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetValuesTranslations &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, languageCode, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetFacetDataFacetValuesTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetFacetDataFacetValuesTranslations> fromWire(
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
      return BoundaryErr<GetFacetDataFacetValuesTranslations>(
        targetType: 'GetFacetDataFacetValuesTranslations',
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
          'languageCode',
          'name',
          'createdAt',
          'updatedAt',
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
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacetValuesTranslations>(
        targetType: 'GetFacetDataFacetValuesTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetValuesTranslations>(
      GetFacetDataFacetValuesTranslations.fromTrusted(
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetValuesTranslations',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetValuesTranslations> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacetValuesTranslations.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetValuesTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetValuesTranslations, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetDataFacetValuesTranslations, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer =>
        ZorphyLens<GetFacetDataFacetValuesTranslations, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer => ZorphyLens<GetFacetDataFacetValuesTranslations, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetFacetDataFacetValuesTranslations, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetDataFacetValuesTranslations, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetValuesTranslationsCopyWith {
  GetFacetDataFacetValuesTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetFacetDataFacetValuesTranslationsCopyWith
    implements GetFacetDataFacetValuesTranslationsCopyWith {
  const _GetFacetDataFacetValuesTranslationsCopyWith(this._value);

  final GetFacetDataFacetValuesTranslations _value;

  @override
  GetFacetDataFacetValuesTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetFacetDataFacetValuesTranslations.fromTrusted(
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetFacetDataFacetValuesTranslationsMockData {
  GetFacetDataFacetValuesTranslationsMockData._();

  static GetFacetDataFacetValuesTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetDataFacetValuesTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetFacetDataFacetValuesTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetValuesTranslations> list({int count = 10}) {
    return List<GetFacetDataFacetValuesTranslations>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetValuesTranslationsWireFixtures {
  GetFacetDataFacetValuesTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetValuesTranslationsMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class GetFacetDataFacetValueList
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetDataFacetValueList.fromTrusted({
    required List<GetFacetDataFacetValueListItems> items,
    required this.totalItems,
  }) : items = List<GetFacetDataFacetValueListItems>.unmodifiable(items);

  final List<GetFacetDataFacetValueListItems> items;

  final int totalItems;

  static const GetFacetDataFacetValueListLenses lenses =
      GetFacetDataFacetValueListLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacetValueList> descriptor =
      _GetFacetDataFacetValueListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  GetFacetDataFacetValueListCopyWith get copyWith =>
      _GetFacetDataFacetValueListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetValueList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'GetFacetDataFacetValueList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<GetFacetDataFacetValueList> fromWire(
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
      return BoundaryErr<GetFacetDataFacetValueList>(
        targetType: 'GetFacetDataFacetValueList',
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
    List<GetFacetDataFacetValueListItems>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <GetFacetDataFacetValueListItems>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          GetFacetDataFacetValueListItems.fromWire(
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
      return BoundaryErr<GetFacetDataFacetValueList>(
        targetType: 'GetFacetDataFacetValueList',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetValueList>(
      GetFacetDataFacetValueList.fromTrusted(
        items: _items!,
        totalItems: _totalItems!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetValueList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetValueList> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacetValueList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetValueList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetValueList, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<GetFacetDataFacetValueList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(
          items: value as List<GetFacetDataFacetValueListItems>,
        ),
      ),
      totalItemsPointer => ZorphyLens<GetFacetDataFacetValueList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetValueListCopyWith {
  GetFacetDataFacetValueList call({
    List<GetFacetDataFacetValueListItems>? items,
    int? totalItems,
  });
}

final class _GetFacetDataFacetValueListCopyWith
    implements GetFacetDataFacetValueListCopyWith {
  const _GetFacetDataFacetValueListCopyWith(this._value);

  final GetFacetDataFacetValueList _value;

  @override
  GetFacetDataFacetValueList call({Object? items, Object? totalItems}) {
    _value;
    return GetFacetDataFacetValueList.fromTrusted(
      items: items == null
          ? _value.items
          : items as List<GetFacetDataFacetValueListItems>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class GetFacetDataFacetValueListMockData {
  GetFacetDataFacetValueListMockData._();

  static GetFacetDataFacetValueList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetDataFacetValueListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetDataFacetValueList.fromTrusted(
      items: [
        ?GetFacetDataFacetValueListItemsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      totalItems: seed % 97 + 372,
    );
  }

  static GetFacetDataFacetValueList? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetValueList> list({int count = 10}) {
    return List<GetFacetDataFacetValueList>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetValueListWireFixtures {
  GetFacetDataFacetValueListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetValueListMockData.single(seed: seed).toWire();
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

final class GetFacetDataFacetValueListItems
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetDataFacetValueListItems.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.facet,
    required this.facetId,
    required this.name,
    required this.code,
    required List<GetFacetDataFacetValueListItemsTranslations> translations,
  }) : translations =
           List<GetFacetDataFacetValueListItemsTranslations>.unmodifiable(
             translations,
           );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final GetFacetDataFacetValueListItemsFacet facet;

  final String facetId;

  final String name;

  final String code;

  final List<GetFacetDataFacetValueListItemsTranslations> translations;

  static const GetFacetDataFacetValueListItemsLenses lenses =
      GetFacetDataFacetValueListItemsLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacetValueListItems>
  descriptor = _GetFacetDataFacetValueListItemsDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String facetPointer = '/facet';

  static const String facetIdPointer = '/facetId';

  static const String namePointer = '/name';

  static const String codePointer = '/code';

  static const String translationsPointer = '/translations';

  GetFacetDataFacetValueListItemsCopyWith get copyWith =>
      _GetFacetDataFacetValueListItemsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetValueListItems &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.facet == other.facet &&
        this.facetId == other.facetId &&
        this.name == other.name &&
        this.code == other.code &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    facet,
    facetId,
    name,
    code,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'GetFacetDataFacetValueListItems(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, facet: ${facet}, facetId: ${facetId}, name: ${name}, code: ${code}, translations: ${translations})';

  static ZorphyBoundaryResult<GetFacetDataFacetValueListItems> fromWire(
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
      return BoundaryErr<GetFacetDataFacetValueListItems>(
        targetType: 'GetFacetDataFacetValueListItems',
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
          'createdAt',
          'updatedAt',
          'languageCode',
          'facet',
          'facetId',
          'name',
          'code',
          'translations',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_facet = rawMap['facet'];
    GetFacetDataFacetValueListItemsFacet? _facet;
    final map_facet = _boundaryObject(raw_facet, facetPointer, violations);
    if (map_facet != null) {
      GetFacetDataFacetValueListItemsFacet.fromWire(
        map_facet,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _facet = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, facetPointer)),
      );
    }
    final Object? raw_facetId = rawMap['facetId'];
    final String? _facetId = _boundaryAs<String>(
      raw_facetId,
      facetIdPointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_translations = rawMap['translations'];
    List<GetFacetDataFacetValueListItemsTranslations>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <GetFacetDataFacetValueListItemsTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetFacetDataFacetValueListItemsTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacetValueListItems>(
        targetType: 'GetFacetDataFacetValueListItems',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetValueListItems>(
      GetFacetDataFacetValueListItems.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        facet: _facet!,
        facetId: _facetId!,
        name: _name!,
        code: _code!,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetValueListItems',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['facet'] = this.facet.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['facetId'] = this.facetId;
    map['name'] = this.name;
    map['code'] = this.code;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetValueListItems> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacetValueListItems.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetValueListItems].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetValueListItems, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facet/')) {
        final nested = GetFacetDataFacetValueListItemsFacet.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<
              GetFacetDataFacetValueListItems,
              GetFacetDataFacetValueListItemsFacet
            >(
              path: facetPointer,
              get: (root) => root.facet,
              set: (root, value) => root.copyWith(facet: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      languageCodePointer =>
        ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      facetPointer => ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
        path: facetPointer,
        get: (root) => root.facet,
        set: (root, value) =>
            root.copyWith(facet: value as GetFacetDataFacetValueListItemsFacet),
      ),
      facetIdPointer => ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
        path: facetIdPointer,
        get: (root) => root.facetId,
        set: (root, value) => root.copyWith(facetId: value as String),
      ),
      namePointer => ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      codePointer => ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      translationsPointer =>
        ZorphyLens<GetFacetDataFacetValueListItems, Object?>(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value as List<GetFacetDataFacetValueListItemsTranslations>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetValueListItemsCopyWith {
  GetFacetDataFacetValueListItems call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    GetFacetDataFacetValueListItemsFacet? facet,
    String? facetId,
    String? name,
    String? code,
    List<GetFacetDataFacetValueListItemsTranslations>? translations,
  });
}

final class _GetFacetDataFacetValueListItemsCopyWith
    implements GetFacetDataFacetValueListItemsCopyWith {
  const _GetFacetDataFacetValueListItemsCopyWith(this._value);

  final GetFacetDataFacetValueListItems _value;

  @override
  GetFacetDataFacetValueListItems call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? facet,
    Object? facetId,
    Object? name,
    Object? code,
    Object? translations,
  }) {
    _value;
    return GetFacetDataFacetValueListItems.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      facet: facet == null
          ? _value.facet
          : facet as GetFacetDataFacetValueListItemsFacet,
      facetId: facetId == null ? _value.facetId : facetId as String,
      name: name == null ? _value.name : name as String,
      code: code == null ? _value.code : code as String,
      translations: translations == null
          ? _value.translations
          : translations as List<GetFacetDataFacetValueListItemsTranslations>,
    );
  }
}

class GetFacetDataFacetValueListItemsMockData {
  GetFacetDataFacetValueListItemsMockData._();

  static GetFacetDataFacetValueListItems single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetDataFacetValueListItemsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetDataFacetValueListItems.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      facet: GetFacetDataFacetValueListItemsFacetMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      facetId: 'facetid-${seed}',
      name: 'name-${seed}',
      code: 'code-${seed}',
      translations: [
        ?GetFacetDataFacetValueListItemsTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetFacetDataFacetValueListItems? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetValueListItems> list({int count = 10}) {
    return List<GetFacetDataFacetValueListItems>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetValueListItemsWireFixtures {
  GetFacetDataFacetValueListItemsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetValueListItemsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('facet'));
    maps.add(Map<String, Object?>.of(base)..remove('facetId'));
    maps.add(Map<String, Object?>.of(base)..['facetId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class GetFacetDataFacetValueListItemsFacet
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetDataFacetValueListItemsFacet.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.code,
    required this.name,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String name;

  static const GetFacetDataFacetValueListItemsFacetLenses lenses =
      GetFacetDataFacetValueListItemsFacetLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacetValueListItemsFacet>
  descriptor = _GetFacetDataFacetValueListItemsFacetDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  GetFacetDataFacetValueListItemsFacetCopyWith get copyWith =>
      _GetFacetDataFacetValueListItemsFacetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetValueListItemsFacet &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.code == other.code &&
        this.name == other.name;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, createdAt, updatedAt, languageCode, code, name]);

  @override
  String toString() =>
      'GetFacetDataFacetValueListItemsFacet(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, name: ${name})';

  static ZorphyBoundaryResult<GetFacetDataFacetValueListItemsFacet> fromWire(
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
      return BoundaryErr<GetFacetDataFacetValueListItemsFacet>(
        targetType: 'GetFacetDataFacetValueListItemsFacet',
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
          'createdAt',
          'updatedAt',
          'languageCode',
          'code',
          'name',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacetValueListItemsFacet>(
        targetType: 'GetFacetDataFacetValueListItemsFacet',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetValueListItemsFacet>(
      GetFacetDataFacetValueListItemsFacet.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        code: _code!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetValueListItemsFacet',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['code'] = this.code;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetValueListItemsFacet> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacetValueListItemsFacet.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetValueListItemsFacet].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetValueListItemsFacet, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetDataFacetValueListItemsFacet, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsFacet, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsFacet, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsFacet, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      codePointer => ZorphyLens<GetFacetDataFacetValueListItemsFacet, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      namePointer => ZorphyLens<GetFacetDataFacetValueListItemsFacet, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetValueListItemsFacetCopyWith {
  GetFacetDataFacetValueListItemsFacet call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? name,
  });
}

final class _GetFacetDataFacetValueListItemsFacetCopyWith
    implements GetFacetDataFacetValueListItemsFacetCopyWith {
  const _GetFacetDataFacetValueListItemsFacetCopyWith(this._value);

  final GetFacetDataFacetValueListItemsFacet _value;

  @override
  GetFacetDataFacetValueListItemsFacet call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? name,
  }) {
    _value;
    return GetFacetDataFacetValueListItemsFacet.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetFacetDataFacetValueListItemsFacetMockData {
  GetFacetDataFacetValueListItemsFacetMockData._();

  static GetFacetDataFacetValueListItemsFacet single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetDataFacetValueListItemsFacet.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetFacetDataFacetValueListItemsFacet? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetValueListItemsFacet> list({int count = 10}) {
    return List<GetFacetDataFacetValueListItemsFacet>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetValueListItemsFacetWireFixtures {
  GetFacetDataFacetValueListItemsFacetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetValueListItemsFacetMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    return maps;
  }
}

final class GetFacetDataFacetValueListItemsTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetDataFacetValueListItemsTranslations.fromTrusted({
    required this.id,
    required this.languageCode,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetFacetDataFacetValueListItemsTranslationsLenses lenses =
      GetFacetDataFacetValueListItemsTranslationsLenses();

  static const ZorphyValueDescriptor<
    GetFacetDataFacetValueListItemsTranslations
  >
  descriptor = _GetFacetDataFacetValueListItemsTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetFacetDataFacetValueListItemsTranslationsCopyWith get copyWith =>
      _GetFacetDataFacetValueListItemsTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetValueListItemsTranslations &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, languageCode, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetFacetDataFacetValueListItemsTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetFacetDataFacetValueListItemsTranslations>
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
      return BoundaryErr<GetFacetDataFacetValueListItemsTranslations>(
        targetType: 'GetFacetDataFacetValueListItemsTranslations',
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
          'languageCode',
          'name',
          'createdAt',
          'updatedAt',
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
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacetValueListItemsTranslations>(
        targetType: 'GetFacetDataFacetValueListItemsTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetValueListItemsTranslations>(
      GetFacetDataFacetValueListItemsTranslations.fromTrusted(
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetValueListItemsTranslations',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetValueListItemsTranslations>
  fromJson(Map<String, dynamic> json) {
    return GetFacetDataFacetValueListItemsTranslations.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetValueListItemsTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetValueListItemsTranslations, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsTranslations, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsTranslations, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsTranslations, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsTranslations, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetDataFacetValueListItemsTranslations, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetValueListItemsTranslationsCopyWith {
  GetFacetDataFacetValueListItemsTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetFacetDataFacetValueListItemsTranslationsCopyWith
    implements GetFacetDataFacetValueListItemsTranslationsCopyWith {
  const _GetFacetDataFacetValueListItemsTranslationsCopyWith(this._value);

  final GetFacetDataFacetValueListItemsTranslations _value;

  @override
  GetFacetDataFacetValueListItemsTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetFacetDataFacetValueListItemsTranslations.fromTrusted(
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetFacetDataFacetValueListItemsTranslationsMockData {
  GetFacetDataFacetValueListItemsTranslationsMockData._();

  static GetFacetDataFacetValueListItemsTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetDataFacetValueListItemsTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetFacetDataFacetValueListItemsTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetValueListItemsTranslations> list({
    int count = 10,
  }) {
    return List<GetFacetDataFacetValueListItemsTranslations>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetValueListItemsTranslationsWireFixtures {
  GetFacetDataFacetValueListItemsTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetValueListItemsTranslationsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class GetFacetDataFacetTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetDataFacetTranslations.fromTrusted({
    required this.id,
    required this.languageCode,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetFacetDataFacetTranslationsLenses lenses =
      GetFacetDataFacetTranslationsLenses();

  static const ZorphyValueDescriptor<GetFacetDataFacetTranslations> descriptor =
      _GetFacetDataFacetTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetFacetDataFacetTranslationsCopyWith get copyWith =>
      _GetFacetDataFacetTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetDataFacetTranslations &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, languageCode, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetFacetDataFacetTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetFacetDataFacetTranslations> fromWire(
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
      return BoundaryErr<GetFacetDataFacetTranslations>(
        targetType: 'GetFacetDataFacetTranslations',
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
          'languageCode',
          'name',
          'createdAt',
          'updatedAt',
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
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetDataFacetTranslations>(
        targetType: 'GetFacetDataFacetTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetDataFacetTranslations>(
      GetFacetDataFacetTranslations.fromTrusted(
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetDataFacetTranslations',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<GetFacetDataFacetTranslations> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetDataFacetTranslations.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetDataFacetTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetDataFacetTranslations, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetDataFacetTranslations, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<GetFacetDataFacetTranslations, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<GetFacetDataFacetTranslations, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      createdAtPointer => ZorphyLens<GetFacetDataFacetTranslations, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetFacetDataFacetTranslations, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetDataFacetTranslationsCopyWith {
  GetFacetDataFacetTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetFacetDataFacetTranslationsCopyWith
    implements GetFacetDataFacetTranslationsCopyWith {
  const _GetFacetDataFacetTranslationsCopyWith(this._value);

  final GetFacetDataFacetTranslations _value;

  @override
  GetFacetDataFacetTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetFacetDataFacetTranslations.fromTrusted(
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetFacetDataFacetTranslationsMockData {
  GetFacetDataFacetTranslationsMockData._();

  static GetFacetDataFacetTranslations single({int seed = 0, int depth = 0}) {
    return GetFacetDataFacetTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetFacetDataFacetTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetDataFacetTranslations> list({int count = 10}) {
    return List<GetFacetDataFacetTranslations>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetDataFacetTranslationsWireFixtures {
  GetFacetDataFacetTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetDataFacetTranslationsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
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

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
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

/// Typed lenses over [GetFacetVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetVariablesLenses {
  const GetFacetVariablesLenses();

  ZorphyLens<GetFacetVariables, String> get id =>
      const ZorphyLens<GetFacetVariables, String>(
        path: GetFacetVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetVariables root) => root.id;

  static GetFacetVariables _setId(GetFacetVariables root, String value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [GetFacetData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataLenses {
  const GetFacetDataLenses();

  ZorphyLens<GetFacetData, GetFacetDataFacet?> get facet =>
      const ZorphyLens<GetFacetData, GetFacetDataFacet?>(
        path: GetFacetData.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static GetFacetDataFacet? _getFacet(GetFacetData root) => root.facet;

  static GetFacetData _setFacet(GetFacetData root, GetFacetDataFacet? value) =>
      root.copyWith(facet: value);
}

/// Typed lenses over [GetFacetDataFacet] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacet.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetLenses {
  const GetFacetDataFacetLenses();

  ZorphyLens<GetFacetDataFacet, String> get id =>
      const ZorphyLens<GetFacetDataFacet, String>(
        path: GetFacetDataFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacet root) => root.id;

  static GetFacetDataFacet _setId(GetFacetDataFacet root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacet, DateTime> get createdAt =>
      const ZorphyLens<GetFacetDataFacet, DateTime>(
        path: GetFacetDataFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetDataFacet root) => root.createdAt;

  static GetFacetDataFacet _setCreatedAt(
    GetFacetDataFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacet, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetDataFacet, DateTime>(
        path: GetFacetDataFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetDataFacet root) => root.updatedAt;

  static GetFacetDataFacet _setUpdatedAt(
    GetFacetDataFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetDataFacet, LanguageCode> get languageCode =>
      const ZorphyLens<GetFacetDataFacet, LanguageCode>(
        path: GetFacetDataFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(GetFacetDataFacet root) =>
      root.languageCode;

  static GetFacetDataFacet _setLanguageCode(
    GetFacetDataFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetDataFacet, String> get code =>
      const ZorphyLens<GetFacetDataFacet, String>(
        path: GetFacetDataFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetDataFacet root) => root.code;

  static GetFacetDataFacet _setCode(GetFacetDataFacet root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<GetFacetDataFacet, String> get name =>
      const ZorphyLens<GetFacetDataFacet, String>(
        path: GetFacetDataFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacet root) => root.name;

  static GetFacetDataFacet _setName(GetFacetDataFacet root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<GetFacetDataFacet, List<GetFacetDataFacetValues>> get values =>
      const ZorphyLens<GetFacetDataFacet, List<GetFacetDataFacetValues>>(
        path: GetFacetDataFacet.valuesPointer,
        get: _getValues,
        set: _setValues,
      );

  static List<GetFacetDataFacetValues> _getValues(GetFacetDataFacet root) =>
      root.values;

  static GetFacetDataFacet _setValues(
    GetFacetDataFacet root,
    List<GetFacetDataFacetValues> value,
  ) => root.copyWith(values: value);

  ZorphyLens<GetFacetDataFacet, GetFacetDataFacetValueList?> get valueList =>
      const ZorphyLens<GetFacetDataFacet, GetFacetDataFacetValueList?>(
        path: GetFacetDataFacet.valueListPointer,
        get: _getValueList,
        set: _setValueList,
      );

  static GetFacetDataFacetValueList? _getValueList(GetFacetDataFacet root) =>
      root.valueList;

  static GetFacetDataFacet _setValueList(
    GetFacetDataFacet root,
    GetFacetDataFacetValueList? value,
  ) => root.copyWith(valueList: value);

  ZorphyLens<GetFacetDataFacet, List<GetFacetDataFacetTranslations>>
  get translations =>
      const ZorphyLens<GetFacetDataFacet, List<GetFacetDataFacetTranslations>>(
        path: GetFacetDataFacet.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetFacetDataFacetTranslations> _getTranslations(
    GetFacetDataFacet root,
  ) => root.translations;

  static GetFacetDataFacet _setTranslations(
    GetFacetDataFacet root,
    List<GetFacetDataFacetTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetFacetDataFacetValues] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetValues.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetValuesLenses {
  const GetFacetDataFacetValuesLenses();

  ZorphyLens<GetFacetDataFacetValues, String> get id =>
      const ZorphyLens<GetFacetDataFacetValues, String>(
        path: GetFacetDataFacetValues.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacetValues root) => root.id;

  static GetFacetDataFacetValues _setId(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacetValues, DateTime> get createdAt =>
      const ZorphyLens<GetFacetDataFacetValues, DateTime>(
        path: GetFacetDataFacetValues.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetDataFacetValues root) => root.createdAt;

  static GetFacetDataFacetValues _setCreatedAt(
    GetFacetDataFacetValues root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacetValues, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetDataFacetValues, DateTime>(
        path: GetFacetDataFacetValues.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetDataFacetValues root) => root.updatedAt;

  static GetFacetDataFacetValues _setUpdatedAt(
    GetFacetDataFacetValues root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetDataFacetValues, LanguageCode> get languageCode =>
      const ZorphyLens<GetFacetDataFacetValues, LanguageCode>(
        path: GetFacetDataFacetValues.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(GetFacetDataFacetValues root) =>
      root.languageCode;

  static GetFacetDataFacetValues _setLanguageCode(
    GetFacetDataFacetValues root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetDataFacetValues, GetFacetDataFacetValuesFacet> get facet =>
      const ZorphyLens<GetFacetDataFacetValues, GetFacetDataFacetValuesFacet>(
        path: GetFacetDataFacetValues.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static GetFacetDataFacetValuesFacet _getFacet(GetFacetDataFacetValues root) =>
      root.facet;

  static GetFacetDataFacetValues _setFacet(
    GetFacetDataFacetValues root,
    GetFacetDataFacetValuesFacet value,
  ) => root.copyWith(facet: value);

  ZorphyLens<GetFacetDataFacetValues, String> get facetId =>
      const ZorphyLens<GetFacetDataFacetValues, String>(
        path: GetFacetDataFacetValues.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static String _getFacetId(GetFacetDataFacetValues root) => root.facetId;

  static GetFacetDataFacetValues _setFacetId(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(facetId: value);

  ZorphyLens<GetFacetDataFacetValues, String> get name =>
      const ZorphyLens<GetFacetDataFacetValues, String>(
        path: GetFacetDataFacetValues.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacetValues root) => root.name;

  static GetFacetDataFacetValues _setName(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetDataFacetValues, String> get code =>
      const ZorphyLens<GetFacetDataFacetValues, String>(
        path: GetFacetDataFacetValues.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetDataFacetValues root) => root.code;

  static GetFacetDataFacetValues _setCode(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetFacetDataFacetValues, List<GetFacetDataFacetValuesTranslations>>
  get translations =>
      const ZorphyLens<
        GetFacetDataFacetValues,
        List<GetFacetDataFacetValuesTranslations>
      >(
        path: GetFacetDataFacetValues.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetFacetDataFacetValuesTranslations> _getTranslations(
    GetFacetDataFacetValues root,
  ) => root.translations;

  static GetFacetDataFacetValues _setTranslations(
    GetFacetDataFacetValues root,
    List<GetFacetDataFacetValuesTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetFacetDataFacetValuesFacet] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetValuesFacet.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetValuesFacetLenses {
  const GetFacetDataFacetValuesFacetLenses();

  ZorphyLens<GetFacetDataFacetValuesFacet, String> get id =>
      const ZorphyLens<GetFacetDataFacetValuesFacet, String>(
        path: GetFacetDataFacetValuesFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacetValuesFacet root) => root.id;

  static GetFacetDataFacetValuesFacet _setId(
    GetFacetDataFacetValuesFacet root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacetValuesFacet, DateTime> get createdAt =>
      const ZorphyLens<GetFacetDataFacetValuesFacet, DateTime>(
        path: GetFacetDataFacetValuesFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetDataFacetValuesFacet root) =>
      root.createdAt;

  static GetFacetDataFacetValuesFacet _setCreatedAt(
    GetFacetDataFacetValuesFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacetValuesFacet, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetDataFacetValuesFacet, DateTime>(
        path: GetFacetDataFacetValuesFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetDataFacetValuesFacet root) =>
      root.updatedAt;

  static GetFacetDataFacetValuesFacet _setUpdatedAt(
    GetFacetDataFacetValuesFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetDataFacetValuesFacet, LanguageCode> get languageCode =>
      const ZorphyLens<GetFacetDataFacetValuesFacet, LanguageCode>(
        path: GetFacetDataFacetValuesFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(GetFacetDataFacetValuesFacet root) =>
      root.languageCode;

  static GetFacetDataFacetValuesFacet _setLanguageCode(
    GetFacetDataFacetValuesFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetDataFacetValuesFacet, String> get code =>
      const ZorphyLens<GetFacetDataFacetValuesFacet, String>(
        path: GetFacetDataFacetValuesFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetDataFacetValuesFacet root) => root.code;

  static GetFacetDataFacetValuesFacet _setCode(
    GetFacetDataFacetValuesFacet root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetFacetDataFacetValuesFacet, String> get name =>
      const ZorphyLens<GetFacetDataFacetValuesFacet, String>(
        path: GetFacetDataFacetValuesFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacetValuesFacet root) => root.name;

  static GetFacetDataFacetValuesFacet _setName(
    GetFacetDataFacetValuesFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [GetFacetDataFacetValuesTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetValuesTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetValuesTranslationsLenses {
  const GetFacetDataFacetValuesTranslationsLenses();

  ZorphyLens<GetFacetDataFacetValuesTranslations, String> get id =>
      const ZorphyLens<GetFacetDataFacetValuesTranslations, String>(
        path: GetFacetDataFacetValuesTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacetValuesTranslations root) => root.id;

  static GetFacetDataFacetValuesTranslations _setId(
    GetFacetDataFacetValuesTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacetValuesTranslations, LanguageCode>
  get languageCode =>
      const ZorphyLens<GetFacetDataFacetValuesTranslations, LanguageCode>(
        path: GetFacetDataFacetValuesTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetDataFacetValuesTranslations root,
  ) => root.languageCode;

  static GetFacetDataFacetValuesTranslations _setLanguageCode(
    GetFacetDataFacetValuesTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetDataFacetValuesTranslations, String> get name =>
      const ZorphyLens<GetFacetDataFacetValuesTranslations, String>(
        path: GetFacetDataFacetValuesTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacetValuesTranslations root) => root.name;

  static GetFacetDataFacetValuesTranslations _setName(
    GetFacetDataFacetValuesTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetDataFacetValuesTranslations, DateTime> get createdAt =>
      const ZorphyLens<GetFacetDataFacetValuesTranslations, DateTime>(
        path: GetFacetDataFacetValuesTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetDataFacetValuesTranslations root) =>
      root.createdAt;

  static GetFacetDataFacetValuesTranslations _setCreatedAt(
    GetFacetDataFacetValuesTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacetValuesTranslations, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetDataFacetValuesTranslations, DateTime>(
        path: GetFacetDataFacetValuesTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetDataFacetValuesTranslations root) =>
      root.updatedAt;

  static GetFacetDataFacetValuesTranslations _setUpdatedAt(
    GetFacetDataFacetValuesTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetFacetDataFacetValueList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetValueList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetValueListLenses {
  const GetFacetDataFacetValueListLenses();

  ZorphyLens<GetFacetDataFacetValueList, List<GetFacetDataFacetValueListItems>>
  get items =>
      const ZorphyLens<
        GetFacetDataFacetValueList,
        List<GetFacetDataFacetValueListItems>
      >(
        path: GetFacetDataFacetValueList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<GetFacetDataFacetValueListItems> _getItems(
    GetFacetDataFacetValueList root,
  ) => root.items;

  static GetFacetDataFacetValueList _setItems(
    GetFacetDataFacetValueList root,
    List<GetFacetDataFacetValueListItems> value,
  ) => root.copyWith(items: value);

  ZorphyLens<GetFacetDataFacetValueList, int> get totalItems =>
      const ZorphyLens<GetFacetDataFacetValueList, int>(
        path: GetFacetDataFacetValueList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(GetFacetDataFacetValueList root) => root.totalItems;

  static GetFacetDataFacetValueList _setTotalItems(
    GetFacetDataFacetValueList root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed lenses over [GetFacetDataFacetValueListItems] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetValueListItems.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetValueListItemsLenses {
  const GetFacetDataFacetValueListItemsLenses();

  ZorphyLens<GetFacetDataFacetValueListItems, String> get id =>
      const ZorphyLens<GetFacetDataFacetValueListItems, String>(
        path: GetFacetDataFacetValueListItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacetValueListItems root) => root.id;

  static GetFacetDataFacetValueListItems _setId(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacetValueListItems, DateTime> get createdAt =>
      const ZorphyLens<GetFacetDataFacetValueListItems, DateTime>(
        path: GetFacetDataFacetValueListItems.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetDataFacetValueListItems root) =>
      root.createdAt;

  static GetFacetDataFacetValueListItems _setCreatedAt(
    GetFacetDataFacetValueListItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacetValueListItems, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetDataFacetValueListItems, DateTime>(
        path: GetFacetDataFacetValueListItems.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetDataFacetValueListItems root) =>
      root.updatedAt;

  static GetFacetDataFacetValueListItems _setUpdatedAt(
    GetFacetDataFacetValueListItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetDataFacetValueListItems, LanguageCode> get languageCode =>
      const ZorphyLens<GetFacetDataFacetValueListItems, LanguageCode>(
        path: GetFacetDataFacetValueListItems.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(GetFacetDataFacetValueListItems root) =>
      root.languageCode;

  static GetFacetDataFacetValueListItems _setLanguageCode(
    GetFacetDataFacetValueListItems root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    GetFacetDataFacetValueListItems,
    GetFacetDataFacetValueListItemsFacet
  >
  get facet =>
      const ZorphyLens<
        GetFacetDataFacetValueListItems,
        GetFacetDataFacetValueListItemsFacet
      >(
        path: GetFacetDataFacetValueListItems.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static GetFacetDataFacetValueListItemsFacet _getFacet(
    GetFacetDataFacetValueListItems root,
  ) => root.facet;

  static GetFacetDataFacetValueListItems _setFacet(
    GetFacetDataFacetValueListItems root,
    GetFacetDataFacetValueListItemsFacet value,
  ) => root.copyWith(facet: value);

  ZorphyLens<GetFacetDataFacetValueListItems, String> get facetId =>
      const ZorphyLens<GetFacetDataFacetValueListItems, String>(
        path: GetFacetDataFacetValueListItems.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static String _getFacetId(GetFacetDataFacetValueListItems root) =>
      root.facetId;

  static GetFacetDataFacetValueListItems _setFacetId(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(facetId: value);

  ZorphyLens<GetFacetDataFacetValueListItems, String> get name =>
      const ZorphyLens<GetFacetDataFacetValueListItems, String>(
        path: GetFacetDataFacetValueListItems.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacetValueListItems root) => root.name;

  static GetFacetDataFacetValueListItems _setName(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetDataFacetValueListItems, String> get code =>
      const ZorphyLens<GetFacetDataFacetValueListItems, String>(
        path: GetFacetDataFacetValueListItems.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetDataFacetValueListItems root) => root.code;

  static GetFacetDataFacetValueListItems _setCode(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<
    GetFacetDataFacetValueListItems,
    List<GetFacetDataFacetValueListItemsTranslations>
  >
  get translations =>
      const ZorphyLens<
        GetFacetDataFacetValueListItems,
        List<GetFacetDataFacetValueListItemsTranslations>
      >(
        path: GetFacetDataFacetValueListItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetFacetDataFacetValueListItemsTranslations> _getTranslations(
    GetFacetDataFacetValueListItems root,
  ) => root.translations;

  static GetFacetDataFacetValueListItems _setTranslations(
    GetFacetDataFacetValueListItems root,
    List<GetFacetDataFacetValueListItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetFacetDataFacetValueListItemsFacet] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetValueListItemsFacet.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetValueListItemsFacetLenses {
  const GetFacetDataFacetValueListItemsFacetLenses();

  ZorphyLens<GetFacetDataFacetValueListItemsFacet, String> get id =>
      const ZorphyLens<GetFacetDataFacetValueListItemsFacet, String>(
        path: GetFacetDataFacetValueListItemsFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacetValueListItemsFacet root) => root.id;

  static GetFacetDataFacetValueListItemsFacet _setId(
    GetFacetDataFacetValueListItemsFacet root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacetValueListItemsFacet, DateTime> get createdAt =>
      const ZorphyLens<GetFacetDataFacetValueListItemsFacet, DateTime>(
        path: GetFacetDataFacetValueListItemsFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetDataFacetValueListItemsFacet root) =>
      root.createdAt;

  static GetFacetDataFacetValueListItemsFacet _setCreatedAt(
    GetFacetDataFacetValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacetValueListItemsFacet, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetDataFacetValueListItemsFacet, DateTime>(
        path: GetFacetDataFacetValueListItemsFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetDataFacetValueListItemsFacet root) =>
      root.updatedAt;

  static GetFacetDataFacetValueListItemsFacet _setUpdatedAt(
    GetFacetDataFacetValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetDataFacetValueListItemsFacet, LanguageCode>
  get languageCode =>
      const ZorphyLens<GetFacetDataFacetValueListItemsFacet, LanguageCode>(
        path: GetFacetDataFacetValueListItemsFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetDataFacetValueListItemsFacet root,
  ) => root.languageCode;

  static GetFacetDataFacetValueListItemsFacet _setLanguageCode(
    GetFacetDataFacetValueListItemsFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetDataFacetValueListItemsFacet, String> get code =>
      const ZorphyLens<GetFacetDataFacetValueListItemsFacet, String>(
        path: GetFacetDataFacetValueListItemsFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetDataFacetValueListItemsFacet root) =>
      root.code;

  static GetFacetDataFacetValueListItemsFacet _setCode(
    GetFacetDataFacetValueListItemsFacet root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetFacetDataFacetValueListItemsFacet, String> get name =>
      const ZorphyLens<GetFacetDataFacetValueListItemsFacet, String>(
        path: GetFacetDataFacetValueListItemsFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacetValueListItemsFacet root) =>
      root.name;

  static GetFacetDataFacetValueListItemsFacet _setName(
    GetFacetDataFacetValueListItemsFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [GetFacetDataFacetValueListItemsTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetValueListItemsTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetValueListItemsTranslationsLenses {
  const GetFacetDataFacetValueListItemsTranslationsLenses();

  ZorphyLens<GetFacetDataFacetValueListItemsTranslations, String> get id =>
      const ZorphyLens<GetFacetDataFacetValueListItemsTranslations, String>(
        path: GetFacetDataFacetValueListItemsTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacetValueListItemsTranslations root) =>
      root.id;

  static GetFacetDataFacetValueListItemsTranslations _setId(
    GetFacetDataFacetValueListItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacetValueListItemsTranslations, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        GetFacetDataFacetValueListItemsTranslations,
        LanguageCode
      >(
        path: GetFacetDataFacetValueListItemsTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetDataFacetValueListItemsTranslations root,
  ) => root.languageCode;

  static GetFacetDataFacetValueListItemsTranslations _setLanguageCode(
    GetFacetDataFacetValueListItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetDataFacetValueListItemsTranslations, String> get name =>
      const ZorphyLens<GetFacetDataFacetValueListItemsTranslations, String>(
        path: GetFacetDataFacetValueListItemsTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacetValueListItemsTranslations root) =>
      root.name;

  static GetFacetDataFacetValueListItemsTranslations _setName(
    GetFacetDataFacetValueListItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetDataFacetValueListItemsTranslations, DateTime>
  get createdAt =>
      const ZorphyLens<GetFacetDataFacetValueListItemsTranslations, DateTime>(
        path: GetFacetDataFacetValueListItemsTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
  ) => root.createdAt;

  static GetFacetDataFacetValueListItemsTranslations _setCreatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacetValueListItemsTranslations, DateTime>
  get updatedAt =>
      const ZorphyLens<GetFacetDataFacetValueListItemsTranslations, DateTime>(
        path: GetFacetDataFacetValueListItemsTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
  ) => root.updatedAt;

  static GetFacetDataFacetValueListItemsTranslations _setUpdatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetFacetDataFacetTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetDataFacetTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetDataFacetTranslationsLenses {
  const GetFacetDataFacetTranslationsLenses();

  ZorphyLens<GetFacetDataFacetTranslations, String> get id =>
      const ZorphyLens<GetFacetDataFacetTranslations, String>(
        path: GetFacetDataFacetTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetDataFacetTranslations root) => root.id;

  static GetFacetDataFacetTranslations _setId(
    GetFacetDataFacetTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetDataFacetTranslations, LanguageCode> get languageCode =>
      const ZorphyLens<GetFacetDataFacetTranslations, LanguageCode>(
        path: GetFacetDataFacetTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(GetFacetDataFacetTranslations root) =>
      root.languageCode;

  static GetFacetDataFacetTranslations _setLanguageCode(
    GetFacetDataFacetTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetDataFacetTranslations, String> get name =>
      const ZorphyLens<GetFacetDataFacetTranslations, String>(
        path: GetFacetDataFacetTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetDataFacetTranslations root) => root.name;

  static GetFacetDataFacetTranslations _setName(
    GetFacetDataFacetTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetDataFacetTranslations, DateTime> get createdAt =>
      const ZorphyLens<GetFacetDataFacetTranslations, DateTime>(
        path: GetFacetDataFacetTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetDataFacetTranslations root) =>
      root.createdAt;

  static GetFacetDataFacetTranslations _setCreatedAt(
    GetFacetDataFacetTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetDataFacetTranslations, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetDataFacetTranslations, DateTime>(
        path: GetFacetDataFacetTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetDataFacetTranslations root) =>
      root.updatedAt;

  static GetFacetDataFacetTranslations _setUpdatedAt(
    GetFacetDataFacetTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetFacetVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetVariablesFields.all`.
abstract final class GetFacetVariablesFields {
  static const ZorphyField<GetFacetVariables, String> id =
      ZorphyField<GetFacetVariables, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<GetFacetVariables, Object?>> all =
      List.unmodifiable([id.asObject]);

  static String _getId(GetFacetVariables root) => root.id;

  static GetFacetVariables _setId(GetFacetVariables root, String value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [GetFacetData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFields.all`.
abstract final class GetFacetDataFields {
  static const ZorphyField<GetFacetData, GetFacetDataFacet?> facet =
      ZorphyField<GetFacetData, GetFacetDataFacet?>(
        name: 'facet',
        jsonKey: 'facet',
        pointer: GetFacetData.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static final List<ZorphyField<GetFacetData, Object?>> all = List.unmodifiable(
    [facet.asObject],
  );

  static GetFacetDataFacet? _getFacet(GetFacetData root) => root.facet;

  static GetFacetData _setFacet(GetFacetData root, GetFacetDataFacet? value) =>
      root.copyWith(facet: value);
}

/// Typed field descriptors over [GetFacetDataFacet] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetFields.all`.
abstract final class GetFacetDataFacetFields {
  static const ZorphyField<GetFacetDataFacet, String> id =
      ZorphyField<GetFacetDataFacet, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetDataFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetDataFacet, DateTime> createdAt =
      ZorphyField<GetFacetDataFacet, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetDataFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<GetFacetDataFacet, DateTime> updatedAt =
      ZorphyField<GetFacetDataFacet, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetDataFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<GetFacetDataFacet, LanguageCode> languageCode =
      ZorphyField<GetFacetDataFacet, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetFacetDataFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<GetFacetDataFacet, String> code =
      ZorphyField<GetFacetDataFacet, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetDataFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetFacetDataFacet, String> name =
      ZorphyField<GetFacetDataFacet, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetDataFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetFacetDataFacet, List<GetFacetDataFacetValues>>
  values = ZorphyField<GetFacetDataFacet, List<GetFacetDataFacetValues>>(
    name: 'values',
    jsonKey: 'values',
    pointer: GetFacetDataFacet.valuesPointer,
    get: _getValues,
    set: _setValues,
  );

  static const ZorphyField<GetFacetDataFacet, GetFacetDataFacetValueList?>
  valueList = ZorphyField<GetFacetDataFacet, GetFacetDataFacetValueList?>(
    name: 'valueList',
    jsonKey: 'valueList',
    pointer: GetFacetDataFacet.valueListPointer,
    get: _getValueList,
    set: _setValueList,
  );

  static const ZorphyField<
    GetFacetDataFacet,
    List<GetFacetDataFacetTranslations>
  >
  translations =
      ZorphyField<GetFacetDataFacet, List<GetFacetDataFacetTranslations>>(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetFacetDataFacet.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<ZorphyField<GetFacetDataFacet, Object?>> all =
      List.unmodifiable([
        id.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        languageCode.asObject,
        code.asObject,
        name.asObject,
        values.asObject,
        valueList.asObject,
        translations.asObject,
      ]);

  static String _getId(GetFacetDataFacet root) => root.id;

  static GetFacetDataFacet _setId(GetFacetDataFacet root, String value) =>
      root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetDataFacet root) => root.createdAt;

  static GetFacetDataFacet _setCreatedAt(
    GetFacetDataFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetDataFacet root) => root.updatedAt;

  static GetFacetDataFacet _setUpdatedAt(
    GetFacetDataFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(GetFacetDataFacet root) =>
      root.languageCode;

  static GetFacetDataFacet _setLanguageCode(
    GetFacetDataFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(GetFacetDataFacet root) => root.code;

  static GetFacetDataFacet _setCode(GetFacetDataFacet root, String value) =>
      root.copyWith(code: value);

  static String _getName(GetFacetDataFacet root) => root.name;

  static GetFacetDataFacet _setName(GetFacetDataFacet root, String value) =>
      root.copyWith(name: value);

  static List<GetFacetDataFacetValues> _getValues(GetFacetDataFacet root) =>
      root.values;

  static GetFacetDataFacet _setValues(
    GetFacetDataFacet root,
    List<GetFacetDataFacetValues> value,
  ) => root.copyWith(values: value);

  static GetFacetDataFacetValueList? _getValueList(GetFacetDataFacet root) =>
      root.valueList;

  static GetFacetDataFacet _setValueList(
    GetFacetDataFacet root,
    GetFacetDataFacetValueList? value,
  ) => root.copyWith(valueList: value);

  static List<GetFacetDataFacetTranslations> _getTranslations(
    GetFacetDataFacet root,
  ) => root.translations;

  static GetFacetDataFacet _setTranslations(
    GetFacetDataFacet root,
    List<GetFacetDataFacetTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetFacetDataFacetValues] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetValuesFields.all`.
abstract final class GetFacetDataFacetValuesFields {
  static const ZorphyField<GetFacetDataFacetValues, String> id =
      ZorphyField<GetFacetDataFacetValues, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetDataFacetValues.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetDataFacetValues, DateTime> createdAt =
      ZorphyField<GetFacetDataFacetValues, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetDataFacetValues.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<GetFacetDataFacetValues, DateTime> updatedAt =
      ZorphyField<GetFacetDataFacetValues, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetDataFacetValues.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<GetFacetDataFacetValues, LanguageCode> languageCode =
      ZorphyField<GetFacetDataFacetValues, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetFacetDataFacetValues.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetFacetDataFacetValues,
    GetFacetDataFacetValuesFacet
  >
  facet = ZorphyField<GetFacetDataFacetValues, GetFacetDataFacetValuesFacet>(
    name: 'facet',
    jsonKey: 'facet',
    pointer: GetFacetDataFacetValues.facetPointer,
    get: _getFacet,
    set: _setFacet,
  );

  static const ZorphyField<GetFacetDataFacetValues, String> facetId =
      ZorphyField<GetFacetDataFacetValues, String>(
        name: 'facetId',
        jsonKey: 'facetId',
        pointer: GetFacetDataFacetValues.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static const ZorphyField<GetFacetDataFacetValues, String> name =
      ZorphyField<GetFacetDataFacetValues, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetDataFacetValues.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetFacetDataFacetValues, String> code =
      ZorphyField<GetFacetDataFacetValues, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetDataFacetValues.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    GetFacetDataFacetValues,
    List<GetFacetDataFacetValuesTranslations>
  >
  translations =
      ZorphyField<
        GetFacetDataFacetValues,
        List<GetFacetDataFacetValuesTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetFacetDataFacetValues.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<ZorphyField<GetFacetDataFacetValues, Object?>> all =
      List.unmodifiable([
        id.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        languageCode.asObject,
        facet.asObject,
        facetId.asObject,
        name.asObject,
        code.asObject,
        translations.asObject,
      ]);

  static String _getId(GetFacetDataFacetValues root) => root.id;

  static GetFacetDataFacetValues _setId(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetDataFacetValues root) => root.createdAt;

  static GetFacetDataFacetValues _setCreatedAt(
    GetFacetDataFacetValues root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetDataFacetValues root) => root.updatedAt;

  static GetFacetDataFacetValues _setUpdatedAt(
    GetFacetDataFacetValues root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(GetFacetDataFacetValues root) =>
      root.languageCode;

  static GetFacetDataFacetValues _setLanguageCode(
    GetFacetDataFacetValues root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static GetFacetDataFacetValuesFacet _getFacet(GetFacetDataFacetValues root) =>
      root.facet;

  static GetFacetDataFacetValues _setFacet(
    GetFacetDataFacetValues root,
    GetFacetDataFacetValuesFacet value,
  ) => root.copyWith(facet: value);

  static String _getFacetId(GetFacetDataFacetValues root) => root.facetId;

  static GetFacetDataFacetValues _setFacetId(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(facetId: value);

  static String _getName(GetFacetDataFacetValues root) => root.name;

  static GetFacetDataFacetValues _setName(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(name: value);

  static String _getCode(GetFacetDataFacetValues root) => root.code;

  static GetFacetDataFacetValues _setCode(
    GetFacetDataFacetValues root,
    String value,
  ) => root.copyWith(code: value);

  static List<GetFacetDataFacetValuesTranslations> _getTranslations(
    GetFacetDataFacetValues root,
  ) => root.translations;

  static GetFacetDataFacetValues _setTranslations(
    GetFacetDataFacetValues root,
    List<GetFacetDataFacetValuesTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetFacetDataFacetValuesFacet] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetValuesFacetFields.all`.
abstract final class GetFacetDataFacetValuesFacetFields {
  static const ZorphyField<GetFacetDataFacetValuesFacet, String> id =
      ZorphyField<GetFacetDataFacetValuesFacet, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetDataFacetValuesFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetDataFacetValuesFacet, DateTime> createdAt =
      ZorphyField<GetFacetDataFacetValuesFacet, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetDataFacetValuesFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<GetFacetDataFacetValuesFacet, DateTime> updatedAt =
      ZorphyField<GetFacetDataFacetValuesFacet, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetDataFacetValuesFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<GetFacetDataFacetValuesFacet, LanguageCode>
  languageCode = ZorphyField<GetFacetDataFacetValuesFacet, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetFacetDataFacetValuesFacet.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<GetFacetDataFacetValuesFacet, String> code =
      ZorphyField<GetFacetDataFacetValuesFacet, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetDataFacetValuesFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetFacetDataFacetValuesFacet, String> name =
      ZorphyField<GetFacetDataFacetValuesFacet, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetDataFacetValuesFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<GetFacetDataFacetValuesFacet, Object?>> all =
      List.unmodifiable([
        id.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        languageCode.asObject,
        code.asObject,
        name.asObject,
      ]);

  static String _getId(GetFacetDataFacetValuesFacet root) => root.id;

  static GetFacetDataFacetValuesFacet _setId(
    GetFacetDataFacetValuesFacet root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetDataFacetValuesFacet root) =>
      root.createdAt;

  static GetFacetDataFacetValuesFacet _setCreatedAt(
    GetFacetDataFacetValuesFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetDataFacetValuesFacet root) =>
      root.updatedAt;

  static GetFacetDataFacetValuesFacet _setUpdatedAt(
    GetFacetDataFacetValuesFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(GetFacetDataFacetValuesFacet root) =>
      root.languageCode;

  static GetFacetDataFacetValuesFacet _setLanguageCode(
    GetFacetDataFacetValuesFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(GetFacetDataFacetValuesFacet root) => root.code;

  static GetFacetDataFacetValuesFacet _setCode(
    GetFacetDataFacetValuesFacet root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetFacetDataFacetValuesFacet root) => root.name;

  static GetFacetDataFacetValuesFacet _setName(
    GetFacetDataFacetValuesFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetFacetDataFacetValuesTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetValuesTranslationsFields.all`.
abstract final class GetFacetDataFacetValuesTranslationsFields {
  static const ZorphyField<GetFacetDataFacetValuesTranslations, String> id =
      ZorphyField<GetFacetDataFacetValuesTranslations, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetDataFacetValuesTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetDataFacetValuesTranslations, LanguageCode>
  languageCode = ZorphyField<GetFacetDataFacetValuesTranslations, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetFacetDataFacetValuesTranslations.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<GetFacetDataFacetValuesTranslations, String> name =
      ZorphyField<GetFacetDataFacetValuesTranslations, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetDataFacetValuesTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetFacetDataFacetValuesTranslations, DateTime>
  createdAt = ZorphyField<GetFacetDataFacetValuesTranslations, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetFacetDataFacetValuesTranslations.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetFacetDataFacetValuesTranslations, DateTime>
  updatedAt = ZorphyField<GetFacetDataFacetValuesTranslations, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetFacetDataFacetValuesTranslations.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<GetFacetDataFacetValuesTranslations, Object?>>
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(GetFacetDataFacetValuesTranslations root) => root.id;

  static GetFacetDataFacetValuesTranslations _setId(
    GetFacetDataFacetValuesTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetFacetDataFacetValuesTranslations root,
  ) => root.languageCode;

  static GetFacetDataFacetValuesTranslations _setLanguageCode(
    GetFacetDataFacetValuesTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(GetFacetDataFacetValuesTranslations root) => root.name;

  static GetFacetDataFacetValuesTranslations _setName(
    GetFacetDataFacetValuesTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(GetFacetDataFacetValuesTranslations root) =>
      root.createdAt;

  static GetFacetDataFacetValuesTranslations _setCreatedAt(
    GetFacetDataFacetValuesTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetDataFacetValuesTranslations root) =>
      root.updatedAt;

  static GetFacetDataFacetValuesTranslations _setUpdatedAt(
    GetFacetDataFacetValuesTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetFacetDataFacetValueList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetValueListFields.all`.
abstract final class GetFacetDataFacetValueListFields {
  static const ZorphyField<
    GetFacetDataFacetValueList,
    List<GetFacetDataFacetValueListItems>
  >
  items =
      ZorphyField<
        GetFacetDataFacetValueList,
        List<GetFacetDataFacetValueListItems>
      >(
        name: 'items',
        jsonKey: 'items',
        pointer: GetFacetDataFacetValueList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<GetFacetDataFacetValueList, int> totalItems =
      ZorphyField<GetFacetDataFacetValueList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: GetFacetDataFacetValueList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<GetFacetDataFacetValueList, Object?>> all =
      List.unmodifiable([items.asObject, totalItems.asObject]);

  static List<GetFacetDataFacetValueListItems> _getItems(
    GetFacetDataFacetValueList root,
  ) => root.items;

  static GetFacetDataFacetValueList _setItems(
    GetFacetDataFacetValueList root,
    List<GetFacetDataFacetValueListItems> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(GetFacetDataFacetValueList root) => root.totalItems;

  static GetFacetDataFacetValueList _setTotalItems(
    GetFacetDataFacetValueList root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed field descriptors over [GetFacetDataFacetValueListItems] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetValueListItemsFields.all`.
abstract final class GetFacetDataFacetValueListItemsFields {
  static const ZorphyField<GetFacetDataFacetValueListItems, String> id =
      ZorphyField<GetFacetDataFacetValueListItems, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetDataFacetValueListItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetDataFacetValueListItems, DateTime>
  createdAt = ZorphyField<GetFacetDataFacetValueListItems, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetFacetDataFacetValueListItems.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetFacetDataFacetValueListItems, DateTime>
  updatedAt = ZorphyField<GetFacetDataFacetValueListItems, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetFacetDataFacetValueListItems.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetFacetDataFacetValueListItems, LanguageCode>
  languageCode = ZorphyField<GetFacetDataFacetValueListItems, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetFacetDataFacetValueListItems.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<
    GetFacetDataFacetValueListItems,
    GetFacetDataFacetValueListItemsFacet
  >
  facet =
      ZorphyField<
        GetFacetDataFacetValueListItems,
        GetFacetDataFacetValueListItemsFacet
      >(
        name: 'facet',
        jsonKey: 'facet',
        pointer: GetFacetDataFacetValueListItems.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static const ZorphyField<GetFacetDataFacetValueListItems, String> facetId =
      ZorphyField<GetFacetDataFacetValueListItems, String>(
        name: 'facetId',
        jsonKey: 'facetId',
        pointer: GetFacetDataFacetValueListItems.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static const ZorphyField<GetFacetDataFacetValueListItems, String> name =
      ZorphyField<GetFacetDataFacetValueListItems, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetDataFacetValueListItems.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetFacetDataFacetValueListItems, String> code =
      ZorphyField<GetFacetDataFacetValueListItems, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetDataFacetValueListItems.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    GetFacetDataFacetValueListItems,
    List<GetFacetDataFacetValueListItemsTranslations>
  >
  translations =
      ZorphyField<
        GetFacetDataFacetValueListItems,
        List<GetFacetDataFacetValueListItemsTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetFacetDataFacetValueListItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<ZorphyField<GetFacetDataFacetValueListItems, Object?>> all =
      List.unmodifiable([
        id.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        languageCode.asObject,
        facet.asObject,
        facetId.asObject,
        name.asObject,
        code.asObject,
        translations.asObject,
      ]);

  static String _getId(GetFacetDataFacetValueListItems root) => root.id;

  static GetFacetDataFacetValueListItems _setId(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetDataFacetValueListItems root) =>
      root.createdAt;

  static GetFacetDataFacetValueListItems _setCreatedAt(
    GetFacetDataFacetValueListItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetDataFacetValueListItems root) =>
      root.updatedAt;

  static GetFacetDataFacetValueListItems _setUpdatedAt(
    GetFacetDataFacetValueListItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(GetFacetDataFacetValueListItems root) =>
      root.languageCode;

  static GetFacetDataFacetValueListItems _setLanguageCode(
    GetFacetDataFacetValueListItems root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static GetFacetDataFacetValueListItemsFacet _getFacet(
    GetFacetDataFacetValueListItems root,
  ) => root.facet;

  static GetFacetDataFacetValueListItems _setFacet(
    GetFacetDataFacetValueListItems root,
    GetFacetDataFacetValueListItemsFacet value,
  ) => root.copyWith(facet: value);

  static String _getFacetId(GetFacetDataFacetValueListItems root) =>
      root.facetId;

  static GetFacetDataFacetValueListItems _setFacetId(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(facetId: value);

  static String _getName(GetFacetDataFacetValueListItems root) => root.name;

  static GetFacetDataFacetValueListItems _setName(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(name: value);

  static String _getCode(GetFacetDataFacetValueListItems root) => root.code;

  static GetFacetDataFacetValueListItems _setCode(
    GetFacetDataFacetValueListItems root,
    String value,
  ) => root.copyWith(code: value);

  static List<GetFacetDataFacetValueListItemsTranslations> _getTranslations(
    GetFacetDataFacetValueListItems root,
  ) => root.translations;

  static GetFacetDataFacetValueListItems _setTranslations(
    GetFacetDataFacetValueListItems root,
    List<GetFacetDataFacetValueListItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetFacetDataFacetValueListItemsFacet] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetValueListItemsFacetFields.all`.
abstract final class GetFacetDataFacetValueListItemsFacetFields {
  static const ZorphyField<GetFacetDataFacetValueListItemsFacet, String> id =
      ZorphyField<GetFacetDataFacetValueListItemsFacet, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetDataFacetValueListItemsFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetDataFacetValueListItemsFacet, DateTime>
  createdAt = ZorphyField<GetFacetDataFacetValueListItemsFacet, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetFacetDataFacetValueListItemsFacet.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetFacetDataFacetValueListItemsFacet, DateTime>
  updatedAt = ZorphyField<GetFacetDataFacetValueListItemsFacet, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetFacetDataFacetValueListItemsFacet.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetFacetDataFacetValueListItemsFacet, LanguageCode>
  languageCode =
      ZorphyField<GetFacetDataFacetValueListItemsFacet, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetFacetDataFacetValueListItemsFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<GetFacetDataFacetValueListItemsFacet, String> code =
      ZorphyField<GetFacetDataFacetValueListItemsFacet, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetDataFacetValueListItemsFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetFacetDataFacetValueListItemsFacet, String> name =
      ZorphyField<GetFacetDataFacetValueListItemsFacet, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetDataFacetValueListItemsFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<GetFacetDataFacetValueListItemsFacet, Object?>>
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    code.asObject,
    name.asObject,
  ]);

  static String _getId(GetFacetDataFacetValueListItemsFacet root) => root.id;

  static GetFacetDataFacetValueListItemsFacet _setId(
    GetFacetDataFacetValueListItemsFacet root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetDataFacetValueListItemsFacet root) =>
      root.createdAt;

  static GetFacetDataFacetValueListItemsFacet _setCreatedAt(
    GetFacetDataFacetValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetDataFacetValueListItemsFacet root) =>
      root.updatedAt;

  static GetFacetDataFacetValueListItemsFacet _setUpdatedAt(
    GetFacetDataFacetValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    GetFacetDataFacetValueListItemsFacet root,
  ) => root.languageCode;

  static GetFacetDataFacetValueListItemsFacet _setLanguageCode(
    GetFacetDataFacetValueListItemsFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(GetFacetDataFacetValueListItemsFacet root) =>
      root.code;

  static GetFacetDataFacetValueListItemsFacet _setCode(
    GetFacetDataFacetValueListItemsFacet root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetFacetDataFacetValueListItemsFacet root) =>
      root.name;

  static GetFacetDataFacetValueListItemsFacet _setName(
    GetFacetDataFacetValueListItemsFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetFacetDataFacetValueListItemsTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetValueListItemsTranslationsFields.all`.
abstract final class GetFacetDataFacetValueListItemsTranslationsFields {
  static const ZorphyField<GetFacetDataFacetValueListItemsTranslations, String>
  id = ZorphyField<GetFacetDataFacetValueListItemsTranslations, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetFacetDataFacetValueListItemsTranslations.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetFacetDataFacetValueListItemsTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<GetFacetDataFacetValueListItemsTranslations, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            GetFacetDataFacetValueListItemsTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<GetFacetDataFacetValueListItemsTranslations, String>
  name = ZorphyField<GetFacetDataFacetValueListItemsTranslations, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetFacetDataFacetValueListItemsTranslations.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetFacetDataFacetValueListItemsTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<GetFacetDataFacetValueListItemsTranslations, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetDataFacetValueListItemsTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetFacetDataFacetValueListItemsTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<GetFacetDataFacetValueListItemsTranslations, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetDataFacetValueListItemsTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<GetFacetDataFacetValueListItemsTranslations, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(GetFacetDataFacetValueListItemsTranslations root) =>
      root.id;

  static GetFacetDataFacetValueListItemsTranslations _setId(
    GetFacetDataFacetValueListItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetFacetDataFacetValueListItemsTranslations root,
  ) => root.languageCode;

  static GetFacetDataFacetValueListItemsTranslations _setLanguageCode(
    GetFacetDataFacetValueListItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(GetFacetDataFacetValueListItemsTranslations root) =>
      root.name;

  static GetFacetDataFacetValueListItemsTranslations _setName(
    GetFacetDataFacetValueListItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
  ) => root.createdAt;

  static GetFacetDataFacetValueListItemsTranslations _setCreatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
  ) => root.updatedAt;

  static GetFacetDataFacetValueListItemsTranslations _setUpdatedAt(
    GetFacetDataFacetValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetFacetDataFacetTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetDataFacetTranslationsFields.all`.
abstract final class GetFacetDataFacetTranslationsFields {
  static const ZorphyField<GetFacetDataFacetTranslations, String> id =
      ZorphyField<GetFacetDataFacetTranslations, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetDataFacetTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetDataFacetTranslations, LanguageCode>
  languageCode = ZorphyField<GetFacetDataFacetTranslations, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetFacetDataFacetTranslations.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<GetFacetDataFacetTranslations, String> name =
      ZorphyField<GetFacetDataFacetTranslations, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetDataFacetTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetFacetDataFacetTranslations, DateTime> createdAt =
      ZorphyField<GetFacetDataFacetTranslations, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetDataFacetTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<GetFacetDataFacetTranslations, DateTime> updatedAt =
      ZorphyField<GetFacetDataFacetTranslations, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetDataFacetTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<GetFacetDataFacetTranslations, Object?>> all =
      List.unmodifiable([
        id.asObject,
        languageCode.asObject,
        name.asObject,
        createdAt.asObject,
        updatedAt.asObject,
      ]);

  static String _getId(GetFacetDataFacetTranslations root) => root.id;

  static GetFacetDataFacetTranslations _setId(
    GetFacetDataFacetTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(GetFacetDataFacetTranslations root) =>
      root.languageCode;

  static GetFacetDataFacetTranslations _setLanguageCode(
    GetFacetDataFacetTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(GetFacetDataFacetTranslations root) => root.name;

  static GetFacetDataFacetTranslations _setName(
    GetFacetDataFacetTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(GetFacetDataFacetTranslations root) =>
      root.createdAt;

  static GetFacetDataFacetTranslations _setCreatedAt(
    GetFacetDataFacetTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetDataFacetTranslations root) =>
      root.updatedAt;

  static GetFacetDataFacetTranslations _setUpdatedAt(
    GetFacetDataFacetTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [GetFacetVariables] (arrrrny/zorphy#1167).
final class _GetFacetVariablesDescriptor
    implements ZorphyValueDescriptor<GetFacetVariables> {
  const _GetFacetVariablesDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetVariables, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [GetFacetVariables.idPointer];

  static final List<String> _descriptorWirePointers = [
    GetFacetVariables.idPointer,
  ];

  String get typeName {
    return 'GetFacetVariables';
  }

  List<ZorphyDescriptorField<GetFacetVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetVariables, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetVariables, Object?>?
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

/// The reflection-free value descriptor for [GetFacetData] (arrrrny/zorphy#1167).
final class _GetFacetDataDescriptor
    implements ZorphyValueDescriptor<GetFacetData> {
  const _GetFacetDataDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'id',
      (entity) => entity.facet != null ? entity.facet!.id : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(facet: entity.facet!.copyWith(id: value as String))
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'createdAt',
      (entity) => entity.facet != null ? entity.facet!.createdAt : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(createdAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'updatedAt',
      (entity) => entity.facet != null ? entity.facet!.updatedAt : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(updatedAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'languageCode',
      (entity) => entity.facet != null ? entity.facet!.languageCode : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(
                languageCode: value as LanguageCode,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'code',
      (entity) => entity.facet != null ? entity.facet!.code : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(code: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'name',
      (entity) => entity.facet != null ? entity.facet!.name : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(name: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'values',
      (entity) => entity.facet != null ? entity.facet!.values : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(
                values: value as List<GetFacetDataFacetValues>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'items',
      (entity) => entity.facet != null && entity.facet!.valueList != null
          ? entity.facet!.valueList!.items
          : null,
      (entity, value) => entity.facet != null && entity.facet!.valueList != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(
                valueList: entity.facet!.valueList!.copyWith(
                  items: value as List<GetFacetDataFacetValueListItems>,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'totalItems',
      (entity) => entity.facet != null && entity.facet!.valueList != null
          ? entity.facet!.valueList!.totalItems
          : null,
      (entity, value) => entity.facet != null && entity.facet!.valueList != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(
                valueList: entity.facet!.valueList!.copyWith(
                  totalItems: value as int,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetData, Object?>(
      'translations',
      (entity) => entity.facet != null ? entity.facet!.translations : null,
      (entity, value) => entity.facet != null
          ? entity.copyWith(
              facet: entity.facet!.copyWith(
                translations: value as List<GetFacetDataFacetTranslations>,
              ),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    '/facet/values',
    '/facet/valueList/items',
    '/facet/valueList/totalItems',
    '/facet/translations',
  ];

  static final List<String> _descriptorWirePointers = [
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    '/facet/values',
    '/facet/valueList/items',
    '/facet/valueList/totalItems',
    '/facet/translations',
  ];

  String get typeName {
    return 'GetFacetData';
  }

  List<ZorphyDescriptorField<GetFacetData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetData, Object?>(
        'facet',
        (entity) => entity.facet,
        (entity, value) => entity.copyWith(facet: value as GetFacetDataFacet?),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetData, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [GetFacetDataFacet] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacet> {
  const _GetFacetDataFacetDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetDataFacet, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'values',
      (entity) => entity.values,
      (entity, value) =>
          entity.copyWith(values: value as List<GetFacetDataFacetValues>),
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'items',
      (entity) => entity.valueList != null ? entity.valueList!.items : null,
      (entity, value) => entity.valueList != null
          ? entity.copyWith(
              valueList: entity.valueList!.copyWith(
                items: value as List<GetFacetDataFacetValueListItems>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'totalItems',
      (entity) =>
          entity.valueList != null ? entity.valueList!.totalItems : null,
      (entity, value) => entity.valueList != null
          ? entity.copyWith(
              valueList: entity.valueList!.copyWith(totalItems: value as int),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetDataFacet, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations: value as List<GetFacetDataFacetTranslations>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacet.idPointer,
    GetFacetDataFacet.createdAtPointer,
    GetFacetDataFacet.updatedAtPointer,
    GetFacetDataFacet.languageCodePointer,
    GetFacetDataFacet.codePointer,
    GetFacetDataFacet.namePointer,
    GetFacetDataFacet.valuesPointer,
    '/valueList/items',
    '/valueList/totalItems',
    GetFacetDataFacet.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacet.idPointer,
    GetFacetDataFacet.createdAtPointer,
    GetFacetDataFacet.updatedAtPointer,
    GetFacetDataFacet.languageCodePointer,
    GetFacetDataFacet.codePointer,
    GetFacetDataFacet.namePointer,
    GetFacetDataFacet.valuesPointer,
    '/valueList/items',
    '/valueList/totalItems',
    GetFacetDataFacet.translationsPointer,
  ];

  String get typeName {
    return 'GetFacetDataFacet';
  }

  List<ZorphyDescriptorField<GetFacetDataFacet, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'values',
        (entity) => entity.values,
        (entity, value) =>
            entity.copyWith(values: value as List<GetFacetDataFacetValues>),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'valueList',
        (entity) => entity.valueList,
        (entity, value) =>
            entity.copyWith(valueList: value as GetFacetDataFacetValueList?),
      ),
      ZorphyDescriptorField<GetFacetDataFacet, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<GetFacetDataFacetTranslations>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacet entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacet> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacet.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacet, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacet, Object?>?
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

/// The reflection-free value descriptor for [GetFacetDataFacetValues] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetValuesDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacetValues> {
  const _GetFacetDataFacetValuesDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetDataFacetValues, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'id',
      (entity) => entity.facet.id,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(id: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'createdAt',
      (entity) => entity.facet.createdAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'updatedAt',
      (entity) => entity.facet.updatedAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'languageCode',
      (entity) => entity.facet.languageCode,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(languageCode: value as LanguageCode),
      ),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'code',
      (entity) => entity.facet.code,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(code: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'name',
      (entity) => entity.facet.name,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(name: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations: value as List<GetFacetDataFacetValuesTranslations>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetValues.idPointer,
    GetFacetDataFacetValues.createdAtPointer,
    GetFacetDataFacetValues.updatedAtPointer,
    GetFacetDataFacetValues.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetDataFacetValues.facetIdPointer,
    GetFacetDataFacetValues.namePointer,
    GetFacetDataFacetValues.codePointer,
    GetFacetDataFacetValues.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetValues.idPointer,
    GetFacetDataFacetValues.createdAtPointer,
    GetFacetDataFacetValues.updatedAtPointer,
    GetFacetDataFacetValues.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetDataFacetValues.facetIdPointer,
    GetFacetDataFacetValues.namePointer,
    GetFacetDataFacetValues.codePointer,
    GetFacetDataFacetValues.translationsPointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetValues';
  }

  List<ZorphyDescriptorField<GetFacetDataFacetValues, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'facet',
        (entity) => entity.facet,
        (entity, value) =>
            entity.copyWith(facet: value as GetFacetDataFacetValuesFacet),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValues, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<GetFacetDataFacetValuesTranslations>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacetValues entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetValues> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetValues.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacetValues, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacetValues, Object?>?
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

/// The reflection-free value descriptor for [GetFacetDataFacetValuesFacet] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetValuesFacetDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacetValuesFacet> {
  const _GetFacetDataFacetValuesFacetDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetValuesFacet.idPointer,
    GetFacetDataFacetValuesFacet.createdAtPointer,
    GetFacetDataFacetValuesFacet.updatedAtPointer,
    GetFacetDataFacetValuesFacet.languageCodePointer,
    GetFacetDataFacetValuesFacet.codePointer,
    GetFacetDataFacetValuesFacet.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetValuesFacet.idPointer,
    GetFacetDataFacetValuesFacet.createdAtPointer,
    GetFacetDataFacetValuesFacet.updatedAtPointer,
    GetFacetDataFacetValuesFacet.languageCodePointer,
    GetFacetDataFacetValuesFacet.codePointer,
    GetFacetDataFacetValuesFacet.namePointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetValuesFacet';
  }

  List<ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacetValuesFacet entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetValuesFacet> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetValuesFacet.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacetValuesFacet, Object?>?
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

/// The reflection-free value descriptor for [GetFacetDataFacetValuesTranslations] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetValuesTranslationsDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacetValuesTranslations> {
  const _GetFacetDataFacetValuesTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetValuesTranslations.idPointer,
    GetFacetDataFacetValuesTranslations.languageCodePointer,
    GetFacetDataFacetValuesTranslations.namePointer,
    GetFacetDataFacetValuesTranslations.createdAtPointer,
    GetFacetDataFacetValuesTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetValuesTranslations.idPointer,
    GetFacetDataFacetValuesTranslations.languageCodePointer,
    GetFacetDataFacetValuesTranslations.namePointer,
    GetFacetDataFacetValuesTranslations.createdAtPointer,
    GetFacetDataFacetValuesTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetValuesTranslations';
  }

  List<ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacetValuesTranslations entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetValuesTranslations> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetValuesTranslations.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacetValuesTranslations, Object?>?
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

/// The reflection-free value descriptor for [GetFacetDataFacetValueList] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetValueListDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacetValueList> {
  const _GetFacetDataFacetValueListDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(
        items: value as List<GetFacetDataFacetValueListItems>,
      ),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetValueList.itemsPointer,
    GetFacetDataFacetValueList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetValueList.itemsPointer,
    GetFacetDataFacetValueList.totalItemsPointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetValueList';
  }

  List<ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(
          items: value as List<GetFacetDataFacetValueListItems>,
        ),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacetValueList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetValueList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetValueList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacetValueList, Object?>?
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

/// The reflection-free value descriptor for [GetFacetDataFacetValueListItems] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetValueListItemsDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacetValueListItems> {
  const _GetFacetDataFacetValueListItemsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'id',
      (entity) => entity.facet.id,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(id: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'createdAt',
      (entity) => entity.facet.createdAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'updatedAt',
      (entity) => entity.facet.updatedAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'languageCode',
      (entity) => entity.facet.languageCode,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(languageCode: value as LanguageCode),
      ),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'code',
      (entity) => entity.facet.code,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(code: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'name',
      (entity) => entity.facet.name,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(name: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value as List<GetFacetDataFacetValueListItemsTranslations>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetValueListItems.idPointer,
    GetFacetDataFacetValueListItems.createdAtPointer,
    GetFacetDataFacetValueListItems.updatedAtPointer,
    GetFacetDataFacetValueListItems.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetDataFacetValueListItems.facetIdPointer,
    GetFacetDataFacetValueListItems.namePointer,
    GetFacetDataFacetValueListItems.codePointer,
    GetFacetDataFacetValueListItems.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetValueListItems.idPointer,
    GetFacetDataFacetValueListItems.createdAtPointer,
    GetFacetDataFacetValueListItems.updatedAtPointer,
    GetFacetDataFacetValueListItems.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetDataFacetValueListItems.facetIdPointer,
    GetFacetDataFacetValueListItems.namePointer,
    GetFacetDataFacetValueListItems.codePointer,
    GetFacetDataFacetValueListItems.translationsPointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetValueListItems';
  }

  List<ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'facet',
        (entity) => entity.facet,
        (entity, value) => entity.copyWith(
          facet: value as GetFacetDataFacetValueListItemsFacet,
        ),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value as List<GetFacetDataFacetValueListItemsTranslations>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacetValueListItems entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetValueListItems> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetValueListItems.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacetValueListItems, Object?>?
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

/// The reflection-free value descriptor for [GetFacetDataFacetValueListItemsFacet] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetValueListItemsFacetDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacetValueListItemsFacet> {
  const _GetFacetDataFacetValueListItemsFacetDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetValueListItemsFacet.idPointer,
    GetFacetDataFacetValueListItemsFacet.createdAtPointer,
    GetFacetDataFacetValueListItemsFacet.updatedAtPointer,
    GetFacetDataFacetValueListItemsFacet.languageCodePointer,
    GetFacetDataFacetValueListItemsFacet.codePointer,
    GetFacetDataFacetValueListItemsFacet.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetValueListItemsFacet.idPointer,
    GetFacetDataFacetValueListItemsFacet.createdAtPointer,
    GetFacetDataFacetValueListItemsFacet.updatedAtPointer,
    GetFacetDataFacetValueListItemsFacet.languageCodePointer,
    GetFacetDataFacetValueListItemsFacet.codePointer,
    GetFacetDataFacetValueListItemsFacet.namePointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetValueListItemsFacet';
  }

  List<ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacetValueListItemsFacet entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetValueListItemsFacet> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetValueListItemsFacet.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacetValueListItemsFacet, Object?>?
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

/// The reflection-free value descriptor for [GetFacetDataFacetValueListItemsTranslations] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetValueListItemsTranslationsDescriptor
    implements
        ZorphyValueDescriptor<GetFacetDataFacetValueListItemsTranslations> {
  const _GetFacetDataFacetValueListItemsTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetDataFacetValueListItemsTranslations, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetFacetDataFacetValueListItemsTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetFacetDataFacetValueListItemsTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetFacetDataFacetValueListItemsTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetFacetDataFacetValueListItemsTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetFacetDataFacetValueListItemsTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetValueListItemsTranslations.idPointer,
    GetFacetDataFacetValueListItemsTranslations.languageCodePointer,
    GetFacetDataFacetValueListItemsTranslations.namePointer,
    GetFacetDataFacetValueListItemsTranslations.createdAtPointer,
    GetFacetDataFacetValueListItemsTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetValueListItemsTranslations.idPointer,
    GetFacetDataFacetValueListItemsTranslations.languageCodePointer,
    GetFacetDataFacetValueListItemsTranslations.namePointer,
    GetFacetDataFacetValueListItemsTranslations.createdAtPointer,
    GetFacetDataFacetValueListItemsTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetValueListItemsTranslations';
  }

  List<
    ZorphyDescriptorField<GetFacetDataFacetValueListItemsTranslations, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetFacetDataFacetValueListItemsTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetDataFacetValueListItemsTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetFacetDataFacetValueListItemsTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetDataFacetValueListItemsTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetFacetDataFacetValueListItemsTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetFacetDataFacetValueListItemsTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetValueListItemsTranslations> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetValueListItemsTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetFacetDataFacetValueListItemsTranslations, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetFacetDataFacetValueListItemsTranslations,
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

/// The reflection-free value descriptor for [GetFacetDataFacetTranslations] (arrrrny/zorphy#1167).
final class _GetFacetDataFacetTranslationsDescriptor
    implements ZorphyValueDescriptor<GetFacetDataFacetTranslations> {
  const _GetFacetDataFacetTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetDataFacetTranslations.idPointer,
    GetFacetDataFacetTranslations.languageCodePointer,
    GetFacetDataFacetTranslations.namePointer,
    GetFacetDataFacetTranslations.createdAtPointer,
    GetFacetDataFacetTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetDataFacetTranslations.idPointer,
    GetFacetDataFacetTranslations.languageCodePointer,
    GetFacetDataFacetTranslations.namePointer,
    GetFacetDataFacetTranslations.createdAtPointer,
    GetFacetDataFacetTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'GetFacetDataFacetTranslations';
  }

  List<ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetDataFacetTranslations entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetDataFacetTranslations> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetDataFacetTranslations.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetDataFacetTranslations, Object?>?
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
