// dart format width=80
part of 'user_custom_fields.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UserCustomFields
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UserCustomFields.fromTrusted({
    this.city,
    this.deviceToken,
    this.email,
    this.fullName,
    this.neighborhood,
    this.os,
    this.osVersion,
    this.phoneBrand,
    this.phoneModel,
    this.town,
  });

  final String? city;

  final String? deviceToken;

  final String? email;

  final String? fullName;

  final String? neighborhood;

  final String? os;

  final String? osVersion;

  final String? phoneBrand;

  final String? phoneModel;

  final String? town;

  static const UserCustomFieldsLenses lenses = UserCustomFieldsLenses();

  static const ZorphyValueDescriptor<UserCustomFields> descriptor =
      _UserCustomFieldsDescriptor._();

  static const String cityPointer = '/city';

  static const String deviceTokenPointer = '/deviceToken';

  static const String emailPointer = '/email';

  static const String fullNamePointer = '/fullName';

  static const String neighborhoodPointer = '/neighborhood';

  static const String osPointer = '/os';

  static const String osVersionPointer = '/osVersion';

  static const String phoneBrandPointer = '/phoneBrand';

  static const String phoneModelPointer = '/phoneModel';

  static const String townPointer = '/town';

  UserCustomFieldsCopyWith get copyWith => _UserCustomFieldsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserCustomFields &&
        this.city == other.city &&
        this.deviceToken == other.deviceToken &&
        this.email == other.email &&
        this.fullName == other.fullName &&
        this.neighborhood == other.neighborhood &&
        this.os == other.os &&
        this.osVersion == other.osVersion &&
        this.phoneBrand == other.phoneBrand &&
        this.phoneModel == other.phoneModel &&
        this.town == other.town;
  }

  @override
  int get hashCode => Object.hashAll([
    city,
    deviceToken,
    email,
    fullName,
    neighborhood,
    os,
    osVersion,
    phoneBrand,
    phoneModel,
    town,
  ]);

  @override
  String toString() =>
      'UserCustomFields(city: ${city}, deviceToken: ${deviceToken}, email: ${email}, fullName: ${fullName}, neighborhood: ${neighborhood}, os: ${os}, osVersion: ${osVersion}, phoneBrand: ${phoneBrand}, phoneModel: ${phoneModel}, town: ${town})';

  static ZorphyBoundaryResult<UserCustomFields> fromWire(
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
      return BoundaryErr<UserCustomFields>(
        targetType: 'UserCustomFields',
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
          'city',
          'deviceToken',
          'email',
          'fullName',
          'neighborhood',
          'os',
          'osVersion',
          'phoneBrand',
          'phoneModel',
          'town',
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
    final Object? raw_city = rawMap['city'];
    String? _city;
    if (raw_city != null) {
      _city = _boundaryAs<String>(raw_city, cityPointer, violations);
    }
    final Object? raw_deviceToken = rawMap['deviceToken'];
    String? _deviceToken;
    if (raw_deviceToken != null) {
      _deviceToken = _boundaryAs<String>(
        raw_deviceToken,
        deviceTokenPointer,
        violations,
      );
    }
    final Object? raw_email = rawMap['email'];
    String? _email;
    if (raw_email != null) {
      _email = _boundaryAs<String>(raw_email, emailPointer, violations);
    }
    final Object? raw_fullName = rawMap['fullName'];
    String? _fullName;
    if (raw_fullName != null) {
      _fullName = _boundaryAs<String>(
        raw_fullName,
        fullNamePointer,
        violations,
      );
    }
    final Object? raw_neighborhood = rawMap['neighborhood'];
    String? _neighborhood;
    if (raw_neighborhood != null) {
      _neighborhood = _boundaryAs<String>(
        raw_neighborhood,
        neighborhoodPointer,
        violations,
      );
    }
    final Object? raw_os = rawMap['os'];
    String? _os;
    if (raw_os != null) {
      _os = _boundaryAs<String>(raw_os, osPointer, violations);
    }
    final Object? raw_osVersion = rawMap['osVersion'];
    String? _osVersion;
    if (raw_osVersion != null) {
      _osVersion = _boundaryAs<String>(
        raw_osVersion,
        osVersionPointer,
        violations,
      );
    }
    final Object? raw_phoneBrand = rawMap['phoneBrand'];
    String? _phoneBrand;
    if (raw_phoneBrand != null) {
      _phoneBrand = _boundaryAs<String>(
        raw_phoneBrand,
        phoneBrandPointer,
        violations,
      );
    }
    final Object? raw_phoneModel = rawMap['phoneModel'];
    String? _phoneModel;
    if (raw_phoneModel != null) {
      _phoneModel = _boundaryAs<String>(
        raw_phoneModel,
        phoneModelPointer,
        violations,
      );
    }
    final Object? raw_town = rawMap['town'];
    String? _town;
    if (raw_town != null) {
      _town = _boundaryAs<String>(raw_town, townPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UserCustomFields>(
        targetType: 'UserCustomFields',
        violations: violations,
      );
    }
    return BoundaryOk<UserCustomFields>(
      UserCustomFields.fromTrusted(
        city: _city,
        deviceToken: _deviceToken,
        email: _email,
        fullName: _fullName,
        neighborhood: _neighborhood,
        os: _os,
        osVersion: _osVersion,
        phoneBrand: _phoneBrand,
        phoneModel: _phoneModel,
        town: _town,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UserCustomFields',
      );
    }
    final map = <String, Object?>{};
    final _city = this.city;
    if (_city != null) {
      map['city'] = _city;
    }
    final _deviceToken = this.deviceToken;
    if (_deviceToken != null) {
      map['deviceToken'] = _deviceToken;
    }
    final _email = this.email;
    if (_email != null) {
      map['email'] = _email;
    }
    final _fullName = this.fullName;
    if (_fullName != null) {
      map['fullName'] = _fullName;
    }
    final _neighborhood = this.neighborhood;
    if (_neighborhood != null) {
      map['neighborhood'] = _neighborhood;
    }
    final _os = this.os;
    if (_os != null) {
      map['os'] = _os;
    }
    final _osVersion = this.osVersion;
    if (_osVersion != null) {
      map['osVersion'] = _osVersion;
    }
    final _phoneBrand = this.phoneBrand;
    if (_phoneBrand != null) {
      map['phoneBrand'] = _phoneBrand;
    }
    final _phoneModel = this.phoneModel;
    if (_phoneModel != null) {
      map['phoneModel'] = _phoneModel;
    }
    final _town = this.town;
    if (_town != null) {
      map['town'] = _town;
    }
    return map;
  }

  static ZorphyBoundaryResult<UserCustomFields> fromJson(
    Map<String, dynamic> json,
  ) {
    return UserCustomFields.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UserCustomFields].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UserCustomFields, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cityPointer => ZorphyLens<UserCustomFields, Object?>(
        path: cityPointer,
        get: (root) => root.city,
        set: (root, value) => root.copyWith(city: value as String?),
      ),
      deviceTokenPointer => ZorphyLens<UserCustomFields, Object?>(
        path: deviceTokenPointer,
        get: (root) => root.deviceToken,
        set: (root, value) => root.copyWith(deviceToken: value as String?),
      ),
      emailPointer => ZorphyLens<UserCustomFields, Object?>(
        path: emailPointer,
        get: (root) => root.email,
        set: (root, value) => root.copyWith(email: value as String?),
      ),
      fullNamePointer => ZorphyLens<UserCustomFields, Object?>(
        path: fullNamePointer,
        get: (root) => root.fullName,
        set: (root, value) => root.copyWith(fullName: value as String?),
      ),
      neighborhoodPointer => ZorphyLens<UserCustomFields, Object?>(
        path: neighborhoodPointer,
        get: (root) => root.neighborhood,
        set: (root, value) => root.copyWith(neighborhood: value as String?),
      ),
      osPointer => ZorphyLens<UserCustomFields, Object?>(
        path: osPointer,
        get: (root) => root.os,
        set: (root, value) => root.copyWith(os: value as String?),
      ),
      osVersionPointer => ZorphyLens<UserCustomFields, Object?>(
        path: osVersionPointer,
        get: (root) => root.osVersion,
        set: (root, value) => root.copyWith(osVersion: value as String?),
      ),
      phoneBrandPointer => ZorphyLens<UserCustomFields, Object?>(
        path: phoneBrandPointer,
        get: (root) => root.phoneBrand,
        set: (root, value) => root.copyWith(phoneBrand: value as String?),
      ),
      phoneModelPointer => ZorphyLens<UserCustomFields, Object?>(
        path: phoneModelPointer,
        get: (root) => root.phoneModel,
        set: (root, value) => root.copyWith(phoneModel: value as String?),
      ),
      townPointer => ZorphyLens<UserCustomFields, Object?>(
        path: townPointer,
        get: (root) => root.town,
        set: (root, value) => root.copyWith(town: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UserCustomFieldsCopyWith {
  UserCustomFields call({
    Object? city = _sentinel,
    Object? deviceToken = _sentinel,
    Object? email = _sentinel,
    Object? fullName = _sentinel,
    Object? neighborhood = _sentinel,
    Object? os = _sentinel,
    Object? osVersion = _sentinel,
    Object? phoneBrand = _sentinel,
    Object? phoneModel = _sentinel,
    Object? town = _sentinel,
  });
}

final class _UserCustomFieldsCopyWith implements UserCustomFieldsCopyWith {
  const _UserCustomFieldsCopyWith(this._value);

  final UserCustomFields _value;

  @override
  UserCustomFields call({
    Object? city = _sentinel,
    Object? deviceToken = _sentinel,
    Object? email = _sentinel,
    Object? fullName = _sentinel,
    Object? neighborhood = _sentinel,
    Object? os = _sentinel,
    Object? osVersion = _sentinel,
    Object? phoneBrand = _sentinel,
    Object? phoneModel = _sentinel,
    Object? town = _sentinel,
  }) {
    _value;
    return UserCustomFields.fromTrusted(
      city: _zorphyCopyWithIdentical(city, _sentinel)
          ? _value.city
          : city as String?,
      deviceToken: _zorphyCopyWithIdentical(deviceToken, _sentinel)
          ? _value.deviceToken
          : deviceToken as String?,
      email: _zorphyCopyWithIdentical(email, _sentinel)
          ? _value.email
          : email as String?,
      fullName: _zorphyCopyWithIdentical(fullName, _sentinel)
          ? _value.fullName
          : fullName as String?,
      neighborhood: _zorphyCopyWithIdentical(neighborhood, _sentinel)
          ? _value.neighborhood
          : neighborhood as String?,
      os: _zorphyCopyWithIdentical(os, _sentinel) ? _value.os : os as String?,
      osVersion: _zorphyCopyWithIdentical(osVersion, _sentinel)
          ? _value.osVersion
          : osVersion as String?,
      phoneBrand: _zorphyCopyWithIdentical(phoneBrand, _sentinel)
          ? _value.phoneBrand
          : phoneBrand as String?,
      phoneModel: _zorphyCopyWithIdentical(phoneModel, _sentinel)
          ? _value.phoneModel
          : phoneModel as String?,
      town: _zorphyCopyWithIdentical(town, _sentinel)
          ? _value.town
          : town as String?,
    );
  }
}

class UserCustomFieldsMockData {
  UserCustomFieldsMockData._();

  static UserCustomFields single({int seed = 0, int depth = 0}) {
    return UserCustomFields.fromTrusted(
      city: 'city-${seed}',
      deviceToken: 'devicetoken-${seed}',
      email: 'email-${seed}',
      fullName: 'fullname-${seed}',
      neighborhood: 'neighborhood-${seed}',
      os: 'os-${seed}',
      osVersion: 'osversion-${seed}',
      phoneBrand: 'phonebrand-${seed}',
      phoneModel: 'phonemodel-${seed}',
      town: 'town-${seed}',
    );
  }

  static UserCustomFields? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UserCustomFields> list({int count = 10}) {
    return List<UserCustomFields>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UserCustomFieldsWireFixtures {
  UserCustomFieldsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UserCustomFieldsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['city'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['deviceToken'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['email'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['fullName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['neighborhood'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['os'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['osVersion'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['phoneBrand'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['phoneModel'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['town'] = 12345);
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

/// Typed lenses over [UserCustomFields] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UserCustomFields.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UserCustomFieldsLenses {
  const UserCustomFieldsLenses();

  ZorphyLens<UserCustomFields, String?> get city =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static String? _getCity(UserCustomFields root) => root.city;

  static UserCustomFields _setCity(UserCustomFields root, String? value) =>
      root.copyWith(city: value);

  ZorphyLens<UserCustomFields, String?> get deviceToken =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.deviceTokenPointer,
        get: _getDeviceToken,
        set: _setDeviceToken,
      );

  static String? _getDeviceToken(UserCustomFields root) => root.deviceToken;

  static UserCustomFields _setDeviceToken(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(deviceToken: value);

  ZorphyLens<UserCustomFields, String?> get email =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.emailPointer,
        get: _getEmail,
        set: _setEmail,
      );

  static String? _getEmail(UserCustomFields root) => root.email;

  static UserCustomFields _setEmail(UserCustomFields root, String? value) =>
      root.copyWith(email: value);

  ZorphyLens<UserCustomFields, String?> get fullName =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(UserCustomFields root) => root.fullName;

  static UserCustomFields _setFullName(UserCustomFields root, String? value) =>
      root.copyWith(fullName: value);

  ZorphyLens<UserCustomFields, String?> get neighborhood =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.neighborhoodPointer,
        get: _getNeighborhood,
        set: _setNeighborhood,
      );

  static String? _getNeighborhood(UserCustomFields root) => root.neighborhood;

  static UserCustomFields _setNeighborhood(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(neighborhood: value);

  ZorphyLens<UserCustomFields, String?> get os =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.osPointer,
        get: _getOs,
        set: _setOs,
      );

  static String? _getOs(UserCustomFields root) => root.os;

  static UserCustomFields _setOs(UserCustomFields root, String? value) =>
      root.copyWith(os: value);

  ZorphyLens<UserCustomFields, String?> get osVersion =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.osVersionPointer,
        get: _getOsVersion,
        set: _setOsVersion,
      );

  static String? _getOsVersion(UserCustomFields root) => root.osVersion;

  static UserCustomFields _setOsVersion(UserCustomFields root, String? value) =>
      root.copyWith(osVersion: value);

  ZorphyLens<UserCustomFields, String?> get phoneBrand =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.phoneBrandPointer,
        get: _getPhoneBrand,
        set: _setPhoneBrand,
      );

  static String? _getPhoneBrand(UserCustomFields root) => root.phoneBrand;

  static UserCustomFields _setPhoneBrand(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(phoneBrand: value);

  ZorphyLens<UserCustomFields, String?> get phoneModel =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.phoneModelPointer,
        get: _getPhoneModel,
        set: _setPhoneModel,
      );

  static String? _getPhoneModel(UserCustomFields root) => root.phoneModel;

  static UserCustomFields _setPhoneModel(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(phoneModel: value);

  ZorphyLens<UserCustomFields, String?> get town =>
      const ZorphyLens<UserCustomFields, String?>(
        path: UserCustomFields.townPointer,
        get: _getTown,
        set: _setTown,
      );

  static String? _getTown(UserCustomFields root) => root.town;

  static UserCustomFields _setTown(UserCustomFields root, String? value) =>
      root.copyWith(town: value);
}

/// Typed field descriptors over [UserCustomFields] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UserCustomFieldsFields.all`.
abstract final class UserCustomFieldsFields {
  static const ZorphyField<UserCustomFields, String?> city =
      ZorphyField<UserCustomFields, String?>(
        name: 'city',
        jsonKey: 'city',
        pointer: UserCustomFields.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static const ZorphyField<UserCustomFields, String?> deviceToken =
      ZorphyField<UserCustomFields, String?>(
        name: 'deviceToken',
        jsonKey: 'deviceToken',
        pointer: UserCustomFields.deviceTokenPointer,
        get: _getDeviceToken,
        set: _setDeviceToken,
      );

  static const ZorphyField<UserCustomFields, String?> email =
      ZorphyField<UserCustomFields, String?>(
        name: 'email',
        jsonKey: 'email',
        pointer: UserCustomFields.emailPointer,
        get: _getEmail,
        set: _setEmail,
      );

  static const ZorphyField<UserCustomFields, String?> fullName =
      ZorphyField<UserCustomFields, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: UserCustomFields.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<UserCustomFields, String?> neighborhood =
      ZorphyField<UserCustomFields, String?>(
        name: 'neighborhood',
        jsonKey: 'neighborhood',
        pointer: UserCustomFields.neighborhoodPointer,
        get: _getNeighborhood,
        set: _setNeighborhood,
      );

  static const ZorphyField<UserCustomFields, String?> os =
      ZorphyField<UserCustomFields, String?>(
        name: 'os',
        jsonKey: 'os',
        pointer: UserCustomFields.osPointer,
        get: _getOs,
        set: _setOs,
      );

  static const ZorphyField<UserCustomFields, String?> osVersion =
      ZorphyField<UserCustomFields, String?>(
        name: 'osVersion',
        jsonKey: 'osVersion',
        pointer: UserCustomFields.osVersionPointer,
        get: _getOsVersion,
        set: _setOsVersion,
      );

  static const ZorphyField<UserCustomFields, String?> phoneBrand =
      ZorphyField<UserCustomFields, String?>(
        name: 'phoneBrand',
        jsonKey: 'phoneBrand',
        pointer: UserCustomFields.phoneBrandPointer,
        get: _getPhoneBrand,
        set: _setPhoneBrand,
      );

  static const ZorphyField<UserCustomFields, String?> phoneModel =
      ZorphyField<UserCustomFields, String?>(
        name: 'phoneModel',
        jsonKey: 'phoneModel',
        pointer: UserCustomFields.phoneModelPointer,
        get: _getPhoneModel,
        set: _setPhoneModel,
      );

  static const ZorphyField<UserCustomFields, String?> town =
      ZorphyField<UserCustomFields, String?>(
        name: 'town',
        jsonKey: 'town',
        pointer: UserCustomFields.townPointer,
        get: _getTown,
        set: _setTown,
      );

  static final List<ZorphyField<UserCustomFields, Object?>> all =
      List.unmodifiable([
        city.asObject,
        deviceToken.asObject,
        email.asObject,
        fullName.asObject,
        neighborhood.asObject,
        os.asObject,
        osVersion.asObject,
        phoneBrand.asObject,
        phoneModel.asObject,
        town.asObject,
      ]);

  static String? _getCity(UserCustomFields root) => root.city;

  static UserCustomFields _setCity(UserCustomFields root, String? value) =>
      root.copyWith(city: value);

  static String? _getDeviceToken(UserCustomFields root) => root.deviceToken;

  static UserCustomFields _setDeviceToken(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(deviceToken: value);

  static String? _getEmail(UserCustomFields root) => root.email;

  static UserCustomFields _setEmail(UserCustomFields root, String? value) =>
      root.copyWith(email: value);

  static String? _getFullName(UserCustomFields root) => root.fullName;

  static UserCustomFields _setFullName(UserCustomFields root, String? value) =>
      root.copyWith(fullName: value);

  static String? _getNeighborhood(UserCustomFields root) => root.neighborhood;

  static UserCustomFields _setNeighborhood(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(neighborhood: value);

  static String? _getOs(UserCustomFields root) => root.os;

  static UserCustomFields _setOs(UserCustomFields root, String? value) =>
      root.copyWith(os: value);

  static String? _getOsVersion(UserCustomFields root) => root.osVersion;

  static UserCustomFields _setOsVersion(UserCustomFields root, String? value) =>
      root.copyWith(osVersion: value);

  static String? _getPhoneBrand(UserCustomFields root) => root.phoneBrand;

  static UserCustomFields _setPhoneBrand(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(phoneBrand: value);

  static String? _getPhoneModel(UserCustomFields root) => root.phoneModel;

  static UserCustomFields _setPhoneModel(
    UserCustomFields root,
    String? value,
  ) => root.copyWith(phoneModel: value);

  static String? _getTown(UserCustomFields root) => root.town;

  static UserCustomFields _setTown(UserCustomFields root, String? value) =>
      root.copyWith(town: value);
}

/// The reflection-free value descriptor for [UserCustomFields] (arrrrny/zorphy#1167).
final class _UserCustomFieldsDescriptor
    implements ZorphyValueDescriptor<UserCustomFields> {
  const _UserCustomFieldsDescriptor._();

  static final List<ZorphyDescriptorField<UserCustomFields, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'city',
      (entity) => entity.city,
      (entity, value) => entity.copyWith(city: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'deviceToken',
      (entity) => entity.deviceToken,
      (entity, value) => entity.copyWith(deviceToken: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'email',
      (entity) => entity.email,
      (entity, value) => entity.copyWith(email: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'fullName',
      (entity) => entity.fullName,
      (entity, value) => entity.copyWith(fullName: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'neighborhood',
      (entity) => entity.neighborhood,
      (entity, value) => entity.copyWith(neighborhood: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'os',
      (entity) => entity.os,
      (entity, value) => entity.copyWith(os: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'osVersion',
      (entity) => entity.osVersion,
      (entity, value) => entity.copyWith(osVersion: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'phoneBrand',
      (entity) => entity.phoneBrand,
      (entity, value) => entity.copyWith(phoneBrand: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'phoneModel',
      (entity) => entity.phoneModel,
      (entity, value) => entity.copyWith(phoneModel: value as String?),
    )),
    (ZorphyDescriptorField<UserCustomFields, Object?>(
      'town',
      (entity) => entity.town,
      (entity, value) => entity.copyWith(town: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UserCustomFields.cityPointer,
    UserCustomFields.deviceTokenPointer,
    UserCustomFields.emailPointer,
    UserCustomFields.fullNamePointer,
    UserCustomFields.neighborhoodPointer,
    UserCustomFields.osPointer,
    UserCustomFields.osVersionPointer,
    UserCustomFields.phoneBrandPointer,
    UserCustomFields.phoneModelPointer,
    UserCustomFields.townPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UserCustomFields.cityPointer,
    UserCustomFields.deviceTokenPointer,
    UserCustomFields.emailPointer,
    UserCustomFields.fullNamePointer,
    UserCustomFields.neighborhoodPointer,
    UserCustomFields.osPointer,
    UserCustomFields.osVersionPointer,
    UserCustomFields.phoneBrandPointer,
    UserCustomFields.phoneModelPointer,
    UserCustomFields.townPointer,
  ];

  String get typeName {
    return 'UserCustomFields';
  }

  List<ZorphyDescriptorField<UserCustomFields, Object?>> get fields {
    return [
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'deviceToken',
        (entity) => entity.deviceToken,
        (entity, value) => entity.copyWith(deviceToken: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'email',
        (entity) => entity.email,
        (entity, value) => entity.copyWith(email: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'neighborhood',
        (entity) => entity.neighborhood,
        (entity, value) => entity.copyWith(neighborhood: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'os',
        (entity) => entity.os,
        (entity, value) => entity.copyWith(os: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'osVersion',
        (entity) => entity.osVersion,
        (entity, value) => entity.copyWith(osVersion: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'phoneBrand',
        (entity) => entity.phoneBrand,
        (entity, value) => entity.copyWith(phoneBrand: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'phoneModel',
        (entity) => entity.phoneModel,
        (entity, value) => entity.copyWith(phoneModel: value as String?),
      ),
      ZorphyDescriptorField<UserCustomFields, Object?>(
        'town',
        (entity) => entity.town,
        (entity, value) => entity.copyWith(town: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UserCustomFields entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UserCustomFields> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UserCustomFields.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UserCustomFields, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UserCustomFields, Object?>? _descriptorByPointer(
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
