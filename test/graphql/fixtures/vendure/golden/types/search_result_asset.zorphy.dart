// dart format width=80
part of 'search_result_asset.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class SearchResultAsset
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const SearchResultAsset.fromTrusted({
    this.focalPoint,
    required this.id,
    required this.preview,
  });

  final Coordinate? focalPoint;

  final String id;

  final String preview;

  static const SearchResultAssetLenses lenses = SearchResultAssetLenses();

  static const ZorphySingleKeyDescriptor<SearchResultAsset> descriptor =
      _SearchResultAssetDescriptor._();

  static const String focalPointPointer = '/focalPoint';

  static const String idPointer = '/id';

  static const String previewPointer = '/preview';

  SearchResultAssetCopyWith get copyWith => _SearchResultAssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResultAsset &&
        this.focalPoint == other.focalPoint &&
        this.id == other.id &&
        this.preview == other.preview;
  }

  @override
  int get hashCode => Object.hashAll([focalPoint, id, preview]);

  @override
  String toString() =>
      'SearchResultAsset(focalPoint: ${focalPoint}, id: ${id}, preview: ${preview})';

  String get principalKey => id;

  static ZorphyBoundaryResult<SearchResultAsset> fromWire(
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
      return BoundaryErr<SearchResultAsset>(
        targetType: 'SearchResultAsset',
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
        if (!<String>{'focalPoint', 'id', 'preview'}.contains(key)) {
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
    final Object? raw_focalPoint = rawMap['focalPoint'];
    Coordinate? _focalPoint;
    if (raw_focalPoint != null) {
      final map_focalPoint = _boundaryObject(
        raw_focalPoint,
        focalPointPointer,
        violations,
      );
      if (map_focalPoint != null) {
        Coordinate.fromWire(
          map_focalPoint,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _focalPoint = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, focalPointPointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_preview = rawMap['preview'];
    final String? _preview = _boundaryAs<String>(
      raw_preview,
      previewPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchResultAsset>(
        targetType: 'SearchResultAsset',
        violations: violations,
      );
    }
    return BoundaryOk<SearchResultAsset>(
      SearchResultAsset.fromTrusted(
        focalPoint: _focalPoint,
        id: _id!,
        preview: _preview!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchResultAsset',
      );
    }
    final map = <String, Object?>{};
    final _focalPoint = this.focalPoint;
    if (_focalPoint != null) {
      map['focalPoint'] = _focalPoint.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['id'] = this.id;
    map['preview'] = this.preview;
    return map;
  }

  static ZorphyBoundaryResult<SearchResultAsset> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchResultAsset.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchResultAsset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchResultAsset, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      focalPointPointer => ZorphyLens<SearchResultAsset, Object?>(
        path: focalPointPointer,
        get: (root) => root.focalPoint,
        set: (root, value) => root.copyWith(focalPoint: value as Coordinate?),
      ),
      idPointer => ZorphyLens<SearchResultAsset, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      previewPointer => ZorphyLens<SearchResultAsset, Object?>(
        path: previewPointer,
        get: (root) => root.preview,
        set: (root, value) => root.copyWith(preview: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchResultAssetCopyWith {
  SearchResultAsset call({
    Object? focalPoint = _sentinel,
    String? id,
    String? preview,
  });
}

final class _SearchResultAssetCopyWith implements SearchResultAssetCopyWith {
  const _SearchResultAssetCopyWith(this._value);

  final SearchResultAsset _value;

  @override
  SearchResultAsset call({
    Object? focalPoint = _sentinel,
    Object? id,
    Object? preview,
  }) {
    _value;
    return SearchResultAsset.fromTrusted(
      focalPoint: _zorphyCopyWithIdentical(focalPoint, _sentinel)
          ? _value.focalPoint
          : focalPoint as Coordinate?,
      id: id == null ? _value.id : id as String,
      preview: preview == null ? _value.preview : preview as String,
    );
  }
}

final class SearchResultAssetPatch implements ZorphyPatch<SearchResultAsset> {
  SearchResultAssetPatch({
    PatchValue<Coordinate?> focalPoint = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> preview = const PatchValue.unchanged(),
  }) : focalPoint = focalPoint,
       id = id,
       preview = preview;

  final PatchValue<Coordinate?> focalPoint;

  final PatchValue<String> id;

  final PatchValue<String> preview;

  SearchResultAssetPatch withFocalPoint(Coordinate? value) {
    return SearchResultAssetPatch(
      focalPoint: PatchValue.set(value),
      id: this.id,
      preview: this.preview,
    );
  }

  SearchResultAssetPatch withId(String value) {
    return SearchResultAssetPatch(
      focalPoint: this.focalPoint,
      id: PatchValue.set(value),
      preview: this.preview,
    );
  }

  SearchResultAssetPatch withPreview(String value) {
    return SearchResultAssetPatch(
      focalPoint: this.focalPoint,
      id: this.id,
      preview: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return focalPoint.isUnchanged && id.isUnchanged && preview.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.focalPoint.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SearchResultAsset.focalPointPointer
            : '${SearchResultAsset.focalPointPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SearchResultAsset.idPointer
            : '${SearchResultAsset.idPointer}$pointer',
      );
    }
    for (final pointer in this.preview.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SearchResultAsset.previewPointer
            : '${SearchResultAsset.previewPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  SearchResultAsset apply(covariant SearchResultAsset target) {
    if (isEmpty) return target;
    return target.copyWith(
      focalPoint: this.focalPoint.isUnchanged
          ? target.focalPoint
          : this.focalPoint.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      preview: this.preview.isUnchanged
          ? target.preview
          : this.preview.valueOrNull,
    );
  }

  @override
  SearchResultAssetPatch compose(ZorphyPatch<SearchResultAsset> next) {
    if (next.isEmpty) return this;
    if (next is! SearchResultAssetPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'SearchResultAssetPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return SearchResultAssetPatch(
      focalPoint: next.focalPoint.isUnchanged
          ? this.focalPoint
          : next.focalPoint,
      id: next.id.isUnchanged ? this.id : next.id,
      preview: next.preview.isUnchanged ? this.preview : next.preview,
    );
  }

  @override
  SearchResultAssetPatch invert(SearchResultAsset before) {
    return SearchResultAssetPatch(
      focalPoint: this.focalPoint.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.focalPoint),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      preview: this.preview.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.preview),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.focalPoint.isSet)
      wire['focalPoint'] = this.focalPoint.valueOrNull?.toWire();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.preview.isSet) wire['preview'] = this.preview.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'SearchResultAsset',
      'patchKind': 'SearchResultAsset',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static SearchResultAssetPatch diff(
    SearchResultAsset previous,
    SearchResultAsset next,
  ) {
    if (identical(previous, next)) return SearchResultAssetPatch();
    final patch_focalPoint = previous.focalPoint != next.focalPoint
        ? PatchValue<Coordinate?>.set(next.focalPoint)
        : const PatchValue<Coordinate?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_preview = previous.preview != next.preview
        ? PatchValue<String>.set(next.preview)
        : const PatchValue<String>.unchanged();
    return SearchResultAssetPatch(
      focalPoint: patch_focalPoint,
      id: patch_id,
      preview: patch_preview,
    );
  }

  static ZorphyBoundaryResult<SearchResultAssetPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<Coordinate?>? focalPointValue;
    if (ops != null && ops.containsKey('focalPoint')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['focalPoint'],
        '$prefix/focalPoint',
        violations,
      );
      focalPointValue = (() {
        if (rawValue == null) return PatchValue<Coordinate?>.set(null);
        final focalPointDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/focalPoint',
            violations,
          );
          return map == null
              ? null
              : Coordinate.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Coordinate?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/focalPoint',
                    ),
                  );
                  return null;
                });
        })();
        return focalPointDecoded == null
            ? null
            : PatchValue<Coordinate?>.set(focalPointDecoded);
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
    PatchValue<String>? previewValue;
    if (ops != null && ops.containsKey('preview')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['preview'],
        '$prefix/preview',
        violations,
      );
      previewValue = (() {
        final previewDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/preview',
          violations,
        );
        return previewDecoded == null
            ? null
            : PatchValue<String>.set(previewDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchResultAssetPatch>(
        targetType: 'SearchResultAssetPatch',
        violations: violations,
      );
    }
    return BoundaryOk<SearchResultAssetPatch>(
      SearchResultAssetPatch(
        focalPoint:
            focalPointValue ?? const PatchValue<Coordinate?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        preview: previewValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class SearchResultAssetMockData {
  SearchResultAssetMockData._();

  static SearchResultAsset single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchResultAssetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchResultAsset.fromTrusted(
      focalPoint: CoordinateMockData.maybeSingle(seed: seed, depth: depth + 1),
      id: 'id-${seed}',
      preview: 'preview-${seed}',
    );
  }

  static SearchResultAsset? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchResultAsset> list({int count = 10}) {
    return List<SearchResultAsset>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static SearchResultAssetPatch samplePatch() {
    var patch = SearchResultAssetPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withPreview('preview-${0}');
    return patch;
  }
}

class SearchResultAssetWireFixtures {
  SearchResultAssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchResultAssetMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('preview'));
    maps.add(Map<String, Object?>.of(base)..['preview'] = 12345);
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

/// Typed lenses over [SearchResultAsset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchResultAsset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchResultAssetLenses {
  const SearchResultAssetLenses();

  ZorphyLens<SearchResultAsset, Coordinate?> get focalPoint =>
      const ZorphyLens<SearchResultAsset, Coordinate?>(
        path: SearchResultAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static Coordinate? _getFocalPoint(SearchResultAsset root) => root.focalPoint;

  static SearchResultAsset _setFocalPoint(
    SearchResultAsset root,
    Coordinate? value,
  ) => root.copyWith(focalPoint: value);

  ZorphyLens<SearchResultAsset, String> get id =>
      const ZorphyLens<SearchResultAsset, String>(
        path: SearchResultAsset.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(SearchResultAsset root) => root.id;

  static SearchResultAsset _setId(SearchResultAsset root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<SearchResultAsset, String> get preview =>
      const ZorphyLens<SearchResultAsset, String>(
        path: SearchResultAsset.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static String _getPreview(SearchResultAsset root) => root.preview;

  static SearchResultAsset _setPreview(SearchResultAsset root, String value) =>
      root.copyWith(preview: value);
}

/// Typed field descriptors over [SearchResultAsset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchResultAssetFields.all`.
abstract final class SearchResultAssetFields {
  static const ZorphyField<SearchResultAsset, Coordinate?> focalPoint =
      ZorphyField<SearchResultAsset, Coordinate?>(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer: SearchResultAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static const ZorphyField<SearchResultAsset, String> id =
      ZorphyField<SearchResultAsset, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: SearchResultAsset.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<SearchResultAsset, String> preview =
      ZorphyField<SearchResultAsset, String>(
        name: 'preview',
        jsonKey: 'preview',
        pointer: SearchResultAsset.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static final List<ZorphyField<SearchResultAsset, Object?>> all =
      List.unmodifiable([focalPoint.asObject, id.asObject, preview.asObject]);

  static Coordinate? _getFocalPoint(SearchResultAsset root) => root.focalPoint;

  static SearchResultAsset _setFocalPoint(
    SearchResultAsset root,
    Coordinate? value,
  ) => root.copyWith(focalPoint: value);

  static String _getId(SearchResultAsset root) => root.id;

  static SearchResultAsset _setId(SearchResultAsset root, String value) =>
      root.copyWith(id: value);

  static String _getPreview(SearchResultAsset root) => root.preview;

  static SearchResultAsset _setPreview(SearchResultAsset root, String value) =>
      root.copyWith(preview: value);
}

/// The reflection-free descriptor for [SearchResultAsset] (issue #251).
final class _SearchResultAssetDescriptor
    implements
        ZorphySingleKeyDescriptor<SearchResultAsset>,
        ZorphyPatchWireDecodable<SearchResultAsset>,
        ZorphyKeyMapDigestible<SearchResultAsset>,
        ZorphySingleKeyDigestible<SearchResultAsset> {
  const _SearchResultAssetDescriptor._();

  static final List<ZorphyDescriptorField<SearchResultAsset, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchResultAsset, Object?>(
      'focalPoint',
      (entity) => entity.focalPoint,
      (entity, value) => entity.copyWith(focalPoint: value as Coordinate?),
    )),
    (ZorphyDescriptorField<SearchResultAsset, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<SearchResultAsset, Object?>(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchResultAsset.focalPointPointer,
    SearchResultAsset.idPointer,
    SearchResultAsset.previewPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchResultAsset.focalPointPointer,
    SearchResultAsset.idPointer,
    SearchResultAsset.previewPointer,
  ];

  String get typeName {
    return 'SearchResultAsset';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<SearchResultAsset, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<SearchResultAsset, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<SearchResultAsset, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(SearchResultAsset entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(SearchResultAsset entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'SearchResultAsset',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(SearchResultAsset entity) {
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

  Object? keyComponent(SearchResultAsset entity, String field) {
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
          path: SearchResultAsset.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'SearchResultAsset',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<SearchResultAsset, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchResultAsset, Object?>(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(focalPoint: value as Coordinate?),
      ),
      ZorphyDescriptorField<SearchResultAsset, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<SearchResultAsset, Object?>(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
    ];
  }

  List<ZorphyIndex<SearchResultAsset>> get indexes {
    return const <ZorphyIndex<SearchResultAsset>>[];
  }

  ZorphyPatch<SearchResultAsset> diff(
    SearchResultAsset previous,
    SearchResultAsset next,
  ) {
    return SearchResultAssetPatch.diff(previous, next);
  }

  SearchResultAsset applyPatch(
    SearchResultAsset entity,
    ZorphyPatch<SearchResultAsset> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(SearchResultAsset entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchResultAsset> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchResultAsset.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<SearchResultAsset>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return SearchResultAssetPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<SearchResultAsset>>>(
          (value) => BoundaryOk<ZorphyPatch<SearchResultAsset>>(value),
          (error) => BoundaryErr<ZorphyPatch<SearchResultAsset>>(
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

  Object principalKeyOf(SearchResultAsset entity) {
    return entity.id;
  }

  ZorphyDescriptorField<SearchResultAsset, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<SearchResultAsset> a,
    ZorphyPatch<SearchResultAsset> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<SearchResultAsset> composePatches(
    ZorphyPatch<SearchResultAsset> base,
    ZorphyPatch<SearchResultAsset> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<SearchResultAsset, Object?>?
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
