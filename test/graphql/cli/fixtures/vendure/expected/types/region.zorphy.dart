// dart format width=80
part of 'region.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Region
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Region.fromTrusted({
    required this.code,
    required this.createdAt,
    required this.enabled,
    required this.id,
    required this.languageCode,
    required this.name,
    this.parent,
    this.parentId,
    required List<RegionTranslation> translations,
    required this.type,
    required this.updatedAt,
  }) : translations = List<RegionTranslation>.unmodifiable(translations);

  final String code;

  final DateTime createdAt;

  final bool enabled;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final Region? parent;

  final String? parentId;

  final List<RegionTranslation> translations;

  final String type;

  final DateTime updatedAt;

  static const RegionLenses lenses = RegionLenses();

  static const ZorphySingleKeyDescriptor<Region> descriptor =
      _RegionDescriptor._();

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String enabledPointer = '/enabled';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String parentPointer = '/parent';

  static const String parentIdPointer = '/parentId';

  static const String translationsPointer = '/translations';

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  RegionCopyWith get copyWith => _RegionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Region &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.enabled == other.enabled &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.parent == other.parent &&
        this.parentId == other.parentId &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.type == other.type &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    createdAt,
    enabled,
    id,
    languageCode,
    name,
    parent,
    parentId,
    ZorphyCollections.hash(translations),
    type,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Region(code: ${code}, createdAt: ${createdAt}, enabled: ${enabled}, id: ${id}, languageCode: ${languageCode}, name: ${name}, parent: ${parent}, parentId: ${parentId}, translations: ${translations}, type: ${type}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Region> fromWire(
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
      return BoundaryErr<Region>(
        targetType: 'Region',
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
          'code',
          'createdAt',
          'enabled',
          'id',
          'languageCode',
          'name',
          'parent',
          'parentId',
          'translations',
          'type',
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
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
    final Object? raw_parent = rawMap['parent'];
    Region? _parent;
    if (raw_parent != null) {
      final map_parent = _boundaryObject(raw_parent, parentPointer, violations);
      if (map_parent != null) {
        Region.fromWire(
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
    List<RegionTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <RegionTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          RegionTranslation.fromWire(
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
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Region>(targetType: 'Region', violations: violations);
    }
    return BoundaryOk<Region>(
      Region.fromTrusted(
        code: _code!,
        createdAt: _createdAt!,
        enabled: _enabled!,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        parent: _parent,
        parentId: _parentId,
        translations: _translations!,
        type: _type!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Region',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['enabled'] = this.enabled;
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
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
    map['type'] = this.type;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Region> fromJson(Map<String, dynamic> json) {
    return Region.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Region].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Region, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/parent/')) {
        final nested = Region.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<Region, Object?>(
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
      codePointer => ZorphyLens<Region, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<Region, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      enabledPointer => ZorphyLens<Region, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      idPointer => ZorphyLens<Region, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<Region, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<Region, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      parentPointer => ZorphyLens<Region, Object?>(
        path: parentPointer,
        get: (root) => root.parent,
        set: (root, value) => root.copyWith(parent: value as Region?),
      ),
      parentIdPointer => ZorphyLens<Region, Object?>(
        path: parentIdPointer,
        get: (root) => root.parentId,
        set: (root, value) => root.copyWith(parentId: value as String?),
      ),
      translationsPointer => ZorphyLens<Region, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) =>
            root.copyWith(translations: value as List<RegionTranslation>),
      ),
      typePointer => ZorphyLens<Region, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      updatedAtPointer => ZorphyLens<Region, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class RegionCopyWith {
  Region call({
    String? code,
    DateTime? createdAt,
    bool? enabled,
    String? id,
    LanguageCode? languageCode,
    String? name,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    List<RegionTranslation>? translations,
    String? type,
    DateTime? updatedAt,
  });
}

final class _RegionCopyWith implements RegionCopyWith {
  const _RegionCopyWith(this._value);

  final Region _value;

  @override
  Region call({
    Object? code,
    Object? createdAt,
    Object? enabled,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    Object? translations,
    Object? type,
    Object? updatedAt,
  }) {
    _value;
    return Region.fromTrusted(
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      parent: _zorphyCopyWithIdentical(parent, _sentinel)
          ? _value.parent
          : parent as Region?,
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as String?,
      translations: translations == null
          ? _value.translations
          : translations as List<RegionTranslation>,
      type: type == null ? _value.type : type as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class RegionPatch implements ZorphyPatch<Region> {
  RegionPatch({
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<bool> enabled = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<Region?> parent = const PatchValue.unchanged(),
    PatchValue<String?> parentId = const PatchValue.unchanged(),
    PatchValue<List<RegionTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<String> type = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : code = code,
       createdAt = createdAt,
       enabled = enabled,
       id = id,
       languageCode = languageCode,
       name = name,
       parent = parent,
       parentId = parentId,
       translations = translations,
       type = type,
       updatedAt = updatedAt;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<bool> enabled;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<Region?> parent;

  final PatchValue<String?> parentId;

  final PatchValue<List<RegionTranslation>> translations;

  final PatchValue<String> type;

  final PatchValue<DateTime> updatedAt;

  RegionPatch withCode(String value) {
    return RegionPatch(
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withCreatedAt(DateTime value) {
    return RegionPatch(
      code: this.code,
      createdAt: PatchValue.set(value),
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withEnabled(bool value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withId(String value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withLanguageCode(LanguageCode value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withName(String value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withParent(Region? value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: PatchValue.set(value),
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withParentId(String? value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: PatchValue.set(value),
      translations: this.translations,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withTranslations(List<RegionTranslation> value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: PatchValue.set(value),
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withType(String value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  RegionPatch withUpdatedAt(DateTime value) {
    return RegionPatch(
      code: this.code,
      createdAt: this.createdAt,
      enabled: this.enabled,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      translations: this.translations,
      type: this.type,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return code.isUnchanged &&
        createdAt.isUnchanged &&
        enabled.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        parent.isUnchanged &&
        parentId.isUnchanged &&
        translations.isUnchanged &&
        type.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty ? Region.codePointer : '${Region.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Region.createdAtPointer
            : '${Region.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.enabled.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Region.enabledPointer
            : '${Region.enabledPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Region.idPointer : '${Region.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Region.languageCodePointer
            : '${Region.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty ? Region.namePointer : '${Region.namePointer}$pointer',
      );
    }
    for (final pointer in this.parent.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Region.parentPointer
            : '${Region.parentPointer}$pointer',
      );
    }
    for (final pointer in this.parentId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Region.parentIdPointer
            : '${Region.parentIdPointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Region.translationsPointer
            : '${Region.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty ? Region.typePointer : '${Region.typePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Region.updatedAtPointer
            : '${Region.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Region apply(covariant Region target) {
    if (isEmpty) return target;
    return target.copyWith(
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      enabled: this.enabled.isUnchanged
          ? target.enabled
          : this.enabled.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      parent: this.parent.isUnchanged ? target.parent : this.parent.valueOrNull,
      parentId: this.parentId.isUnchanged
          ? target.parentId
          : this.parentId.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  RegionPatch compose(ZorphyPatch<Region> next) {
    if (next.isEmpty) return this;
    if (next is! RegionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'RegionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return RegionPatch(
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      enabled: next.enabled.isUnchanged ? this.enabled : next.enabled,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      parent: next.parent.isUnchanged ? this.parent : next.parent,
      parentId: next.parentId.isUnchanged ? this.parentId : next.parentId,
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations,
      type: next.type.isUnchanged ? this.type : next.type,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  RegionPatch invert(Region before) {
    return RegionPatch(
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      enabled: this.enabled.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.enabled),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      parent: this.parent.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parent),
      parentId: this.parentId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parentId),
      translations: this.translations.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.translations),
      type: this.type.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.type),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.enabled.isSet) wire['enabled'] = this.enabled.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.parent.isSet) wire['parent'] = this.parent.valueOrNull?.toWire();
    if (this.parentId.isSet) wire['parentId'] = this.parentId.valueOrNull;
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.type.isSet) wire['type'] = this.type.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Region',
      'patchKind': 'Region',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static RegionPatch diff(Region previous, Region next) {
    if (identical(previous, next)) return RegionPatch();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_enabled = previous.enabled != next.enabled
        ? PatchValue<bool>.set(next.enabled)
        : const PatchValue<bool>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_parent = previous.parent != next.parent
        ? PatchValue<Region?>.set(next.parent)
        : const PatchValue<Region?>.unchanged();
    final patch_parentId = previous.parentId != next.parentId
        ? PatchValue<String?>.set(next.parentId)
        : const PatchValue<String?>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<RegionTranslation>>.set(next.translations)
        : const PatchValue<List<RegionTranslation>>.unchanged();
    final patch_type = previous.type != next.type
        ? PatchValue<String>.set(next.type)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return RegionPatch(
      code: patch_code,
      createdAt: patch_createdAt,
      enabled: patch_enabled,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      parent: patch_parent,
      parentId: patch_parentId,
      translations: patch_translations,
      type: patch_type,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<RegionPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? codeValue;
    if (ops != null && ops.containsKey('code')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['code'],
        '$prefix/code',
        violations,
      );
      codeValue = (() {
        final codeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/code',
          violations,
        );
        return codeDecoded == null ? null : PatchValue<String>.set(codeDecoded);
      })();
    }
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<bool>? enabledValue;
    if (ops != null && ops.containsKey('enabled')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['enabled'],
        '$prefix/enabled',
        violations,
      );
      enabledValue = (() {
        final enabledDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/enabled',
          violations,
        );
        return enabledDecoded == null
            ? null
            : PatchValue<bool>.set(enabledDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<LanguageCode>? languageCodeValue;
    if (ops != null && ops.containsKey('languageCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['languageCode'],
        '$prefix/languageCode',
        violations,
      );
      languageCodeValue = (() {
        final languageCodeDecoded = ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          rawValue,
          '$prefix/languageCode',
          violations,
          mode: mode,
        );
        return languageCodeDecoded == null
            ? null
            : PatchValue<LanguageCode>.set(languageCodeDecoded);
      })();
    }
    PatchValue<String>? nameValue;
    if (ops != null && ops.containsKey('name')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['name'],
        '$prefix/name',
        violations,
      );
      nameValue = (() {
        final nameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/name',
          violations,
        );
        return nameDecoded == null ? null : PatchValue<String>.set(nameDecoded);
      })();
    }
    PatchValue<Region?>? parentValue;
    if (ops != null && ops.containsKey('parent')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parent'],
        '$prefix/parent',
        violations,
      );
      parentValue = (() {
        if (rawValue == null) return PatchValue<Region?>.set(null);
        final parentDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/parent',
            violations,
          );
          return map == null
              ? null
              : Region.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Region?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/parent'),
                  );
                  return null;
                });
        })();
        return parentDecoded == null
            ? null
            : PatchValue<Region?>.set(parentDecoded);
      })();
    }
    PatchValue<String?>? parentIdValue;
    if (ops != null && ops.containsKey('parentId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parentId'],
        '$prefix/parentId',
        violations,
      );
      parentIdValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final parentIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/parentId',
          violations,
        );
        return parentIdDecoded == null
            ? null
            : PatchValue<String?>.set(parentIdDecoded);
      })();
    }
    PatchValue<List<RegionTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<RegionTranslation>(
              rawValue,
              '$prefix/translations',
              violations,
              (element, elementPath, violations) => (() {
                final map = ZorphyPatchWire.asObject(
                  element,
                  elementPath,
                  violations,
                );
                return map == null
                    ? null
                    : RegionTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<RegionTranslation?>((decoded) => decoded, (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
              })(),
            );
        return translationsDecoded == null
            ? null
            : PatchValue<List<RegionTranslation>>.set(translationsDecoded);
      })();
    }
    PatchValue<String>? typeValue;
    if (ops != null && ops.containsKey('type')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['type'],
        '$prefix/type',
        violations,
      );
      typeValue = (() {
        final typeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/type',
          violations,
        );
        return typeDecoded == null ? null : PatchValue<String>.set(typeDecoded);
      })();
    }
    PatchValue<DateTime>? updatedAtValue;
    if (ops != null && ops.containsKey('updatedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['updatedAt'],
        '$prefix/updatedAt',
        violations,
      );
      updatedAtValue = (() {
        final updatedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/updatedAt',
          violations,
        );
        return updatedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(updatedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RegionPatch>(
        targetType: 'RegionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<RegionPatch>(
      RegionPatch(
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        enabled: enabledValue ?? const PatchValue<bool>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        parent: parentValue ?? const PatchValue<Region?>.unchanged(),
        parentId: parentIdValue ?? const PatchValue<String?>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<RegionTranslation>>.unchanged(),
        type: typeValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class RegionMockData {
  RegionMockData._();

  static Region single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RegionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Region.fromTrusted(
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      parent: RegionMockData.maybeSingle(seed: seed, depth: depth + 1),
      parentId: 'parentid-${seed}',
      translations: [
        ?RegionTranslationMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      type: 'type-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Region? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Region> list({int count = 10}) {
    return List<Region>.generate(count, (index) => single(seed: index));
  }

  static RegionPatch samplePatch() {
    var patch = RegionPatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withEnabled((0 + 465) % 2 == 0);
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withParentId('parentid-${0}');
    patch = patch.withType('type-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class RegionWireFixtures {
  RegionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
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

/// Typed lenses over [Region] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Region.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegionLenses {
  const RegionLenses();

  ZorphyLens<Region, String> get code => const ZorphyLens<Region, String>(
    path: Region.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static String _getCode(Region root) => root.code;

  static Region _setCode(Region root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<Region, DateTime> get createdAt =>
      const ZorphyLens<Region, DateTime>(
        path: Region.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Region root) => root.createdAt;

  static Region _setCreatedAt(Region root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Region, bool> get enabled => const ZorphyLens<Region, bool>(
    path: Region.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static bool _getEnabled(Region root) => root.enabled;

  static Region _setEnabled(Region root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<Region, String> get id => const ZorphyLens<Region, String>(
    path: Region.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Region root) => root.id;

  static Region _setId(Region root, String value) => root.copyWith(id: value);

  ZorphyLens<Region, LanguageCode> get languageCode =>
      const ZorphyLens<Region, LanguageCode>(
        path: Region.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(Region root) => root.languageCode;

  static Region _setLanguageCode(Region root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  ZorphyLens<Region, String> get name => const ZorphyLens<Region, String>(
    path: Region.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Region root) => root.name;

  static Region _setName(Region root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<Region, Region?> get parent => const ZorphyLens<Region, Region?>(
    path: Region.parentPointer,
    get: _getParent,
    set: _setParent,
  );

  static Region? _getParent(Region root) => root.parent;

  static Region _setParent(Region root, Region? value) =>
      root.copyWith(parent: value);

  ZorphyLens<Region, String?> get parentId => const ZorphyLens<Region, String?>(
    path: Region.parentIdPointer,
    get: _getParentId,
    set: _setParentId,
  );

  static String? _getParentId(Region root) => root.parentId;

  static Region _setParentId(Region root, String? value) =>
      root.copyWith(parentId: value);

  ZorphyLens<Region, List<RegionTranslation>> get translations =>
      const ZorphyLens<Region, List<RegionTranslation>>(
        path: Region.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<RegionTranslation> _getTranslations(Region root) =>
      root.translations;

  static Region _setTranslations(Region root, List<RegionTranslation> value) =>
      root.copyWith(translations: value);

  ZorphyLens<Region, String> get type => const ZorphyLens<Region, String>(
    path: Region.typePointer,
    get: _getType,
    set: _setType,
  );

  static String _getType(Region root) => root.type;

  static Region _setType(Region root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<Region, DateTime> get updatedAt =>
      const ZorphyLens<Region, DateTime>(
        path: Region.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Region root) => root.updatedAt;

  static Region _setUpdatedAt(Region root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Region] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegionFields.all`.
abstract final class RegionFields {
  static const ZorphyField<Region, String> code = ZorphyField<Region, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: Region.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<Region, DateTime> createdAt =
      ZorphyField<Region, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Region.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Region, bool> enabled = ZorphyField<Region, bool>(
    name: 'enabled',
    jsonKey: 'enabled',
    pointer: Region.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static const ZorphyField<Region, String> id = ZorphyField<Region, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Region.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Region, LanguageCode> languageCode =
      ZorphyField<Region, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: Region.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<Region, String> name = ZorphyField<Region, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Region.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Region, Region?> parent =
      ZorphyField<Region, Region?>(
        name: 'parent',
        jsonKey: 'parent',
        pointer: Region.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static const ZorphyField<Region, String?> parentId =
      ZorphyField<Region, String?>(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: Region.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<Region, List<RegionTranslation>> translations =
      ZorphyField<Region, List<RegionTranslation>>(
        name: 'translations',
        jsonKey: 'translations',
        pointer: Region.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static const ZorphyField<Region, String> type = ZorphyField<Region, String>(
    name: 'type',
    jsonKey: 'type',
    pointer: Region.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<Region, DateTime> updatedAt =
      ZorphyField<Region, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Region.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Region, Object?>> all = List.unmodifiable([
    code.asObject,
    createdAt.asObject,
    enabled.asObject,
    id.asObject,
    languageCode.asObject,
    name.asObject,
    parent.asObject,
    parentId.asObject,
    translations.asObject,
    type.asObject,
    updatedAt.asObject,
  ]);

  static String _getCode(Region root) => root.code;

  static Region _setCode(Region root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(Region root) => root.createdAt;

  static Region _setCreatedAt(Region root, DateTime value) =>
      root.copyWith(createdAt: value);

  static bool _getEnabled(Region root) => root.enabled;

  static Region _setEnabled(Region root, bool value) =>
      root.copyWith(enabled: value);

  static String _getId(Region root) => root.id;

  static Region _setId(Region root, String value) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(Region root) => root.languageCode;

  static Region _setLanguageCode(Region root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  static String _getName(Region root) => root.name;

  static Region _setName(Region root, String value) =>
      root.copyWith(name: value);

  static Region? _getParent(Region root) => root.parent;

  static Region _setParent(Region root, Region? value) =>
      root.copyWith(parent: value);

  static String? _getParentId(Region root) => root.parentId;

  static Region _setParentId(Region root, String? value) =>
      root.copyWith(parentId: value);

  static List<RegionTranslation> _getTranslations(Region root) =>
      root.translations;

  static Region _setTranslations(Region root, List<RegionTranslation> value) =>
      root.copyWith(translations: value);

  static String _getType(Region root) => root.type;

  static Region _setType(Region root, String value) =>
      root.copyWith(type: value);

  static DateTime _getUpdatedAt(Region root) => root.updatedAt;

  static Region _setUpdatedAt(Region root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Region] (issue #251).
final class _RegionDescriptor
    implements
        ZorphySingleKeyDescriptor<Region>,
        ZorphyPatchWireDecodable<Region>,
        ZorphyKeyMapDigestible<Region>,
        ZorphySingleKeyDigestible<Region> {
  const _RegionDescriptor._();

  static final List<ZorphyDescriptorField<Region, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Region, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'code',
      (entity) => entity.parent != null ? entity.parent!.code : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(code: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'createdAt',
      (entity) => entity.parent != null ? entity.parent!.createdAt : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(createdAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'enabled',
      (entity) => entity.parent != null ? entity.parent!.enabled : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(enabled: value as bool),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'id',
      (entity) => entity.parent != null ? entity.parent!.id : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'languageCode',
      (entity) => entity.parent != null ? entity.parent!.languageCode : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                languageCode: value as LanguageCode,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'name',
      (entity) => entity.parent != null ? entity.parent!.name : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(name: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'parent',
      (entity) => entity.parent != null ? entity.parent!.parent : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(parent: value as Region?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'parentId',
      (entity) => entity.parent != null ? entity.parent!.parentId : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(parentId: value as String?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'translations',
      (entity) => entity.parent != null ? entity.parent!.translations : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                translations: value as List<RegionTranslation>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'type',
      (entity) => entity.parent != null ? entity.parent!.type : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(type: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'updatedAt',
      (entity) => entity.parent != null ? entity.parent!.updatedAt : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(updatedAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String?),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) =>
          entity.copyWith(translations: value as List<RegionTranslation>),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<Region, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Region.codePointer,
    Region.createdAtPointer,
    Region.enabledPointer,
    Region.idPointer,
    Region.languageCodePointer,
    Region.namePointer,
    '/parent/code',
    '/parent/createdAt',
    '/parent/enabled',
    '/parent/id',
    '/parent/languageCode',
    '/parent/name',
    '/parent/parent',
    '/parent/parentId',
    '/parent/translations',
    '/parent/type',
    '/parent/updatedAt',
    Region.parentIdPointer,
    Region.translationsPointer,
    Region.typePointer,
    Region.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Region.codePointer,
    Region.createdAtPointer,
    Region.enabledPointer,
    Region.idPointer,
    Region.languageCodePointer,
    Region.namePointer,
    '/parent/code',
    '/parent/createdAt',
    '/parent/enabled',
    '/parent/id',
    '/parent/languageCode',
    '/parent/name',
    '/parent/parent',
    '/parent/parentId',
    '/parent/translations',
    '/parent/type',
    '/parent/updatedAt',
    Region.parentIdPointer,
    Region.translationsPointer,
    Region.typePointer,
    Region.updatedAtPointer,
  ];

  String get typeName {
    return 'Region';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Region, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Region, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Region, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Region entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Region entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Region',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Region entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(Region entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Region.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Region',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Region, Object?>> get fields {
    return [
      ZorphyDescriptorField<Region, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'parent',
        (entity) => entity.parent,
        (entity, value) => entity.copyWith(parent: value as Region?),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String?),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) =>
            entity.copyWith(translations: value as List<RegionTranslation>),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<Region, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Region>> get indexes {
    return const <ZorphyIndex<Region>>[];
  }

  ZorphyPatch<Region> diff(Region previous, Region next) {
    return RegionPatch.diff(previous, next);
  }

  Region applyPatch(Region entity, ZorphyPatch<Region> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Region entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Region> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Region.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Region>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return RegionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Region>>>(
          (value) => BoundaryOk<ZorphyPatch<Region>>(value),
          (error) => BoundaryErr<ZorphyPatch<Region>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Region entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Region, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Region> a, ZorphyPatch<Region> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Region> composePatches(
    ZorphyPatch<Region> base,
    ZorphyPatch<Region> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Region, Object?>? _descriptorByPointer(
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
