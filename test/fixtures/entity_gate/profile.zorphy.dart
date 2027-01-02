// dart format width=80
part of 'profile.dart';

// ignore_for_file: type=lint
final class Profile
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Profile.fromTrusted({required this.profileId});

  final String profileId;

  static const ProfileLenses lenses = ProfileLenses();

  static const ZorphySingleKeyDescriptor<Profile> descriptor =
      _ProfileDescriptor._();

  static const String profileIdPointer = '/profileId';

  ProfileCopyWith get copyWith => _ProfileCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Profile && this.profileId == other.profileId;
  }

  @override
  int get hashCode => Object.hashAll([profileId]);

  @override
  String toString() => 'Profile(profileId: ${profileId})';

  String get principalKey => profileId;

  static ZorphyBoundaryResult<Profile> fromWire(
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
    } else if (persistedVersion > 2) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 2',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 2) {
      rawMap = migrateProfile(rawMap, persistedVersion);
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<Profile>(
        targetType: 'Profile',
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
        if (!<String>{'profileId'}.contains(key)) {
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
    final Object? raw_profileId = rawMap['profileId'];
    final String? _profileId = _boundaryAs<String>(
      raw_profileId,
      profileIdPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Profile>(
        targetType: 'Profile',
        violations: violations,
      );
    }
    return BoundaryOk<Profile>(Profile.fromTrusted(profileId: _profileId!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Profile',
      );
    }
    final map = <String, Object?>{};
    map['schemaVersion'] = 2;
    map['profileId'] = this.profileId;
    return map;
  }

  static ZorphyBoundaryResult<Profile> fromJson(Map<String, dynamic> json) {
    return Profile.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Profile].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Profile, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      profileIdPointer => ZorphyLens<Profile, Object?>(
        path: profileIdPointer,
        get: (root) => root.profileId,
        set: (root, value) => root.copyWith(profileId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ProfileCopyWith {
  Profile call({String? profileId});
}

final class _ProfileCopyWith implements ProfileCopyWith {
  const _ProfileCopyWith(this._value);

  final Profile _value;

  @override
  Profile call({Object? profileId}) {
    _value;
    return Profile.fromTrusted(
      profileId: profileId == null ? _value.profileId : profileId as String,
    );
  }
}

final class ProfilePatch implements ZorphyPatch<Profile> {
  ProfilePatch({PatchValue<String> profileId = const PatchValue.unchanged()})
    : profileId = profileId;

  final PatchValue<String> profileId;

  ProfilePatch withProfileId(String value) {
    return ProfilePatch(profileId: PatchValue.set(value));
  }

  @override
  bool get isEmpty {
    return profileId.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.profileId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Profile.profileIdPointer
            : '${Profile.profileIdPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Profile apply(covariant Profile target) {
    if (isEmpty) return target;
    return target.copyWith(
      profileId: this.profileId.isUnchanged
          ? target.profileId
          : this.profileId.valueOrNull,
    );
  }

  @override
  ProfilePatch compose(ZorphyPatch<Profile> next) {
    if (next.isEmpty) return this;
    if (next is! ProfilePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProfilePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProfilePatch(
      profileId: next.profileId.isUnchanged ? this.profileId : next.profileId,
    );
  }

  @override
  ProfilePatch invert(Profile before) {
    return ProfilePatch(
      profileId: this.profileId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.profileId),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.profileId.isSet) wire['profileId'] = this.profileId.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Profile',
      'patchKind': 'Profile',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProfilePatch diff(Profile previous, Profile next) {
    if (identical(previous, next)) return ProfilePatch();
    final patch_profileId = previous.profileId != next.profileId
        ? PatchValue<String>.set(next.profileId)
        : const PatchValue<String>.unchanged();
    return ProfilePatch(profileId: patch_profileId);
  }

  static ZorphyBoundaryResult<ProfilePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? profileIdValue;
    if (ops != null && ops.containsKey('profileId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['profileId'],
        '$prefix/profileId',
        violations,
      );
      profileIdValue = (() {
        final profileIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/profileId',
          violations,
        );
        return profileIdDecoded == null
            ? null
            : PatchValue<String>.set(profileIdDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProfilePatch>(
        targetType: 'ProfilePatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProfilePatch>(
      ProfilePatch(
        profileId: profileIdValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class ProfileMockData {
  ProfileMockData._();

  static Profile single({int seed = 0, int depth = 0}) {
    return Profile.fromTrusted(profileId: 'profileid-${seed}');
  }

  static Profile? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Profile> list({int count = 10}) {
    return List<Profile>.generate(count, (index) => single(seed: index));
  }

  static ProfilePatch samplePatch() {
    var patch = ProfilePatch();
    patch = patch.withProfileId('profileid-${0}');
    return patch;
  }
}

class ProfileWireFixtures {
  ProfileWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProfileMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('profileId'));
    maps.add(Map<String, Object?>.of(base)..['profileId'] = 12345);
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

/// Typed lenses over [Profile] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Profile.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProfileLenses {
  const ProfileLenses();

  ZorphyLens<Profile, String> get profileId =>
      const ZorphyLens<Profile, String>(
        path: Profile.profileIdPointer,
        get: _getProfileId,
        set: _setProfileId,
      );

  static String _getProfileId(Profile root) => root.profileId;

  static Profile _setProfileId(Profile root, String value) =>
      root.copyWith(profileId: value);
}

/// Typed field descriptors over [Profile] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProfileFields.all`.
abstract final class ProfileFields {
  static const ZorphyField<Profile, String> profileId =
      ZorphyField<Profile, String>(
        name: 'profileId',
        jsonKey: 'profileId',
        pointer: Profile.profileIdPointer,
        get: _getProfileId,
        set: _setProfileId,
      );

  static final List<ZorphyField<Profile, Object?>> all = List.unmodifiable([
    profileId.asObject,
  ]);

  static String _getProfileId(Profile root) => root.profileId;

  static Profile _setProfileId(Profile root, String value) =>
      root.copyWith(profileId: value);
}

/// The reflection-free descriptor for [Profile] (issue #251).
final class _ProfileDescriptor
    implements
        ZorphySingleKeyDescriptor<Profile>,
        ZorphyPatchWireDecodable<Profile>,
        ZorphyKeyMapDigestible<Profile>,
        ZorphySingleKeyDigestible<Profile> {
  const _ProfileDescriptor._();

  static final List<ZorphyDescriptorField<Profile, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Profile, Object?>(
      'profileId',
      (entity) => entity.profileId,
      (entity, value) => entity.copyWith(profileId: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [Profile.profileIdPointer];

  static final List<String> _descriptorWirePointers = [
    Profile.profileIdPointer,
  ];

  String get typeName {
    return 'Profile';
  }

  int get schemaVersion {
    return 2;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return migrateProfile;
  }

  List<ZorphyDescriptorField<Profile, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Profile, Object?>(
        'profileId',
        (entity) => entity.profileId,
        (entity, value) => entity.copyWith(profileId: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Profile, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Profile entity) {
    return <String, Object?>{'profileId': entity.profileId};
  }

  ZorphyBoundaryResult<void> validateKey(Profile entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Profile',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Profile entity) {
    return _keySegment('profileId', entity.profileId);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'profileId', 'expected String');
    }
    return _keySegment('profileId', key);
  }

  Object? keyComponent(Profile entity, String field) {
    switch (field) {
      case 'profileId':
        return entity.profileId;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['profileId'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Profile.profileIdPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Profile',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Profile, Object?>> get fields {
    return [
      ZorphyDescriptorField<Profile, Object?>(
        'profileId',
        (entity) => entity.profileId,
        (entity, value) => entity.copyWith(profileId: value as String),
      ),
    ];
  }

  List<ZorphyIndex<Profile>> get indexes {
    return const <ZorphyIndex<Profile>>[];
  }

  ZorphyPatch<Profile> diff(Profile previous, Profile next) {
    return ProfilePatch.diff(previous, next);
  }

  Profile applyPatch(Profile entity, ZorphyPatch<Profile> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Profile entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Profile> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Profile.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Profile>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProfilePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Profile>>>(
          (value) => BoundaryOk<ZorphyPatch<Profile>>(value),
          (error) => BoundaryErr<ZorphyPatch<Profile>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('profileId', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Profile entity) {
    return entity.profileId;
  }

  ZorphyDescriptorField<Profile, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Profile> a, ZorphyPatch<Profile> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Profile> composePatches(
    ZorphyPatch<Profile> base,
    ZorphyPatch<Profile> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Profile, Object?>? _descriptorByPointer(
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
