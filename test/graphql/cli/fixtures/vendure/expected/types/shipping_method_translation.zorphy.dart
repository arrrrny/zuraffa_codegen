// dart format width=80
part of 'shipping_method_translation.dart';

// ignore_for_file: type=lint
final class ShippingMethodTranslation
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const ShippingMethodTranslation.fromTrusted({
    required this.createdAt,
    required this.description,
    required this.id,
    required this.languageCode,
    required this.name,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final String description;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime updatedAt;

  static const ShippingMethodTranslationLenses lenses =
      ShippingMethodTranslationLenses();

  static const ZorphySingleKeyDescriptor<ShippingMethodTranslation> descriptor =
      _ShippingMethodTranslationDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  ShippingMethodTranslationCopyWith get copyWith =>
      _ShippingMethodTranslationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShippingMethodTranslation &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    description,
    id,
    languageCode,
    name,
    updatedAt,
  ]);

  @override
  String toString() =>
      'ShippingMethodTranslation(createdAt: ${createdAt}, description: ${description}, id: ${id}, languageCode: ${languageCode}, name: ${name}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ShippingMethodTranslation> fromWire(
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
      return BoundaryErr<ShippingMethodTranslation>(
        targetType: 'ShippingMethodTranslation',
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
          'createdAt',
          'description',
          'id',
          'languageCode',
          'name',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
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
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ShippingMethodTranslation>(
        targetType: 'ShippingMethodTranslation',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingMethodTranslation>(
      ShippingMethodTranslation.fromTrusted(
        createdAt: _createdAt!,
        description: _description!,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ShippingMethodTranslation',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['description'] = this.description;
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ShippingMethodTranslation> fromJson(
    Map<String, dynamic> json,
  ) {
    return ShippingMethodTranslation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ShippingMethodTranslation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ShippingMethodTranslation, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<ShippingMethodTranslation, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      descriptionPointer => ZorphyLens<ShippingMethodTranslation, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      idPointer => ZorphyLens<ShippingMethodTranslation, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<ShippingMethodTranslation, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<ShippingMethodTranslation, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<ShippingMethodTranslation, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ShippingMethodTranslationCopyWith {
  ShippingMethodTranslation call({
    DateTime? createdAt,
    String? description,
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? updatedAt,
  });
}

final class _ShippingMethodTranslationCopyWith
    implements ShippingMethodTranslationCopyWith {
  const _ShippingMethodTranslationCopyWith(this._value);

  final ShippingMethodTranslation _value;

  @override
  ShippingMethodTranslation call({
    Object? createdAt,
    Object? description,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? updatedAt,
  }) {
    _value;
    return ShippingMethodTranslation.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      description: description == null
          ? _value.description
          : description as String,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ShippingMethodTranslationPatch
    implements ZorphyPatch<ShippingMethodTranslation> {
  ShippingMethodTranslationPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       description = description,
       id = id,
       languageCode = languageCode,
       name = name,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> description;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<DateTime> updatedAt;

  ShippingMethodTranslationPatch withCreatedAt(DateTime value) {
    return ShippingMethodTranslationPatch(
      createdAt: PatchValue.set(value),
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodTranslationPatch withDescription(String value) {
    return ShippingMethodTranslationPatch(
      createdAt: this.createdAt,
      description: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodTranslationPatch withId(String value) {
    return ShippingMethodTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodTranslationPatch withLanguageCode(LanguageCode value) {
    return ShippingMethodTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodTranslationPatch withName(String value) {
    return ShippingMethodTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ShippingMethodTranslationPatch withUpdatedAt(DateTime value) {
    return ShippingMethodTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        description.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodTranslation.createdAtPointer
            : '${ShippingMethodTranslation.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodTranslation.descriptionPointer
            : '${ShippingMethodTranslation.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodTranslation.idPointer
            : '${ShippingMethodTranslation.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodTranslation.languageCodePointer
            : '${ShippingMethodTranslation.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodTranslation.namePointer
            : '${ShippingMethodTranslation.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodTranslation.updatedAtPointer
            : '${ShippingMethodTranslation.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ShippingMethodTranslation apply(covariant ShippingMethodTranslation target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  ShippingMethodTranslationPatch compose(
    ZorphyPatch<ShippingMethodTranslation> next,
  ) {
    if (next.isEmpty) return this;
    if (next is! ShippingMethodTranslationPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ShippingMethodTranslationPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ShippingMethodTranslationPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  ShippingMethodTranslationPatch invert(ShippingMethodTranslation before) {
    return ShippingMethodTranslationPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ShippingMethodTranslation',
      'patchKind': 'ShippingMethodTranslation',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ShippingMethodTranslationPatch diff(
    ShippingMethodTranslation previous,
    ShippingMethodTranslation next,
  ) {
    if (identical(previous, next)) return ShippingMethodTranslationPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ShippingMethodTranslationPatch(
      createdAt: patch_createdAt,
      description: patch_description,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ShippingMethodTranslationPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<String>? descriptionValue;
    if (ops != null && ops.containsKey('description')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['description'],
        '$prefix/description',
        violations,
      );
      descriptionValue = (() {
        final descriptionDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/description',
          violations,
        );
        return descriptionDecoded == null
            ? null
            : PatchValue<String>.set(descriptionDecoded);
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
      return BoundaryErr<ShippingMethodTranslationPatch>(
        targetType: 'ShippingMethodTranslationPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingMethodTranslationPatch>(
      ShippingMethodTranslationPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ShippingMethodTranslationMockData {
  ShippingMethodTranslationMockData._();

  static ShippingMethodTranslation single({int seed = 0, int depth = 0}) {
    return ShippingMethodTranslation.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static ShippingMethodTranslation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ShippingMethodTranslation> list({int count = 10}) {
    return List<ShippingMethodTranslation>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static ShippingMethodTranslationPatch samplePatch() {
    var patch = ShippingMethodTranslationPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class ShippingMethodTranslationWireFixtures {
  ShippingMethodTranslationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ShippingMethodTranslationMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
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

/// Typed lenses over [ShippingMethodTranslation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ShippingMethodTranslation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ShippingMethodTranslationLenses {
  const ShippingMethodTranslationLenses();

  ZorphyLens<ShippingMethodTranslation, DateTime> get createdAt =>
      const ZorphyLens<ShippingMethodTranslation, DateTime>(
        path: ShippingMethodTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ShippingMethodTranslation root) =>
      root.createdAt;

  static ShippingMethodTranslation _setCreatedAt(
    ShippingMethodTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ShippingMethodTranslation, String> get description =>
      const ZorphyLens<ShippingMethodTranslation, String>(
        path: ShippingMethodTranslation.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(ShippingMethodTranslation root) =>
      root.description;

  static ShippingMethodTranslation _setDescription(
    ShippingMethodTranslation root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<ShippingMethodTranslation, String> get id =>
      const ZorphyLens<ShippingMethodTranslation, String>(
        path: ShippingMethodTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ShippingMethodTranslation root) => root.id;

  static ShippingMethodTranslation _setId(
    ShippingMethodTranslation root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<ShippingMethodTranslation, LanguageCode> get languageCode =>
      const ZorphyLens<ShippingMethodTranslation, LanguageCode>(
        path: ShippingMethodTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(ShippingMethodTranslation root) =>
      root.languageCode;

  static ShippingMethodTranslation _setLanguageCode(
    ShippingMethodTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ShippingMethodTranslation, String> get name =>
      const ZorphyLens<ShippingMethodTranslation, String>(
        path: ShippingMethodTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ShippingMethodTranslation root) => root.name;

  static ShippingMethodTranslation _setName(
    ShippingMethodTranslation root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<ShippingMethodTranslation, DateTime> get updatedAt =>
      const ZorphyLens<ShippingMethodTranslation, DateTime>(
        path: ShippingMethodTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ShippingMethodTranslation root) =>
      root.updatedAt;

  static ShippingMethodTranslation _setUpdatedAt(
    ShippingMethodTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ShippingMethodTranslation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ShippingMethodTranslationFields.all`.
abstract final class ShippingMethodTranslationFields {
  static const ZorphyField<ShippingMethodTranslation, DateTime> createdAt =
      ZorphyField<ShippingMethodTranslation, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ShippingMethodTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ShippingMethodTranslation, String> description =
      ZorphyField<ShippingMethodTranslation, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: ShippingMethodTranslation.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ShippingMethodTranslation, String> id =
      ZorphyField<ShippingMethodTranslation, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ShippingMethodTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ShippingMethodTranslation, LanguageCode>
  languageCode = ZorphyField<ShippingMethodTranslation, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: ShippingMethodTranslation.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<ShippingMethodTranslation, String> name =
      ZorphyField<ShippingMethodTranslation, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ShippingMethodTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ShippingMethodTranslation, DateTime> updatedAt =
      ZorphyField<ShippingMethodTranslation, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ShippingMethodTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ShippingMethodTranslation, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        description.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static DateTime _getCreatedAt(ShippingMethodTranslation root) =>
      root.createdAt;

  static ShippingMethodTranslation _setCreatedAt(
    ShippingMethodTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static String _getDescription(ShippingMethodTranslation root) =>
      root.description;

  static ShippingMethodTranslation _setDescription(
    ShippingMethodTranslation root,
    String value,
  ) => root.copyWith(description: value);

  static String _getId(ShippingMethodTranslation root) => root.id;

  static ShippingMethodTranslation _setId(
    ShippingMethodTranslation root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(ShippingMethodTranslation root) =>
      root.languageCode;

  static ShippingMethodTranslation _setLanguageCode(
    ShippingMethodTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(ShippingMethodTranslation root) => root.name;

  static ShippingMethodTranslation _setName(
    ShippingMethodTranslation root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getUpdatedAt(ShippingMethodTranslation root) =>
      root.updatedAt;

  static ShippingMethodTranslation _setUpdatedAt(
    ShippingMethodTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [ShippingMethodTranslation] (issue #251).
final class _ShippingMethodTranslationDescriptor
    implements
        ZorphySingleKeyDescriptor<ShippingMethodTranslation>,
        ZorphyPatchWireDecodable<ShippingMethodTranslation>,
        ZorphyKeyMapDigestible<ShippingMethodTranslation>,
        ZorphySingleKeyDigestible<ShippingMethodTranslation> {
  const _ShippingMethodTranslationDescriptor._();

  static final List<ZorphyDescriptorField<ShippingMethodTranslation, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ShippingMethodTranslation.createdAtPointer,
    ShippingMethodTranslation.descriptionPointer,
    ShippingMethodTranslation.idPointer,
    ShippingMethodTranslation.languageCodePointer,
    ShippingMethodTranslation.namePointer,
    ShippingMethodTranslation.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ShippingMethodTranslation.createdAtPointer,
    ShippingMethodTranslation.descriptionPointer,
    ShippingMethodTranslation.idPointer,
    ShippingMethodTranslation.languageCodePointer,
    ShippingMethodTranslation.namePointer,
    ShippingMethodTranslation.updatedAtPointer,
  ];

  String get typeName {
    return 'ShippingMethodTranslation';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ShippingMethodTranslation, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ShippingMethodTranslation, Object?>
  get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ShippingMethodTranslation entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ShippingMethodTranslation entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ShippingMethodTranslation',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ShippingMethodTranslation entity) {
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

  Object? keyComponent(ShippingMethodTranslation entity, String field) {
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
          path: ShippingMethodTranslation.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ShippingMethodTranslation',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ShippingMethodTranslation, Object?>> get fields {
    return [
      ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ShippingMethodTranslation, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ShippingMethodTranslation>> get indexes {
    return const <ZorphyIndex<ShippingMethodTranslation>>[];
  }

  ZorphyPatch<ShippingMethodTranslation> diff(
    ShippingMethodTranslation previous,
    ShippingMethodTranslation next,
  ) {
    return ShippingMethodTranslationPatch.diff(previous, next);
  }

  ShippingMethodTranslation applyPatch(
    ShippingMethodTranslation entity,
    ZorphyPatch<ShippingMethodTranslation> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ShippingMethodTranslation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ShippingMethodTranslation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ShippingMethodTranslation.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ShippingMethodTranslation>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ShippingMethodTranslationPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ShippingMethodTranslation>>>(
          (value) => BoundaryOk<ZorphyPatch<ShippingMethodTranslation>>(value),
          (error) => BoundaryErr<ZorphyPatch<ShippingMethodTranslation>>(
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

  Object principalKeyOf(ShippingMethodTranslation entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ShippingMethodTranslation, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ShippingMethodTranslation> a,
    ZorphyPatch<ShippingMethodTranslation> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ShippingMethodTranslation> composePatches(
    ZorphyPatch<ShippingMethodTranslation> base,
    ZorphyPatch<ShippingMethodTranslation> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ShippingMethodTranslation, Object?>?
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
