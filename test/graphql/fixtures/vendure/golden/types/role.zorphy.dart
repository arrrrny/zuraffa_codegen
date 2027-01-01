// dart format width=80
part of 'role.dart';

// ignore_for_file: type=lint
final class Role
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Role.fromTrusted({
    required List<Channel> channels,
    required this.code,
    required this.createdAt,
    required this.description,
    required this.id,
    required List<Permission> permissions,
    required this.updatedAt,
  }) : channels = List<Channel>.unmodifiable(channels),
       permissions = List<Permission>.unmodifiable(permissions);

  final List<Channel> channels;

  final String code;

  final DateTime createdAt;

  final String description;

  final String id;

  final List<Permission> permissions;

  final DateTime updatedAt;

  static const RoleLenses lenses = RoleLenses();

  static const ZorphySingleKeyDescriptor<Role> descriptor = _RoleDescriptor._();

  static const String channelsPointer = '/channels';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String permissionsPointer = '/permissions';

  static const String updatedAtPointer = '/updatedAt';

  RoleCopyWith get copyWith => _RoleCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Role &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        ZorphyCollections.equals(this.permissions, other.permissions) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(channels),
    code,
    createdAt,
    description,
    id,
    ZorphyCollections.hash(permissions),
    updatedAt,
  ]);

  @override
  String toString() =>
      'Role(channels: ${channels}, code: ${code}, createdAt: ${createdAt}, description: ${description}, id: ${id}, permissions: ${permissions}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Role> fromWire(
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
      return BoundaryErr<Role>(
        targetType: 'Role',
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
          'channels',
          'code',
          'createdAt',
          'description',
          'id',
          'permissions',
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
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_permissions = rawMap['permissions'];
    List<Permission>? _permissions;
    final list_permissions = _boundaryList(
      raw_permissions,
      permissionsPointer,
      violations,
    );
    if (list_permissions != null) {
      final decoded_permissions = <Permission>[];
      for (var i = 0; i < list_permissions.length; i++) {
        final path_permissions = permissionsPointer + '[$i]';
        final element_permissions = _boundaryEnumFromWire<Permission>(
          Permission.values,
          list_permissions[i],
          (v) => Permission.fromWire(v),
          path_permissions,
          violations,
          mode: mode,
        );
        if (element_permissions != null) {
          decoded_permissions.add(element_permissions);
        }
      }
      _permissions = decoded_permissions;
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Role>(targetType: 'Role', violations: violations);
    }
    return BoundaryOk<Role>(
      Role.fromTrusted(
        channels: _channels!,
        code: _code!,
        createdAt: _createdAt!,
        description: _description!,
        id: _id!,
        permissions: _permissions!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Role',
      );
    }
    final map = <String, Object?>{};
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['description'] = this.description;
    map['id'] = this.id;
    map['permissions'] = this.permissions.map((e) => e.toWire()).toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Role> fromJson(Map<String, dynamic> json) {
    return Role.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Role].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Role, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      channelsPointer => ZorphyLens<Role, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(channels: value as List<Channel>),
      ),
      codePointer => ZorphyLens<Role, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<Role, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      descriptionPointer => ZorphyLens<Role, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      idPointer => ZorphyLens<Role, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      permissionsPointer => ZorphyLens<Role, Object?>(
        path: permissionsPointer,
        get: (root) => root.permissions,
        set: (root, value) =>
            root.copyWith(permissions: value as List<Permission>),
      ),
      updatedAtPointer => ZorphyLens<Role, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class RoleCopyWith {
  Role call({
    List<Channel>? channels,
    String? code,
    DateTime? createdAt,
    String? description,
    String? id,
    List<Permission>? permissions,
    DateTime? updatedAt,
  });
}

final class _RoleCopyWith implements RoleCopyWith {
  const _RoleCopyWith(this._value);

  final Role _value;

