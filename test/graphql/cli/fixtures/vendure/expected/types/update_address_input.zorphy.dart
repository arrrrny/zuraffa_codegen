// dart format width=80
part of 'update_address_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateAddressInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateAddressInput.fromTrusted({
    this.city,
    this.company,
    this.countryCode,
    this.customFields,
    this.defaultBillingAddress,
    this.defaultShippingAddress,
    this.fullName,
    required this.id,
    this.phoneNumber,
    this.postalCode,
    this.province,
    this.streetLine1,
    this.streetLine2,
  });

  final String? city;

  final String? company;

  final String? countryCode;

  final Object? customFields;

  final bool? defaultBillingAddress;

  final bool? defaultShippingAddress;

  final String? fullName;

  final String id;

  final String? phoneNumber;

  final String? postalCode;

  final String? province;

  final String? streetLine1;

  final String? streetLine2;

  static const UpdateAddressInputLenses lenses = UpdateAddressInputLenses();

  static const ZorphyValueDescriptor<UpdateAddressInput> descriptor =
      _UpdateAddressInputDescriptor._();

  static const String cityPointer = '/city';

  static const String companyPointer = '/company';

  static const String countryCodePointer = '/countryCode';

  static const String customFieldsPointer = '/customFields';

  static const String defaultBillingAddressPointer = '/defaultBillingAddress';

  static const String defaultShippingAddressPointer = '/defaultShippingAddress';

  static const String fullNamePointer = '/fullName';

  static const String idPointer = '/id';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String postalCodePointer = '/postalCode';

  static const String provincePointer = '/province';

  static const String streetLine1Pointer = '/streetLine1';

  static const String streetLine2Pointer = '/streetLine2';

  UpdateAddressInputCopyWith get copyWith => _UpdateAddressInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateAddressInput &&
        this.city == other.city &&
        this.company == other.company &&
        this.countryCode == other.countryCode &&
        this.customFields == other.customFields &&
        this.defaultBillingAddress == other.defaultBillingAddress &&
        this.defaultShippingAddress == other.defaultShippingAddress &&
        this.fullName == other.fullName &&
        this.id == other.id &&
        this.phoneNumber == other.phoneNumber &&
        this.postalCode == other.postalCode &&
        this.province == other.province &&
        this.streetLine1 == other.streetLine1 &&
        this.streetLine2 == other.streetLine2;
  }

  @override
  int get hashCode => Object.hashAll([
    city,
    company,
    countryCode,
    customFields,
    defaultBillingAddress,
    defaultShippingAddress,
    fullName,
    id,
    phoneNumber,
    postalCode,
    province,
    streetLine1,
    streetLine2,
  ]);

  @override
  String toString() =>
      'UpdateAddressInput(city: ${city}, company: ${company}, countryCode: ${countryCode}, customFields: ${customFields}, defaultBillingAddress: ${defaultBillingAddress}, defaultShippingAddress: ${defaultShippingAddress}, fullName: ${fullName}, id: ${id}, phoneNumber: ${phoneNumber}, postalCode: ${postalCode}, province: ${province}, streetLine1: ${streetLine1}, streetLine2: ${streetLine2})';

  static ZorphyBoundaryResult<UpdateAddressInput> fromWire(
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
      return BoundaryErr<UpdateAddressInput>(
        targetType: 'UpdateAddressInput',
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
          'company',
          'countryCode',
          'customFields',
          'defaultBillingAddress',
          'defaultShippingAddress',
          'fullName',
          'id',
          'phoneNumber',
          'postalCode',
          'province',
          'streetLine1',
          'streetLine2',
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
    final Object? raw_company = rawMap['company'];
    String? _company;
    if (raw_company != null) {
      _company = _boundaryAs<String>(raw_company, companyPointer, violations);
    }
    final Object? raw_countryCode = rawMap['countryCode'];
    String? _countryCode;
    if (raw_countryCode != null) {
      _countryCode = _boundaryAs<String>(
        raw_countryCode,
        countryCodePointer,
        violations,
      );
    }
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_defaultBillingAddress = rawMap['defaultBillingAddress'];
    bool? _defaultBillingAddress;
    if (raw_defaultBillingAddress != null) {
      _defaultBillingAddress = _boundaryAs<bool>(
        raw_defaultBillingAddress,
        defaultBillingAddressPointer,
        violations,
      );
    }
    final Object? raw_defaultShippingAddress = rawMap['defaultShippingAddress'];
    bool? _defaultShippingAddress;
    if (raw_defaultShippingAddress != null) {
      _defaultShippingAddress = _boundaryAs<bool>(
        raw_defaultShippingAddress,
        defaultShippingAddressPointer,
        violations,
      );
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    String? _phoneNumber;
    if (raw_phoneNumber != null) {
      _phoneNumber = _boundaryAs<String>(
        raw_phoneNumber,
        phoneNumberPointer,
        violations,
      );
    }
    final Object? raw_postalCode = rawMap['postalCode'];
    String? _postalCode;
    if (raw_postalCode != null) {
      _postalCode = _boundaryAs<String>(
        raw_postalCode,
        postalCodePointer,
        violations,
      );
    }
    final Object? raw_province = rawMap['province'];
    String? _province;
    if (raw_province != null) {
      _province = _boundaryAs<String>(
        raw_province,
        provincePointer,
        violations,
      );
    }
    final Object? raw_streetLine1 = rawMap['streetLine1'];
    String? _streetLine1;
    if (raw_streetLine1 != null) {
      _streetLine1 = _boundaryAs<String>(
        raw_streetLine1,
        streetLine1Pointer,
        violations,
      );
    }
    final Object? raw_streetLine2 = rawMap['streetLine2'];
    String? _streetLine2;
    if (raw_streetLine2 != null) {
      _streetLine2 = _boundaryAs<String>(
        raw_streetLine2,
        streetLine2Pointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateAddressInput>(
        targetType: 'UpdateAddressInput',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateAddressInput>(
      UpdateAddressInput.fromTrusted(
        city: _city,
        company: _company,
        countryCode: _countryCode,
        customFields: _customFields,
        defaultBillingAddress: _defaultBillingAddress,
        defaultShippingAddress: _defaultShippingAddress,
        fullName: _fullName,
        id: _id!,
        phoneNumber: _phoneNumber,
        postalCode: _postalCode,
        province: _province,
        streetLine1: _streetLine1,
        streetLine2: _streetLine2,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateAddressInput',
      );
    }
    final map = <String, Object?>{};
    final _city = this.city;
    if (_city != null) {
      map['city'] = _city;
    }
    final _company = this.company;
    if (_company != null) {
      map['company'] = _company;
    }
    final _countryCode = this.countryCode;
    if (_countryCode != null) {
      map['countryCode'] = _countryCode;
    }
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    final _defaultBillingAddress = this.defaultBillingAddress;
    if (_defaultBillingAddress != null) {
      map['defaultBillingAddress'] = _defaultBillingAddress;
    }
    final _defaultShippingAddress = this.defaultShippingAddress;
    if (_defaultShippingAddress != null) {
      map['defaultShippingAddress'] = _defaultShippingAddress;
    }
    final _fullName = this.fullName;
    if (_fullName != null) {
      map['fullName'] = _fullName;
    }
    map['id'] = this.id;
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber;
    }
    final _postalCode = this.postalCode;
    if (_postalCode != null) {
      map['postalCode'] = _postalCode;
    }
    final _province = this.province;
    if (_province != null) {
      map['province'] = _province;
    }
    final _streetLine1 = this.streetLine1;
    if (_streetLine1 != null) {
      map['streetLine1'] = _streetLine1;
    }
    final _streetLine2 = this.streetLine2;
    if (_streetLine2 != null) {
      map['streetLine2'] = _streetLine2;
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateAddressInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateAddressInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateAddressInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateAddressInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cityPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: cityPointer,
        get: (root) => root.city,
        set: (root, value) => root.copyWith(city: value as String?),
      ),
      companyPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: companyPointer,
        get: (root) => root.company,
        set: (root, value) => root.copyWith(company: value as String?),
      ),
      countryCodePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: countryCodePointer,
        get: (root) => root.countryCode,
        set: (root, value) => root.copyWith(countryCode: value as String?),
      ),
      customFieldsPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      defaultBillingAddressPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: defaultBillingAddressPointer,
        get: (root) => root.defaultBillingAddress,
        set: (root, value) =>
            root.copyWith(defaultBillingAddress: value as bool?),
      ),
      defaultShippingAddressPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: defaultShippingAddressPointer,
        get: (root) => root.defaultShippingAddress,
        set: (root, value) =>
            root.copyWith(defaultShippingAddress: value as bool?),
      ),
      fullNamePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: fullNamePointer,
        get: (root) => root.fullName,
        set: (root, value) => root.copyWith(fullName: value as String?),
      ),
      idPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      phoneNumberPointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      postalCodePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: postalCodePointer,
        get: (root) => root.postalCode,
        set: (root, value) => root.copyWith(postalCode: value as String?),
      ),
      provincePointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: provincePointer,
        get: (root) => root.province,
        set: (root, value) => root.copyWith(province: value as String?),
      ),
      streetLine1Pointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: streetLine1Pointer,
        get: (root) => root.streetLine1,
        set: (root, value) => root.copyWith(streetLine1: value as String?),
      ),
      streetLine2Pointer => ZorphyLens<UpdateAddressInput, Object?>(
        path: streetLine2Pointer,
        get: (root) => root.streetLine2,
        set: (root, value) => root.copyWith(streetLine2: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateAddressInputCopyWith {
  UpdateAddressInput call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Object? countryCode = _sentinel,
    Object? customFields = _sentinel,
    Object? defaultBillingAddress = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? fullName = _sentinel,
    String? id,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    Object? streetLine1 = _sentinel,
    Object? streetLine2 = _sentinel,
  });
}

