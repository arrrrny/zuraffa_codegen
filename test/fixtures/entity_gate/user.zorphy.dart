// dart format width=80
part of 'user.dart';

// ignore_for_file: type=lint
final class User
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const User.fromTrusted({required this.id, required this.name});

  final String id;

  final String name;

  static const UserLenses lenses = UserLenses();

  static const ZorphySingleKeyDescriptor<User> descriptor = _UserDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  UserCopyWith get copyWith => _UserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && this.id == other.id && this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([id, name]);

  @override
  String toString() => 'User(id: ${id}, name: ${name})';

  String get principalKey => id;

  static ZorphyBoundaryResult<User> fromWire(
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
      return BoundaryErr<User>(
        targetType: 'User',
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
        if (!<String>{'id', 'name'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<User>(targetType: 'User', violations: violations);
    }
    return BoundaryOk<User>(User.fromTrusted(id: _id!, name: _name!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding User',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<User> fromJson(Map<String, dynamic> json) {
    return User.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [User].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<User, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<User, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<User, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class UserCopyWith {
  User call({String? id, String? name});
}

final class _UserCopyWith implements UserCopyWith {
  const _UserCopyWith(this._value);

  final User _value;

  @override
  User call({Object? id, Object? name}) {
    _value;
    return User.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

final class UserPatch implements ZorphyPatch<User> {
  UserPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
  }) : id = id,
       name = name;

  final PatchValue<String> id;

  final PatchValue<String> name;

  UserPatch withId(String value) {
    return UserPatch(id: PatchValue.set(value), name: this.name);
  }

  UserPatch withName(String value) {
    return UserPatch(id: this.id, name: PatchValue.set(value));
  }

  @override
  bool get isEmpty {
    return id.isUnchanged && name.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(pointer.isEmpty ? User.idPointer : '${User.idPointer}$pointer');
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty ? User.namePointer : '${User.namePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  User apply(covariant User target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
    );
  }

  @override
  UserPatch compose(ZorphyPatch<User> next) {
    if (next.isEmpty) return this;
    if (next is! UserPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'UserPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return UserPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      name: next.name.isUnchanged ? this.name : next.name,
    );
  }

  @override
  UserPatch invert(User before) {
    return UserPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'User',
      'patchKind': 'User',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static UserPatch diff(User previous, User next) {
    if (identical(previous, next)) return UserPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    return UserPatch(id: patch_id, name: patch_name);
  }

  static ZorphyBoundaryResult<UserPatch> fromWire(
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
    if (violations.isNotEmpty) {
      return BoundaryErr<UserPatch>(
        targetType: 'UserPatch',
        violations: violations,
      );
    }
    return BoundaryOk<UserPatch>(
      UserPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class UserMockData {
  UserMockData._();

  static User single({int seed = 0, int depth = 0}) {
    return User.fromTrusted(id: 'id-${seed}', name: 'name-${seed}');
  }

  static User? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<User> list({int count = 10}) {
    return List<User>.generate(count, (index) => single(seed: index));
  }

  static UserPatch samplePatch() {
    var patch = UserPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    return patch;
  }
}

class UserWireFixtures {
  UserWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UserMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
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

/// Typed lenses over [User] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `User.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UserLenses {
  const UserLenses();

  ZorphyLens<User, String> get id => const ZorphyLens<User, String>(
    path: User.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(User root) => root.id;

  static User _setId(User root, String value) => root.copyWith(id: value);

  ZorphyLens<User, String> get name => const ZorphyLens<User, String>(
    path: User.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(User root) => root.name;

  static User _setName(User root, String value) => root.copyWith(name: value);
}

/// Typed field descriptors over [User] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UserFields.all`.
abstract final class UserFields {
  static const ZorphyField<User, String> id = ZorphyField<User, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: User.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<User, String> name = ZorphyField<User, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: User.namePointer,
    get: _getName,
    set: _setName,
  );

  static final List<ZorphyField<User, Object?>> all = List.unmodifiable([
    id.asObject,
    name.asObject,
  ]);

  static String _getId(User root) => root.id;

  static User _setId(User root, String value) => root.copyWith(id: value);

  static String _getName(User root) => root.name;

  static User _setName(User root, String value) => root.copyWith(name: value);
}

/// The reflection-free descriptor for [User] (issue #251).
final class _UserDescriptor
    implements
        ZorphySingleKeyDescriptor<User>,
        ZorphyPatchWireDecodable<User>,
        ZorphyKeyMapDigestible<User>,
        ZorphySingleKeyDigestible<User> {
  const _UserDescriptor._();

  static final List<ZorphyDescriptorField<User, Object?>> _descriptorAllFields =
      [
        (ZorphyDescriptorField<User, Object?>(
          'id',
          (entity) => entity.id,
          (entity, value) => entity.copyWith(id: value as String),
        )),
        (ZorphyDescriptorField<User, Object?>(
          'name',
          (entity) => entity.name,
          (entity, value) => entity.copyWith(name: value as String),
        )),
      ];

  static final List<String> _descriptorPointers = [
    User.idPointer,
    User.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    User.idPointer,
    User.namePointer,
  ];

  String get typeName {
    return 'User';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<User, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<User, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<User, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(User entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(User entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'User',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(User entity) {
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

  Object? keyComponent(User entity, String field) {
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
          path: User.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'User',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<User, Object?>> get fields {
    return [
      ZorphyDescriptorField<User, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<User, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  List<ZorphyIndex<User>> get indexes {
    return const <ZorphyIndex<User>>[];
  }

  ZorphyPatch<User> diff(User previous, User next) {
    return UserPatch.diff(previous, next);
  }

  User applyPatch(User entity, ZorphyPatch<User> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(User entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<User> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return User.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<User>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return UserPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<User>>>(
          (value) => BoundaryOk<ZorphyPatch<User>>(value),
          (error) => BoundaryErr<ZorphyPatch<User>>(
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

  Object principalKeyOf(User entity) {
    return entity.id;
  }

  ZorphyDescriptorField<User, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<User> a, ZorphyPatch<User> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<User> composePatches(
    ZorphyPatch<User> base,
    ZorphyPatch<User> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<User, Object?>? _descriptorByPointer(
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
