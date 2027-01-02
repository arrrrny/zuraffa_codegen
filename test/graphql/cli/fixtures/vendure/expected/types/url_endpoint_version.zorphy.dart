// dart format width=80
part of 'url_endpoint_version.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UrlEndpointVersion
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  UrlEndpointVersion.fromTrusted({
    required this.id,
    required this.version,
    required List<Channel> channels,
    required this.snapshot,
    required this.activeSince,
    this.activeUntil,
    this.changeNote,
    required this.endpointId,
    required this.createdAt,
    required this.updatedAt,
  }) : channels = List<Channel>.unmodifiable(channels);

  final String id;

  final int version;

  final List<Channel> channels;

  final Object snapshot;

  final DateTime activeSince;

  final DateTime? activeUntil;

  final String? changeNote;

  final String endpointId;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const UrlEndpointVersionLenses lenses = UrlEndpointVersionLenses();

  static const ZorphySingleKeyDescriptor<UrlEndpointVersion> descriptor =
      _UrlEndpointVersionDescriptor._();

  static const String idPointer = '/id';

  static const String versionPointer = '/version';

  static const String channelsPointer = '/channels';

  static const String snapshotPointer = '/snapshot';

  static const String activeSincePointer = '/activeSince';

  static const String activeUntilPointer = '/activeUntil';

  static const String changeNotePointer = '/changeNote';

  static const String endpointIdPointer = '/endpointId';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  UrlEndpointVersionCopyWith get copyWith => _UrlEndpointVersionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UrlEndpointVersion &&
        this.id == other.id &&
        this.version == other.version &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        this.snapshot == other.snapshot &&
        this.activeSince == other.activeSince &&
        this.activeUntil == other.activeUntil &&
        this.changeNote == other.changeNote &&
        this.endpointId == other.endpointId &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    version,
    ZorphyCollections.hash(channels),
    snapshot,
    activeSince,
    activeUntil,
    changeNote,
    endpointId,
    createdAt,
    updatedAt,
  ]);

  @override
  String toString() =>
      'UrlEndpointVersion(id: ${id}, version: ${version}, channels: ${channels}, snapshot: ${snapshot}, activeSince: ${activeSince}, activeUntil: ${activeUntil}, changeNote: ${changeNote}, endpointId: ${endpointId}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<UrlEndpointVersion> fromWire(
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
      return BoundaryErr<UrlEndpointVersion>(
        targetType: 'UrlEndpointVersion',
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
          'version',
          'channels',
          'snapshot',
          'activeSince',
          'activeUntil',
          'changeNote',
          'endpointId',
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
    final Object? raw_version = rawMap['version'];
    final int? _version = _boundaryAs<int>(
      raw_version,
      versionPointer,
      violations,
    );
    final Object? raw_channels = rawMap['channels'];
    List<Channel>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels = <Channel>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          Channel.fromWire(
            element_channels,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_channels.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_channels),
            ),
          );
        }
      }
      _channels = decoded_channels;
    }
    final Object? raw_snapshot = rawMap['snapshot'];
    final Object? _snapshot = _boundaryAs<Object>(
      raw_snapshot,
      snapshotPointer,
      violations,
    );
    final Object? raw_activeSince = rawMap['activeSince'];
    final DateTime? _activeSince = _boundaryDateTime(
      raw_activeSince,
      activeSincePointer,
      violations,
    );
    final Object? raw_activeUntil = rawMap['activeUntil'];
    DateTime? _activeUntil;
    if (raw_activeUntil != null) {
      _activeUntil = _boundaryDateTime(
        raw_activeUntil,
        activeUntilPointer,
        violations,
      );
    }
    final Object? raw_changeNote = rawMap['changeNote'];
    String? _changeNote;
    if (raw_changeNote != null) {
      _changeNote = _boundaryAs<String>(
        raw_changeNote,
        changeNotePointer,
        violations,
      );
    }
    final Object? raw_endpointId = rawMap['endpointId'];
    final String? _endpointId = _boundaryAs<String>(
      raw_endpointId,
      endpointIdPointer,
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
      return BoundaryErr<UrlEndpointVersion>(
        targetType: 'UrlEndpointVersion',
        violations: violations,
      );
    }
    return BoundaryOk<UrlEndpointVersion>(
      UrlEndpointVersion.fromTrusted(
        id: _id!,
        version: _version!,
        channels: _channels!,
        snapshot: _snapshot!,
        activeSince: _activeSince!,
        activeUntil: _activeUntil,
        changeNote: _changeNote,
        endpointId: _endpointId!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UrlEndpointVersion',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['version'] = this.version;
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['snapshot'] = this.snapshot;
    map['activeSince'] = this.activeSince.toIso8601String();
    final _activeUntil = this.activeUntil;
    if (_activeUntil != null) {
      map['activeUntil'] = _activeUntil.toIso8601String();
    }
    final _changeNote = this.changeNote;
    if (_changeNote != null) {
      map['changeNote'] = _changeNote;
    }
    map['endpointId'] = this.endpointId;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<UrlEndpointVersion> fromJson(
    Map<String, dynamic> json,
  ) {
    return UrlEndpointVersion.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UrlEndpointVersion].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UrlEndpointVersion, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      versionPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: versionPointer,
        get: (root) => root.version,
        set: (root, value) => root.copyWith(version: value as int),
      ),
      channelsPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(channels: value as List<Channel>),
      ),
      snapshotPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: snapshotPointer,
        get: (root) => root.snapshot,
        set: (root, value) => root.copyWith(snapshot: value as Object),
      ),
      activeSincePointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: activeSincePointer,
        get: (root) => root.activeSince,
        set: (root, value) => root.copyWith(activeSince: value as DateTime),
      ),
      activeUntilPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: activeUntilPointer,
        get: (root) => root.activeUntil,
        set: (root, value) => root.copyWith(activeUntil: value as DateTime?),
      ),
      changeNotePointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: changeNotePointer,
        get: (root) => root.changeNote,
        set: (root, value) => root.copyWith(changeNote: value as String?),
      ),
      endpointIdPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: endpointIdPointer,
        get: (root) => root.endpointId,
        set: (root, value) => root.copyWith(endpointId: value as String),
      ),
      createdAtPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<UrlEndpointVersion, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class UrlEndpointVersionCopyWith {
  UrlEndpointVersion call({
    String? id,
    int? version,
    List<Channel>? channels,
    Object? snapshot,
    DateTime? activeSince,
    Object? activeUntil = _sentinel,
    Object? changeNote = _sentinel,
    String? endpointId,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _UrlEndpointVersionCopyWith implements UrlEndpointVersionCopyWith {
  const _UrlEndpointVersionCopyWith(this._value);

  final UrlEndpointVersion _value;

  @override
  UrlEndpointVersion call({
    Object? id,
    Object? version,
    Object? channels,
    Object? snapshot,
    Object? activeSince,
    Object? activeUntil = _sentinel,
    Object? changeNote = _sentinel,
    Object? endpointId,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return UrlEndpointVersion.fromTrusted(
      id: id == null ? _value.id : id as String,
      version: version == null ? _value.version : version as int,
      channels: channels == null ? _value.channels : channels as List<Channel>,
      snapshot: snapshot == null ? _value.snapshot : snapshot,
      activeSince: activeSince == null
          ? _value.activeSince
          : activeSince as DateTime,
      activeUntil: _zorphyCopyWithIdentical(activeUntil, _sentinel)
          ? _value.activeUntil
          : activeUntil as DateTime?,
      changeNote: _zorphyCopyWithIdentical(changeNote, _sentinel)
          ? _value.changeNote
          : changeNote as String?,
      endpointId: endpointId == null ? _value.endpointId : endpointId as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class UrlEndpointVersionPatch implements ZorphyPatch<UrlEndpointVersion> {
  UrlEndpointVersionPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<int> version = const PatchValue.unchanged(),
    PatchValue<List<Channel>> channels = const PatchValue.unchanged(),
    PatchValue<Object> snapshot = const PatchValue.unchanged(),
    PatchValue<DateTime> activeSince = const PatchValue.unchanged(),
    PatchValue<DateTime?> activeUntil = const PatchValue.unchanged(),
    PatchValue<String?> changeNote = const PatchValue.unchanged(),
    PatchValue<String> endpointId = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : id = id,
       version = version,
       channels = channels,
       snapshot = snapshot,
       activeSince = activeSince,
       activeUntil = activeUntil,
       changeNote = changeNote,
       endpointId = endpointId,
       createdAt = createdAt,
       updatedAt = updatedAt;

  final PatchValue<String> id;

  final PatchValue<int> version;

  final PatchValue<List<Channel>> channels;

  final PatchValue<Object> snapshot;

  final PatchValue<DateTime> activeSince;

  final PatchValue<DateTime?> activeUntil;

  final PatchValue<String?> changeNote;

  final PatchValue<String> endpointId;

  final PatchValue<DateTime> createdAt;

  final PatchValue<DateTime> updatedAt;

  UrlEndpointVersionPatch withId(String value) {
    return UrlEndpointVersionPatch(
      id: PatchValue.set(value),
      version: this.version,
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withVersion(int value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: PatchValue.set(value),
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withChannels(List<Channel> value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: PatchValue.set(value),
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withSnapshot(Object value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: this.channels,
      snapshot: PatchValue.set(value),
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withActiveSince(DateTime value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: PatchValue.set(value),
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withActiveUntil(DateTime? value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: PatchValue.set(value),
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withChangeNote(String? value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: PatchValue.set(value),
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withEndpointId(String value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: PatchValue.set(value),
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withCreatedAt(DateTime value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  UrlEndpointVersionPatch withUpdatedAt(DateTime value) {
    return UrlEndpointVersionPatch(
      id: this.id,
      version: this.version,
      channels: this.channels,
      snapshot: this.snapshot,
      activeSince: this.activeSince,
      activeUntil: this.activeUntil,
      changeNote: this.changeNote,
      endpointId: this.endpointId,
      createdAt: this.createdAt,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        version.isUnchanged &&
        channels.isUnchanged &&
        snapshot.isUnchanged &&
        activeSince.isUnchanged &&
        activeUntil.isUnchanged &&
        changeNote.isUnchanged &&
        endpointId.isUnchanged &&
        createdAt.isUnchanged &&
        updatedAt.isUnchanged;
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
            ? UrlEndpointVersion.idPointer
            : '${UrlEndpointVersion.idPointer}$pointer',
      );
    }
    for (final pointer in this.version.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.versionPointer
            : '${UrlEndpointVersion.versionPointer}$pointer',
      );
    }
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.channelsPointer
            : '${UrlEndpointVersion.channelsPointer}$pointer',
      );
    }
    for (final pointer in this.snapshot.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.snapshotPointer
            : '${UrlEndpointVersion.snapshotPointer}$pointer',
      );
    }
    for (final pointer in this.activeSince.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.activeSincePointer
            : '${UrlEndpointVersion.activeSincePointer}$pointer',
      );
    }
    for (final pointer in this.activeUntil.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.activeUntilPointer
            : '${UrlEndpointVersion.activeUntilPointer}$pointer',
      );
    }
    for (final pointer in this.changeNote.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.changeNotePointer
            : '${UrlEndpointVersion.changeNotePointer}$pointer',
      );
    }
    for (final pointer in this.endpointId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.endpointIdPointer
            : '${UrlEndpointVersion.endpointIdPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.createdAtPointer
            : '${UrlEndpointVersion.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpointVersion.updatedAtPointer
            : '${UrlEndpointVersion.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  UrlEndpointVersion apply(covariant UrlEndpointVersion target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      version: this.version.isUnchanged
          ? target.version
          : this.version.valueOrNull,
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.valueOrNull,
      snapshot: this.snapshot.isUnchanged
          ? target.snapshot
          : this.snapshot.valueOrNull,
      activeSince: this.activeSince.isUnchanged
          ? target.activeSince
          : this.activeSince.valueOrNull,
      activeUntil: this.activeUntil.isUnchanged
          ? target.activeUntil
          : this.activeUntil.valueOrNull,
      changeNote: this.changeNote.isUnchanged
          ? target.changeNote
          : this.changeNote.valueOrNull,
      endpointId: this.endpointId.isUnchanged
          ? target.endpointId
          : this.endpointId.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  UrlEndpointVersionPatch compose(ZorphyPatch<UrlEndpointVersion> next) {
    if (next.isEmpty) return this;
    if (next is! UrlEndpointVersionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'UrlEndpointVersionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return UrlEndpointVersionPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      version: next.version.isUnchanged ? this.version : next.version,
      channels: next.channels.isUnchanged ? this.channels : next.channels,
      snapshot: next.snapshot.isUnchanged ? this.snapshot : next.snapshot,
      activeSince: next.activeSince.isUnchanged
          ? this.activeSince
          : next.activeSince,
      activeUntil: next.activeUntil.isUnchanged
          ? this.activeUntil
          : next.activeUntil,
      changeNote: next.changeNote.isUnchanged
          ? this.changeNote
          : next.changeNote,
      endpointId: next.endpointId.isUnchanged
          ? this.endpointId
          : next.endpointId,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  UrlEndpointVersionPatch invert(UrlEndpointVersion before) {
    return UrlEndpointVersionPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      version: this.version.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.version),
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channels),
      snapshot: this.snapshot.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.snapshot),
      activeSince: this.activeSince.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.activeSince),
      activeUntil: this.activeUntil.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.activeUntil),
      changeNote: this.changeNote.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.changeNote),
      endpointId: this.endpointId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.endpointId),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.version.isSet) wire['version'] = this.version.valueOrNull;
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.snapshot.isSet) wire['snapshot'] = this.snapshot.valueOrNull;
    if (this.activeSince.isSet)
      wire['activeSince'] = this.activeSince.valueOrNull?.toIso8601String();
    if (this.activeUntil.isSet)
      wire['activeUntil'] = this.activeUntil.valueOrNull?.toIso8601String();
    if (this.changeNote.isSet) wire['changeNote'] = this.changeNote.valueOrNull;
    if (this.endpointId.isSet) wire['endpointId'] = this.endpointId.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'UrlEndpointVersion',
      'patchKind': 'UrlEndpointVersion',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static UrlEndpointVersionPatch diff(
    UrlEndpointVersion previous,
    UrlEndpointVersion next,
  ) {
    if (identical(previous, next)) return UrlEndpointVersionPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_version = previous.version != next.version
        ? PatchValue<int>.set(next.version)
        : const PatchValue<int>.unchanged();
    final patch_channels =
        !zorphyCollectionEquals(previous.channels, next.channels)
        ? PatchValue<List<Channel>>.set(next.channels)
        : const PatchValue<List<Channel>>.unchanged();
    final patch_snapshot = previous.snapshot != next.snapshot
        ? PatchValue<Object>.set(next.snapshot)
        : const PatchValue<Object>.unchanged();
    final patch_activeSince = previous.activeSince != next.activeSince
        ? PatchValue<DateTime>.set(next.activeSince)
        : const PatchValue<DateTime>.unchanged();
    final patch_activeUntil = previous.activeUntil != next.activeUntil
        ? PatchValue<DateTime?>.set(next.activeUntil)
        : const PatchValue<DateTime?>.unchanged();
    final patch_changeNote = previous.changeNote != next.changeNote
        ? PatchValue<String?>.set(next.changeNote)
        : const PatchValue<String?>.unchanged();
    final patch_endpointId = previous.endpointId != next.endpointId
        ? PatchValue<String>.set(next.endpointId)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return UrlEndpointVersionPatch(
      id: patch_id,
      version: patch_version,
      channels: patch_channels,
      snapshot: patch_snapshot,
      activeSince: patch_activeSince,
      activeUntil: patch_activeUntil,
      changeNote: patch_changeNote,
      endpointId: patch_endpointId,
      createdAt: patch_createdAt,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<UrlEndpointVersionPatch> fromWire(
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
    PatchValue<int>? versionValue;
    if (ops != null && ops.containsKey('version')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['version'],
        '$prefix/version',
        violations,
      );
      versionValue = (() {
        final versionDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/version',
          violations,
        );
        return versionDecoded == null
            ? null
            : PatchValue<int>.set(versionDecoded);
      })();
    }
    PatchValue<List<Channel>>? channelsValue;
    if (ops != null && ops.containsKey('channels')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channels'],
        '$prefix/channels',
        violations,
      );
      channelsValue = (() {
        final channelsDecoded = ZorphyPatchWire.listValue<Channel>(
          rawValue,
          '$prefix/channels',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Channel.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Channel?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return channelsDecoded == null
            ? null
            : PatchValue<List<Channel>>.set(channelsDecoded);
      })();
    }
    PatchValue<Object>? snapshotValue;
    if (ops != null && ops.containsKey('snapshot')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['snapshot'],
        '$prefix/snapshot',
        violations,
      );
      snapshotValue = (() {
        final snapshotDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/snapshot',
          violations,
        );
        return snapshotDecoded == null
            ? null
            : PatchValue<Object>.set(snapshotDecoded);
      })();
    }
    PatchValue<DateTime>? activeSinceValue;
    if (ops != null && ops.containsKey('activeSince')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['activeSince'],
        '$prefix/activeSince',
        violations,
      );
      activeSinceValue = (() {
        final activeSinceDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/activeSince',
          violations,
        );
        return activeSinceDecoded == null
            ? null
            : PatchValue<DateTime>.set(activeSinceDecoded);
      })();
    }
    PatchValue<DateTime?>? activeUntilValue;
    if (ops != null && ops.containsKey('activeUntil')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['activeUntil'],
        '$prefix/activeUntil',
        violations,
      );
      activeUntilValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final activeUntilDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/activeUntil',
          violations,
        );
        return activeUntilDecoded == null
            ? null
            : PatchValue<DateTime?>.set(activeUntilDecoded);
      })();
    }
    PatchValue<String?>? changeNoteValue;
    if (ops != null && ops.containsKey('changeNote')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['changeNote'],
        '$prefix/changeNote',
        violations,
      );
      changeNoteValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final changeNoteDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/changeNote',
          violations,
        );
        return changeNoteDecoded == null
            ? null
            : PatchValue<String?>.set(changeNoteDecoded);
      })();
    }
    PatchValue<String>? endpointIdValue;
    if (ops != null && ops.containsKey('endpointId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['endpointId'],
        '$prefix/endpointId',
        violations,
      );
      endpointIdValue = (() {
        final endpointIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/endpointId',
          violations,
        );
        return endpointIdDecoded == null
            ? null
            : PatchValue<String>.set(endpointIdDecoded);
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
      return BoundaryErr<UrlEndpointVersionPatch>(
        targetType: 'UrlEndpointVersionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<UrlEndpointVersionPatch>(
      UrlEndpointVersionPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        version: versionValue ?? const PatchValue<int>.unchanged(),
        channels: channelsValue ?? const PatchValue<List<Channel>>.unchanged(),
        snapshot: snapshotValue ?? const PatchValue<Object>.unchanged(),
        activeSince: activeSinceValue ?? const PatchValue<DateTime>.unchanged(),
        activeUntil:
            activeUntilValue ?? const PatchValue<DateTime?>.unchanged(),
        changeNote: changeNoteValue ?? const PatchValue<String?>.unchanged(),
        endpointId: endpointIdValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class UrlEndpointVersionMockData {
  UrlEndpointVersionMockData._();

  static UrlEndpointVersion single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UrlEndpointVersionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    throw UnsupportedError(
      'UrlEndpointVersionMockData has no seedable value: snapshot is Object, which this emitter cannot seed',
    );
  }

  static UrlEndpointVersion? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UrlEndpointVersion> list({int count = 10}) {
    return List<UrlEndpointVersion>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static UrlEndpointVersionPatch samplePatch() {
    var patch = UrlEndpointVersionPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withVersion(0 % 97 + 424);
    patch = patch.withActiveSince(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 724)),
    );
    patch = patch.withActiveUntil(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 680)),
    );
    patch = patch.withChangeNote('changenote-${0}');
    patch = patch.withEndpointId('endpointid-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class UrlEndpointVersionWireFixtures {
  UrlEndpointVersionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UrlEndpointVersionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('version'));
    maps.add(Map<String, Object?>.of(base)..['version'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('snapshot'));
    maps.add(Map<String, Object?>.of(base)..remove('activeSince'));
    maps.add(Map<String, Object?>.of(base)..['activeSince'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['activeUntil'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['changeNote'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('endpointId'));
    maps.add(Map<String, Object?>.of(base)..['endpointId'] = 12345);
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

/// Typed lenses over [UrlEndpointVersion] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UrlEndpointVersion.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UrlEndpointVersionLenses {
  const UrlEndpointVersionLenses();

  ZorphyLens<UrlEndpointVersion, String> get id =>
      const ZorphyLens<UrlEndpointVersion, String>(
        path: UrlEndpointVersion.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UrlEndpointVersion root) => root.id;

  static UrlEndpointVersion _setId(UrlEndpointVersion root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<UrlEndpointVersion, int> get version =>
      const ZorphyLens<UrlEndpointVersion, int>(
        path: UrlEndpointVersion.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static int _getVersion(UrlEndpointVersion root) => root.version;

  static UrlEndpointVersion _setVersion(UrlEndpointVersion root, int value) =>
      root.copyWith(version: value);

  ZorphyLens<UrlEndpointVersion, List<Channel>> get channels =>
      const ZorphyLens<UrlEndpointVersion, List<Channel>>(
        path: UrlEndpointVersion.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<Channel> _getChannels(UrlEndpointVersion root) => root.channels;

  static UrlEndpointVersion _setChannels(
    UrlEndpointVersion root,
    List<Channel> value,
  ) => root.copyWith(channels: value);

  ZorphyLens<UrlEndpointVersion, Object> get snapshot =>
      const ZorphyLens<UrlEndpointVersion, Object>(
        path: UrlEndpointVersion.snapshotPointer,
        get: _getSnapshot,
        set: _setSnapshot,
      );

  static Object _getSnapshot(UrlEndpointVersion root) => root.snapshot;

  static UrlEndpointVersion _setSnapshot(
    UrlEndpointVersion root,
    Object value,
  ) => root.copyWith(snapshot: value);

  ZorphyLens<UrlEndpointVersion, DateTime> get activeSince =>
      const ZorphyLens<UrlEndpointVersion, DateTime>(
        path: UrlEndpointVersion.activeSincePointer,
        get: _getActiveSince,
        set: _setActiveSince,
      );

  static DateTime _getActiveSince(UrlEndpointVersion root) => root.activeSince;

  static UrlEndpointVersion _setActiveSince(
    UrlEndpointVersion root,
    DateTime value,
  ) => root.copyWith(activeSince: value);

  ZorphyLens<UrlEndpointVersion, DateTime?> get activeUntil =>
      const ZorphyLens<UrlEndpointVersion, DateTime?>(
        path: UrlEndpointVersion.activeUntilPointer,
        get: _getActiveUntil,
        set: _setActiveUntil,
      );

  static DateTime? _getActiveUntil(UrlEndpointVersion root) => root.activeUntil;

  static UrlEndpointVersion _setActiveUntil(
    UrlEndpointVersion root,
    DateTime? value,
  ) => root.copyWith(activeUntil: value);

  ZorphyLens<UrlEndpointVersion, String?> get changeNote =>
      const ZorphyLens<UrlEndpointVersion, String?>(
        path: UrlEndpointVersion.changeNotePointer,
        get: _getChangeNote,
        set: _setChangeNote,
      );

  static String? _getChangeNote(UrlEndpointVersion root) => root.changeNote;

  static UrlEndpointVersion _setChangeNote(
    UrlEndpointVersion root,
    String? value,
  ) => root.copyWith(changeNote: value);

  ZorphyLens<UrlEndpointVersion, String> get endpointId =>
      const ZorphyLens<UrlEndpointVersion, String>(
        path: UrlEndpointVersion.endpointIdPointer,
        get: _getEndpointId,
        set: _setEndpointId,
      );

  static String _getEndpointId(UrlEndpointVersion root) => root.endpointId;

  static UrlEndpointVersion _setEndpointId(
    UrlEndpointVersion root,
    String value,
  ) => root.copyWith(endpointId: value);

  ZorphyLens<UrlEndpointVersion, DateTime> get createdAt =>
      const ZorphyLens<UrlEndpointVersion, DateTime>(
        path: UrlEndpointVersion.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(UrlEndpointVersion root) => root.createdAt;

  static UrlEndpointVersion _setCreatedAt(
    UrlEndpointVersion root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<UrlEndpointVersion, DateTime> get updatedAt =>
      const ZorphyLens<UrlEndpointVersion, DateTime>(
        path: UrlEndpointVersion.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(UrlEndpointVersion root) => root.updatedAt;

  static UrlEndpointVersion _setUpdatedAt(
    UrlEndpointVersion root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [UrlEndpointVersion] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UrlEndpointVersionFields.all`.
abstract final class UrlEndpointVersionFields {
  static const ZorphyField<UrlEndpointVersion, String> id =
      ZorphyField<UrlEndpointVersion, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UrlEndpointVersion.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UrlEndpointVersion, int> version =
      ZorphyField<UrlEndpointVersion, int>(
        name: 'version',
        jsonKey: 'version',
        pointer: UrlEndpointVersion.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static const ZorphyField<UrlEndpointVersion, List<Channel>> channels =
      ZorphyField<UrlEndpointVersion, List<Channel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: UrlEndpointVersion.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<UrlEndpointVersion, Object> snapshot =
      ZorphyField<UrlEndpointVersion, Object>(
        name: 'snapshot',
        jsonKey: 'snapshot',
        pointer: UrlEndpointVersion.snapshotPointer,
        get: _getSnapshot,
        set: _setSnapshot,
      );

  static const ZorphyField<UrlEndpointVersion, DateTime> activeSince =
      ZorphyField<UrlEndpointVersion, DateTime>(
        name: 'activeSince',
        jsonKey: 'activeSince',
        pointer: UrlEndpointVersion.activeSincePointer,
        get: _getActiveSince,
        set: _setActiveSince,
      );

  static const ZorphyField<UrlEndpointVersion, DateTime?> activeUntil =
      ZorphyField<UrlEndpointVersion, DateTime?>(
        name: 'activeUntil',
        jsonKey: 'activeUntil',
        pointer: UrlEndpointVersion.activeUntilPointer,
        get: _getActiveUntil,
        set: _setActiveUntil,
      );

  static const ZorphyField<UrlEndpointVersion, String?> changeNote =
      ZorphyField<UrlEndpointVersion, String?>(
        name: 'changeNote',
        jsonKey: 'changeNote',
        pointer: UrlEndpointVersion.changeNotePointer,
        get: _getChangeNote,
        set: _setChangeNote,
      );

  static const ZorphyField<UrlEndpointVersion, String> endpointId =
      ZorphyField<UrlEndpointVersion, String>(
        name: 'endpointId',
        jsonKey: 'endpointId',
        pointer: UrlEndpointVersion.endpointIdPointer,
        get: _getEndpointId,
        set: _setEndpointId,
      );

  static const ZorphyField<UrlEndpointVersion, DateTime> createdAt =
      ZorphyField<UrlEndpointVersion, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: UrlEndpointVersion.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<UrlEndpointVersion, DateTime> updatedAt =
      ZorphyField<UrlEndpointVersion, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: UrlEndpointVersion.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<UrlEndpointVersion, Object?>> all =
      List.unmodifiable([
        id.asObject,
        version.asObject,
        channels.asObject,
        snapshot.asObject,
        activeSince.asObject,
        activeUntil.asObject,
        changeNote.asObject,
        endpointId.asObject,
        createdAt.asObject,
        updatedAt.asObject,
      ]);

  static String _getId(UrlEndpointVersion root) => root.id;

  static UrlEndpointVersion _setId(UrlEndpointVersion root, String value) =>
      root.copyWith(id: value);

  static int _getVersion(UrlEndpointVersion root) => root.version;

  static UrlEndpointVersion _setVersion(UrlEndpointVersion root, int value) =>
      root.copyWith(version: value);

  static List<Channel> _getChannels(UrlEndpointVersion root) => root.channels;

  static UrlEndpointVersion _setChannels(
    UrlEndpointVersion root,
    List<Channel> value,
  ) => root.copyWith(channels: value);

  static Object _getSnapshot(UrlEndpointVersion root) => root.snapshot;

  static UrlEndpointVersion _setSnapshot(
    UrlEndpointVersion root,
    Object value,
  ) => root.copyWith(snapshot: value);

  static DateTime _getActiveSince(UrlEndpointVersion root) => root.activeSince;

  static UrlEndpointVersion _setActiveSince(
    UrlEndpointVersion root,
    DateTime value,
  ) => root.copyWith(activeSince: value);

  static DateTime? _getActiveUntil(UrlEndpointVersion root) => root.activeUntil;

  static UrlEndpointVersion _setActiveUntil(
    UrlEndpointVersion root,
    DateTime? value,
  ) => root.copyWith(activeUntil: value);

  static String? _getChangeNote(UrlEndpointVersion root) => root.changeNote;

  static UrlEndpointVersion _setChangeNote(
    UrlEndpointVersion root,
    String? value,
  ) => root.copyWith(changeNote: value);

  static String _getEndpointId(UrlEndpointVersion root) => root.endpointId;

  static UrlEndpointVersion _setEndpointId(
    UrlEndpointVersion root,
    String value,
  ) => root.copyWith(endpointId: value);

  static DateTime _getCreatedAt(UrlEndpointVersion root) => root.createdAt;

  static UrlEndpointVersion _setCreatedAt(
    UrlEndpointVersion root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(UrlEndpointVersion root) => root.updatedAt;

  static UrlEndpointVersion _setUpdatedAt(
    UrlEndpointVersion root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [UrlEndpointVersion] (issue #251).
final class _UrlEndpointVersionDescriptor
    implements
        ZorphySingleKeyDescriptor<UrlEndpointVersion>,
        ZorphyPatchWireDecodable<UrlEndpointVersion>,
        ZorphyKeyMapDigestible<UrlEndpointVersion>,
        ZorphySingleKeyDigestible<UrlEndpointVersion> {
  const _UrlEndpointVersionDescriptor._();

  static final List<ZorphyDescriptorField<UrlEndpointVersion, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as int),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(channels: value as List<Channel>),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'snapshot',
      (entity) => entity.snapshot,
      (entity, value) => entity.copyWith(snapshot: value as Object),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'activeSince',
      (entity) => entity.activeSince,
      (entity, value) => entity.copyWith(activeSince: value as DateTime),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'activeUntil',
      (entity) => entity.activeUntil,
      (entity, value) => entity.copyWith(activeUntil: value as DateTime?),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'changeNote',
      (entity) => entity.changeNote,
      (entity, value) => entity.copyWith(changeNote: value as String?),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'endpointId',
      (entity) => entity.endpointId,
      (entity, value) => entity.copyWith(endpointId: value as String),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<UrlEndpointVersion, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UrlEndpointVersion.idPointer,
    UrlEndpointVersion.versionPointer,
    UrlEndpointVersion.channelsPointer,
    UrlEndpointVersion.snapshotPointer,
    UrlEndpointVersion.activeSincePointer,
    UrlEndpointVersion.activeUntilPointer,
    UrlEndpointVersion.changeNotePointer,
    UrlEndpointVersion.endpointIdPointer,
    UrlEndpointVersion.createdAtPointer,
    UrlEndpointVersion.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UrlEndpointVersion.idPointer,
    UrlEndpointVersion.versionPointer,
    UrlEndpointVersion.channelsPointer,
    UrlEndpointVersion.snapshotPointer,
    UrlEndpointVersion.activeSincePointer,
    UrlEndpointVersion.activeUntilPointer,
    UrlEndpointVersion.changeNotePointer,
    UrlEndpointVersion.endpointIdPointer,
    UrlEndpointVersion.createdAtPointer,
    UrlEndpointVersion.updatedAtPointer,
  ];

  String get typeName {
    return 'UrlEndpointVersion';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<UrlEndpointVersion, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<UrlEndpointVersion, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(UrlEndpointVersion entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(UrlEndpointVersion entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'UrlEndpointVersion',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(UrlEndpointVersion entity) {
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

  Object? keyComponent(UrlEndpointVersion entity, String field) {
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
          path: UrlEndpointVersion.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'UrlEndpointVersion',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<UrlEndpointVersion, Object?>> get fields {
    return [
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as int),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(channels: value as List<Channel>),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'snapshot',
        (entity) => entity.snapshot,
        (entity, value) => entity.copyWith(snapshot: value as Object),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'activeSince',
        (entity) => entity.activeSince,
        (entity, value) => entity.copyWith(activeSince: value as DateTime),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'activeUntil',
        (entity) => entity.activeUntil,
        (entity, value) => entity.copyWith(activeUntil: value as DateTime?),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'changeNote',
        (entity) => entity.changeNote,
        (entity, value) => entity.copyWith(changeNote: value as String?),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'endpointId',
        (entity) => entity.endpointId,
        (entity, value) => entity.copyWith(endpointId: value as String),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<UrlEndpointVersion, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<UrlEndpointVersion>> get indexes {
    return const <ZorphyIndex<UrlEndpointVersion>>[];
  }

  ZorphyPatch<UrlEndpointVersion> diff(
    UrlEndpointVersion previous,
    UrlEndpointVersion next,
  ) {
    return UrlEndpointVersionPatch.diff(previous, next);
  }

  UrlEndpointVersion applyPatch(
    UrlEndpointVersion entity,
    ZorphyPatch<UrlEndpointVersion> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(UrlEndpointVersion entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UrlEndpointVersion> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UrlEndpointVersion.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<UrlEndpointVersion>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return UrlEndpointVersionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<UrlEndpointVersion>>>(
          (value) => BoundaryOk<ZorphyPatch<UrlEndpointVersion>>(value),
          (error) => BoundaryErr<ZorphyPatch<UrlEndpointVersion>>(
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

  Object principalKeyOf(UrlEndpointVersion entity) {
    return entity.id;
  }

  ZorphyDescriptorField<UrlEndpointVersion, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<UrlEndpointVersion> a,
    ZorphyPatch<UrlEndpointVersion> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<UrlEndpointVersion> composePatches(
    ZorphyPatch<UrlEndpointVersion> base,
    ZorphyPatch<UrlEndpointVersion> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<UrlEndpointVersion, Object?>?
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
