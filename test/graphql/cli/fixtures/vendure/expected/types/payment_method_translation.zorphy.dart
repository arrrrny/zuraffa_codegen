// dart format width=80
part of 'payment_method_translation.dart';

// ignore_for_file: type=lint
final class PaymentMethodTranslation
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const PaymentMethodTranslation.fromTrusted({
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

  static const PaymentMethodTranslationLenses lenses =
      PaymentMethodTranslationLenses();

  static const ZorphySingleKeyDescriptor<PaymentMethodTranslation> descriptor =
      _PaymentMethodTranslationDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  PaymentMethodTranslationCopyWith get copyWith =>
      _PaymentMethodTranslationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentMethodTranslation &&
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
      'PaymentMethodTranslation(createdAt: ${createdAt}, description: ${description}, id: ${id}, languageCode: ${languageCode}, name: ${name}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<PaymentMethodTranslation> fromWire(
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
      return BoundaryErr<PaymentMethodTranslation>(
        targetType: 'PaymentMethodTranslation',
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
      return BoundaryErr<PaymentMethodTranslation>(
        targetType: 'PaymentMethodTranslation',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentMethodTranslation>(
      PaymentMethodTranslation.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaymentMethodTranslation',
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

  static ZorphyBoundaryResult<PaymentMethodTranslation> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentMethodTranslation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaymentMethodTranslation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaymentMethodTranslation, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<PaymentMethodTranslation, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      descriptionPointer => ZorphyLens<PaymentMethodTranslation, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      idPointer => ZorphyLens<PaymentMethodTranslation, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<PaymentMethodTranslation, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<PaymentMethodTranslation, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<PaymentMethodTranslation, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentMethodTranslationCopyWith {
  PaymentMethodTranslation call({
    DateTime? createdAt,
    String? description,
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? updatedAt,
  });
}

final class _PaymentMethodTranslationCopyWith
    implements PaymentMethodTranslationCopyWith {
  const _PaymentMethodTranslationCopyWith(this._value);

  final PaymentMethodTranslation _value;

  @override
  PaymentMethodTranslation call({
    Object? createdAt,
    Object? description,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? updatedAt,
  }) {
    _value;
    return PaymentMethodTranslation.fromTrusted(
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

final class PaymentMethodTranslationPatch
    implements ZorphyPatch<PaymentMethodTranslation> {
  PaymentMethodTranslationPatch({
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

  PaymentMethodTranslationPatch withCreatedAt(DateTime value) {
    return PaymentMethodTranslationPatch(
      createdAt: PatchValue.set(value),
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodTranslationPatch withDescription(String value) {
    return PaymentMethodTranslationPatch(
      createdAt: this.createdAt,
      description: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodTranslationPatch withId(String value) {
    return PaymentMethodTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodTranslationPatch withLanguageCode(LanguageCode value) {
    return PaymentMethodTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodTranslationPatch withName(String value) {
    return PaymentMethodTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  PaymentMethodTranslationPatch withUpdatedAt(DateTime value) {
    return PaymentMethodTranslationPatch(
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
            ? PaymentMethodTranslation.createdAtPointer
            : '${PaymentMethodTranslation.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodTranslation.descriptionPointer
            : '${PaymentMethodTranslation.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodTranslation.idPointer
            : '${PaymentMethodTranslation.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodTranslation.languageCodePointer
            : '${PaymentMethodTranslation.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodTranslation.namePointer
            : '${PaymentMethodTranslation.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodTranslation.updatedAtPointer
            : '${PaymentMethodTranslation.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  PaymentMethodTranslation apply(covariant PaymentMethodTranslation target) {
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
  PaymentMethodTranslationPatch compose(
    ZorphyPatch<PaymentMethodTranslation> next,
  ) {
    if (next.isEmpty) return this;
    if (next is! PaymentMethodTranslationPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'PaymentMethodTranslationPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return PaymentMethodTranslationPatch(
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
  PaymentMethodTranslationPatch invert(PaymentMethodTranslation before) {
    return PaymentMethodTranslationPatch(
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
      'entityType': 'PaymentMethodTranslation',
      'patchKind': 'PaymentMethodTranslation',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static PaymentMethodTranslationPatch diff(
    PaymentMethodTranslation previous,
    PaymentMethodTranslation next,
  ) {
    if (identical(previous, next)) return PaymentMethodTranslationPatch();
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
    return PaymentMethodTranslationPatch(
      createdAt: patch_createdAt,
      description: patch_description,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<PaymentMethodTranslationPatch> fromWire(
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
      return BoundaryErr<PaymentMethodTranslationPatch>(
        targetType: 'PaymentMethodTranslationPatch',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentMethodTranslationPatch>(
      PaymentMethodTranslationPatch(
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

class PaymentMethodTranslationMockData {
  PaymentMethodTranslationMockData._();

  static PaymentMethodTranslation single({int seed = 0, int depth = 0}) {
    return PaymentMethodTranslation.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static PaymentMethodTranslation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaymentMethodTranslation> list({int count = 10}) {
    return List<PaymentMethodTranslation>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static PaymentMethodTranslationPatch samplePatch() {
    var patch = PaymentMethodTranslationPatch();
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

class PaymentMethodTranslationWireFixtures {
  PaymentMethodTranslationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PaymentMethodTranslationMockData.single(seed: seed).toWire();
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

/// Typed lenses over [PaymentMethodTranslation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaymentMethodTranslation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentMethodTranslationLenses {
  const PaymentMethodTranslationLenses();

  ZorphyLens<PaymentMethodTranslation, DateTime> get createdAt =>
      const ZorphyLens<PaymentMethodTranslation, DateTime>(
        path: PaymentMethodTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(PaymentMethodTranslation root) =>
      root.createdAt;

  static PaymentMethodTranslation _setCreatedAt(
    PaymentMethodTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<PaymentMethodTranslation, String> get description =>
      const ZorphyLens<PaymentMethodTranslation, String>(
        path: PaymentMethodTranslation.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(PaymentMethodTranslation root) =>
      root.description;

  static PaymentMethodTranslation _setDescription(
    PaymentMethodTranslation root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<PaymentMethodTranslation, String> get id =>
      const ZorphyLens<PaymentMethodTranslation, String>(
        path: PaymentMethodTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(PaymentMethodTranslation root) => root.id;

  static PaymentMethodTranslation _setId(
    PaymentMethodTranslation root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<PaymentMethodTranslation, LanguageCode> get languageCode =>
      const ZorphyLens<PaymentMethodTranslation, LanguageCode>(
        path: PaymentMethodTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(PaymentMethodTranslation root) =>
      root.languageCode;

  static PaymentMethodTranslation _setLanguageCode(
    PaymentMethodTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<PaymentMethodTranslation, String> get name =>
      const ZorphyLens<PaymentMethodTranslation, String>(
        path: PaymentMethodTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(PaymentMethodTranslation root) => root.name;

  static PaymentMethodTranslation _setName(
    PaymentMethodTranslation root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<PaymentMethodTranslation, DateTime> get updatedAt =>
      const ZorphyLens<PaymentMethodTranslation, DateTime>(
        path: PaymentMethodTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(PaymentMethodTranslation root) =>
      root.updatedAt;

  static PaymentMethodTranslation _setUpdatedAt(
    PaymentMethodTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [PaymentMethodTranslation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentMethodTranslationFields.all`.
abstract final class PaymentMethodTranslationFields {
  static const ZorphyField<PaymentMethodTranslation, DateTime> createdAt =
      ZorphyField<PaymentMethodTranslation, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: PaymentMethodTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<PaymentMethodTranslation, String> description =
      ZorphyField<PaymentMethodTranslation, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: PaymentMethodTranslation.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<PaymentMethodTranslation, String> id =
      ZorphyField<PaymentMethodTranslation, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: PaymentMethodTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<PaymentMethodTranslation, LanguageCode>
  languageCode = ZorphyField<PaymentMethodTranslation, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: PaymentMethodTranslation.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<PaymentMethodTranslation, String> name =
      ZorphyField<PaymentMethodTranslation, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: PaymentMethodTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<PaymentMethodTranslation, DateTime> updatedAt =
      ZorphyField<PaymentMethodTranslation, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: PaymentMethodTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<PaymentMethodTranslation, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        description.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static DateTime _getCreatedAt(PaymentMethodTranslation root) =>
      root.createdAt;

  static PaymentMethodTranslation _setCreatedAt(
    PaymentMethodTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static String _getDescription(PaymentMethodTranslation root) =>
      root.description;

  static PaymentMethodTranslation _setDescription(
    PaymentMethodTranslation root,
    String value,
  ) => root.copyWith(description: value);

  static String _getId(PaymentMethodTranslation root) => root.id;

  static PaymentMethodTranslation _setId(
    PaymentMethodTranslation root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(PaymentMethodTranslation root) =>
      root.languageCode;

  static PaymentMethodTranslation _setLanguageCode(
    PaymentMethodTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(PaymentMethodTranslation root) => root.name;

  static PaymentMethodTranslation _setName(
    PaymentMethodTranslation root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getUpdatedAt(PaymentMethodTranslation root) =>
      root.updatedAt;

  static PaymentMethodTranslation _setUpdatedAt(
    PaymentMethodTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [PaymentMethodTranslation] (issue #251).
final class _PaymentMethodTranslationDescriptor
    implements
        ZorphySingleKeyDescriptor<PaymentMethodTranslation>,
        ZorphyPatchWireDecodable<PaymentMethodTranslation>,
        ZorphyKeyMapDigestible<PaymentMethodTranslation>,
        ZorphySingleKeyDigestible<PaymentMethodTranslation> {
  const _PaymentMethodTranslationDescriptor._();

  static final List<ZorphyDescriptorField<PaymentMethodTranslation, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PaymentMethodTranslation.createdAtPointer,
    PaymentMethodTranslation.descriptionPointer,
    PaymentMethodTranslation.idPointer,
    PaymentMethodTranslation.languageCodePointer,
    PaymentMethodTranslation.namePointer,
    PaymentMethodTranslation.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PaymentMethodTranslation.createdAtPointer,
    PaymentMethodTranslation.descriptionPointer,
    PaymentMethodTranslation.idPointer,
    PaymentMethodTranslation.languageCodePointer,
    PaymentMethodTranslation.namePointer,
    PaymentMethodTranslation.updatedAtPointer,
  ];

  String get typeName {
    return 'PaymentMethodTranslation';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<PaymentMethodTranslation, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<PaymentMethodTranslation, Object?>
  get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(PaymentMethodTranslation entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(PaymentMethodTranslation entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'PaymentMethodTranslation',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(PaymentMethodTranslation entity) {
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

  Object? keyComponent(PaymentMethodTranslation entity, String field) {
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
          path: PaymentMethodTranslation.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'PaymentMethodTranslation',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<PaymentMethodTranslation, Object?>> get fields {
    return [
      ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<PaymentMethodTranslation, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<PaymentMethodTranslation>> get indexes {
    return const <ZorphyIndex<PaymentMethodTranslation>>[];
  }

  ZorphyPatch<PaymentMethodTranslation> diff(
    PaymentMethodTranslation previous,
    PaymentMethodTranslation next,
  ) {
    return PaymentMethodTranslationPatch.diff(previous, next);
  }

  PaymentMethodTranslation applyPatch(
    PaymentMethodTranslation entity,
    ZorphyPatch<PaymentMethodTranslation> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(PaymentMethodTranslation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PaymentMethodTranslation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PaymentMethodTranslation.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<PaymentMethodTranslation>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return PaymentMethodTranslationPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<PaymentMethodTranslation>>>(
          (value) => BoundaryOk<ZorphyPatch<PaymentMethodTranslation>>(value),
          (error) => BoundaryErr<ZorphyPatch<PaymentMethodTranslation>>(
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

  Object principalKeyOf(PaymentMethodTranslation entity) {
    return entity.id;
  }

  ZorphyDescriptorField<PaymentMethodTranslation, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<PaymentMethodTranslation> a,
    ZorphyPatch<PaymentMethodTranslation> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<PaymentMethodTranslation> composePatches(
    ZorphyPatch<PaymentMethodTranslation> base,
    ZorphyPatch<PaymentMethodTranslation> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<PaymentMethodTranslation, Object?>?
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