final class _UpdateAddressInputCopyWith implements UpdateAddressInputCopyWith {
  const _UpdateAddressInputCopyWith(this._value);

  final UpdateAddressInput _value;

  @override
  UpdateAddressInput call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Object? countryCode = _sentinel,
    Object? customFields = _sentinel,
    Object? defaultBillingAddress = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? fullName = _sentinel,
    Object? id,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    Object? streetLine1 = _sentinel,
    Object? streetLine2 = _sentinel,
  }) {
    _value;
    return UpdateAddressInput.fromTrusted(
      city: _zorphyCopyWithIdentical(city, _sentinel)
          ? _value.city
          : city as String?,
      company: _zorphyCopyWithIdentical(company, _sentinel)
          ? _value.company
          : company as String?,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      defaultBillingAddress:
          _zorphyCopyWithIdentical(defaultBillingAddress, _sentinel)
          ? _value.defaultBillingAddress
          : defaultBillingAddress as bool?,
      defaultShippingAddress:
          _zorphyCopyWithIdentical(defaultShippingAddress, _sentinel)
          ? _value.defaultShippingAddress
          : defaultShippingAddress as bool?,
      fullName: _zorphyCopyWithIdentical(fullName, _sentinel)
          ? _value.fullName
          : fullName as String?,
      id: id == null ? _value.id : id as String,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      postalCode: _zorphyCopyWithIdentical(postalCode, _sentinel)
          ? _value.postalCode
          : postalCode as String?,
      province: _zorphyCopyWithIdentical(province, _sentinel)
          ? _value.province
          : province as String?,
      streetLine1: _zorphyCopyWithIdentical(streetLine1, _sentinel)
          ? _value.streetLine1
          : streetLine1 as String?,
      streetLine2: _zorphyCopyWithIdentical(streetLine2, _sentinel)
          ? _value.streetLine2
          : streetLine2 as String?,
    );
  }
}

