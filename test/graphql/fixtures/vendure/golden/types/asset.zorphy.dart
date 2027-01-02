// dart format width=80
part of 'asset.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Asset
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Asset.fromTrusted({
    required this.createdAt,
    this.customFields,
    required this.fileSize,
    this.focalPoint,
    required this.height,
    required this.id,
    required this.mimeType,
    required this.name,
    required this.preview,
    required this.source,
    required List<Tag> tags,
    required this.type,
    required this.updatedAt,
    required this.width,
  }) : tags = List<Tag>.unmodifiable(tags);

  final DateTime createdAt;

  final Object? customFields;

  final int fileSize;

  final Coordinate? focalPoint;

  final int height;

  final String id;

  final String mimeType;

  final String name;

  final String preview;

  final String source;

  final List<Tag> tags;

  final AssetType type;

  final DateTime updatedAt;

  final int width;

  static const AssetLenses lenses = AssetLenses();

  static const ZorphySingleKeyDescriptor<Asset> descriptor =
      _AssetDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String fileSizePointer = '/fileSize';

  static const String focalPointPointer = '/focalPoint';

  static const String heightPointer = '/height';

  static const String idPointer = '/id';

  static const String mimeTypePointer = '/mimeType';

  static const String namePointer = '/name';

  static const String previewPointer = '/preview';

  static const String sourcePointer = '/source';

  static const String tagsPointer = '/tags';

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  static const String widthPointer = '/width';

  AssetCopyWith get copyWith => _AssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Asset &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.fileSize == other.fileSize &&
        this.focalPoint == other.focalPoint &&
        this.height == other.height &&
        this.id == other.id &&
        this.mimeType == other.mimeType &&
        this.name == other.name &&
        this.preview == other.preview &&
        this.source == other.source &&
        ZorphyCollections.equals(this.tags, other.tags) &&
        this.type == other.type &&
        this.updatedAt == other.updatedAt &&
        this.width == other.width;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    customFields,
    fileSize,
    focalPoint,
    height,
    id,
    mimeType,
    name,
    preview,
    source,
    ZorphyCollections.hash(tags),
    type,
    updatedAt,
    width,
  ]);

  @override
  String toString() =>
      'Asset(createdAt: ${createdAt}, customFields: ${customFields}, fileSize: ${fileSize}, focalPoint: ${focalPoint}, height: ${height}, id: ${id}, mimeType: ${mimeType}, name: ${name}, preview: ${preview}, source: ${source}, tags: ${tags}, type: ${type}, updatedAt: ${updatedAt}, width: ${width})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Asset> fromWire(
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
      return BoundaryErr<Asset>(
        targetType: 'Asset',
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
          'customFields',
          'fileSize',
          'focalPoint',
          'height',
          'id',
          'mimeType',
          'name',
          'preview',
          'source',
          'tags',
          'type',
          'updatedAt',
          'width',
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
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_fileSize = rawMap['fileSize'];
    final int? _fileSize = _boundaryAs<int>(
      raw_fileSize,
      fileSizePointer,
      violations,
    );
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
    final Object? raw_height = rawMap['height'];
    final int? _height = _boundaryAs<int>(
      raw_height,
      heightPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_mimeType = rawMap['mimeType'];
    final String? _mimeType = _boundaryAs<String>(
      raw_mimeType,
      mimeTypePointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_preview = rawMap['preview'];
    final String? _preview = _boundaryAs<String>(
      raw_preview,
      previewPointer,
      violations,
    );
    final Object? raw_source = rawMap['source'];
    final String? _source = _boundaryAs<String>(
      raw_source,
      sourcePointer,
      violations,
    );
    final Object? raw_tags = rawMap['tags'];
    List<Tag>? _tags;
    final list_tags = _boundaryList(raw_tags, tagsPointer, violations);
    if (list_tags != null) {
      final decoded_tags = <Tag>[];
      for (var i = 0; i < list_tags.length; i++) {
        final path_tags = tagsPointer + '[$i]';
        final element_tags = _boundaryObject(
          list_tags[i],
          path_tags,
          violations,
        );
        if (element_tags != null) {
          Tag.fromWire(
            element_tags,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_tags.add(value),
            (error) =>
                violations.addAll(_boundaryPrefix(error.violations, path_tags)),
          );
        }
      }
      _tags = decoded_tags;
    }
    final Object? raw_type = rawMap['type'];
    final AssetType? _type = _boundaryEnumFromWire<AssetType>(
      AssetType.values,
      raw_type,
      (v) => AssetType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_width = rawMap['width'];
    final int? _width = _boundaryAs<int>(raw_width, widthPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<Asset>(targetType: 'Asset', violations: violations);
    }
    return BoundaryOk<Asset>(
      Asset.fromTrusted(
        createdAt: _createdAt!,
        customFields: _customFields,
        fileSize: _fileSize!,
        focalPoint: _focalPoint,
        height: _height!,
        id: _id!,
        mimeType: _mimeType!,
        name: _name!,
        preview: _preview!,
        source: _source!,
        tags: _tags!,
        type: _type!,
        updatedAt: _updatedAt!,
        width: _width!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Asset',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['fileSize'] = this.fileSize;
    final _focalPoint = this.focalPoint;
    if (_focalPoint != null) {
      map['focalPoint'] = _focalPoint.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['height'] = this.height;
    map['id'] = this.id;
    map['mimeType'] = this.mimeType;
    map['name'] = this.name;
    map['preview'] = this.preview;
    map['source'] = this.source;
    map['tags'] = this.tags
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['type'] = this.type.toWire();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['width'] = this.width;
    return map;
  }

  static ZorphyBoundaryResult<Asset> fromJson(Map<String, dynamic> json) {
    return Asset.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Asset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Asset, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<Asset, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Asset, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      fileSizePointer => ZorphyLens<Asset, Object?>(
        path: fileSizePointer,
        get: (root) => root.fileSize,
        set: (root, value) => root.copyWith(fileSize: value as int),
      ),
      focalPointPointer => ZorphyLens<Asset, Object?>(
        path: focalPointPointer,
        get: (root) => root.focalPoint,
        set: (root, value) => root.copyWith(focalPoint: value as Coordinate?),
      ),
      heightPointer => ZorphyLens<Asset, Object?>(
        path: heightPointer,
        get: (root) => root.height,
        set: (root, value) => root.copyWith(height: value as int),
      ),
      idPointer => ZorphyLens<Asset, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      mimeTypePointer => ZorphyLens<Asset, Object?>(
        path: mimeTypePointer,
        get: (root) => root.mimeType,
        set: (root, value) => root.copyWith(mimeType: value as String),
      ),
      namePointer => ZorphyLens<Asset, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      previewPointer => ZorphyLens<Asset, Object?>(
        path: previewPointer,
        get: (root) => root.preview,
        set: (root, value) => root.copyWith(preview: value as String),
      ),
      sourcePointer => ZorphyLens<Asset, Object?>(
        path: sourcePointer,
        get: (root) => root.source,
        set: (root, value) => root.copyWith(source: value as String),
      ),
      tagsPointer => ZorphyLens<Asset, Object?>(
        path: tagsPointer,
        get: (root) => root.tags,
        set: (root, value) => root.copyWith(tags: value as List<Tag>),
      ),
      typePointer => ZorphyLens<Asset, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as AssetType),
      ),
      updatedAtPointer => ZorphyLens<Asset, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      widthPointer => ZorphyLens<Asset, Object?>(
        path: widthPointer,
        get: (root) => root.width,
        set: (root, value) => root.copyWith(width: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class AssetCopyWith {
  Asset call({
    DateTime? createdAt,
    Object? customFields = _sentinel,
    int? fileSize,
    Object? focalPoint = _sentinel,
    int? height,
    String? id,
    String? mimeType,
    String? name,
    String? preview,
    String? source,
    List<Tag>? tags,
    AssetType? type,
    DateTime? updatedAt,
    int? width,
  });
}

final class _AssetCopyWith implements AssetCopyWith {
  const _AssetCopyWith(this._value);

  final Asset _value;

  @override
  Asset call({
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? fileSize,
    Object? focalPoint = _sentinel,
    Object? height,
    Object? id,
    Object? mimeType,
    Object? name,
    Object? preview,
    Object? source,
    Object? tags,
    Object? type,
    Object? updatedAt,
    Object? width,
  }) {
    _value;
    return Asset.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      fileSize: fileSize == null ? _value.fileSize : fileSize as int,
      focalPoint: _zorphyCopyWithIdentical(focalPoint, _sentinel)
          ? _value.focalPoint
          : focalPoint as Coordinate?,
      height: height == null ? _value.height : height as int,
      id: id == null ? _value.id : id as String,
      mimeType: mimeType == null ? _value.mimeType : mimeType as String,
      name: name == null ? _value.name : name as String,
      preview: preview == null ? _value.preview : preview as String,
      source: source == null ? _value.source : source as String,
      tags: tags == null ? _value.tags : tags as List<Tag>,
      type: type == null ? _value.type : type as AssetType,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      width: width == null ? _value.width : width as int,
    );
  }
}

final class AssetPatch implements ZorphyPatch<Asset> {
  AssetPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<int> fileSize = const PatchValue.unchanged(),
    PatchValue<Coordinate?> focalPoint = const PatchValue.unchanged(),
    PatchValue<int> height = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> mimeType = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<String> preview = const PatchValue.unchanged(),
    PatchValue<String> source = const PatchValue.unchanged(),
    PatchValue<List<Tag>> tags = const PatchValue.unchanged(),
    PatchValue<AssetType> type = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<int> width = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       customFields = customFields,
       fileSize = fileSize,
       focalPoint = focalPoint,
       height = height,
       id = id,
       mimeType = mimeType,
       name = name,
       preview = preview,
       source = source,
       tags = tags,
       type = type,
       updatedAt = updatedAt,
       width = width;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<int> fileSize;

  final PatchValue<Coordinate?> focalPoint;

  final PatchValue<int> height;

  final PatchValue<String> id;

  final PatchValue<String> mimeType;

  final PatchValue<String> name;

  final PatchValue<String> preview;

  final PatchValue<String> source;

  final PatchValue<List<Tag>> tags;

  final PatchValue<AssetType> type;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<int> width;

  AssetPatch withCreatedAt(DateTime value) {
    return AssetPatch(
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withCustomFields(Object? value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withFileSize(int value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: PatchValue.set(value),
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withFocalPoint(Coordinate? value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: PatchValue.set(value),
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withHeight(int value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: PatchValue.set(value),
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withId(String value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: PatchValue.set(value),
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withMimeType(String value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: PatchValue.set(value),
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withName(String value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: PatchValue.set(value),
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withPreview(String value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: PatchValue.set(value),
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withSource(String value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: PatchValue.set(value),
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withTags(List<Tag> value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: PatchValue.set(value),
      type: this.type,
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withType(AssetType value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: PatchValue.set(value),
      updatedAt: this.updatedAt,
      width: this.width,
    );
  }

  AssetPatch withUpdatedAt(DateTime value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: PatchValue.set(value),
      width: this.width,
    );
  }

  AssetPatch withWidth(int value) {
    return AssetPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      fileSize: this.fileSize,
      focalPoint: this.focalPoint,
      height: this.height,
      id: this.id,
      mimeType: this.mimeType,
      name: this.name,
      preview: this.preview,
      source: this.source,
      tags: this.tags,
      type: this.type,
      updatedAt: this.updatedAt,
      width: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        customFields.isUnchanged &&
        fileSize.isUnchanged &&
        focalPoint.isUnchanged &&
        height.isUnchanged &&
        id.isUnchanged &&
        mimeType.isUnchanged &&
        name.isUnchanged &&
        preview.isUnchanged &&
        source.isUnchanged &&
        tags.isUnchanged &&
        type.isUnchanged &&
        updatedAt.isUnchanged &&
        width.isUnchanged;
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
            ? Asset.createdAtPointer
            : '${Asset.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.customFieldsPointer
            : '${Asset.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.fileSize.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.fileSizePointer
            : '${Asset.fileSizePointer}$pointer',
      );
    }
    for (final pointer in this.focalPoint.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.focalPointPointer
            : '${Asset.focalPointPointer}$pointer',
      );
    }
    for (final pointer in this.height.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.heightPointer
            : '${Asset.heightPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Asset.idPointer : '${Asset.idPointer}$pointer',
      );
    }
    for (final pointer in this.mimeType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.mimeTypePointer
            : '${Asset.mimeTypePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty ? Asset.namePointer : '${Asset.namePointer}$pointer',
      );
    }
    for (final pointer in this.preview.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.previewPointer
            : '${Asset.previewPointer}$pointer',
      );
    }
    for (final pointer in this.source.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.sourcePointer
            : '${Asset.sourcePointer}$pointer',
      );
    }
    for (final pointer in this.tags.changedPaths) {
      paths.add(
        pointer.isEmpty ? Asset.tagsPointer : '${Asset.tagsPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty ? Asset.typePointer : '${Asset.typePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Asset.updatedAtPointer
            : '${Asset.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.width.changedPaths) {
      paths.add(
        pointer.isEmpty ? Asset.widthPointer : '${Asset.widthPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Asset apply(covariant Asset target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      fileSize: this.fileSize.isUnchanged
          ? target.fileSize
          : this.fileSize.valueOrNull,
      focalPoint: this.focalPoint.isUnchanged
          ? target.focalPoint
          : this.focalPoint.valueOrNull,
      height: this.height.isUnchanged ? target.height : this.height.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      mimeType: this.mimeType.isUnchanged
          ? target.mimeType
          : this.mimeType.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      preview: this.preview.isUnchanged
          ? target.preview
          : this.preview.valueOrNull,
      source: this.source.isUnchanged ? target.source : this.source.valueOrNull,
      tags: this.tags.isUnchanged ? target.tags : this.tags.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      width: this.width.isUnchanged ? target.width : this.width.valueOrNull,
    );
  }

  @override
  AssetPatch compose(ZorphyPatch<Asset> next) {
    if (next.isEmpty) return this;
    if (next is! AssetPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'AssetPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return AssetPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      fileSize: next.fileSize.isUnchanged ? this.fileSize : next.fileSize,
      focalPoint: next.focalPoint.isUnchanged
          ? this.focalPoint
          : next.focalPoint,
      height: next.height.isUnchanged ? this.height : next.height,
      id: next.id.isUnchanged ? this.id : next.id,
      mimeType: next.mimeType.isUnchanged ? this.mimeType : next.mimeType,
      name: next.name.isUnchanged ? this.name : next.name,
      preview: next.preview.isUnchanged ? this.preview : next.preview,
      source: next.source.isUnchanged ? this.source : next.source,
      tags: next.tags.isUnchanged ? this.tags : next.tags,
      type: next.type.isUnchanged ? this.type : next.type,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      width: next.width.isUnchanged ? this.width : next.width,
    );
  }

  @override
  AssetPatch invert(Asset before) {
    return AssetPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      fileSize: this.fileSize.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.fileSize),
      focalPoint: this.focalPoint.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.focalPoint),
      height: this.height.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.height),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      mimeType: this.mimeType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.mimeType),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      preview: this.preview.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.preview),
      source: this.source.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.source),
      tags: this.tags.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.tags),
      type: this.type.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.type),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      width: this.width.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.width),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.fileSize.isSet) wire['fileSize'] = this.fileSize.valueOrNull;
    if (this.focalPoint.isSet)
      wire['focalPoint'] = this.focalPoint.valueOrNull?.toWire();
    if (this.height.isSet) wire['height'] = this.height.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.mimeType.isSet) wire['mimeType'] = this.mimeType.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.preview.isSet) wire['preview'] = this.preview.valueOrNull;
    if (this.source.isSet) wire['source'] = this.source.valueOrNull;
    if (this.tags.isSet)
      wire['tags'] = this.tags.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.type.isSet)
      wire['type'] = this.type.valueOrNull == null
          ? null
          : EnumName(this.type.valueOrNull!).name;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.width.isSet) wire['width'] = this.width.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Asset',
      'patchKind': 'Asset',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static AssetPatch diff(Asset previous, Asset next) {
    if (identical(previous, next)) return AssetPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_fileSize = previous.fileSize != next.fileSize
        ? PatchValue<int>.set(next.fileSize)
        : const PatchValue<int>.unchanged();
    final patch_focalPoint = previous.focalPoint != next.focalPoint
        ? PatchValue<Coordinate?>.set(next.focalPoint)
        : const PatchValue<Coordinate?>.unchanged();
    final patch_height = previous.height != next.height
        ? PatchValue<int>.set(next.height)
        : const PatchValue<int>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_mimeType = previous.mimeType != next.mimeType
        ? PatchValue<String>.set(next.mimeType)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_preview = previous.preview != next.preview
        ? PatchValue<String>.set(next.preview)
        : const PatchValue<String>.unchanged();
    final patch_source = previous.source != next.source
        ? PatchValue<String>.set(next.source)
        : const PatchValue<String>.unchanged();
    final patch_tags = !zorphyCollectionEquals(previous.tags, next.tags)
        ? PatchValue<List<Tag>>.set(next.tags)
        : const PatchValue<List<Tag>>.unchanged();
    final patch_type = previous.type != next.type
        ? PatchValue<AssetType>.set(next.type)
        : const PatchValue<AssetType>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_width = previous.width != next.width
        ? PatchValue<int>.set(next.width)
        : const PatchValue<int>.unchanged();
    return AssetPatch(
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      fileSize: patch_fileSize,
      focalPoint: patch_focalPoint,
      height: patch_height,
      id: patch_id,
      mimeType: patch_mimeType,
      name: patch_name,
      preview: patch_preview,
      source: patch_source,
      tags: patch_tags,
      type: patch_type,
      updatedAt: patch_updatedAt,
      width: patch_width,
    );
  }

  static ZorphyBoundaryResult<AssetPatch> fromWire(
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
    PatchValue<Object?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/customFields',
          violations,
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Object?>.set(customFieldsDecoded);
      })();
    }
    PatchValue<int>? fileSizeValue;
    if (ops != null && ops.containsKey('fileSize')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['fileSize'],
        '$prefix/fileSize',
        violations,
      );
      fileSizeValue = (() {
        final fileSizeDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/fileSize',
          violations,
        );
        return fileSizeDecoded == null
            ? null
            : PatchValue<int>.set(fileSizeDecoded);
      })();
    }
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
    PatchValue<int>? heightValue;
    if (ops != null && ops.containsKey('height')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['height'],
        '$prefix/height',
        violations,
      );
      heightValue = (() {
        final heightDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/height',
          violations,
        );
        return heightDecoded == null
            ? null
            : PatchValue<int>.set(heightDecoded);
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
    PatchValue<String>? mimeTypeValue;
    if (ops != null && ops.containsKey('mimeType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['mimeType'],
        '$prefix/mimeType',
        violations,
      );
      mimeTypeValue = (() {
        final mimeTypeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/mimeType',
          violations,
        );
        return mimeTypeDecoded == null
            ? null
            : PatchValue<String>.set(mimeTypeDecoded);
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
    PatchValue<String>? sourceValue;
    if (ops != null && ops.containsKey('source')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['source'],
        '$prefix/source',
        violations,
      );
      sourceValue = (() {
        final sourceDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/source',
          violations,
        );
        return sourceDecoded == null
            ? null
            : PatchValue<String>.set(sourceDecoded);
      })();
    }
    PatchValue<List<Tag>>? tagsValue;
    if (ops != null && ops.containsKey('tags')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['tags'],
        '$prefix/tags',
        violations,
      );
      tagsValue = (() {
        final tagsDecoded = ZorphyPatchWire.listValue<Tag>(
          rawValue,
          '$prefix/tags',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Tag.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Tag?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return tagsDecoded == null
            ? null
            : PatchValue<List<Tag>>.set(tagsDecoded);
      })();
    }
    PatchValue<AssetType>? typeValue;
    if (ops != null && ops.containsKey('type')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['type'],
        '$prefix/type',
        violations,
      );
      typeValue = (() {
        final typeDecoded = ZorphyPatchWire.enumByName<AssetType>(
          AssetType.values,
          rawValue,
          '$prefix/type',
          violations,
          mode: mode,
        );
        return typeDecoded == null
            ? null
            : PatchValue<AssetType>.set(typeDecoded);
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
    PatchValue<int>? widthValue;
    if (ops != null && ops.containsKey('width')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['width'],
        '$prefix/width',
        violations,
      );
      widthValue = (() {
        final widthDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/width',
          violations,
        );
        return widthDecoded == null ? null : PatchValue<int>.set(widthDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AssetPatch>(
        targetType: 'AssetPatch',
        violations: violations,
      );
    }
    return BoundaryOk<AssetPatch>(
      AssetPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        fileSize: fileSizeValue ?? const PatchValue<int>.unchanged(),
        focalPoint:
            focalPointValue ?? const PatchValue<Coordinate?>.unchanged(),
        height: heightValue ?? const PatchValue<int>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        mimeType: mimeTypeValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        preview: previewValue ?? const PatchValue<String>.unchanged(),
        source: sourceValue ?? const PatchValue<String>.unchanged(),
        tags: tagsValue ?? const PatchValue<List<Tag>>.unchanged(),
        type: typeValue ?? const PatchValue<AssetType>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        width: widthValue ?? const PatchValue<int>.unchanged(),
      ),
    );
  }
}

class AssetMockData {
  AssetMockData._();

  static Asset single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AssetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Asset.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      fileSize: seed % 97 + 197,
      focalPoint: CoordinateMockData.maybeSingle(seed: seed, depth: depth + 1),
      height: seed % 97 + 703,
      id: 'id-${seed}',
      mimeType: 'mimetype-${seed}',
      name: 'name-${seed}',
      preview: 'preview-${seed}',
      source: 'source-${seed}',
      tags: [?TagMockData.maybeSingle(seed: seed, depth: depth + 1)],
      type: AssetType.values[seed % AssetType.values.length],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      width: seed % 97 + 854,
    );
  }

  static Asset? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Asset> list({int count = 10}) {
    return List<Asset>.generate(count, (index) => single(seed: index));
  }

  static AssetPatch samplePatch() {
    var patch = AssetPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withFileSize(0 % 97 + 197);
    patch = patch.withHeight(0 % 97 + 703);
    patch = patch.withId('id-${0}');
    patch = patch.withMimeType('mimetype-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withPreview('preview-${0}');
    patch = patch.withSource('source-${0}');
    patch = patch.withType(AssetType.values[0 % AssetType.values.length]);
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withWidth(0 % 97 + 854);
    return patch;
  }
}

