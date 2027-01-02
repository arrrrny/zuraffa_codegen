// dart format width=80
part of 'product_translation.dart';

// ignore_for_file: type=lint
final class ProductTranslation
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const ProductTranslation.fromTrusted({
    required this.createdAt,
    required this.description,
    required this.id,
    required this.languageCode,
    required this.name,
    required this.slug,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final String description;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final String slug;

  final DateTime updatedAt;

  static const ProductTranslationLenses lenses = ProductTranslationLenses();

  static const ZorphySingleKeyDescriptor<ProductTranslation> descriptor =
      _ProductTranslationDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  static const String updatedAtPointer = '/updatedAt';

  ProductTranslationCopyWith get copyWith => _ProductTranslationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductTranslation &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.slug == other.slug &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    description,
    id,
    languageCode,
    name,
    slug,
    updatedAt,
  ]);

  @override
  String toString() =>
      'ProductTranslation(createdAt: ${createdAt}, description: ${description}, id: ${id}, languageCode: ${languageCode}, name: ${name}, slug: ${slug}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ProductTranslation> fromWire(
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
      return BoundaryErr<ProductTranslation>(
        targetType: 'ProductTranslation',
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
          'slug',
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
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductTranslation>(
        targetType: 'ProductTranslation',
        violations: violations,
      );
    }
    return BoundaryOk<ProductTranslation>(
      ProductTranslation.fromTrusted(
        createdAt: _createdAt!,
        description: _description!,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        slug: _slug!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductTranslation',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['description'] = this.description;
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['slug'] = this.slug;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ProductTranslation> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductTranslation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductTranslation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductTranslation, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<ProductTranslation, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      descriptionPointer => ZorphyLens<ProductTranslation, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      idPointer => ZorphyLens<ProductTranslation, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<ProductTranslation, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<ProductTranslation, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      slugPointer => ZorphyLens<ProductTranslation, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      updatedAtPointer => ZorphyLens<ProductTranslation, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductTranslationCopyWith {
  ProductTranslation call({
    DateTime? createdAt,
    String? description,
    String? id,
    LanguageCode? languageCode,
    String? name,
    String? slug,
    DateTime? updatedAt,
  });
}

final class _ProductTranslationCopyWith implements ProductTranslationCopyWith {
  const _ProductTranslationCopyWith(this._value);

  final ProductTranslation _value;

  @override
  ProductTranslation call({
    Object? createdAt,
    Object? description,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? slug,
    Object? updatedAt,
  }) {
    _value;
    return ProductTranslation.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      description: description == null
          ? _value.description
          : description as String,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      slug: slug == null ? _value.slug : slug as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ProductTranslationPatch implements ZorphyPatch<ProductTranslation> {
  ProductTranslationPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<String> slug = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       description = description,
       id = id,
       languageCode = languageCode,
       name = name,
       slug = slug,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> description;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<String> slug;

  final PatchValue<DateTime> updatedAt;

  ProductTranslationPatch withCreatedAt(DateTime value) {
    return ProductTranslationPatch(
      createdAt: PatchValue.set(value),
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      slug: this.slug,
      updatedAt: this.updatedAt,
    );
  }

  ProductTranslationPatch withDescription(String value) {
    return ProductTranslationPatch(
      createdAt: this.createdAt,
      description: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      slug: this.slug,
      updatedAt: this.updatedAt,
    );
  }

  ProductTranslationPatch withId(String value) {
    return ProductTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      slug: this.slug,
      updatedAt: this.updatedAt,
    );
  }

  ProductTranslationPatch withLanguageCode(LanguageCode value) {
    return ProductTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      slug: this.slug,
      updatedAt: this.updatedAt,
    );
  }

  ProductTranslationPatch withName(String value) {
    return ProductTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      slug: this.slug,
      updatedAt: this.updatedAt,
    );
  }

  ProductTranslationPatch withSlug(String value) {
    return ProductTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      slug: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ProductTranslationPatch withUpdatedAt(DateTime value) {
    return ProductTranslationPatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      slug: this.slug,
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
        slug.isUnchanged &&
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
            ? ProductTranslation.createdAtPointer
            : '${ProductTranslation.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductTranslation.descriptionPointer
            : '${ProductTranslation.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductTranslation.idPointer
            : '${ProductTranslation.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductTranslation.languageCodePointer
            : '${ProductTranslation.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductTranslation.namePointer
            : '${ProductTranslation.namePointer}$pointer',
      );
    }
    for (final pointer in this.slug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductTranslation.slugPointer
            : '${ProductTranslation.slugPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductTranslation.updatedAtPointer
            : '${ProductTranslation.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProductTranslation apply(covariant ProductTranslation target) {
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
      slug: this.slug.isUnchanged ? target.slug : this.slug.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  ProductTranslationPatch compose(ZorphyPatch<ProductTranslation> next) {
    if (next.isEmpty) return this;
    if (next is! ProductTranslationPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductTranslationPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductTranslationPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      slug: next.slug.isUnchanged ? this.slug : next.slug,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  ProductTranslationPatch invert(ProductTranslation before) {
    return ProductTranslationPatch(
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
      slug: this.slug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slug),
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
    if (this.slug.isSet) wire['slug'] = this.slug.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProductTranslation',
      'patchKind': 'ProductTranslation',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductTranslationPatch diff(
    ProductTranslation previous,
    ProductTranslation next,
  ) {
    if (identical(previous, next)) return ProductTranslationPatch();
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
    final patch_slug = previous.slug != next.slug
        ? PatchValue<String>.set(next.slug)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ProductTranslationPatch(
      createdAt: patch_createdAt,
      description: patch_description,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      slug: patch_slug,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ProductTranslationPatch> fromWire(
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
    PatchValue<String>? slugValue;
    if (ops != null && ops.containsKey('slug')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['slug'],
        '$prefix/slug',
        violations,
      );
      slugValue = (() {
        final slugDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/slug',
          violations,
        );
        return slugDecoded == null ? null : PatchValue<String>.set(slugDecoded);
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
      return BoundaryErr<ProductTranslationPatch>(
        targetType: 'ProductTranslationPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductTranslationPatch>(
      ProductTranslationPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        slug: slugValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ProductTranslationMockData {
  ProductTranslationMockData._();

  static ProductTranslation single({int seed = 0, int depth = 0}) {
    return ProductTranslation.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      slug: 'slug-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static ProductTranslation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductTranslation> list({int count = 10}) {
    return List<ProductTranslation>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static ProductTranslationPatch samplePatch() {
    var patch = ProductTranslationPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withSlug('slug-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class ProductTranslationWireFixtures {
  ProductTranslationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductTranslationMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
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

/// Typed lenses over [ProductTranslation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductTranslation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductTranslationLenses {
  const ProductTranslationLenses();

  ZorphyLens<ProductTranslation, DateTime> get createdAt =>
      const ZorphyLens<ProductTranslation, DateTime>(
        path: ProductTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ProductTranslation root) => root.createdAt;

  static ProductTranslation _setCreatedAt(
    ProductTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ProductTranslation, String> get description =>
      const ZorphyLens<ProductTranslation, String>(
        path: ProductTranslation.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(ProductTranslation root) => root.description;

  static ProductTranslation _setDescription(
    ProductTranslation root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<ProductTranslation, String> get id =>
      const ZorphyLens<ProductTranslation, String>(
        path: ProductTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ProductTranslation root) => root.id;

  static ProductTranslation _setId(ProductTranslation root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ProductTranslation, LanguageCode> get languageCode =>
      const ZorphyLens<ProductTranslation, LanguageCode>(
        path: ProductTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(ProductTranslation root) =>
      root.languageCode;

  static ProductTranslation _setLanguageCode(
    ProductTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ProductTranslation, String> get name =>
      const ZorphyLens<ProductTranslation, String>(
        path: ProductTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ProductTranslation root) => root.name;

  static ProductTranslation _setName(ProductTranslation root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ProductTranslation, String> get slug =>
      const ZorphyLens<ProductTranslation, String>(
        path: ProductTranslation.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(ProductTranslation root) => root.slug;

  static ProductTranslation _setSlug(ProductTranslation root, String value) =>
      root.copyWith(slug: value);

  ZorphyLens<ProductTranslation, DateTime> get updatedAt =>
      const ZorphyLens<ProductTranslation, DateTime>(
        path: ProductTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ProductTranslation root) => root.updatedAt;

  static ProductTranslation _setUpdatedAt(
    ProductTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductTranslation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductTranslationFields.all`.
abstract final class ProductTranslationFields {
  static const ZorphyField<ProductTranslation, DateTime> createdAt =
      ZorphyField<ProductTranslation, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductTranslation, String> description =
      ZorphyField<ProductTranslation, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: ProductTranslation.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ProductTranslation, String> id =
      ZorphyField<ProductTranslation, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductTranslation, LanguageCode> languageCode =
      ZorphyField<ProductTranslation, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: ProductTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<ProductTranslation, String> name =
      ZorphyField<ProductTranslation, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductTranslation, String> slug =
      ZorphyField<ProductTranslation, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: ProductTranslation.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<ProductTranslation, DateTime> updatedAt =
      ZorphyField<ProductTranslation, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ProductTranslation, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        description.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        slug.asObject,
        updatedAt.asObject,
      ]);

  static DateTime _getCreatedAt(ProductTranslation root) => root.createdAt;

  static ProductTranslation _setCreatedAt(
    ProductTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static String _getDescription(ProductTranslation root) => root.description;

  static ProductTranslation _setDescription(
    ProductTranslation root,
    String value,
  ) => root.copyWith(description: value);

  static String _getId(ProductTranslation root) => root.id;

  static ProductTranslation _setId(ProductTranslation root, String value) =>
      root.copyWith(id: value);

  static LanguageCode _getLanguageCode(ProductTranslation root) =>
      root.languageCode;

  static ProductTranslation _setLanguageCode(
    ProductTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(ProductTranslation root) => root.name;

  static ProductTranslation _setName(ProductTranslation root, String value) =>
      root.copyWith(name: value);

  static String _getSlug(ProductTranslation root) => root.slug;

  static ProductTranslation _setSlug(ProductTranslation root, String value) =>
      root.copyWith(slug: value);

  static DateTime _getUpdatedAt(ProductTranslation root) => root.updatedAt;

  static ProductTranslation _setUpdatedAt(
    ProductTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [ProductTranslation] (issue #251).
final class _ProductTranslationDescriptor
    implements
        ZorphySingleKeyDescriptor<ProductTranslation>,
        ZorphyPatchWireDecodable<ProductTranslation>,
        ZorphyKeyMapDigestible<ProductTranslation>,
        ZorphySingleKeyDigestible<ProductTranslation> {
  const _ProductTranslationDescriptor._();

  static final List<ZorphyDescriptorField<ProductTranslation, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductTranslation, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ProductTranslation, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<ProductTranslation, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ProductTranslation, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<ProductTranslation, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ProductTranslation, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
    (ZorphyDescriptorField<ProductTranslation, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductTranslation.createdAtPointer,
    ProductTranslation.descriptionPointer,
    ProductTranslation.idPointer,
    ProductTranslation.languageCodePointer,
    ProductTranslation.namePointer,
    ProductTranslation.slugPointer,
    ProductTranslation.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductTranslation.createdAtPointer,
    ProductTranslation.descriptionPointer,
    ProductTranslation.idPointer,
    ProductTranslation.languageCodePointer,
    ProductTranslation.namePointer,
    ProductTranslation.slugPointer,
    ProductTranslation.updatedAtPointer,
  ];

  String get typeName {
    return 'ProductTranslation';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ProductTranslation, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ProductTranslation, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ProductTranslation entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ProductTranslation entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProductTranslation',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProductTranslation entity) {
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

  Object? keyComponent(ProductTranslation entity, String field) {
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
          path: ProductTranslation.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProductTranslation',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ProductTranslation, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      ZorphyDescriptorField<ProductTranslation, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ProductTranslation>> get indexes {
    return const <ZorphyIndex<ProductTranslation>>[];
  }

  ZorphyPatch<ProductTranslation> diff(
    ProductTranslation previous,
    ProductTranslation next,
  ) {
    return ProductTranslationPatch.diff(previous, next);
  }

  ProductTranslation applyPatch(
    ProductTranslation entity,
    ZorphyPatch<ProductTranslation> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProductTranslation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductTranslation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductTranslation.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProductTranslation>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductTranslationPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProductTranslation>>>(
          (value) => BoundaryOk<ZorphyPatch<ProductTranslation>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProductTranslation>>(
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

  Object principalKeyOf(ProductTranslation entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ProductTranslation, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProductTranslation> a,
    ZorphyPatch<ProductTranslation> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ProductTranslation> composePatches(
    ZorphyPatch<ProductTranslation> base,
    ZorphyPatch<ProductTranslation> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ProductTranslation, Object?>?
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
