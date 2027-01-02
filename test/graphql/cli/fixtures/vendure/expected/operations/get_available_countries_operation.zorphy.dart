// dart format width=80
part of 'get_available_countries_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetAvailableCountriesData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetAvailableCountriesData.fromTrusted({
    required List<GetAvailableCountriesDataAvailableCountries>
    availableCountries,
  }) : availableCountries =
           List<GetAvailableCountriesDataAvailableCountries>.unmodifiable(
             availableCountries,
           );

  final List<GetAvailableCountriesDataAvailableCountries> availableCountries;

  static const GetAvailableCountriesDataLenses lenses =
      GetAvailableCountriesDataLenses();

  static const ZorphyValueDescriptor<GetAvailableCountriesData> descriptor =
      _GetAvailableCountriesDataDescriptor._();

  static const String availableCountriesPointer = '/availableCountries';

  GetAvailableCountriesDataCopyWith get copyWith =>
      _GetAvailableCountriesDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAvailableCountriesData &&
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
      'GetAvailableCountriesData(availableCountries: ${availableCountries})';

  static ZorphyBoundaryResult<GetAvailableCountriesData> fromWire(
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
      return BoundaryErr<GetAvailableCountriesData>(
        targetType: 'GetAvailableCountriesData',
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
    List<GetAvailableCountriesDataAvailableCountries>? _availableCountries;
    final list_availableCountries = _boundaryList(
      raw_availableCountries,
      availableCountriesPointer,
      violations,
    );
    if (list_availableCountries != null) {
      final decoded_availableCountries =
          <GetAvailableCountriesDataAvailableCountries>[];
      for (var i = 0; i < list_availableCountries.length; i++) {
        final path_availableCountries = availableCountriesPointer + '[$i]';
        final element_availableCountries = _boundaryObject(
          list_availableCountries[i],
          path_availableCountries,
          violations,
        );
        if (element_availableCountries != null) {
          GetAvailableCountriesDataAvailableCountries.fromWire(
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
      return BoundaryErr<GetAvailableCountriesData>(
        targetType: 'GetAvailableCountriesData',
        violations: violations,
      );
    }
    return BoundaryOk<GetAvailableCountriesData>(
      GetAvailableCountriesData.fromTrusted(
        availableCountries: _availableCountries!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAvailableCountriesData',
      );
    }
    final map = <String, Object?>{};
    map['availableCountries'] = this.availableCountries
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetAvailableCountriesData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetAvailableCountriesData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAvailableCountriesData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAvailableCountriesData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      availableCountriesPointer =>
        ZorphyLens<GetAvailableCountriesData, Object?>(
          path: availableCountriesPointer,
          get: (root) => root.availableCountries,
          set: (root, value) => root.copyWith(
            availableCountries:
                value as List<GetAvailableCountriesDataAvailableCountries>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAvailableCountriesDataCopyWith {
  GetAvailableCountriesData call({
    List<GetAvailableCountriesDataAvailableCountries>? availableCountries,
  });
}

final class _GetAvailableCountriesDataCopyWith
    implements GetAvailableCountriesDataCopyWith {
  const _GetAvailableCountriesDataCopyWith(this._value);

  final GetAvailableCountriesData _value;

  @override
  GetAvailableCountriesData call({Object? availableCountries}) {
    _value;
    return GetAvailableCountriesData.fromTrusted(
      availableCountries: availableCountries == null
          ? _value.availableCountries
          : availableCountries
                as List<GetAvailableCountriesDataAvailableCountries>,
    );
  }
}

class GetAvailableCountriesDataMockData {
  GetAvailableCountriesDataMockData._();

  static GetAvailableCountriesData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetAvailableCountriesDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetAvailableCountriesData.fromTrusted(
      availableCountries: [
        ?GetAvailableCountriesDataAvailableCountriesMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetAvailableCountriesData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAvailableCountriesData> list({int count = 10}) {
    return List<GetAvailableCountriesData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAvailableCountriesDataWireFixtures {
  GetAvailableCountriesDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAvailableCountriesDataMockData.single(seed: seed).toWire();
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

final class GetAvailableCountriesDataAvailableCountries
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetAvailableCountriesDataAvailableCountries.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.code,
    required this.type,
    required this.name,
    required this.enabled,
    this.parent,
    this.parentId,
    required List<GetAvailableCountriesDataAvailableCountriesTranslations>
    translations,
  }) : translations =
           List<
             GetAvailableCountriesDataAvailableCountriesTranslations
           >.unmodifiable(translations);

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String type;

  final String name;

  final bool enabled;

  final GetAvailableCountriesDataAvailableCountriesParent? parent;

  final String? parentId;

  final List<GetAvailableCountriesDataAvailableCountriesTranslations>
  translations;

  static const GetAvailableCountriesDataAvailableCountriesLenses lenses =
      GetAvailableCountriesDataAvailableCountriesLenses();

  static const ZorphyValueDescriptor<
    GetAvailableCountriesDataAvailableCountries
  >
  descriptor = _GetAvailableCountriesDataAvailableCountriesDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String typePointer = '/type';

  static const String namePointer = '/name';

  static const String enabledPointer = '/enabled';

  static const String parentPointer = '/parent';

  static const String parentIdPointer = '/parentId';

  static const String translationsPointer = '/translations';

  GetAvailableCountriesDataAvailableCountriesCopyWith get copyWith =>
      _GetAvailableCountriesDataAvailableCountriesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAvailableCountriesDataAvailableCountries &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.code == other.code &&
        this.type == other.type &&
        this.name == other.name &&
        this.enabled == other.enabled &&
        this.parent == other.parent &&
        this.parentId == other.parentId &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    code,
    type,
    name,
    enabled,
    parent,
    parentId,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'GetAvailableCountriesDataAvailableCountries(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, type: ${type}, name: ${name}, enabled: ${enabled}, parent: ${parent}, parentId: ${parentId}, translations: ${translations})';

  static ZorphyBoundaryResult<GetAvailableCountriesDataAvailableCountries>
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
      return BoundaryErr<GetAvailableCountriesDataAvailableCountries>(
        targetType: 'GetAvailableCountriesDataAvailableCountries',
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
          'type',
          'name',
          'enabled',
          'parent',
          'parentId',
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
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_parent = rawMap['parent'];
    GetAvailableCountriesDataAvailableCountriesParent? _parent;
    if (raw_parent != null) {
      final map_parent = _boundaryObject(raw_parent, parentPointer, violations);
      if (map_parent != null) {
        GetAvailableCountriesDataAvailableCountriesParent.fromWire(
          map_parent,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _parent = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, parentPointer),
          ),
        );
      }
    }
    final Object? raw_parentId = rawMap['parentId'];
    String? _parentId;
    if (raw_parentId != null) {
      _parentId = _boundaryAs<String>(
        raw_parentId,
        parentIdPointer,
        violations,
      );
    }
    final Object? raw_translations = rawMap['translations'];
    List<GetAvailableCountriesDataAvailableCountriesTranslations>?
    _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <GetAvailableCountriesDataAvailableCountriesTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetAvailableCountriesDataAvailableCountriesTranslations.fromWire(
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
      return BoundaryErr<GetAvailableCountriesDataAvailableCountries>(
        targetType: 'GetAvailableCountriesDataAvailableCountries',
        violations: violations,
      );
    }
    return BoundaryOk<GetAvailableCountriesDataAvailableCountries>(
      GetAvailableCountriesDataAvailableCountries.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        code: _code!,
        type: _type!,
        name: _name!,
        enabled: _enabled!,
        parent: _parent,
        parentId: _parentId,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAvailableCountriesDataAvailableCountries',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['code'] = this.code;
    map['type'] = this.type;
    map['name'] = this.name;
    map['enabled'] = this.enabled;
    final _parent = this.parent;
    if (_parent != null) {
      map['parent'] = _parent.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId;
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetAvailableCountriesDataAvailableCountries>
  fromJson(Map<String, dynamic> json) {
    return GetAvailableCountriesDataAvailableCountries.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAvailableCountriesDataAvailableCountries].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/parent/')) {
        final nested =
            GetAvailableCountriesDataAvailableCountriesParent.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: parentPointer + nested.path,
          get: (root) {
            final parent = root.parent;
            return parent == null ? null : nested.get(parent);
          },
          set: (root, value) {
            final parent = root.parent;
            if (parent == null) return root;
            if (value == null) return root;
            return root.copyWith(parent: nested.set(parent, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      codePointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      typePointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      namePointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      enabledPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: enabledPointer,
          get: (root) => root.enabled,
          set: (root, value) => root.copyWith(enabled: value as bool),
        ),
      parentPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: parentPointer,
          get: (root) => root.parent,
          set: (root, value) => root.copyWith(
            parent: value as GetAvailableCountriesDataAvailableCountriesParent?,
          ),
        ),
      parentIdPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: parentIdPointer,
          get: (root) => root.parentId,
          set: (root, value) => root.copyWith(parentId: value as String?),
        ),
      translationsPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountries, Object?>(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<
                      GetAvailableCountriesDataAvailableCountriesTranslations
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAvailableCountriesDataAvailableCountriesCopyWith {
  GetAvailableCountriesDataAvailableCountries call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? type,
    String? name,
    bool? enabled,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    List<GetAvailableCountriesDataAvailableCountriesTranslations>? translations,
  });
}

final class _GetAvailableCountriesDataAvailableCountriesCopyWith
    implements GetAvailableCountriesDataAvailableCountriesCopyWith {
  const _GetAvailableCountriesDataAvailableCountriesCopyWith(this._value);

  final GetAvailableCountriesDataAvailableCountries _value;

  @override
  GetAvailableCountriesDataAvailableCountries call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? type,
    Object? name,
    Object? enabled,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    Object? translations,
  }) {
    _value;
    return GetAvailableCountriesDataAvailableCountries.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      code: code == null ? _value.code : code as String,
      type: type == null ? _value.type : type as String,
      name: name == null ? _value.name : name as String,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      parent: _zorphyCopyWithIdentical(parent, _sentinel)
          ? _value.parent
          : parent as GetAvailableCountriesDataAvailableCountriesParent?,
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as String?,
      translations: translations == null
          ? _value.translations
          : translations
                as List<
                  GetAvailableCountriesDataAvailableCountriesTranslations
                >,
    );
  }
}

class GetAvailableCountriesDataAvailableCountriesMockData {
  GetAvailableCountriesDataAvailableCountriesMockData._();

  static GetAvailableCountriesDataAvailableCountries single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetAvailableCountriesDataAvailableCountriesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetAvailableCountriesDataAvailableCountries.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      type: 'type-${seed}',
      name: 'name-${seed}',
      enabled: (seed + 465) % 2 == 0,
      parent:
          GetAvailableCountriesDataAvailableCountriesParentMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      parentId: 'parentid-${seed}',
      translations: [
        ?GetAvailableCountriesDataAvailableCountriesTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetAvailableCountriesDataAvailableCountries? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAvailableCountriesDataAvailableCountries> list({
    int count = 10,
  }) {
    return List<GetAvailableCountriesDataAvailableCountries>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAvailableCountriesDataAvailableCountriesWireFixtures {
  GetAvailableCountriesDataAvailableCountriesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAvailableCountriesDataAvailableCountriesMockData.single(
      seed: seed,
    ).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class GetAvailableCountriesDataAvailableCountriesParent
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetAvailableCountriesDataAvailableCountriesParent.fromTrusted({
    required this.id,
    required this.code,
  });

  final String id;

  final String code;

  static const GetAvailableCountriesDataAvailableCountriesParentLenses lenses =
      GetAvailableCountriesDataAvailableCountriesParentLenses();

  static const ZorphyValueDescriptor<
    GetAvailableCountriesDataAvailableCountriesParent
  >
  descriptor = _GetAvailableCountriesDataAvailableCountriesParentDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  GetAvailableCountriesDataAvailableCountriesParentCopyWith get copyWith =>
      _GetAvailableCountriesDataAvailableCountriesParentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAvailableCountriesDataAvailableCountriesParent &&
        this.id == other.id &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([id, code]);

  @override
  String toString() =>
      'GetAvailableCountriesDataAvailableCountriesParent(id: ${id}, code: ${code})';

  static ZorphyBoundaryResult<GetAvailableCountriesDataAvailableCountriesParent>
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
      return BoundaryErr<GetAvailableCountriesDataAvailableCountriesParent>(
        targetType: 'GetAvailableCountriesDataAvailableCountriesParent',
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
        if (!<String>{'id', 'code'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetAvailableCountriesDataAvailableCountriesParent>(
        targetType: 'GetAvailableCountriesDataAvailableCountriesParent',
        violations: violations,
      );
    }
    return BoundaryOk<GetAvailableCountriesDataAvailableCountriesParent>(
      GetAvailableCountriesDataAvailableCountriesParent.fromTrusted(
        id: _id!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAvailableCountriesDataAvailableCountriesParent',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<GetAvailableCountriesDataAvailableCountriesParent>
  fromJson(Map<String, dynamic> json) {
    return GetAvailableCountriesDataAvailableCountriesParent.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAvailableCountriesDataAvailableCountriesParent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAvailableCountriesDataAvailableCountriesParent, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountriesParent, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      codePointer =>
        ZorphyLens<GetAvailableCountriesDataAvailableCountriesParent, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAvailableCountriesDataAvailableCountriesParentCopyWith {
  GetAvailableCountriesDataAvailableCountriesParent call({
    String? id,
    String? code,
  });
}

final class _GetAvailableCountriesDataAvailableCountriesParentCopyWith
    implements GetAvailableCountriesDataAvailableCountriesParentCopyWith {
  const _GetAvailableCountriesDataAvailableCountriesParentCopyWith(this._value);

  final GetAvailableCountriesDataAvailableCountriesParent _value;

  @override
  GetAvailableCountriesDataAvailableCountriesParent call({
    Object? id,
    Object? code,
  }) {
    _value;
    return GetAvailableCountriesDataAvailableCountriesParent.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
    );
  }
}

class GetAvailableCountriesDataAvailableCountriesParentMockData {
  GetAvailableCountriesDataAvailableCountriesParentMockData._();

  static GetAvailableCountriesDataAvailableCountriesParent single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetAvailableCountriesDataAvailableCountriesParent.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
    );
  }

  static GetAvailableCountriesDataAvailableCountriesParent? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAvailableCountriesDataAvailableCountriesParent> list({
    int count = 10,
  }) {
    return List<GetAvailableCountriesDataAvailableCountriesParent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAvailableCountriesDataAvailableCountriesParentWireFixtures {
  GetAvailableCountriesDataAvailableCountriesParentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAvailableCountriesDataAvailableCountriesParentMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    return maps;
  }
}

final class GetAvailableCountriesDataAvailableCountriesTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetAvailableCountriesDataAvailableCountriesTranslations.fromTrusted({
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

  static const GetAvailableCountriesDataAvailableCountriesTranslationsLenses
  lenses = GetAvailableCountriesDataAvailableCountriesTranslationsLenses();

  static const ZorphyValueDescriptor<
    GetAvailableCountriesDataAvailableCountriesTranslations
  >
  descriptor =
      _GetAvailableCountriesDataAvailableCountriesTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetAvailableCountriesDataAvailableCountriesTranslationsCopyWith
  get copyWith =>
      _GetAvailableCountriesDataAvailableCountriesTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAvailableCountriesDataAvailableCountriesTranslations &&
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
      'GetAvailableCountriesDataAvailableCountriesTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    GetAvailableCountriesDataAvailableCountriesTranslations
  >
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
      return BoundaryErr<
        GetAvailableCountriesDataAvailableCountriesTranslations
      >(
        targetType: 'GetAvailableCountriesDataAvailableCountriesTranslations',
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
      return BoundaryErr<
        GetAvailableCountriesDataAvailableCountriesTranslations
      >(
        targetType: 'GetAvailableCountriesDataAvailableCountriesTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetAvailableCountriesDataAvailableCountriesTranslations>(
      GetAvailableCountriesDataAvailableCountriesTranslations.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAvailableCountriesDataAvailableCountriesTranslations',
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

  static ZorphyBoundaryResult<
    GetAvailableCountriesDataAvailableCountriesTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return GetAvailableCountriesDataAvailableCountriesTranslations.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAvailableCountriesDataAvailableCountriesTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetAvailableCountriesDataAvailableCountriesTranslations,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<
          GetAvailableCountriesDataAvailableCountriesTranslations,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<
          GetAvailableCountriesDataAvailableCountriesTranslations,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetAvailableCountriesDataAvailableCountriesTranslations,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetAvailableCountriesDataAvailableCountriesTranslations,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAvailableCountriesDataAvailableCountriesTranslationsCopyWith {
  GetAvailableCountriesDataAvailableCountriesTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetAvailableCountriesDataAvailableCountriesTranslationsCopyWith
    implements GetAvailableCountriesDataAvailableCountriesTranslationsCopyWith {
  const _GetAvailableCountriesDataAvailableCountriesTranslationsCopyWith(
    this._value,
  );

  final GetAvailableCountriesDataAvailableCountriesTranslations _value;

  @override
  GetAvailableCountriesDataAvailableCountriesTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetAvailableCountriesDataAvailableCountriesTranslations.fromTrusted(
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

class GetAvailableCountriesDataAvailableCountriesTranslationsMockData {
  GetAvailableCountriesDataAvailableCountriesTranslationsMockData._();

  static GetAvailableCountriesDataAvailableCountriesTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetAvailableCountriesDataAvailableCountriesTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetAvailableCountriesDataAvailableCountriesTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAvailableCountriesDataAvailableCountriesTranslations> list({
    int count = 10,
  }) {
    return List<
      GetAvailableCountriesDataAvailableCountriesTranslations
    >.generate(count, (index) => single(seed: index));
  }
}

class GetAvailableCountriesDataAvailableCountriesTranslationsWireFixtures {
  GetAvailableCountriesDataAvailableCountriesTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAvailableCountriesDataAvailableCountriesTranslationsMockData.single(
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

/// Typed lenses over [GetAvailableCountriesData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAvailableCountriesData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAvailableCountriesDataLenses {
  const GetAvailableCountriesDataLenses();

  ZorphyLens<
    GetAvailableCountriesData,
    List<GetAvailableCountriesDataAvailableCountries>
  >
  get availableCountries =>
      const ZorphyLens<
        GetAvailableCountriesData,
        List<GetAvailableCountriesDataAvailableCountries>
      >(
        path: GetAvailableCountriesData.availableCountriesPointer,
        get: _getAvailableCountries,
        set: _setAvailableCountries,
      );

  static List<GetAvailableCountriesDataAvailableCountries>
  _getAvailableCountries(GetAvailableCountriesData root) =>
      root.availableCountries;

  static GetAvailableCountriesData _setAvailableCountries(
    GetAvailableCountriesData root,
    List<GetAvailableCountriesDataAvailableCountries> value,
  ) => root.copyWith(availableCountries: value);
}

/// Typed lenses over [GetAvailableCountriesDataAvailableCountries] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAvailableCountriesDataAvailableCountries.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAvailableCountriesDataAvailableCountriesLenses {
  const GetAvailableCountriesDataAvailableCountriesLenses();

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, String> get id =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, String>(
        path: GetAvailableCountriesDataAvailableCountries.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetAvailableCountriesDataAvailableCountries root) =>
      root.id;

  static GetAvailableCountriesDataAvailableCountries _setId(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, DateTime>
  get createdAt =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, DateTime>(
        path: GetAvailableCountriesDataAvailableCountries.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.createdAt;

  static GetAvailableCountriesDataAvailableCountries _setCreatedAt(
    GetAvailableCountriesDataAvailableCountries root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, DateTime>
  get updatedAt =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, DateTime>(
        path: GetAvailableCountriesDataAvailableCountries.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.updatedAt;

  static GetAvailableCountriesDataAvailableCountries _setUpdatedAt(
    GetAvailableCountriesDataAvailableCountries root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountries,
        LanguageCode
      >(
        path: GetAvailableCountriesDataAvailableCountries.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.languageCode;

  static GetAvailableCountriesDataAvailableCountries _setLanguageCode(
    GetAvailableCountriesDataAvailableCountries root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, String> get code =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, String>(
        path: GetAvailableCountriesDataAvailableCountries.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetAvailableCountriesDataAvailableCountries root) =>
      root.code;

  static GetAvailableCountriesDataAvailableCountries _setCode(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, String> get type =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, String>(
        path: GetAvailableCountriesDataAvailableCountries.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(GetAvailableCountriesDataAvailableCountries root) =>
      root.type;

  static GetAvailableCountriesDataAvailableCountries _setType(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, String> get name =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, String>(
        path: GetAvailableCountriesDataAvailableCountries.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetAvailableCountriesDataAvailableCountries root) =>
      root.name;

  static GetAvailableCountriesDataAvailableCountries _setName(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, bool> get enabled =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, bool>(
        path: GetAvailableCountriesDataAvailableCountries.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(GetAvailableCountriesDataAvailableCountries root) =>
      root.enabled;

  static GetAvailableCountriesDataAvailableCountries _setEnabled(
    GetAvailableCountriesDataAvailableCountries root,
    bool value,
  ) => root.copyWith(enabled: value);

  ZorphyLens<
    GetAvailableCountriesDataAvailableCountries,
    GetAvailableCountriesDataAvailableCountriesParent?
  >
  get parent =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountries,
        GetAvailableCountriesDataAvailableCountriesParent?
      >(
        path: GetAvailableCountriesDataAvailableCountries.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static GetAvailableCountriesDataAvailableCountriesParent? _getParent(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.parent;

  static GetAvailableCountriesDataAvailableCountries _setParent(
    GetAvailableCountriesDataAvailableCountries root,
    GetAvailableCountriesDataAvailableCountriesParent? value,
  ) => root.copyWith(parent: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountries, String?>
  get parentId =>
      const ZorphyLens<GetAvailableCountriesDataAvailableCountries, String?>(
        path: GetAvailableCountriesDataAvailableCountries.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String? _getParentId(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.parentId;

  static GetAvailableCountriesDataAvailableCountries _setParentId(
    GetAvailableCountriesDataAvailableCountries root,
    String? value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<
    GetAvailableCountriesDataAvailableCountries,
    List<GetAvailableCountriesDataAvailableCountriesTranslations>
  >
  get translations =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountries,
        List<GetAvailableCountriesDataAvailableCountriesTranslations>
      >(
        path: GetAvailableCountriesDataAvailableCountries.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetAvailableCountriesDataAvailableCountriesTranslations>
  _getTranslations(GetAvailableCountriesDataAvailableCountries root) =>
      root.translations;

  static GetAvailableCountriesDataAvailableCountries _setTranslations(
    GetAvailableCountriesDataAvailableCountries root,
    List<GetAvailableCountriesDataAvailableCountriesTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetAvailableCountriesDataAvailableCountriesParent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAvailableCountriesDataAvailableCountriesParent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAvailableCountriesDataAvailableCountriesParentLenses {
  const GetAvailableCountriesDataAvailableCountriesParentLenses();

  ZorphyLens<GetAvailableCountriesDataAvailableCountriesParent, String>
  get id =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountriesParent,
        String
      >(
        path: GetAvailableCountriesDataAvailableCountriesParent.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetAvailableCountriesDataAvailableCountriesParent root,
  ) => root.id;

  static GetAvailableCountriesDataAvailableCountriesParent _setId(
    GetAvailableCountriesDataAvailableCountriesParent root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountriesParent, String>
  get code =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountriesParent,
        String
      >(
        path: GetAvailableCountriesDataAvailableCountriesParent.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    GetAvailableCountriesDataAvailableCountriesParent root,
  ) => root.code;

  static GetAvailableCountriesDataAvailableCountriesParent _setCode(
    GetAvailableCountriesDataAvailableCountriesParent root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed lenses over [GetAvailableCountriesDataAvailableCountriesTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAvailableCountriesDataAvailableCountriesTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAvailableCountriesDataAvailableCountriesTranslationsLenses {
  const GetAvailableCountriesDataAvailableCountriesTranslationsLenses();

  ZorphyLens<GetAvailableCountriesDataAvailableCountriesTranslations, String>
  get id =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        String
      >(
        path: GetAvailableCountriesDataAvailableCountriesTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.id;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setId(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        LanguageCode
      >(
        path: GetAvailableCountriesDataAvailableCountriesTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.languageCode;

  static GetAvailableCountriesDataAvailableCountriesTranslations
  _setLanguageCode(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountriesTranslations, String>
  get name =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        String
      >(
        path:
            GetAvailableCountriesDataAvailableCountriesTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.name;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setName(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountriesTranslations, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        DateTime
      >(
        path: GetAvailableCountriesDataAvailableCountriesTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.createdAt;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setCreatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetAvailableCountriesDataAvailableCountriesTranslations, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        DateTime
      >(
        path: GetAvailableCountriesDataAvailableCountriesTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.updatedAt;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setUpdatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetAvailableCountriesData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAvailableCountriesDataFields.all`.
abstract final class GetAvailableCountriesDataFields {
  static const ZorphyField<
    GetAvailableCountriesData,
    List<GetAvailableCountriesDataAvailableCountries>
  >
  availableCountries =
      ZorphyField<
        GetAvailableCountriesData,
        List<GetAvailableCountriesDataAvailableCountries>
      >(
        name: 'availableCountries',
        jsonKey: 'availableCountries',
        pointer: GetAvailableCountriesData.availableCountriesPointer,
        get: _getAvailableCountries,
        set: _setAvailableCountries,
      );

  static final List<ZorphyField<GetAvailableCountriesData, Object?>> all =
      List.unmodifiable([availableCountries.asObject]);

  static List<GetAvailableCountriesDataAvailableCountries>
  _getAvailableCountries(GetAvailableCountriesData root) =>
      root.availableCountries;

  static GetAvailableCountriesData _setAvailableCountries(
    GetAvailableCountriesData root,
    List<GetAvailableCountriesDataAvailableCountries> value,
  ) => root.copyWith(availableCountries: value);
}

/// Typed field descriptors over [GetAvailableCountriesDataAvailableCountries] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAvailableCountriesDataAvailableCountriesFields.all`.
abstract final class GetAvailableCountriesDataAvailableCountriesFields {
  static const ZorphyField<GetAvailableCountriesDataAvailableCountries, String>
  id = ZorphyField<GetAvailableCountriesDataAvailableCountries, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetAvailableCountriesDataAvailableCountries.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountries,
    DateTime
  >
  createdAt =
      ZorphyField<GetAvailableCountriesDataAvailableCountries, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetAvailableCountriesDataAvailableCountries.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountries,
    DateTime
  >
  updatedAt =
      ZorphyField<GetAvailableCountriesDataAvailableCountries, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetAvailableCountriesDataAvailableCountries.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountries,
    LanguageCode
  >
  languageCode =
      ZorphyField<GetAvailableCountriesDataAvailableCountries, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            GetAvailableCountriesDataAvailableCountries.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<GetAvailableCountriesDataAvailableCountries, String>
  code = ZorphyField<GetAvailableCountriesDataAvailableCountries, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetAvailableCountriesDataAvailableCountries.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<GetAvailableCountriesDataAvailableCountries, String>
  type = ZorphyField<GetAvailableCountriesDataAvailableCountries, String>(
    name: 'type',
    jsonKey: 'type',
    pointer: GetAvailableCountriesDataAvailableCountries.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<GetAvailableCountriesDataAvailableCountries, String>
  name = ZorphyField<GetAvailableCountriesDataAvailableCountries, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetAvailableCountriesDataAvailableCountries.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<GetAvailableCountriesDataAvailableCountries, bool>
  enabled = ZorphyField<GetAvailableCountriesDataAvailableCountries, bool>(
    name: 'enabled',
    jsonKey: 'enabled',
    pointer: GetAvailableCountriesDataAvailableCountries.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountries,
    GetAvailableCountriesDataAvailableCountriesParent?
  >
  parent =
      ZorphyField<
        GetAvailableCountriesDataAvailableCountries,
        GetAvailableCountriesDataAvailableCountriesParent?
      >(
        name: 'parent',
        jsonKey: 'parent',
        pointer: GetAvailableCountriesDataAvailableCountries.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static const ZorphyField<GetAvailableCountriesDataAvailableCountries, String?>
  parentId = ZorphyField<GetAvailableCountriesDataAvailableCountries, String?>(
    name: 'parentId',
    jsonKey: 'parentId',
    pointer: GetAvailableCountriesDataAvailableCountries.parentIdPointer,
    get: _getParentId,
    set: _setParentId,
  );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountries,
    List<GetAvailableCountriesDataAvailableCountriesTranslations>
  >
  translations =
      ZorphyField<
        GetAvailableCountriesDataAvailableCountries,
        List<GetAvailableCountriesDataAvailableCountriesTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer:
            GetAvailableCountriesDataAvailableCountries.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<GetAvailableCountriesDataAvailableCountries, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    code.asObject,
    type.asObject,
    name.asObject,
    enabled.asObject,
    parent.asObject,
    parentId.asObject,
    translations.asObject,
  ]);

  static String _getId(GetAvailableCountriesDataAvailableCountries root) =>
      root.id;

  static GetAvailableCountriesDataAvailableCountries _setId(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.createdAt;

  static GetAvailableCountriesDataAvailableCountries _setCreatedAt(
    GetAvailableCountriesDataAvailableCountries root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.updatedAt;

  static GetAvailableCountriesDataAvailableCountries _setUpdatedAt(
    GetAvailableCountriesDataAvailableCountries root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.languageCode;

  static GetAvailableCountriesDataAvailableCountries _setLanguageCode(
    GetAvailableCountriesDataAvailableCountries root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(GetAvailableCountriesDataAvailableCountries root) =>
      root.code;

  static GetAvailableCountriesDataAvailableCountries _setCode(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(code: value);

  static String _getType(GetAvailableCountriesDataAvailableCountries root) =>
      root.type;

  static GetAvailableCountriesDataAvailableCountries _setType(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(type: value);

  static String _getName(GetAvailableCountriesDataAvailableCountries root) =>
      root.name;

  static GetAvailableCountriesDataAvailableCountries _setName(
    GetAvailableCountriesDataAvailableCountries root,
    String value,
  ) => root.copyWith(name: value);

  static bool _getEnabled(GetAvailableCountriesDataAvailableCountries root) =>
      root.enabled;

  static GetAvailableCountriesDataAvailableCountries _setEnabled(
    GetAvailableCountriesDataAvailableCountries root,
    bool value,
  ) => root.copyWith(enabled: value);

  static GetAvailableCountriesDataAvailableCountriesParent? _getParent(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.parent;

  static GetAvailableCountriesDataAvailableCountries _setParent(
    GetAvailableCountriesDataAvailableCountries root,
    GetAvailableCountriesDataAvailableCountriesParent? value,
  ) => root.copyWith(parent: value);

  static String? _getParentId(
    GetAvailableCountriesDataAvailableCountries root,
  ) => root.parentId;

  static GetAvailableCountriesDataAvailableCountries _setParentId(
    GetAvailableCountriesDataAvailableCountries root,
    String? value,
  ) => root.copyWith(parentId: value);

  static List<GetAvailableCountriesDataAvailableCountriesTranslations>
  _getTranslations(GetAvailableCountriesDataAvailableCountries root) =>
      root.translations;

  static GetAvailableCountriesDataAvailableCountries _setTranslations(
    GetAvailableCountriesDataAvailableCountries root,
    List<GetAvailableCountriesDataAvailableCountriesTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetAvailableCountriesDataAvailableCountriesParent] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAvailableCountriesDataAvailableCountriesParentFields.all`.
abstract final class GetAvailableCountriesDataAvailableCountriesParentFields {
  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountriesParent,
    String
  >
  id = ZorphyField<GetAvailableCountriesDataAvailableCountriesParent, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetAvailableCountriesDataAvailableCountriesParent.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountriesParent,
    String
  >
  code = ZorphyField<GetAvailableCountriesDataAvailableCountriesParent, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetAvailableCountriesDataAvailableCountriesParent.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static final List<
    ZorphyField<GetAvailableCountriesDataAvailableCountriesParent, Object?>
  >
  all = List.unmodifiable([id.asObject, code.asObject]);

  static String _getId(
    GetAvailableCountriesDataAvailableCountriesParent root,
  ) => root.id;

  static GetAvailableCountriesDataAvailableCountriesParent _setId(
    GetAvailableCountriesDataAvailableCountriesParent root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(
    GetAvailableCountriesDataAvailableCountriesParent root,
  ) => root.code;

  static GetAvailableCountriesDataAvailableCountriesParent _setCode(
    GetAvailableCountriesDataAvailableCountriesParent root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [GetAvailableCountriesDataAvailableCountriesTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAvailableCountriesDataAvailableCountriesTranslationsFields.all`.
abstract final class GetAvailableCountriesDataAvailableCountriesTranslationsFields {
  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    String
  >
  id =
      ZorphyField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            GetAvailableCountriesDataAvailableCountriesTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetAvailableCountriesDataAvailableCountriesTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    String
  >
  name =
      ZorphyField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            GetAvailableCountriesDataAvailableCountriesTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetAvailableCountriesDataAvailableCountriesTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetAvailableCountriesDataAvailableCountriesTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.id;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setId(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.languageCode;

  static GetAvailableCountriesDataAvailableCountriesTranslations
  _setLanguageCode(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.name;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setName(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.createdAt;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setCreatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
  ) => root.updatedAt;

  static GetAvailableCountriesDataAvailableCountriesTranslations _setUpdatedAt(
    GetAvailableCountriesDataAvailableCountriesTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [GetAvailableCountriesData] (arrrrny/zorphy#1167).
final class _GetAvailableCountriesDataDescriptor
    implements ZorphyValueDescriptor<GetAvailableCountriesData> {
  const _GetAvailableCountriesDataDescriptor._();

  static final List<ZorphyDescriptorField<GetAvailableCountriesData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetAvailableCountriesData, Object?>(
      'availableCountries',
      (entity) => entity.availableCountries,
      (entity, value) => entity.copyWith(
        availableCountries:
            value as List<GetAvailableCountriesDataAvailableCountries>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAvailableCountriesData.availableCountriesPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAvailableCountriesData.availableCountriesPointer,
  ];

  String get typeName {
    return 'GetAvailableCountriesData';
  }

  List<ZorphyDescriptorField<GetAvailableCountriesData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetAvailableCountriesData, Object?>(
        'availableCountries',
        (entity) => entity.availableCountries,
        (entity, value) => entity.copyWith(
          availableCountries:
              value as List<GetAvailableCountriesDataAvailableCountries>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetAvailableCountriesData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAvailableCountriesData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAvailableCountriesData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetAvailableCountriesData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetAvailableCountriesData, Object?>?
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

/// The reflection-free value descriptor for [GetAvailableCountriesDataAvailableCountries] (arrrrny/zorphy#1167).
final class _GetAvailableCountriesDataAvailableCountriesDescriptor
    implements
        ZorphyValueDescriptor<GetAvailableCountriesDataAvailableCountries> {
  const _GetAvailableCountriesDataAvailableCountriesDescriptor._();

  static final List<
    ZorphyDescriptorField<GetAvailableCountriesDataAvailableCountries, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'id',
      (entity) => entity.parent != null ? entity.parent!.id : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'code',
      (entity) => entity.parent != null ? entity.parent!.code : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(code: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountries,
      Object?
    >(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value
                as List<
                  GetAvailableCountriesDataAvailableCountriesTranslations
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAvailableCountriesDataAvailableCountries.idPointer,
    GetAvailableCountriesDataAvailableCountries.createdAtPointer,
    GetAvailableCountriesDataAvailableCountries.updatedAtPointer,
    GetAvailableCountriesDataAvailableCountries.languageCodePointer,
    GetAvailableCountriesDataAvailableCountries.codePointer,
    GetAvailableCountriesDataAvailableCountries.typePointer,
    GetAvailableCountriesDataAvailableCountries.namePointer,
    GetAvailableCountriesDataAvailableCountries.enabledPointer,
    '/parent/id',
    '/parent/code',
    GetAvailableCountriesDataAvailableCountries.parentIdPointer,
    GetAvailableCountriesDataAvailableCountries.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAvailableCountriesDataAvailableCountries.idPointer,
    GetAvailableCountriesDataAvailableCountries.createdAtPointer,
    GetAvailableCountriesDataAvailableCountries.updatedAtPointer,
    GetAvailableCountriesDataAvailableCountries.languageCodePointer,
    GetAvailableCountriesDataAvailableCountries.codePointer,
    GetAvailableCountriesDataAvailableCountries.typePointer,
    GetAvailableCountriesDataAvailableCountries.namePointer,
    GetAvailableCountriesDataAvailableCountries.enabledPointer,
    '/parent/id',
    '/parent/code',
    GetAvailableCountriesDataAvailableCountries.parentIdPointer,
    GetAvailableCountriesDataAvailableCountries.translationsPointer,
  ];

  String get typeName {
    return 'GetAvailableCountriesDataAvailableCountries';
  }

  List<
    ZorphyDescriptorField<GetAvailableCountriesDataAvailableCountries, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'parent',
        (entity) => entity.parent,
        (entity, value) => entity.copyWith(
          parent: value as GetAvailableCountriesDataAvailableCountriesParent?,
        ),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String?),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountries,
        Object?
      >(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value
                  as List<
                    GetAvailableCountriesDataAvailableCountriesTranslations
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAvailableCountriesDataAvailableCountries entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAvailableCountriesDataAvailableCountries> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAvailableCountriesDataAvailableCountries.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetAvailableCountriesDataAvailableCountries, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAvailableCountriesDataAvailableCountries,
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

/// The reflection-free value descriptor for [GetAvailableCountriesDataAvailableCountriesParent] (arrrrny/zorphy#1167).
final class _GetAvailableCountriesDataAvailableCountriesParentDescriptor
    implements
        ZorphyValueDescriptor<
          GetAvailableCountriesDataAvailableCountriesParent
        > {
  const _GetAvailableCountriesDataAvailableCountriesParentDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesParent,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesParent,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesParent,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAvailableCountriesDataAvailableCountriesParent.idPointer,
    GetAvailableCountriesDataAvailableCountriesParent.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAvailableCountriesDataAvailableCountriesParent.idPointer,
    GetAvailableCountriesDataAvailableCountriesParent.codePointer,
  ];

  String get typeName {
    return 'GetAvailableCountriesDataAvailableCountriesParent';
  }

  List<
    ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesParent,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountriesParent,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountriesParent,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAvailableCountriesDataAvailableCountriesParent entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAvailableCountriesDataAvailableCountriesParent>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAvailableCountriesDataAvailableCountriesParent.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAvailableCountriesDataAvailableCountriesParent,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAvailableCountriesDataAvailableCountriesParent,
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

/// The reflection-free value descriptor for [GetAvailableCountriesDataAvailableCountriesTranslations] (arrrrny/zorphy#1167).
final class _GetAvailableCountriesDataAvailableCountriesTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          GetAvailableCountriesDataAvailableCountriesTranslations
        > {
  const _GetAvailableCountriesDataAvailableCountriesTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAvailableCountriesDataAvailableCountriesTranslations.idPointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.languageCodePointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.namePointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.createdAtPointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAvailableCountriesDataAvailableCountriesTranslations.idPointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.languageCodePointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.namePointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.createdAtPointer,
    GetAvailableCountriesDataAvailableCountriesTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'GetAvailableCountriesDataAvailableCountriesTranslations';
  }

  List<
    ZorphyDescriptorField<
      GetAvailableCountriesDataAvailableCountriesTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetAvailableCountriesDataAvailableCountriesTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAvailableCountriesDataAvailableCountriesTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAvailableCountriesDataAvailableCountriesTranslations>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAvailableCountriesDataAvailableCountriesTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAvailableCountriesDataAvailableCountriesTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAvailableCountriesDataAvailableCountriesTranslations,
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