class AssetWireFixtures {
  AssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AssetMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('fileSize'));
    maps.add(Map<String, Object?>.of(base)..['fileSize'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('height'));
    maps.add(Map<String, Object?>.of(base)..['height'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('mimeType'));
    maps.add(Map<String, Object?>.of(base)..['mimeType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('preview'));
    maps.add(Map<String, Object?>.of(base)..['preview'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('source'));
    maps.add(Map<String, Object?>.of(base)..['source'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tags'));
    maps.add(Map<String, Object?>.of(base)..['tags'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('width'));
    maps.add(Map<String, Object?>.of(base)..['width'] = 'not-an-int');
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

/// Typed lenses over [Asset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Asset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AssetLenses {
  const AssetLenses();

  ZorphyLens<Asset, DateTime> get createdAt =>
      const ZorphyLens<Asset, DateTime>(
        path: Asset.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Asset root) => root.createdAt;

  static Asset _setCreatedAt(Asset root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Asset, Object?> get customFields =>
      const ZorphyLens<Asset, Object?>(
        path: Asset.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Asset root) => root.customFields;

  static Asset _setCustomFields(Asset root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Asset, int> get fileSize => const ZorphyLens<Asset, int>(
    path: Asset.fileSizePointer,
    get: _getFileSize,
    set: _setFileSize,
  );

  static int _getFileSize(Asset root) => root.fileSize;

  static Asset _setFileSize(Asset root, int value) =>
      root.copyWith(fileSize: value);

  ZorphyLens<Asset, Coordinate?> get focalPoint =>
      const ZorphyLens<Asset, Coordinate?>(
        path: Asset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static Coordinate? _getFocalPoint(Asset root) => root.focalPoint;

  static Asset _setFocalPoint(Asset root, Coordinate? value) =>
      root.copyWith(focalPoint: value);

  ZorphyLens<Asset, int> get height => const ZorphyLens<Asset, int>(
    path: Asset.heightPointer,
    get: _getHeight,
    set: _setHeight,
  );

  static int _getHeight(Asset root) => root.height;

  static Asset _setHeight(Asset root, int value) =>
      root.copyWith(height: value);

  ZorphyLens<Asset, String> get id => const ZorphyLens<Asset, String>(
    path: Asset.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Asset root) => root.id;

  static Asset _setId(Asset root, String value) => root.copyWith(id: value);

  ZorphyLens<Asset, String> get mimeType => const ZorphyLens<Asset, String>(
    path: Asset.mimeTypePointer,
    get: _getMimeType,
    set: _setMimeType,
  );

  static String _getMimeType(Asset root) => root.mimeType;

  static Asset _setMimeType(Asset root, String value) =>
      root.copyWith(mimeType: value);

  ZorphyLens<Asset, String> get name => const ZorphyLens<Asset, String>(
    path: Asset.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Asset root) => root.name;

  static Asset _setName(Asset root, String value) => root.copyWith(name: value);

  ZorphyLens<Asset, String> get preview => const ZorphyLens<Asset, String>(
    path: Asset.previewPointer,
    get: _getPreview,
    set: _setPreview,
  );

  static String _getPreview(Asset root) => root.preview;

  static Asset _setPreview(Asset root, String value) =>
      root.copyWith(preview: value);

  ZorphyLens<Asset, String> get source => const ZorphyLens<Asset, String>(
    path: Asset.sourcePointer,
    get: _getSource,
    set: _setSource,
  );

  static String _getSource(Asset root) => root.source;

  static Asset _setSource(Asset root, String value) =>
      root.copyWith(source: value);

  ZorphyLens<Asset, List<Tag>> get tags => const ZorphyLens<Asset, List<Tag>>(
    path: Asset.tagsPointer,
    get: _getTags,
    set: _setTags,
  );

  static List<Tag> _getTags(Asset root) => root.tags;

  static Asset _setTags(Asset root, List<Tag> value) =>
      root.copyWith(tags: value);

  ZorphyLens<Asset, AssetType> get type => const ZorphyLens<Asset, AssetType>(
    path: Asset.typePointer,
    get: _getType,
    set: _setType,
  );

  static AssetType _getType(Asset root) => root.type;

  static Asset _setType(Asset root, AssetType value) =>
      root.copyWith(type: value);

  ZorphyLens<Asset, DateTime> get updatedAt =>
      const ZorphyLens<Asset, DateTime>(
        path: Asset.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Asset root) => root.updatedAt;

  static Asset _setUpdatedAt(Asset root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<Asset, int> get width => const ZorphyLens<Asset, int>(
    path: Asset.widthPointer,
    get: _getWidth,
    set: _setWidth,
  );

  static int _getWidth(Asset root) => root.width;

  static Asset _setWidth(Asset root, int value) => root.copyWith(width: value);
}

/// Typed field descriptors over [Asset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AssetFields.all`.
abstract final class AssetFields {
  static const ZorphyField<Asset, DateTime> createdAt =
      ZorphyField<Asset, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Asset.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Asset, Object?> customFields =
      ZorphyField<Asset, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Asset.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Asset, int> fileSize = ZorphyField<Asset, int>(
    name: 'fileSize',
    jsonKey: 'fileSize',
    pointer: Asset.fileSizePointer,
    get: _getFileSize,
    set: _setFileSize,
  );

  static const ZorphyField<Asset, Coordinate?> focalPoint =
      ZorphyField<Asset, Coordinate?>(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer: Asset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static const ZorphyField<Asset, int> height = ZorphyField<Asset, int>(
    name: 'height',
    jsonKey: 'height',
    pointer: Asset.heightPointer,
    get: _getHeight,
    set: _setHeight,
  );

  static const ZorphyField<Asset, String> id = ZorphyField<Asset, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Asset.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Asset, String> mimeType = ZorphyField<Asset, String>(
    name: 'mimeType',
    jsonKey: 'mimeType',
    pointer: Asset.mimeTypePointer,
    get: _getMimeType,
    set: _setMimeType,
  );

  static const ZorphyField<Asset, String> name = ZorphyField<Asset, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Asset.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Asset, String> preview = ZorphyField<Asset, String>(
    name: 'preview',
    jsonKey: 'preview',
    pointer: Asset.previewPointer,
    get: _getPreview,
    set: _setPreview,
  );

  static const ZorphyField<Asset, String> source = ZorphyField<Asset, String>(
    name: 'source',
    jsonKey: 'source',
    pointer: Asset.sourcePointer,
    get: _getSource,
    set: _setSource,
  );

  static const ZorphyField<Asset, List<Tag>> tags =
      ZorphyField<Asset, List<Tag>>(
        name: 'tags',
        jsonKey: 'tags',
        pointer: Asset.tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static const ZorphyField<Asset, AssetType> type =
      ZorphyField<Asset, AssetType>(
        name: 'type',
        jsonKey: 'type',
        pointer: Asset.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<Asset, DateTime> updatedAt =
      ZorphyField<Asset, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Asset.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<Asset, int> width = ZorphyField<Asset, int>(
    name: 'width',
    jsonKey: 'width',
    pointer: Asset.widthPointer,
    get: _getWidth,
    set: _setWidth,
  );

  static final List<ZorphyField<Asset, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    customFields.asObject,
    fileSize.asObject,
    focalPoint.asObject,
    height.asObject,
    id.asObject,
    mimeType.asObject,
    name.asObject,
    preview.asObject,
    source.asObject,
    tags.asObject,
    type.asObject,
    updatedAt.asObject,
    width.asObject,
  ]);

  static DateTime _getCreatedAt(Asset root) => root.createdAt;

  static Asset _setCreatedAt(Asset root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Asset root) => root.customFields;

  static Asset _setCustomFields(Asset root, Object? value) =>
      root.copyWith(customFields: value);

  static int _getFileSize(Asset root) => root.fileSize;

  static Asset _setFileSize(Asset root, int value) =>
      root.copyWith(fileSize: value);

  static Coordinate? _getFocalPoint(Asset root) => root.focalPoint;

  static Asset _setFocalPoint(Asset root, Coordinate? value) =>
      root.copyWith(focalPoint: value);

  static int _getHeight(Asset root) => root.height;

  static Asset _setHeight(Asset root, int value) =>
      root.copyWith(height: value);

  static String _getId(Asset root) => root.id;

  static Asset _setId(Asset root, String value) => root.copyWith(id: value);

  static String _getMimeType(Asset root) => root.mimeType;

  static Asset _setMimeType(Asset root, String value) =>
      root.copyWith(mimeType: value);

  static String _getName(Asset root) => root.name;

  static Asset _setName(Asset root, String value) => root.copyWith(name: value);

  static String _getPreview(Asset root) => root.preview;

  static Asset _setPreview(Asset root, String value) =>
      root.copyWith(preview: value);

  static String _getSource(Asset root) => root.source;

  static Asset _setSource(Asset root, String value) =>
      root.copyWith(source: value);

  static List<Tag> _getTags(Asset root) => root.tags;

  static Asset _setTags(Asset root, List<Tag> value) =>
      root.copyWith(tags: value);

  static AssetType _getType(Asset root) => root.type;

  static Asset _setType(Asset root, AssetType value) =>
      root.copyWith(type: value);

  static DateTime _getUpdatedAt(Asset root) => root.updatedAt;

  static Asset _setUpdatedAt(Asset root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static int _getWidth(Asset root) => root.width;

  static Asset _setWidth(Asset root, int value) => root.copyWith(width: value);
}

/// The reflection-free descriptor for [Asset] (issue #251).
final class _AssetDescriptor
    implements
        ZorphySingleKeyDescriptor<Asset>,
        ZorphyPatchWireDecodable<Asset>,
        ZorphyKeyMapDigestible<Asset>,
        ZorphySingleKeyDigestible<Asset> {
  const _AssetDescriptor._();

  static final List<ZorphyDescriptorField<Asset, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Asset, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'fileSize',
      (entity) => entity.fileSize,
      (entity, value) => entity.copyWith(fileSize: value as int),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'focalPoint',
      (entity) => entity.focalPoint,
      (entity, value) => entity.copyWith(focalPoint: value as Coordinate?),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'height',
      (entity) => entity.height,
      (entity, value) => entity.copyWith(height: value as int),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'mimeType',
      (entity) => entity.mimeType,
      (entity, value) => entity.copyWith(mimeType: value as String),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'source',
      (entity) => entity.source,
      (entity, value) => entity.copyWith(source: value as String),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'tags',
      (entity) => entity.tags,
      (entity, value) => entity.copyWith(tags: value as List<Tag>),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as AssetType),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Asset, Object?>(
      'width',
      (entity) => entity.width,
      (entity, value) => entity.copyWith(width: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Asset.createdAtPointer,
    Asset.customFieldsPointer,
    Asset.fileSizePointer,
    Asset.focalPointPointer,
    Asset.heightPointer,
    Asset.idPointer,
    Asset.mimeTypePointer,
    Asset.namePointer,
    Asset.previewPointer,
    Asset.sourcePointer,
    Asset.tagsPointer,
    Asset.typePointer,
    Asset.updatedAtPointer,
    Asset.widthPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Asset.createdAtPointer,
    Asset.customFieldsPointer,
    Asset.fileSizePointer,
    Asset.focalPointPointer,
    Asset.heightPointer,
    Asset.idPointer,
    Asset.mimeTypePointer,
    Asset.namePointer,
    Asset.previewPointer,
    Asset.sourcePointer,
    Asset.tagsPointer,
    Asset.typePointer,
    Asset.updatedAtPointer,
    Asset.widthPointer,
  ];

  String get typeName {
    return 'Asset';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Asset, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Asset, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Asset, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Asset entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Asset entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Asset',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Asset entity) {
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

  Object? keyComponent(Asset entity, String field) {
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
          path: Asset.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Asset',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Asset, Object?>> get fields {
    return [
      ZorphyDescriptorField<Asset, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'fileSize',
        (entity) => entity.fileSize,
        (entity, value) => entity.copyWith(fileSize: value as int),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(focalPoint: value as Coordinate?),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'height',
        (entity) => entity.height,
        (entity, value) => entity.copyWith(height: value as int),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'mimeType',
        (entity) => entity.mimeType,
        (entity, value) => entity.copyWith(mimeType: value as String),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'source',
        (entity) => entity.source,
        (entity, value) => entity.copyWith(source: value as String),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'tags',
        (entity) => entity.tags,
        (entity, value) => entity.copyWith(tags: value as List<Tag>),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as AssetType),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<Asset, Object?>(
        'width',
        (entity) => entity.width,
        (entity, value) => entity.copyWith(width: value as int),
      ),
    ];
  }

  List<ZorphyIndex<Asset>> get indexes {
    return const <ZorphyIndex<Asset>>[];
  }

  ZorphyPatch<Asset> diff(Asset previous, Asset next) {
    return AssetPatch.diff(previous, next);
  }

  Asset applyPatch(Asset entity, ZorphyPatch<Asset> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Asset entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Asset> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Asset.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Asset>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return AssetPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Asset>>>(
          (value) => BoundaryOk<ZorphyPatch<Asset>>(value),
          (error) => BoundaryErr<ZorphyPatch<Asset>>(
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

  Object principalKeyOf(Asset entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Asset, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Asset> a, ZorphyPatch<Asset> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Asset> composePatches(
    ZorphyPatch<Asset> base,
    ZorphyPatch<Asset> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Asset, Object?>? _descriptorByPointer(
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
