// dart format width=80
part of 'zone.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Zone
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Zone.fromTrusted({
    required this.createdAt,
    this.customFields,
    required this.id,
    required List<Region> members,
    required this.name,
    required this.updatedAt,
  }) : members = List<Region>.unmodifiable(members);

  final DateTime createdAt;

  final Object? customFields;

  final String id;

  final List<Region> members;

  final String name;

  final DateTime updatedAt;

  static const ZoneLenses lenses = ZoneLenses();

  static const ZorphySingleKeyDescriptor<Zone> descriptor = _ZoneDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String idPointer = '/id';

  static const String membersPointer = '/members';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  ZoneCopyWith get copyWith => _ZoneCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Zone &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.id == other.id &&
        ZorphyCollections.equals(this.members, other.members) &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    customFields,
    id,
    ZorphyCollections.hash(members),
    name,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Zone(createdAt: ${createdAt}, customFields: ${customFields}, id: ${id}, members: ${members}, name: ${name}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Zone> fromWire(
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
      return BoundaryErr<Zone>(
        targetType: 'Zone',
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
          'id',
          'members',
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
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_members = rawMap['members'];
    List<Region>? _members;
    final list_members = _boundaryList(raw_members, membersPointer, violations);
    if (list_members != null) {
      final decoded_members = <Region>[];
      for (var i = 0; i < list_members.length; i++) {
        final path_members = membersPointer + '[$i]';
        final element_members = _boundaryObject(
          list_members[i],
          path_members,
          violations,
        );
        if (element_members != null) {
          Region.fromWire(
            element_members,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_members.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_members),
            ),
          );
        }
      }
      _members = decoded_members;
    }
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
      return BoundaryErr<Zone>(targetType: 'Zone', violations: violations);
    }
    return BoundaryOk<Zone>(
      Zone.fromTrusted(
        createdAt: _createdAt!,
        customFields: _customFields,
        id: _id!,
        members: _members!,
        name: _name!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Zone',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['id'] = this.id;
    map['members'] = this.members
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['name'] = this.name;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Zone> fromJson(Map<String, dynamic> json) {
    return Zone.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Zone].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Zone, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<Zone, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Zone, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      idPointer => ZorphyLens<Zone, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      membersPointer => ZorphyLens<Zone, Object?>(
        path: membersPointer,
        get: (root) => root.members,
        set: (root, value) => root.copyWith(members: value as List<Region>),
      ),
      namePointer => ZorphyLens<Zone, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<Zone, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ZoneCopyWith {
  Zone call({
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? id,
    List<Region>? members,
    String? name,
    DateTime? updatedAt,
  });
}

final class _ZoneCopyWith implements ZoneCopyWith {
  const _ZoneCopyWith(this._value);

  final Zone _value;

  @override
  Zone call({
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? id,
    Object? members,
    Object? name,
    Object? updatedAt,
  }) {
    _value;
    return Zone.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      id: id == null ? _value.id : id as String,
      members: members == null ? _value.members : members as List<Region>,
      name: name == null ? _value.name : name as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ZonePatch implements ZorphyPatch<Zone> {
  ZonePatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<List<Region>> members = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       customFields = customFields,
       id = id,
       members = members,
       name = name,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> id;

  final PatchValue<List<Region>> members;

  final PatchValue<String> name;

  final PatchValue<DateTime> updatedAt;

  ZonePatch withCreatedAt(DateTime value) {
    return ZonePatch(
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      id: this.id,
      members: this.members,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ZonePatch withCustomFields(Object? value) {
    return ZonePatch(
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      id: this.id,
      members: this.members,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ZonePatch withId(String value) {
    return ZonePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: PatchValue.set(value),
      members: this.members,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ZonePatch withMembers(List<Region> value) {
    return ZonePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      members: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  ZonePatch withName(String value) {
    return ZonePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      members: this.members,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ZonePatch withUpdatedAt(DateTime value) {
    return ZonePatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      members: this.members,
      name: this.name,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        customFields.isUnchanged &&
        id.isUnchanged &&
        members.isUnchanged &&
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
            ? Zone.createdAtPointer
            : '${Zone.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Zone.customFieldsPointer
            : '${Zone.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(pointer.isEmpty ? Zone.idPointer : '${Zone.idPointer}$pointer');
    }
    for (final pointer in this.members.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Zone.membersPointer
            : '${Zone.membersPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty ? Zone.namePointer : '${Zone.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Zone.updatedAtPointer
            : '${Zone.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Zone apply(covariant Zone target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      members: this.members.isUnchanged
          ? target.members
          : this.members.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  ZonePatch compose(ZorphyPatch<Zone> next) {
    if (next.isEmpty) return this;
    if (next is! ZonePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ZonePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ZonePatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      id: next.id.isUnchanged ? this.id : next.id,
      members: next.members.isUnchanged ? this.members : next.members,
      name: next.name.isUnchanged ? this.name : next.name,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  ZonePatch invert(Zone before) {
    return ZonePatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      members: this.members.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.members),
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
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.members.isSet)
      wire['members'] = this.members.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Zone',
      'patchKind': 'Zone',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ZonePatch diff(Zone previous, Zone next) {
    if (identical(previous, next)) return ZonePatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_members =
        !zorphyCollectionEquals(previous.members, next.members)
        ? PatchValue<List<Region>>.set(next.members)
        : const PatchValue<List<Region>>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ZonePatch(
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      id: patch_id,
      members: patch_members,
      name: patch_name,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ZonePatch> fromWire(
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
    PatchValue<List<Region>>? membersValue;
    if (ops != null && ops.containsKey('members')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['members'],
        '$prefix/members',
        violations,
      );
      membersValue = (() {
        final membersDecoded = ZorphyPatchWire.listValue<Region>(
          rawValue,
          '$prefix/members',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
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
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return membersDecoded == null
            ? null
            : PatchValue<List<Region>>.set(membersDecoded);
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
      return BoundaryErr<ZonePatch>(
        targetType: 'ZonePatch',
        violations: violations,
      );
    }
    return BoundaryOk<ZonePatch>(
      ZonePatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        members: membersValue ?? const PatchValue<List<Region>>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ZoneMockData {
  ZoneMockData._();

  static Zone single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZoneMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Zone.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      members: [?RegionMockData.maybeSingle(seed: seed, depth: depth + 1)],
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Zone? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Zone> list({int count = 10}) {
    return List<Zone>.generate(count, (index) => single(seed: index));
  }

  static ZonePatch samplePatch() {
    var patch = ZonePatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class ZoneWireFixtures {
  ZoneWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZoneMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('members'));
    maps.add(Map<String, Object?>.of(base)..['members'] = 'not-a-list');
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

/// Typed lenses over [Zone] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Zone.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZoneLenses {
  const ZoneLenses();

  ZorphyLens<Zone, DateTime> get createdAt => const ZorphyLens<Zone, DateTime>(
    path: Zone.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static DateTime _getCreatedAt(Zone root) => root.createdAt;

  static Zone _setCreatedAt(Zone root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Zone, Object?> get customFields => const ZorphyLens<Zone, Object?>(
    path: Zone.customFieldsPointer,
    get: _getCustomFields,
    set: _setCustomFields,
  );

  static Object? _getCustomFields(Zone root) => root.customFields;

  static Zone _setCustomFields(Zone root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Zone, String> get id => const ZorphyLens<Zone, String>(
    path: Zone.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Zone root) => root.id;

  static Zone _setId(Zone root, String value) => root.copyWith(id: value);

  ZorphyLens<Zone, List<Region>> get members =>
      const ZorphyLens<Zone, List<Region>>(
        path: Zone.membersPointer,
        get: _getMembers,
        set: _setMembers,
      );

  static List<Region> _getMembers(Zone root) => root.members;

  static Zone _setMembers(Zone root, List<Region> value) =>
      root.copyWith(members: value);

  ZorphyLens<Zone, String> get name => const ZorphyLens<Zone, String>(
    path: Zone.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Zone root) => root.name;

  static Zone _setName(Zone root, String value) => root.copyWith(name: value);

  ZorphyLens<Zone, DateTime> get updatedAt => const ZorphyLens<Zone, DateTime>(
    path: Zone.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static DateTime _getUpdatedAt(Zone root) => root.updatedAt;

  static Zone _setUpdatedAt(Zone root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Zone] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZoneFields.all`.
abstract final class ZoneFields {
  static const ZorphyField<Zone, DateTime> createdAt =
      ZorphyField<Zone, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Zone.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Zone, Object?> customFields =
      ZorphyField<Zone, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Zone.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Zone, String> id = ZorphyField<Zone, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Zone.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Zone, List<Region>> members =
      ZorphyField<Zone, List<Region>>(
        name: 'members',
        jsonKey: 'members',
        pointer: Zone.membersPointer,
        get: _getMembers,
        set: _setMembers,
      );

  static const ZorphyField<Zone, String> name = ZorphyField<Zone, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Zone.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Zone, DateTime> updatedAt =
      ZorphyField<Zone, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Zone.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Zone, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    customFields.asObject,
    id.asObject,
    members.asObject,
    name.asObject,
    updatedAt.asObject,
  ]);

  static DateTime _getCreatedAt(Zone root) => root.createdAt;

  static Zone _setCreatedAt(Zone root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Zone root) => root.customFields;

  static Zone _setCustomFields(Zone root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getId(Zone root) => root.id;

  static Zone _setId(Zone root, String value) => root.copyWith(id: value);

  static List<Region> _getMembers(Zone root) => root.members;

  static Zone _setMembers(Zone root, List<Region> value) =>
      root.copyWith(members: value);

  static String _getName(Zone root) => root.name;

  static Zone _setName(Zone root, String value) => root.copyWith(name: value);

  static DateTime _getUpdatedAt(Zone root) => root.updatedAt;

  static Zone _setUpdatedAt(Zone root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Zone] (issue #251).
final class _ZoneDescriptor
    implements
        ZorphySingleKeyDescriptor<Zone>,
        ZorphyPatchWireDecodable<Zone>,
        ZorphyKeyMapDigestible<Zone>,
        ZorphySingleKeyDigestible<Zone> {
  const _ZoneDescriptor._();

  static final List<ZorphyDescriptorField<Zone, Object?>> _descriptorAllFields =
      [
        (ZorphyDescriptorField<Zone, Object?>(
          'createdAt',
          (entity) => entity.createdAt,
          (entity, value) => entity.copyWith(createdAt: value as DateTime),
        )),
        (ZorphyDescriptorField<Zone, Object?>(
          'customFields',
          (entity) => entity.customFields,
          (entity, value) => entity.copyWith(customFields: value),
        )),
        (ZorphyDescriptorField<Zone, Object?>(
          'id',
          (entity) => entity.id,
          (entity, value) => entity.copyWith(id: value as String),
        )),
        (ZorphyDescriptorField<Zone, Object?>(
          'members',
          (entity) => entity.members,
          (entity, value) => entity.copyWith(members: value as List<Region>),
        )),
        (ZorphyDescriptorField<Zone, Object?>(
          'name',
          (entity) => entity.name,
          (entity, value) => entity.copyWith(name: value as String),
        )),
        (ZorphyDescriptorField<Zone, Object?>(
          'updatedAt',
          (entity) => entity.updatedAt,
          (entity, value) => entity.copyWith(updatedAt: value as DateTime),
        )),
      ];

  static final List<String> _descriptorPointers = [
    Zone.createdAtPointer,
    Zone.customFieldsPointer,
    Zone.idPointer,
    Zone.membersPointer,
    Zone.namePointer,
    Zone.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Zone.createdAtPointer,
    Zone.customFieldsPointer,
    Zone.idPointer,
    Zone.membersPointer,
    Zone.namePointer,
    Zone.updatedAtPointer,
  ];

  String get typeName {
    return 'Zone';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Zone, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Zone, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Zone, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Zone entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Zone entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Zone',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Zone entity) {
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

  Object? keyComponent(Zone entity, String field) {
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
          path: Zone.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Zone',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Zone, Object?>> get fields {
    return [
      ZorphyDescriptorField<Zone, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Zone, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Zone, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Zone, Object?>(
        'members',
        (entity) => entity.members,
        (entity, value) => entity.copyWith(members: value as List<Region>),
      ),
      ZorphyDescriptorField<Zone, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Zone, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Zone>> get indexes {
    return const <ZorphyIndex<Zone>>[];
  }

  ZorphyPatch<Zone> diff(Zone previous, Zone next) {
    return ZonePatch.diff(previous, next);
  }

  Zone applyPatch(Zone entity, ZorphyPatch<Zone> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Zone entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Zone> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Zone.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Zone>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ZonePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Zone>>>(
          (value) => BoundaryOk<ZorphyPatch<Zone>>(value),
          (error) => BoundaryErr<ZorphyPatch<Zone>>(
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

  Object principalKeyOf(Zone entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Zone, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Zone> a, ZorphyPatch<Zone> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Zone> composePatches(
    ZorphyPatch<Zone> base,
    ZorphyPatch<Zone> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Zone, Object?>? _descriptorByPointer(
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
