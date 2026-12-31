// dart format width=80
part of 'user.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class User
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  User.fromTrusted({
    required List<AuthenticationMethod> authenticationMethods,
    required this.createdAt,
    this.customFields,
    required this.id,
    required this.identifier,
    this.lastLogin,
    required List<Role> roles,
    required this.updatedAt,
    required this.verified,
  }) : authenticationMethods = List<AuthenticationMethod>.unmodifiable(
         authenticationMethods,
       ),
       roles = List<Role>.unmodifiable(roles);

  final List<AuthenticationMethod> authenticationMethods;

  final DateTime createdAt;

  final Object? customFields;

  final String id;

  final String identifier;

  final DateTime? lastLogin;

  final List<Role> roles;

  final DateTime updatedAt;

  final bool verified;

  static const UserLenses lenses = UserLenses();

  static const ZorphySingleKeyDescriptor<User> descriptor = _UserDescriptor._();

  static const String authenticationMethodsPointer = '/authenticationMethods';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String idPointer = '/id';

  static const String identifierPointer = '/identifier';

  static const String lastLoginPointer = '/lastLogin';

  static const String rolesPointer = '/roles';

  static const String updatedAtPointer = '/updatedAt';

  static const String verifiedPointer = '/verified';

  UserCopyWith get copyWith => _UserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        ZorphyCollections.equals(
          this.authenticationMethods,
          other.authenticationMethods,
        ) &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.id == other.id &&
        this.identifier == other.identifier &&
        this.lastLogin == other.lastLogin &&
        ZorphyCollections.equals(this.roles, other.roles) &&
        this.updatedAt == other.updatedAt &&
        this.verified == other.verified;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(authenticationMethods),
    createdAt,
    customFields,
    id,
    identifier,
    lastLogin,
    ZorphyCollections.hash(roles),
    updatedAt,
    verified,
  ]);

  @override
  String toString() =>
      'User(authenticationMethods: ${authenticationMethods}, createdAt: ${createdAt}, customFields: ${customFields}, id: ${id}, identifier: ${identifier}, lastLogin: ${lastLogin}, roles: ${roles}, updatedAt: ${updatedAt}, verified: ${verified})';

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
        if (!<String>{
          'authenticationMethods',
          'createdAt',
          'customFields',
          'id',
          'identifier',
          'lastLogin',
          'roles',
          'updatedAt',
          'verified',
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
    final Object? raw_authenticationMethods = rawMap['authenticationMethods'];
    List<AuthenticationMethod>? _authenticationMethods;
    final list_authenticationMethods = _boundaryList(
      raw_authenticationMethods,
      authenticationMethodsPointer,
      violations,
    );
    if (list_authenticationMethods != null) {
      final decoded_authenticationMethods = <AuthenticationMethod>[];
      for (var i = 0; i < list_authenticationMethods.length; i++) {
        final path_authenticationMethods =
            authenticationMethodsPointer + '[$i]';
        final element_authenticationMethods = _boundaryObject(
          list_authenticationMethods[i],
          path_authenticationMethods,
          violations,
        );
        if (element_authenticationMethods != null) {
          AuthenticationMethod.fromWire(
            element_authenticationMethods,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_authenticationMethods.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_authenticationMethods),
            ),
          );
        }
      }
      _authenticationMethods = decoded_authenticationMethods;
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
    final Object? raw_identifier = rawMap['identifier'];
    final String? _identifier = _boundaryAs<String>(
      raw_identifier,
      identifierPointer,
      violations,
    );
    final Object? raw_lastLogin = rawMap['lastLogin'];
    DateTime? _lastLogin;
    if (raw_lastLogin != null) {
      _lastLogin = _boundaryDateTime(
        raw_lastLogin,
        lastLoginPointer,
        violations,
      );
    }
    final Object? raw_roles = rawMap['roles'];
    List<Role>? _roles;
    final list_roles = _boundaryList(raw_roles, rolesPointer, violations);
    if (list_roles != null) {
      final decoded_roles = <Role>[];
      for (var i = 0; i < list_roles.length; i++) {
        final path_roles = rolesPointer + '[$i]';
        final element_roles = _boundaryObject(
          list_roles[i],
          path_roles,
          violations,
        );
        if (element_roles != null) {
          Role.fromWire(
            element_roles,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_roles.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_roles),
            ),
          );
        }
      }
      _roles = decoded_roles;
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_verified = rawMap['verified'];
    final bool? _verified = _boundaryAs<bool>(
      raw_verified,
      verifiedPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<User>(targetType: 'User', violations: violations);
    }
    return BoundaryOk<User>(
      User.fromTrusted(
        authenticationMethods: _authenticationMethods!,
        createdAt: _createdAt!,
        customFields: _customFields,
        id: _id!,
        identifier: _identifier!,
        lastLogin: _lastLogin,
        roles: _roles!,
        updatedAt: _updatedAt!,
        verified: _verified!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding User',
      );
    }
    final map = <String, Object?>{};
    map['authenticationMethods'] = this.authenticationMethods
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['id'] = this.id;
    map['identifier'] = this.identifier;
    final _lastLogin = this.lastLogin;
    if (_lastLogin != null) {
      map['lastLogin'] = _lastLogin.toIso8601String();
    }
    map['roles'] = this.roles
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['verified'] = this.verified;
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
      authenticationMethodsPointer => ZorphyLens<User, Object?>(
        path: authenticationMethodsPointer,
        get: (root) => root.authenticationMethods,
        set: (root, value) => root.copyWith(
          authenticationMethods: value as List<AuthenticationMethod>,
        ),
      ),
      createdAtPointer => ZorphyLens<User, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<User, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      idPointer => ZorphyLens<User, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      identifierPointer => ZorphyLens<User, Object?>(
        path: identifierPointer,
        get: (root) => root.identifier,
        set: (root, value) => root.copyWith(identifier: value as String),
      ),
      lastLoginPointer => ZorphyLens<User, Object?>(
        path: lastLoginPointer,
        get: (root) => root.lastLogin,
        set: (root, value) => root.copyWith(lastLogin: value as DateTime?),
      ),
      rolesPointer => ZorphyLens<User, Object?>(
        path: rolesPointer,
        get: (root) => root.roles,
        set: (root, value) => root.copyWith(roles: value as List<Role>),
      ),
      updatedAtPointer => ZorphyLens<User, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      verifiedPointer => ZorphyLens<User, Object?>(
        path: verifiedPointer,
        get: (root) => root.verified,
        set: (root, value) => root.copyWith(verified: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class UserCopyWith {
  User call({
    List<AuthenticationMethod>? authenticationMethods,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? id,
    String? identifier,
    Object? lastLogin = _sentinel,
    List<Role>? roles,
    DateTime? updatedAt,
    bool? verified,
  });
}

final class _UserCopyWith implements UserCopyWith {
  const _UserCopyWith(this._value);

  final User _value;

  @override
  User call({
    Object? authenticationMethods,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? id,
    Object? identifier,
    Object? lastLogin = _sentinel,
    Object? roles,
    Object? updatedAt,
    Object? verified,
  }) {
    _value;
    return User.fromTrusted(
      authenticationMethods: authenticationMethods == null
          ? _value.authenticationMethods
          : authenticationMethods as List<AuthenticationMethod>,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      id: id == null ? _value.id : id as String,
      identifier: identifier == null ? _value.identifier : identifier as String,
      lastLogin: _zorphyCopyWithIdentical(lastLogin, _sentinel)
          ? _value.lastLogin
          : lastLogin as DateTime?,
      roles: roles == null ? _value.roles : roles as List<Role>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      verified: verified == null ? _value.verified : verified as bool,
    );
  }
}

final class UserPatch implements ZorphyPatch<User> {
  UserPatch({
    PatchValue<List<AuthenticationMethod>> authenticationMethods =
        const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> identifier = const PatchValue.unchanged(),
    PatchValue<DateTime?> lastLogin = const PatchValue.unchanged(),
    PatchValue<List<Role>> roles = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<bool> verified = const PatchValue.unchanged(),
  }) : authenticationMethods = authenticationMethods,
       createdAt = createdAt,
       customFields = customFields,
       id = id,
       identifier = identifier,
       lastLogin = lastLogin,
       roles = roles,
       updatedAt = updatedAt,
       verified = verified;

  final PatchValue<List<AuthenticationMethod>> authenticationMethods;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> id;

  final PatchValue<String> identifier;

  final PatchValue<DateTime?> lastLogin;

  final PatchValue<List<Role>> roles;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<bool> verified;

  UserPatch withAuthenticationMethods(List<AuthenticationMethod> value) {
    return UserPatch(
      authenticationMethods: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      identifier: this.identifier,
      lastLogin: this.lastLogin,
      roles: this.roles,
      updatedAt: this.updatedAt,
      verified: this.verified,
    );
  }

  UserPatch withCreatedAt(DateTime value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      id: this.id,
      identifier: this.identifier,
      lastLogin: this.lastLogin,
      roles: this.roles,
      updatedAt: this.updatedAt,
      verified: this.verified,
    );
  }

  UserPatch withCustomFields(Object? value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      id: this.id,
      identifier: this.identifier,
      lastLogin: this.lastLogin,
      roles: this.roles,
      updatedAt: this.updatedAt,
      verified: this.verified,
    );
  }

  UserPatch withId(String value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: PatchValue.set(value),
      identifier: this.identifier,
      lastLogin: this.lastLogin,
      roles: this.roles,
      updatedAt: this.updatedAt,
      verified: this.verified,
    );
  }

  UserPatch withIdentifier(String value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      identifier: PatchValue.set(value),
      lastLogin: this.lastLogin,
      roles: this.roles,
      updatedAt: this.updatedAt,
      verified: this.verified,
    );
  }

  UserPatch withLastLogin(DateTime? value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      identifier: this.identifier,
      lastLogin: PatchValue.set(value),
      roles: this.roles,
      updatedAt: this.updatedAt,
      verified: this.verified,
    );
  }

  UserPatch withRoles(List<Role> value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      identifier: this.identifier,
      lastLogin: this.lastLogin,
      roles: PatchValue.set(value),
      updatedAt: this.updatedAt,
      verified: this.verified,
    );
  }

  UserPatch withUpdatedAt(DateTime value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      identifier: this.identifier,
      lastLogin: this.lastLogin,
      roles: this.roles,
      updatedAt: PatchValue.set(value),
      verified: this.verified,
    );
  }

  UserPatch withVerified(bool value) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods,
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      identifier: this.identifier,
      lastLogin: this.lastLogin,
      roles: this.roles,
      updatedAt: this.updatedAt,
      verified: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return authenticationMethods.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        id.isUnchanged &&
        identifier.isUnchanged &&
        lastLogin.isUnchanged &&
        roles.isUnchanged &&
        updatedAt.isUnchanged &&
        verified.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.authenticationMethods.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? User.authenticationMethodsPointer
            : '${User.authenticationMethodsPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? User.createdAtPointer
            : '${User.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? User.customFieldsPointer
            : '${User.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(pointer.isEmpty ? User.idPointer : '${User.idPointer}$pointer');
    }
    for (final pointer in this.identifier.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? User.identifierPointer
            : '${User.identifierPointer}$pointer',
      );
    }
    for (final pointer in this.lastLogin.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? User.lastLoginPointer
            : '${User.lastLoginPointer}$pointer',
      );
    }
    for (final pointer in this.roles.changedPaths) {
      paths.add(
        pointer.isEmpty ? User.rolesPointer : '${User.rolesPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? User.updatedAtPointer
            : '${User.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.verified.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? User.verifiedPointer
            : '${User.verifiedPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  User apply(covariant User target) {
    if (isEmpty) return target;
    return target.copyWith(
      authenticationMethods: this.authenticationMethods.isUnchanged
          ? target.authenticationMethods
          : this.authenticationMethods.isDelta
          ? this.authenticationMethods.deltaOrNull!.apply(
              target.authenticationMethods,
            )
          : this.authenticationMethods.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      identifier: this.identifier.isUnchanged
          ? target.identifier
          : this.identifier.valueOrNull,
      lastLogin: this.lastLogin.isUnchanged
          ? target.lastLogin
          : this.lastLogin.valueOrNull,
      roles: this.roles.isUnchanged
          ? target.roles
          : this.roles.isDelta
          ? this.roles.deltaOrNull!.apply(target.roles)
          : this.roles.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      verified: this.verified.isUnchanged
          ? target.verified
          : this.verified.valueOrNull,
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
      authenticationMethods: next.authenticationMethods.isUnchanged
          ? this.authenticationMethods
          : next.authenticationMethods.isSet
          ? next.authenticationMethods
          : this.authenticationMethods.isUnchanged
          ? next.authenticationMethods
          : this.authenticationMethods.isDelta
          ? PatchValue.delta(
              this.authenticationMethods.deltaOrNull!.compose(
                next.authenticationMethods.deltaOrNull!,
              ),
            )
          : PatchValue.set(
              next.authenticationMethods.deltaOrNull!.apply(
                this.authenticationMethods.valueOrNull!,
              ),
            ),
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      id: next.id.isUnchanged ? this.id : next.id,
      identifier: next.identifier.isUnchanged
          ? this.identifier
          : next.identifier,
      lastLogin: next.lastLogin.isUnchanged ? this.lastLogin : next.lastLogin,
      roles: next.roles.isUnchanged
          ? this.roles
          : next.roles.isSet
          ? next.roles
          : this.roles.isUnchanged
          ? next.roles
          : this.roles.isDelta
          ? PatchValue.delta(
              this.roles.deltaOrNull!.compose(next.roles.deltaOrNull!),
            )
          : PatchValue.set(
              next.roles.deltaOrNull!.apply(this.roles.valueOrNull!),
            ),
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      verified: next.verified.isUnchanged ? this.verified : next.verified,
    );
  }

  @override
  UserPatch invert(User before) {
    return UserPatch(
      authenticationMethods: this.authenticationMethods.isUnchanged
          ? const PatchValue.unchanged()
          : this.authenticationMethods.isDelta
          ? PatchValue.delta(
              this.authenticationMethods.deltaOrNull!.invert(
                before.authenticationMethods,
              ),
            )
          : PatchValue.set(before.authenticationMethods),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      identifier: this.identifier.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.identifier),
      lastLogin: this.lastLogin.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lastLogin),
      roles: this.roles.isUnchanged
          ? const PatchValue.unchanged()
          : this.roles.isDelta
          ? PatchValue.delta(this.roles.deltaOrNull!.invert(before.roles))
          : PatchValue.set(before.roles),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      verified: this.verified.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.verified),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.authenticationMethods.isSet)
      wire['authenticationMethods'] = this.authenticationMethods.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.authenticationMethods.isDelta)
      wire['authenticationMethods'] =
          (this.authenticationMethods.deltaOrNull!
                  as ListPatchDelta<AuthenticationMethod>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.identifier.isSet) wire['identifier'] = this.identifier.valueOrNull;
    if (this.lastLogin.isSet)
      wire['lastLogin'] = this.lastLogin.valueOrNull?.toIso8601String();
    if (this.roles.isSet)
      wire['roles'] = this.roles.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.roles.isDelta)
      wire['roles'] = (this.roles.deltaOrNull! as ListPatchDelta<Role>)
          .mapElements((element) => element.toWire())
          .toWire();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.verified.isSet) wire['verified'] = this.verified.valueOrNull;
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
    final patch_authenticationMethods =
        !zorphyCollectionEquals(
          previous.authenticationMethods,
          next.authenticationMethods,
        )
        ? PatchValue<List<AuthenticationMethod>>.delta(
            ListPatchDelta.diffKeyed(
              previous.authenticationMethods,
              next.authenticationMethods,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<AuthenticationMethod>>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_identifier = previous.identifier != next.identifier
        ? PatchValue<String>.set(next.identifier)
        : const PatchValue<String>.unchanged();
    final patch_lastLogin = previous.lastLogin != next.lastLogin
        ? PatchValue<DateTime?>.set(next.lastLogin)
        : const PatchValue<DateTime?>.unchanged();
    final patch_roles = !zorphyCollectionEquals(previous.roles, next.roles)
        ? PatchValue<List<Role>>.delta(
            ListPatchDelta.diffKeyed(
              previous.roles,
              next.roles,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<Role>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_verified = previous.verified != next.verified
        ? PatchValue<bool>.set(next.verified)
        : const PatchValue<bool>.unchanged();
    return UserPatch(
      authenticationMethods: patch_authenticationMethods,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      id: patch_id,
      identifier: patch_identifier,
      lastLogin: patch_lastLogin,
      roles: patch_roles,
      updatedAt: patch_updatedAt,
      verified: patch_verified,
    );
  }

  static ZorphyBoundaryResult<UserPatch> fromWire(Map<String, Object?> raw) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<List<AuthenticationMethod>>? authenticationMethodsValue;
    if (ops != null && ops.containsKey('authenticationMethods')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['authenticationMethods'],
        '$prefix/authenticationMethods',
        violations,
      );
      authenticationMethodsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<AuthenticationMethod>(
            rawValue,
            '$prefix/authenticationMethods',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : AuthenticationMethod.fromWire(
                      map,
                    ).fold<AuthenticationMethod?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<AuthenticationMethod>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<AuthenticationMethod>(
            rawValue,
            '$prefix/authenticationMethods',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : AuthenticationMethod.fromWire(
                      map,
                    ).fold<AuthenticationMethod?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<AuthenticationMethod>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/authenticationMethods',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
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
    PatchValue<String>? identifierValue;
    if (ops != null && ops.containsKey('identifier')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['identifier'],
        '$prefix/identifier',
        violations,
      );
      identifierValue = (() {
        final identifierDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/identifier',
          violations,
        );
        return identifierDecoded == null
            ? null
            : PatchValue<String>.set(identifierDecoded);
      })();
    }
    PatchValue<DateTime?>? lastLoginValue;
    if (ops != null && ops.containsKey('lastLogin')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lastLogin'],
        '$prefix/lastLogin',
        violations,
      );
      lastLoginValue = (() {
        if (rawValue == null) return PatchValue<DateTime?>.set(null);
        final lastLoginDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/lastLogin',
          violations,
        );
        return lastLoginDecoded == null
            ? null
            : PatchValue<DateTime?>.set(lastLoginDecoded);
      })();
    }
    PatchValue<List<Role>>? rolesValue;
    if (ops != null && ops.containsKey('roles')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['roles'],
        '$prefix/roles',
        violations,
      );
      rolesValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<Role>(
            rawValue,
            '$prefix/roles',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : Role.fromWire(map).fold<Role?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null ? null : PatchValue<List<Role>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<Role>(
            rawValue,
            '$prefix/roles',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : Role.fromWire(map).fold<Role?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null ? null : PatchValue<List<Role>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/roles',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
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
    PatchValue<bool>? verifiedValue;
    if (ops != null && ops.containsKey('verified')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['verified'],
        '$prefix/verified',
        violations,
      );
      verifiedValue = (() {
        final verifiedDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/verified',
          violations,
        );
        return verifiedDecoded == null
            ? null
            : PatchValue<bool>.set(verifiedDecoded);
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
        authenticationMethods:
            authenticationMethodsValue ??
            const PatchValue<List<AuthenticationMethod>>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        identifier: identifierValue ?? const PatchValue<String>.unchanged(),
        lastLogin: lastLoginValue ?? const PatchValue<DateTime?>.unchanged(),
        roles: rolesValue ?? const PatchValue<List<Role>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        verified: verifiedValue ?? const PatchValue<bool>.unchanged(),
      ),
    );
  }
}

