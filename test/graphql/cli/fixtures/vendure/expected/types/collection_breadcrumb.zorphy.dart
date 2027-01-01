// dart format width=80
part of 'collection_breadcrumb.dart';

// ignore_for_file: type=lint
final class CollectionBreadcrumb
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const CollectionBreadcrumb.fromTrusted({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;

  final String name;

  final String slug;

  static const CollectionBreadcrumbLenses lenses = CollectionBreadcrumbLenses();

  static const ZorphySingleKeyDescriptor<CollectionBreadcrumb> descriptor =
      _CollectionBreadcrumbDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  CollectionBreadcrumbCopyWith get copyWith =>
      _CollectionBreadcrumbCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionBreadcrumb &&
        this.id == other.id &&
        this.name == other.name &&
        this.slug == other.slug;
  }

  @override
  int get hashCode => Object.hashAll([id, name, slug]);

  @override
  String toString() =>
      'CollectionBreadcrumb(id: ${id}, name: ${name}, slug: ${slug})';

  String get principalKey => id;

  static ZorphyBoundaryResult<CollectionBreadcrumb> fromWire(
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
      return BoundaryErr<CollectionBreadcrumb>(
        targetType: 'CollectionBreadcrumb',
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
        if (!<String>{'id', 'name', 'slug'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<CollectionBreadcrumb>(
        targetType: 'CollectionBreadcrumb',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionBreadcrumb>(
      CollectionBreadcrumb.fromTrusted(id: _id!, name: _name!, slug: _slug!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CollectionBreadcrumb',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['slug'] = this.slug;
    return map;
  }

  static ZorphyBoundaryResult<CollectionBreadcrumb> fromJson(
    Map<String, dynamic> json,
  ) {
    return CollectionBreadcrumb.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CollectionBreadcrumb].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CollectionBreadcrumb, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<CollectionBreadcrumb, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<CollectionBreadcrumb, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      slugPointer => ZorphyLens<CollectionBreadcrumb, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionBreadcrumbCopyWith {
  CollectionBreadcrumb call({String? id, String? name, String? slug});
}

final class _CollectionBreadcrumbCopyWith
    implements CollectionBreadcrumbCopyWith {
  const _CollectionBreadcrumbCopyWith(this._value);

  final CollectionBreadcrumb _value;

  @override
  CollectionBreadcrumb call({Object? id, Object? name, Object? slug}) {
    _value;
    return CollectionBreadcrumb.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      slug: slug == null ? _value.slug : slug as String,
    );
  }
}

final class CollectionBreadcrumbPatch
    implements ZorphyPatch<CollectionBreadcrumb> {
  CollectionBreadcrumbPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<String> slug = const PatchValue.unchanged(),
  }) : id = id,
       name = name,
       slug = slug;

  final PatchValue<String> id;

  final PatchValue<String> name;

  final PatchValue<String> slug;

  CollectionBreadcrumbPatch withId(String value) {
    return CollectionBreadcrumbPatch(
      id: PatchValue.set(value),
      name: this.name,
      slug: this.slug,
    );
  }

  CollectionBreadcrumbPatch withName(String value) {
    return CollectionBreadcrumbPatch(
      id: this.id,
      name: PatchValue.set(value),
      slug: this.slug,
    );
  }

  CollectionBreadcrumbPatch withSlug(String value) {
    return CollectionBreadcrumbPatch(
      id: this.id,
      name: this.name,
      slug: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged && name.isUnchanged && slug.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CollectionBreadcrumb.idPointer
            : '${CollectionBreadcrumb.idPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CollectionBreadcrumb.namePointer
            : '${CollectionBreadcrumb.namePointer}$pointer',
      );
    }
    for (final pointer in this.slug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CollectionBreadcrumb.slugPointer
            : '${CollectionBreadcrumb.slugPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CollectionBreadcrumb apply(covariant CollectionBreadcrumb target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      slug: this.slug.isUnchanged ? target.slug : this.slug.valueOrNull,
    );
  }

  @override
  CollectionBreadcrumbPatch compose(ZorphyPatch<CollectionBreadcrumb> next) {
    if (next.isEmpty) return this;
    if (next is! CollectionBreadcrumbPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CollectionBreadcrumbPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CollectionBreadcrumbPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      name: next.name.isUnchanged ? this.name : next.name,
      slug: next.slug.isUnchanged ? this.slug : next.slug,
    );
  }

  @override
  CollectionBreadcrumbPatch invert(CollectionBreadcrumb before) {
    return CollectionBreadcrumbPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      slug: this.slug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slug),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.slug.isSet) wire['slug'] = this.slug.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CollectionBreadcrumb',
      'patchKind': 'CollectionBreadcrumb',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CollectionBreadcrumbPatch diff(
    CollectionBreadcrumb previous,
    CollectionBreadcrumb next,
  ) {
    if (identical(previous, next)) return CollectionBreadcrumbPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_slug = previous.slug != next.slug
        ? PatchValue<String>.set(next.slug)
        : const PatchValue<String>.unchanged();
    return CollectionBreadcrumbPatch(
      id: patch_id,
      name: patch_name,
      slug: patch_slug,
    );
  }

  static ZorphyBoundaryResult<CollectionBreadcrumbPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    if (violations.isNotEmpty) {
      return BoundaryErr<CollectionBreadcrumbPatch>(
        targetType: 'CollectionBreadcrumbPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionBreadcrumbPatch>(
      CollectionBreadcrumbPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        slug: slugValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class CollectionBreadcrumbMockData {
  CollectionBreadcrumbMockData._();

  static CollectionBreadcrumb single({int seed = 0, int depth = 0}) {
    return CollectionBreadcrumb.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      slug: 'slug-${seed}',
    );
  }

  static CollectionBreadcrumb? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CollectionBreadcrumb> list({int count = 10}) {
    return List<CollectionBreadcrumb>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static CollectionBreadcrumbPatch samplePatch() {
    var patch = CollectionBreadcrumbPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withSlug('slug-${0}');
    return patch;
  }
}

class CollectionBreadcrumbWireFixtures {
  CollectionBreadcrumbWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CollectionBreadcrumbMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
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

/// Typed lenses over [CollectionBreadcrumb] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CollectionBreadcrumb.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionBreadcrumbLenses {
  const CollectionBreadcrumbLenses();

  ZorphyLens<CollectionBreadcrumb, String> get id =>
      const ZorphyLens<CollectionBreadcrumb, String>(
        path: CollectionBreadcrumb.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(CollectionBreadcrumb root) => root.id;

  static CollectionBreadcrumb _setId(CollectionBreadcrumb root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<CollectionBreadcrumb, String> get name =>
      const ZorphyLens<CollectionBreadcrumb, String>(
        path: CollectionBreadcrumb.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(CollectionBreadcrumb root) => root.name;

  static CollectionBreadcrumb _setName(
    CollectionBreadcrumb root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<CollectionBreadcrumb, String> get slug =>
      const ZorphyLens<CollectionBreadcrumb, String>(
        path: CollectionBreadcrumb.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(CollectionBreadcrumb root) => root.slug;

  static CollectionBreadcrumb _setSlug(
    CollectionBreadcrumb root,
    String value,
  ) => root.copyWith(slug: value);
}

/// Typed field descriptors over [CollectionBreadcrumb] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionBreadcrumbFields.all`.
abstract final class CollectionBreadcrumbFields {
  static const ZorphyField<CollectionBreadcrumb, String> id =
      ZorphyField<CollectionBreadcrumb, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: CollectionBreadcrumb.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CollectionBreadcrumb, String> name =
      ZorphyField<CollectionBreadcrumb, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: CollectionBreadcrumb.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<CollectionBreadcrumb, String> slug =
      ZorphyField<CollectionBreadcrumb, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: CollectionBreadcrumb.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static final List<ZorphyField<CollectionBreadcrumb, Object?>> all =
      List.unmodifiable([id.asObject, name.asObject, slug.asObject]);

  static String _getId(CollectionBreadcrumb root) => root.id;

  static CollectionBreadcrumb _setId(CollectionBreadcrumb root, String value) =>
      root.copyWith(id: value);

  static String _getName(CollectionBreadcrumb root) => root.name;

  static CollectionBreadcrumb _setName(
    CollectionBreadcrumb root,
    String value,
  ) => root.copyWith(name: value);

  static String _getSlug(CollectionBreadcrumb root) => root.slug;

  static CollectionBreadcrumb _setSlug(
    CollectionBreadcrumb root,
    String value,
  ) => root.copyWith(slug: value);
}

/// The reflection-free descriptor for [CollectionBreadcrumb] (issue #251).
final class _CollectionBreadcrumbDescriptor
    implements
        ZorphySingleKeyDescriptor<CollectionBreadcrumb>,
        ZorphyPatchWireDecodable<CollectionBreadcrumb>,
        ZorphyKeyMapDigestible<CollectionBreadcrumb>,
        ZorphySingleKeyDigestible<CollectionBreadcrumb> {
  const _CollectionBreadcrumbDescriptor._();

  static final List<ZorphyDescriptorField<CollectionBreadcrumb, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CollectionBreadcrumb, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<CollectionBreadcrumb, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<CollectionBreadcrumb, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CollectionBreadcrumb.idPointer,
    CollectionBreadcrumb.namePointer,
    CollectionBreadcrumb.slugPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CollectionBreadcrumb.idPointer,
    CollectionBreadcrumb.namePointer,
    CollectionBreadcrumb.slugPointer,
  ];

  String get typeName {
    return 'CollectionBreadcrumb';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<CollectionBreadcrumb, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<CollectionBreadcrumb, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<CollectionBreadcrumb, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(CollectionBreadcrumb entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(CollectionBreadcrumb entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CollectionBreadcrumb',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CollectionBreadcrumb entity) {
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

  Object? keyComponent(CollectionBreadcrumb entity, String field) {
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
          path: CollectionBreadcrumb.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CollectionBreadcrumb',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<CollectionBreadcrumb, Object?>> get fields {
    return [
      ZorphyDescriptorField<CollectionBreadcrumb, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<CollectionBreadcrumb, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<CollectionBreadcrumb, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
    ];
  }

  List<ZorphyIndex<CollectionBreadcrumb>> get indexes {
    return const <ZorphyIndex<CollectionBreadcrumb>>[];
  }

  ZorphyPatch<CollectionBreadcrumb> diff(
    CollectionBreadcrumb previous,
    CollectionBreadcrumb next,
  ) {
    return CollectionBreadcrumbPatch.diff(previous, next);
  }

  CollectionBreadcrumb applyPatch(
    CollectionBreadcrumb entity,
    ZorphyPatch<CollectionBreadcrumb> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CollectionBreadcrumb entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CollectionBreadcrumb> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CollectionBreadcrumb.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CollectionBreadcrumb>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CollectionBreadcrumbPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CollectionBreadcrumb>>>(
          (value) => BoundaryOk<ZorphyPatch<CollectionBreadcrumb>>(value),
          (error) => BoundaryErr<ZorphyPatch<CollectionBreadcrumb>>(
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

  Object principalKeyOf(CollectionBreadcrumb entity) {
    return entity.id;
  }

  ZorphyDescriptorField<CollectionBreadcrumb, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CollectionBreadcrumb> a,
    ZorphyPatch<CollectionBreadcrumb> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<CollectionBreadcrumb> composePatches(
    ZorphyPatch<CollectionBreadcrumb> base,
    ZorphyPatch<CollectionBreadcrumb> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<CollectionBreadcrumb, Object?>?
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