  @override
  Role call({
    Object? channels,
    Object? code,
    Object? createdAt,
    Object? description,
    Object? id,
    Object? permissions,
    Object? updatedAt,
  }) {
    _value;
    return Role.fromTrusted(
      channels: channels == null ? _value.channels : channels as List<Channel>,
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      description: description == null
          ? _value.description
          : description as String,
      id: id == null ? _value.id : id as String,
      permissions: permissions == null
          ? _value.permissions
          : permissions as List<Permission>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class RolePatch implements ZorphyPatch<Role> {
  RolePatch({
    PatchValue<List<Channel>> channels = const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<List<Permission>> permissions = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : channels = channels,
       code = code,
       createdAt = createdAt,
       description = description,
       id = id,
       permissions = permissions,
       updatedAt = updatedAt;

  final PatchValue<List<Channel>> channels;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> description;

  final PatchValue<String> id;

  final PatchValue<List<Permission>> permissions;

  final PatchValue<DateTime> updatedAt;

  RolePatch withChannels(List<Channel> value) {
    return RolePatch(
      channels: PatchValue.set(value),
      code: this.code,
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      permissions: this.permissions,
      updatedAt: this.updatedAt,
    );
  }

  RolePatch withCode(String value) {
    return RolePatch(
      channels: this.channels,
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      permissions: this.permissions,
      updatedAt: this.updatedAt,
    );
  }

  RolePatch withCreatedAt(DateTime value) {
    return RolePatch(
      channels: this.channels,
      code: this.code,
      createdAt: PatchValue.set(value),
      description: this.description,
      id: this.id,
      permissions: this.permissions,
      updatedAt: this.updatedAt,
    );
  }

  RolePatch withDescription(String value) {
    return RolePatch(
      channels: this.channels,
      code: this.code,
      createdAt: this.createdAt,
      description: PatchValue.set(value),
      id: this.id,
      permissions: this.permissions,
      updatedAt: this.updatedAt,
    );
  }

  RolePatch withId(String value) {
    return RolePatch(
      channels: this.channels,
      code: this.code,
      createdAt: this.createdAt,
      description: this.description,
      id: PatchValue.set(value),
      permissions: this.permissions,
      updatedAt: this.updatedAt,
    );
  }

  RolePatch withPermissions(List<Permission> value) {
    return RolePatch(
      channels: this.channels,
      code: this.code,
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      permissions: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  RolePatch withUpdatedAt(DateTime value) {
    return RolePatch(
      channels: this.channels,
      code: this.code,
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      permissions: this.permissions,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return channels.isUnchanged &&
        code.isUnchanged &&
        createdAt.isUnchanged &&
        description.isUnchanged &&
        id.isUnchanged &&
        permissions.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Role.channelsPointer
            : '${Role.channelsPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty ? Role.codePointer : '${Role.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Role.createdAtPointer
            : '${Role.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Role.descriptionPointer
            : '${Role.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(pointer.isEmpty ? Role.idPointer : '${Role.idPointer}$pointer');
    }
    for (final pointer in this.permissions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Role.permissionsPointer
            : '${Role.permissionsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Role.updatedAtPointer
            : '${Role.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Role apply(covariant Role target) {
    if (isEmpty) return target;
    return target.copyWith(
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.valueOrNull,
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      permissions: this.permissions.isUnchanged
          ? target.permissions
          : this.permissions.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  RolePatch compose(ZorphyPatch<Role> next) {
    if (next.isEmpty) return this;
    if (next is! RolePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'RolePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return RolePatch(
      channels: next.channels.isUnchanged ? this.channels : next.channels,
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      id: next.id.isUnchanged ? this.id : next.id,
      permissions: next.permissions.isUnchanged
          ? this.permissions
          : next.permissions,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  RolePatch invert(Role before) {
    return RolePatch(
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channels),
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      permissions: this.permissions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.permissions),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.permissions.isSet)
      wire['permissions'] = this.permissions.valueOrNull
          ?.map((element) => EnumName(element).name)
          .toList();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Role',
      'patchKind': 'Role',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static RolePatch diff(Role previous, Role next) {
    if (identical(previous, next)) return RolePatch();
    final patch_channels =
        !zorphyCollectionEquals(previous.channels, next.channels)
        ? PatchValue<List<Channel>>.set(next.channels)
        : const PatchValue<List<Channel>>.unchanged();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_permissions =
        !zorphyCollectionEquals(previous.permissions, next.permissions)
        ? PatchValue<List<Permission>>.set(next.permissions)
        : const PatchValue<List<Permission>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return RolePatch(
      channels: patch_channels,
      code: patch_code,
      createdAt: patch_createdAt,
      description: patch_description,
      id: patch_id,
      permissions: patch_permissions,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<RolePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<List<Permission>>? permissionsValue;
    if (ops != null && ops.containsKey('permissions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['permissions'],
        '$prefix/permissions',
        violations,
      );
      permissionsValue = (() {
        final permissionsDecoded = ZorphyPatchWire.listValue<Permission>(
          rawValue,
          '$prefix/permissions',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.enumByName<Permission>(
                Permission.values,
                element,
                elementPath,
                violations,
                mode: mode,
              ),
        );
        return permissionsDecoded == null
            ? null
            : PatchValue<List<Permission>>.set(permissionsDecoded);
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
      return BoundaryErr<RolePatch>(
        targetType: 'RolePatch',
        violations: violations,
      );
    }
    return BoundaryOk<RolePatch>(
      RolePatch(
        channels: channelsValue ?? const PatchValue<List<Channel>>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        permissions:
            permissionsValue ?? const PatchValue<List<Permission>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class RoleMockData {
  RoleMockData._();

  static Role single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RoleMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Role.fromTrusted(
      channels: [?ChannelMockData.maybeSingle(seed: seed, depth: depth + 1)],
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      id: 'id-${seed}',
      permissions: [Permission.values[seed % Permission.values.length]],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Role? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Role> list({int count = 10}) {
    return List<Role>.generate(count, (index) => single(seed: index));
  }

  static RolePatch samplePatch() {
    var patch = RolePatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withPermissions([
      Permission.values[0 % Permission.values.length],
    ]);
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class RoleWireFixtures {
  RoleWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RoleMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('permissions'));
    maps.add(Map<String, Object?>.of(base)..['permissions'] = 'not-a-list');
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

/// Typed lenses over [Role] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Role.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RoleLenses {
  const RoleLenses();

  ZorphyLens<Role, List<Channel>> get channels =>
      const ZorphyLens<Role, List<Channel>>(
        path: Role.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<Channel> _getChannels(Role root) => root.channels;

  static Role _setChannels(Role root, List<Channel> value) =>
      root.copyWith(channels: value);

  ZorphyLens<Role, String> get code => const ZorphyLens<Role, String>(
    path: Role.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static String _getCode(Role root) => root.code;

  static Role _setCode(Role root, String value) => root.copyWith(code: value);

  ZorphyLens<Role, DateTime> get createdAt => const ZorphyLens<Role, DateTime>(
    path: Role.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static DateTime _getCreatedAt(Role root) => root.createdAt;

  static Role _setCreatedAt(Role root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Role, String> get description => const ZorphyLens<Role, String>(
    path: Role.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static String _getDescription(Role root) => root.description;

  static Role _setDescription(Role root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Role, String> get id => const ZorphyLens<Role, String>(
    path: Role.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Role root) => root.id;

  static Role _setId(Role root, String value) => root.copyWith(id: value);

  ZorphyLens<Role, List<Permission>> get permissions =>
      const ZorphyLens<Role, List<Permission>>(
        path: Role.permissionsPointer,
        get: _getPermissions,
        set: _setPermissions,
      );

  static List<Permission> _getPermissions(Role root) => root.permissions;

  static Role _setPermissions(Role root, List<Permission> value) =>
      root.copyWith(permissions: value);

  ZorphyLens<Role, DateTime> get updatedAt => const ZorphyLens<Role, DateTime>(
    path: Role.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static DateTime _getUpdatedAt(Role root) => root.updatedAt;

  static Role _setUpdatedAt(Role root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Role] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RoleFields.all`.
abstract final class RoleFields {
  static const ZorphyField<Role, List<Channel>> channels =
      ZorphyField<Role, List<Channel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: Role.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<Role, String> code = ZorphyField<Role, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: Role.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<Role, DateTime> createdAt =
      ZorphyField<Role, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Role.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Role, String> description =
      ZorphyField<Role, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Role.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Role, String> id = ZorphyField<Role, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Role.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Role, List<Permission>> permissions =
      ZorphyField<Role, List<Permission>>(
        name: 'permissions',
        jsonKey: 'permissions',
        pointer: Role.permissionsPointer,
        get: _getPermissions,
        set: _setPermissions,
      );

  static const ZorphyField<Role, DateTime> updatedAt =
      ZorphyField<Role, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Role.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Role, Object?>> all = List.unmodifiable([
    channels.asObject,
    code.asObject,
    createdAt.asObject,
    description.asObject,
    id.asObject,
    permissions.asObject,
    updatedAt.asObject,
  ]);

  static List<Channel> _getChannels(Role root) => root.channels;

  static Role _setChannels(Role root, List<Channel> value) =>
      root.copyWith(channels: value);

  static String _getCode(Role root) => root.code;

  static Role _setCode(Role root, String value) => root.copyWith(code: value);

  static DateTime _getCreatedAt(Role root) => root.createdAt;

  static Role _setCreatedAt(Role root, DateTime value) =>
      root.copyWith(createdAt: value);

  static String _getDescription(Role root) => root.description;

  static Role _setDescription(Role root, String value) =>
      root.copyWith(description: value);

  static String _getId(Role root) => root.id;

  static Role _setId(Role root, String value) => root.copyWith(id: value);

  static List<Permission> _getPermissions(Role root) => root.permissions;

  static Role _setPermissions(Role root, List<Permission> value) =>
      root.copyWith(permissions: value);

  static DateTime _getUpdatedAt(Role root) => root.updatedAt;

  static Role _setUpdatedAt(Role root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Role] (issue #251).
final class _RoleDescriptor
    implements
        ZorphySingleKeyDescriptor<Role>,
        ZorphyPatchWireDecodable<Role>,
        ZorphyKeyMapDigestible<Role>,
        ZorphySingleKeyDigestible<Role> {
  const _RoleDescriptor._();

  static final List<ZorphyDescriptorField<Role, Object?>> _descriptorAllFields =
      [
        (ZorphyDescriptorField<Role, Object?>(
          'channels',
          (entity) => entity.channels,
          (entity, value) => entity.copyWith(channels: value as List<Channel>),
        )),
        (ZorphyDescriptorField<Role, Object?>(
          'code',
          (entity) => entity.code,
          (entity, value) => entity.copyWith(code: value as String),
        )),
        (ZorphyDescriptorField<Role, Object?>(
          'createdAt',
          (entity) => entity.createdAt,
          (entity, value) => entity.copyWith(createdAt: value as DateTime),
        )),
        (ZorphyDescriptorField<Role, Object?>(
          'description',
          (entity) => entity.description,
          (entity, value) => entity.copyWith(description: value as String),
        )),
        (ZorphyDescriptorField<Role, Object?>(
          'id',
          (entity) => entity.id,
          (entity, value) => entity.copyWith(id: value as String),
        )),
        (ZorphyDescriptorField<Role, Object?>(
          'permissions',
          (entity) => entity.permissions,
          (entity, value) =>
              entity.copyWith(permissions: value as List<Permission>),
        )),
        (ZorphyDescriptorField<Role, Object?>(
          'updatedAt',
          (entity) => entity.updatedAt,
          (entity, value) => entity.copyWith(updatedAt: value as DateTime),
        )),
      ];

  static final List<String> _descriptorPointers = [
    Role.channelsPointer,
    Role.codePointer,
    Role.createdAtPointer,
    Role.descriptionPointer,
    Role.idPointer,
    Role.permissionsPointer,
    Role.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Role.channelsPointer,
    Role.codePointer,
    Role.createdAtPointer,
    Role.descriptionPointer,
    Role.idPointer,
    Role.permissionsPointer,
    Role.updatedAtPointer,
  ];

  String get typeName {
    return 'Role';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Role, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Role, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Role, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Role entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Role entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Role',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Role entity) {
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

  Object? keyComponent(Role entity, String field) {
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
          path: Role.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Role',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Role, Object?>> get fields {
    return [
      ZorphyDescriptorField<Role, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(channels: value as List<Channel>),
      ),
      ZorphyDescriptorField<Role, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<Role, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Role, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<Role, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Role, Object?>(
        'permissions',
        (entity) => entity.permissions,
        (entity, value) =>
            entity.copyWith(permissions: value as List<Permission>),
      ),
      ZorphyDescriptorField<Role, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Role>> get indexes {
    return const <ZorphyIndex<Role>>[];
  }

  ZorphyPatch<Role> diff(Role previous, Role next) {
    return RolePatch.diff(previous, next);
  }

  Role applyPatch(Role entity, ZorphyPatch<Role> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Role entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Role> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Role.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Role>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return RolePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Role>>>(
          (value) => BoundaryOk<ZorphyPatch<Role>>(value),
          (error) => BoundaryErr<ZorphyPatch<Role>>(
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

  Object principalKeyOf(Role entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Role, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Role> a, ZorphyPatch<Role> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Role> composePatches(
    ZorphyPatch<Role> base,
    ZorphyPatch<Role> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Role, Object?>? _descriptorByPointer(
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