class UserMockData {
  UserMockData._();

  static User single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UserMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return User.fromTrusted(
      authenticationMethods: [
        ?AuthenticationMethodMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      identifier: 'identifier-${seed}',
      lastLogin: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 971)),
      roles: [?RoleMockData.maybeSingle(seed: seed, depth: depth + 1)],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      verified: seed.isEven,
    );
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
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withIdentifier('identifier-${0}');
    patch = patch.withLastLogin(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 971)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withVerified(0.isEven);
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
    maps.add(Map<String, Object?>.of(base)..remove('authenticationMethods'));
    maps.add(
      Map<String, Object?>.of(base)..['authenticationMethods'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('identifier'));
    maps.add(Map<String, Object?>.of(base)..['identifier'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['lastLogin'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('roles'));
    maps.add(Map<String, Object?>.of(base)..['roles'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('verified'));
    maps.add(Map<String, Object?>.of(base)..['verified'] = 'not-a-bool');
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

/// Typed lenses over [User] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `User.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UserLenses {
  const UserLenses();

  ZorphyLens<User, List<AuthenticationMethod>> get authenticationMethods =>
      const ZorphyLens<User, List<AuthenticationMethod>>(
        path: User.authenticationMethodsPointer,
        get: _getAuthenticationMethods,
        set: _setAuthenticationMethods,
      );

  static List<AuthenticationMethod> _getAuthenticationMethods(User root) =>
      root.authenticationMethods;

  static User _setAuthenticationMethods(
    User root,
    List<AuthenticationMethod> value,
  ) => root.copyWith(authenticationMethods: value);

  ZorphyLens<User, DateTime> get createdAt => const ZorphyLens<User, DateTime>(
    path: User.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static DateTime _getCreatedAt(User root) => root.createdAt;

  static User _setCreatedAt(User root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<User, Object?> get customFields => const ZorphyLens<User, Object?>(
    path: User.customFieldsPointer,
    get: _getCustomFields,
    set: _setCustomFields,
  );

  static Object? _getCustomFields(User root) => root.customFields;

  static User _setCustomFields(User root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<User, String> get id => const ZorphyLens<User, String>(
    path: User.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(User root) => root.id;

  static User _setId(User root, String value) => root.copyWith(id: value);

  ZorphyLens<User, String> get identifier => const ZorphyLens<User, String>(
    path: User.identifierPointer,
    get: _getIdentifier,
    set: _setIdentifier,
  );

  static String _getIdentifier(User root) => root.identifier;

  static User _setIdentifier(User root, String value) =>
      root.copyWith(identifier: value);

  ZorphyLens<User, DateTime?> get lastLogin =>
      const ZorphyLens<User, DateTime?>(
        path: User.lastLoginPointer,
        get: _getLastLogin,
        set: _setLastLogin,
      );

  static DateTime? _getLastLogin(User root) => root.lastLogin;

  static User _setLastLogin(User root, DateTime? value) =>
      root.copyWith(lastLogin: value);

  ZorphyLens<User, List<Role>> get roles => const ZorphyLens<User, List<Role>>(
    path: User.rolesPointer,
    get: _getRoles,
    set: _setRoles,
  );

  static List<Role> _getRoles(User root) => root.roles;

  static User _setRoles(User root, List<Role> value) =>
      root.copyWith(roles: value);

  ZorphyLens<User, DateTime> get updatedAt => const ZorphyLens<User, DateTime>(
    path: User.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static DateTime _getUpdatedAt(User root) => root.updatedAt;

  static User _setUpdatedAt(User root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<User, bool> get verified => const ZorphyLens<User, bool>(
    path: User.verifiedPointer,
    get: _getVerified,
    set: _setVerified,
  );

  static bool _getVerified(User root) => root.verified;

  static User _setVerified(User root, bool value) =>
      root.copyWith(verified: value);
}

/// Typed field descriptors over [User] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UserFields.all`.
abstract final class UserFields {
  static const ZorphyField<User, List<AuthenticationMethod>>
  authenticationMethods = ZorphyField<User, List<AuthenticationMethod>>(
    name: 'authenticationMethods',
    jsonKey: 'authenticationMethods',
    pointer: User.authenticationMethodsPointer,
    get: _getAuthenticationMethods,
    set: _setAuthenticationMethods,
  );

  static const ZorphyField<User, DateTime> createdAt =
      ZorphyField<User, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: User.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<User, Object?> customFields =
      ZorphyField<User, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: User.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<User, String> id = ZorphyField<User, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: User.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<User, String> identifier = ZorphyField<User, String>(
    name: 'identifier',
    jsonKey: 'identifier',
    pointer: User.identifierPointer,
    get: _getIdentifier,
    set: _setIdentifier,
  );

  static const ZorphyField<User, DateTime?> lastLogin =
      ZorphyField<User, DateTime?>(
        name: 'lastLogin',
        jsonKey: 'lastLogin',
        pointer: User.lastLoginPointer,
        get: _getLastLogin,
        set: _setLastLogin,
      );

  static const ZorphyField<User, List<Role>> roles =
      ZorphyField<User, List<Role>>(
        name: 'roles',
        jsonKey: 'roles',
        pointer: User.rolesPointer,
        get: _getRoles,
        set: _setRoles,
      );

  static const ZorphyField<User, DateTime> updatedAt =
      ZorphyField<User, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: User.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<User, bool> verified = ZorphyField<User, bool>(
    name: 'verified',
    jsonKey: 'verified',
    pointer: User.verifiedPointer,
    get: _getVerified,
    set: _setVerified,
  );

  static final List<ZorphyField<User, Object?>> all = List.unmodifiable([
    authenticationMethods.asObject,
    createdAt.asObject,
    customFields.asObject,
    id.asObject,
    identifier.asObject,
    lastLogin.asObject,
    roles.asObject,
    updatedAt.asObject,
    verified.asObject,
  ]);

  static List<AuthenticationMethod> _getAuthenticationMethods(User root) =>
      root.authenticationMethods;

  static User _setAuthenticationMethods(
    User root,
    List<AuthenticationMethod> value,
  ) => root.copyWith(authenticationMethods: value);

  static DateTime _getCreatedAt(User root) => root.createdAt;

  static User _setCreatedAt(User root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(User root) => root.customFields;

  static User _setCustomFields(User root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getId(User root) => root.id;

  static User _setId(User root, String value) => root.copyWith(id: value);

  static String _getIdentifier(User root) => root.identifier;

  static User _setIdentifier(User root, String value) =>
      root.copyWith(identifier: value);

  static DateTime? _getLastLogin(User root) => root.lastLogin;

  static User _setLastLogin(User root, DateTime? value) =>
      root.copyWith(lastLogin: value);

  static List<Role> _getRoles(User root) => root.roles;

  static User _setRoles(User root, List<Role> value) =>
      root.copyWith(roles: value);

  static DateTime _getUpdatedAt(User root) => root.updatedAt;

  static User _setUpdatedAt(User root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static bool _getVerified(User root) => root.verified;

  static User _setVerified(User root, bool value) =>
      root.copyWith(verified: value);
}

/// The reflection-free descriptor for [User] (issue #251).
final class _UserDescriptor
    implements
        ZorphySingleKeyDescriptor<User>,
        ZorphyPatchWireDecodable<User>,
        ZorphyKeyMapDigestible<User>,
        ZorphySingleKeyDigestible<User> {
  const _UserDescriptor._();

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

  List<Field<User, Object?>> get principalKeyFields {
    return [
      Field<User, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<User, Object?> get principalKeyField {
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

  List<Field<User, Object?>> get fields {
    return [
      Field<User, Object?>(
        'authenticationMethods',
        (entity) => entity.authenticationMethods,
        (entity, value) => entity.copyWith(
          authenticationMethods: value as List<AuthenticationMethod>,
        ),
      ),
      Field<User, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<User, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      Field<User, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<User, Object?>(
        'identifier',
        (entity) => entity.identifier,
        (entity, value) => entity.copyWith(identifier: value as String),
      ),
      Field<User, Object?>(
        'lastLogin',
        (entity) => entity.lastLogin,
        (entity, value) => entity.copyWith(lastLogin: value as DateTime?),
      ),
      Field<User, Object?>(
        'roles',
        (entity) => entity.roles,
        (entity, value) => entity.copyWith(roles: value as List<Role>),
      ),
      Field<User, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      Field<User, Object?>(
        'verified',
        (entity) => entity.verified,
        (entity, value) => entity.copyWith(verified: value as bool),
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

  Field<User, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(ZorphyPatch<User> a, ZorphyPatch<User> b) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<User> composePatches(
    ZorphyPatch<User> base,
    ZorphyPatch<User> next,
  ) {
    return base.compose(next);
  }
}