class UpdateAddressInputMockData {
  UpdateAddressInputMockData._();

  static UpdateAddressInput single({int seed = 0, int depth = 0}) {
    return UpdateAddressInput.fromTrusted(
      city: 'city-${seed}',
      company: 'company-${seed}',
      countryCode: 'countrycode-${seed}',
      defaultBillingAddress: seed.isEven,
      defaultShippingAddress: (seed + 645) % 2 == 0,
      fullName: 'fullname-${seed}',
      id: 'id-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      postalCode: 'postalcode-${seed}',
      province: 'province-${seed}',
      streetLine1: 'streetline1-${seed}',
      streetLine2: 'streetline2-${seed}',
    );
  }

  static UpdateAddressInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateAddressInput> list({int count = 10}) {
    return List<UpdateAddressInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateAddressInputWireFixtures {
  UpdateAddressInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateAddressInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['city'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['company'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['countryCode'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['defaultBillingAddress'] = 'not-a-bool',
    );
    maps.add(
      Map<String, Object?>.of(base)..['defaultShippingAddress'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..['fullName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['phoneNumber'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['postalCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['province'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['streetLine1'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['streetLine2'] = 12345);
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

/// Typed lenses over [UpdateAddressInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateAddressInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateAddressInputLenses {
  const UpdateAddressInputLenses();

  ZorphyLens<UpdateAddressInput, String?> get city =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static String? _getCity(UpdateAddressInput root) => root.city;

  static UpdateAddressInput _setCity(UpdateAddressInput root, String? value) =>
      root.copyWith(city: value);

  ZorphyLens<UpdateAddressInput, String?> get company =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static String? _getCompany(UpdateAddressInput root) => root.company;

  static UpdateAddressInput _setCompany(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(company: value);

  ZorphyLens<UpdateAddressInput, String?> get countryCode =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(UpdateAddressInput root) => root.countryCode;

  static UpdateAddressInput _setCountryCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(countryCode: value);

  ZorphyLens<UpdateAddressInput, Object?> get customFields =>
      const ZorphyLens<UpdateAddressInput, Object?>(
        path: UpdateAddressInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(UpdateAddressInput root) => root.customFields;

  static UpdateAddressInput _setCustomFields(
    UpdateAddressInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<UpdateAddressInput, bool?> get defaultBillingAddress =>
      const ZorphyLens<UpdateAddressInput, bool?>(
        path: UpdateAddressInput.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static bool? _getDefaultBillingAddress(UpdateAddressInput root) =>
      root.defaultBillingAddress;

  static UpdateAddressInput _setDefaultBillingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);

  ZorphyLens<UpdateAddressInput, bool?> get defaultShippingAddress =>
      const ZorphyLens<UpdateAddressInput, bool?>(
        path: UpdateAddressInput.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static bool? _getDefaultShippingAddress(UpdateAddressInput root) =>
      root.defaultShippingAddress;

  static UpdateAddressInput _setDefaultShippingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  ZorphyLens<UpdateAddressInput, String?> get fullName =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(UpdateAddressInput root) => root.fullName;

  static UpdateAddressInput _setFullName(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(fullName: value);

  ZorphyLens<UpdateAddressInput, String> get id =>
      const ZorphyLens<UpdateAddressInput, String>(
        path: UpdateAddressInput.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateAddressInput root) => root.id;

  static UpdateAddressInput _setId(UpdateAddressInput root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<UpdateAddressInput, String?> get phoneNumber =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(UpdateAddressInput root) => root.phoneNumber;

  static UpdateAddressInput _setPhoneNumber(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<UpdateAddressInput, String?> get postalCode =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static String? _getPostalCode(UpdateAddressInput root) => root.postalCode;

  static UpdateAddressInput _setPostalCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(postalCode: value);

  ZorphyLens<UpdateAddressInput, String?> get province =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static String? _getProvince(UpdateAddressInput root) => root.province;

  static UpdateAddressInput _setProvince(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(province: value);

  ZorphyLens<UpdateAddressInput, String?> get streetLine1 =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static String? _getStreetLine1(UpdateAddressInput root) => root.streetLine1;

  static UpdateAddressInput _setStreetLine1(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine1: value);

  ZorphyLens<UpdateAddressInput, String?> get streetLine2 =>
      const ZorphyLens<UpdateAddressInput, String?>(
        path: UpdateAddressInput.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static String? _getStreetLine2(UpdateAddressInput root) => root.streetLine2;

  static UpdateAddressInput _setStreetLine2(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine2: value);
}

/// Typed field descriptors over [UpdateAddressInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateAddressInputFields.all`.
abstract final class UpdateAddressInputFields {
  static const ZorphyField<UpdateAddressInput, String?> city =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'city',
        jsonKey: 'city',
        pointer: UpdateAddressInput.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static const ZorphyField<UpdateAddressInput, String?> company =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'company',
        jsonKey: 'company',
        pointer: UpdateAddressInput.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static const ZorphyField<UpdateAddressInput, String?> countryCode =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'countryCode',
        jsonKey: 'countryCode',
        pointer: UpdateAddressInput.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static const ZorphyField<UpdateAddressInput, Object?> customFields =
      ZorphyField<UpdateAddressInput, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: UpdateAddressInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<UpdateAddressInput, bool?> defaultBillingAddress =
      ZorphyField<UpdateAddressInput, bool?>(
        name: 'defaultBillingAddress',
        jsonKey: 'defaultBillingAddress',
        pointer: UpdateAddressInput.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static const ZorphyField<UpdateAddressInput, bool?> defaultShippingAddress =
      ZorphyField<UpdateAddressInput, bool?>(
        name: 'defaultShippingAddress',
        jsonKey: 'defaultShippingAddress',
        pointer: UpdateAddressInput.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static const ZorphyField<UpdateAddressInput, String?> fullName =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: UpdateAddressInput.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<UpdateAddressInput, String> id =
      ZorphyField<UpdateAddressInput, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UpdateAddressInput.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UpdateAddressInput, String?> phoneNumber =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: UpdateAddressInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<UpdateAddressInput, String?> postalCode =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'postalCode',
        jsonKey: 'postalCode',
        pointer: UpdateAddressInput.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static const ZorphyField<UpdateAddressInput, String?> province =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'province',
        jsonKey: 'province',
        pointer: UpdateAddressInput.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static const ZorphyField<UpdateAddressInput, String?> streetLine1 =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'streetLine1',
        jsonKey: 'streetLine1',
        pointer: UpdateAddressInput.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static const ZorphyField<UpdateAddressInput, String?> streetLine2 =
      ZorphyField<UpdateAddressInput, String?>(
        name: 'streetLine2',
        jsonKey: 'streetLine2',
        pointer: UpdateAddressInput.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static final List<ZorphyField<UpdateAddressInput, Object?>> all =
      List.unmodifiable([
        city.asObject,
        company.asObject,
        countryCode.asObject,
        customFields.asObject,
        defaultBillingAddress.asObject,
        defaultShippingAddress.asObject,
        fullName.asObject,
        id.asObject,
        phoneNumber.asObject,
        postalCode.asObject,
        province.asObject,
        streetLine1.asObject,
        streetLine2.asObject,
      ]);

  static String? _getCity(UpdateAddressInput root) => root.city;

  static UpdateAddressInput _setCity(UpdateAddressInput root, String? value) =>
      root.copyWith(city: value);

  static String? _getCompany(UpdateAddressInput root) => root.company;

  static UpdateAddressInput _setCompany(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(company: value);

  static String? _getCountryCode(UpdateAddressInput root) => root.countryCode;

  static UpdateAddressInput _setCountryCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(countryCode: value);

  static Object? _getCustomFields(UpdateAddressInput root) => root.customFields;

  static UpdateAddressInput _setCustomFields(
    UpdateAddressInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  static bool? _getDefaultBillingAddress(UpdateAddressInput root) =>
      root.defaultBillingAddress;

  static UpdateAddressInput _setDefaultBillingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);

  static bool? _getDefaultShippingAddress(UpdateAddressInput root) =>
      root.defaultShippingAddress;

  static UpdateAddressInput _setDefaultShippingAddress(
    UpdateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  static String? _getFullName(UpdateAddressInput root) => root.fullName;

  static UpdateAddressInput _setFullName(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(fullName: value);

  static String _getId(UpdateAddressInput root) => root.id;

  static UpdateAddressInput _setId(UpdateAddressInput root, String value) =>
      root.copyWith(id: value);

  static String? _getPhoneNumber(UpdateAddressInput root) => root.phoneNumber;

  static UpdateAddressInput _setPhoneNumber(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String? _getPostalCode(UpdateAddressInput root) => root.postalCode;

  static UpdateAddressInput _setPostalCode(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(postalCode: value);

  static String? _getProvince(UpdateAddressInput root) => root.province;

  static UpdateAddressInput _setProvince(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(province: value);

  static String? _getStreetLine1(UpdateAddressInput root) => root.streetLine1;

  static UpdateAddressInput _setStreetLine1(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine1: value);

  static String? _getStreetLine2(UpdateAddressInput root) => root.streetLine2;

  static UpdateAddressInput _setStreetLine2(
    UpdateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine2: value);
}

/// The reflection-free value descriptor for [UpdateAddressInput] (arrrrny/zorphy#1167).
final class _UpdateAddressInputDescriptor
    implements ZorphyValueDescriptor<UpdateAddressInput> {
  const _UpdateAddressInputDescriptor._();

  static final List<ZorphyDescriptorField<UpdateAddressInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'city',
      (entity) => entity.city,
      (entity, value) => entity.copyWith(city: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'company',
      (entity) => entity.company,
      (entity, value) => entity.copyWith(company: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'defaultBillingAddress',
      (entity) => entity.defaultBillingAddress,
      (entity, value) => entity.copyWith(defaultBillingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'defaultShippingAddress',
      (entity) => entity.defaultShippingAddress,
      (entity, value) =>
          entity.copyWith(defaultShippingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'fullName',
      (entity) => entity.fullName,
      (entity, value) => entity.copyWith(fullName: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'postalCode',
      (entity) => entity.postalCode,
      (entity, value) => entity.copyWith(postalCode: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'province',
      (entity) => entity.province,
      (entity, value) => entity.copyWith(province: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'streetLine1',
      (entity) => entity.streetLine1,
      (entity, value) => entity.copyWith(streetLine1: value as String?),
    )),
    (ZorphyDescriptorField<UpdateAddressInput, Object?>(
      'streetLine2',
      (entity) => entity.streetLine2,
      (entity, value) => entity.copyWith(streetLine2: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateAddressInput.cityPointer,
    UpdateAddressInput.companyPointer,
    UpdateAddressInput.countryCodePointer,
    UpdateAddressInput.customFieldsPointer,
    UpdateAddressInput.defaultBillingAddressPointer,
    UpdateAddressInput.defaultShippingAddressPointer,
    UpdateAddressInput.fullNamePointer,
    UpdateAddressInput.idPointer,
    UpdateAddressInput.phoneNumberPointer,
    UpdateAddressInput.postalCodePointer,
    UpdateAddressInput.provincePointer,
    UpdateAddressInput.streetLine1Pointer,
    UpdateAddressInput.streetLine2Pointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateAddressInput.cityPointer,
    UpdateAddressInput.companyPointer,
    UpdateAddressInput.countryCodePointer,
    UpdateAddressInput.customFieldsPointer,
    UpdateAddressInput.defaultBillingAddressPointer,
    UpdateAddressInput.defaultShippingAddressPointer,
    UpdateAddressInput.fullNamePointer,
    UpdateAddressInput.idPointer,
    UpdateAddressInput.phoneNumberPointer,
    UpdateAddressInput.postalCodePointer,
    UpdateAddressInput.provincePointer,
    UpdateAddressInput.streetLine1Pointer,
    UpdateAddressInput.streetLine2Pointer,
  ];

  String get typeName {
    return 'UpdateAddressInput';
  }

  List<ZorphyDescriptorField<UpdateAddressInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'company',
        (entity) => entity.company,
        (entity, value) => entity.copyWith(company: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'defaultBillingAddress',
        (entity) => entity.defaultBillingAddress,
        (entity, value) =>
            entity.copyWith(defaultBillingAddress: value as bool?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'defaultShippingAddress',
        (entity) => entity.defaultShippingAddress,
        (entity, value) =>
            entity.copyWith(defaultShippingAddress: value as bool?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'postalCode',
        (entity) => entity.postalCode,
        (entity, value) => entity.copyWith(postalCode: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'province',
        (entity) => entity.province,
        (entity, value) => entity.copyWith(province: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'streetLine1',
        (entity) => entity.streetLine1,
        (entity, value) => entity.copyWith(streetLine1: value as String?),
      ),
      ZorphyDescriptorField<UpdateAddressInput, Object?>(
        'streetLine2',
        (entity) => entity.streetLine2,
        (entity, value) => entity.copyWith(streetLine2: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateAddressInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateAddressInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateAddressInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateAddressInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateAddressInput, Object?>?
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
