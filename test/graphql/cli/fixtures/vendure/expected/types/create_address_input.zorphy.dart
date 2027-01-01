// dart format width=80
part of 'create_address_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CreateAddressInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CreateAddressInput.fromTrusted({
    this.city,
    this.company,
    required this.countryCode,
    this.customFields,
    this.defaultBillingAddress,
    this.defaultShippingAddress,
    this.fullName,
    this.phoneNumber,
    this.postalCode,
    this.province,
    required this.streetLine1,
    this.streetLine2,
  });

  final String? city;

  final String? company;

  final String countryCode;

  final Object? customFields;

  final bool? defaultBillingAddress;

  final bool? defaultShippingAddress;

  final String? fullName;

  final String? phoneNumber;

  final String? postalCode;

  final String? province;

  final String streetLine1;

  final String? streetLine2;

  static const CreateAddressInputLenses lenses = CreateAddressInputLenses();

  static const ZorphyValueDescriptor<CreateAddressInput> descriptor =
      _CreateAddressInputDescriptor._();

  static const String cityPointer = '/city';

  static const String companyPointer = '/company';

  static const String countryCodePointer = '/countryCode';

  static const String customFieldsPointer = '/customFields';

  static const String defaultBillingAddressPointer = '/defaultBillingAddress';

  static const String defaultShippingAddressPointer = '/defaultShippingAddress';

  static const String fullNamePointer = '/fullName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String postalCodePointer = '/postalCode';

  static const String provincePointer = '/province';

  static const String streetLine1Pointer = '/streetLine1';

  static const String streetLine2Pointer = '/streetLine2';

  CreateAddressInputCopyWith get copyWith => _CreateAddressInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateAddressInput &&
        this.city == other.city &&
        this.company == other.company &&
        this.countryCode == other.countryCode &&
        this.customFields == other.customFields &&
        this.defaultBillingAddress == other.defaultBillingAddress &&
        this.defaultShippingAddress == other.defaultShippingAddress &&
        this.fullName == other.fullName &&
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
    phoneNumber,
    postalCode,
    province,
    streetLine1,
    streetLine2,
  ]);

  @override
  String toString() =>
      'CreateAddressInput(city: ${city}, company: ${company}, countryCode: ${countryCode}, customFields: ${customFields}, defaultBillingAddress: ${defaultBillingAddress}, defaultShippingAddress: ${defaultShippingAddress}, fullName: ${fullName}, phoneNumber: ${phoneNumber}, postalCode: ${postalCode}, province: ${province}, streetLine1: ${streetLine1}, streetLine2: ${streetLine2})';

  static ZorphyBoundaryResult<CreateAddressInput> fromWire(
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
      return BoundaryErr<CreateAddressInput>(
        targetType: 'CreateAddressInput',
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
    final String? _countryCode = _boundaryAs<String>(
      raw_countryCode,
      countryCodePointer,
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
    final String? _streetLine1 = _boundaryAs<String>(
      raw_streetLine1,
      streetLine1Pointer,
      violations,
    );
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
      return BoundaryErr<CreateAddressInput>(
        targetType: 'CreateAddressInput',
        violations: violations,
      );
    }
    return BoundaryOk<CreateAddressInput>(
      CreateAddressInput.fromTrusted(
        city: _city,
        company: _company,
        countryCode: _countryCode!,
        customFields: _customFields,
        defaultBillingAddress: _defaultBillingAddress,
        defaultShippingAddress: _defaultShippingAddress,
        fullName: _fullName,
        phoneNumber: _phoneNumber,
        postalCode: _postalCode,
        province: _province,
        streetLine1: _streetLine1!,
        streetLine2: _streetLine2,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateAddressInput',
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
    map['countryCode'] = this.countryCode;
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
    map['streetLine1'] = this.streetLine1;
    final _streetLine2 = this.streetLine2;
    if (_streetLine2 != null) {
      map['streetLine2'] = _streetLine2;
    }
    return map;
  }

  static ZorphyBoundaryResult<CreateAddressInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return CreateAddressInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateAddressInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CreateAddressInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cityPointer => ZorphyLens<CreateAddressInput, Object?>(
        path: cityPointer,
        get: (root) => root.city,
        set: (root, value) => root.copyWith(city: value as String?),
      ),
      companyPointer => ZorphyLens<CreateAddressInput, Object?>(
        path: companyPointer,
        get: (root) => root.company,
        set: (root, value) => root.copyWith(company: value as String?),
      ),
      countryCodePointer => ZorphyLens<CreateAddressInput, Object?>(
        path: countryCodePointer,
        get: (root) => root.countryCode,
        set: (root, value) => root.copyWith(countryCode: value as String),
      ),
      customFieldsPointer => ZorphyLens<CreateAddressInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      defaultBillingAddressPointer => ZorphyLens<CreateAddressInput, Object?>(
        path: defaultBillingAddressPointer,
        get: (root) => root.defaultBillingAddress,
        set: (root, value) =>
            root.copyWith(defaultBillingAddress: value as bool?),
      ),
      defaultShippingAddressPointer => ZorphyLens<CreateAddressInput, Object?>(
        path: defaultShippingAddressPointer,
        get: (root) => root.defaultShippingAddress,
        set: (root, value) =>
            root.copyWith(defaultShippingAddress: value as bool?),
      ),
      fullNamePointer => ZorphyLens<CreateAddressInput, Object?>(
        path: fullNamePointer,
        get: (root) => root.fullName,
        set: (root, value) => root.copyWith(fullName: value as String?),
      ),
      phoneNumberPointer => ZorphyLens<CreateAddressInput, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      postalCodePointer => ZorphyLens<CreateAddressInput, Object?>(
        path: postalCodePointer,
        get: (root) => root.postalCode,
        set: (root, value) => root.copyWith(postalCode: value as String?),
      ),
      provincePointer => ZorphyLens<CreateAddressInput, Object?>(
        path: provincePointer,
        get: (root) => root.province,
        set: (root, value) => root.copyWith(province: value as String?),
      ),
      streetLine1Pointer => ZorphyLens<CreateAddressInput, Object?>(
        path: streetLine1Pointer,
        get: (root) => root.streetLine1,
        set: (root, value) => root.copyWith(streetLine1: value as String),
      ),
      streetLine2Pointer => ZorphyLens<CreateAddressInput, Object?>(
        path: streetLine2Pointer,
        get: (root) => root.streetLine2,
        set: (root, value) => root.copyWith(streetLine2: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CreateAddressInputCopyWith {
  CreateAddressInput call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    String? countryCode,
    Object? customFields = _sentinel,
    Object? defaultBillingAddress = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? fullName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    String? streetLine1,
    Object? streetLine2 = _sentinel,
  });
}

final class _CreateAddressInputCopyWith implements CreateAddressInputCopyWith {
  const _CreateAddressInputCopyWith(this._value);

  final CreateAddressInput _value;

  @override
  CreateAddressInput call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Object? countryCode,
    Object? customFields = _sentinel,
    Object? defaultBillingAddress = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? fullName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    Object? streetLine1,
    Object? streetLine2 = _sentinel,
  }) {
    _value;
    return CreateAddressInput.fromTrusted(
      city: _zorphyCopyWithIdentical(city, _sentinel)
          ? _value.city
          : city as String?,
      company: _zorphyCopyWithIdentical(company, _sentinel)
          ? _value.company
          : company as String?,
      countryCode: countryCode == null
          ? _value.countryCode
          : countryCode as String,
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
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      postalCode: _zorphyCopyWithIdentical(postalCode, _sentinel)
          ? _value.postalCode
          : postalCode as String?,
      province: _zorphyCopyWithIdentical(province, _sentinel)
          ? _value.province
          : province as String?,
      streetLine1: streetLine1 == null
          ? _value.streetLine1
          : streetLine1 as String,
      streetLine2: _zorphyCopyWithIdentical(streetLine2, _sentinel)
          ? _value.streetLine2
          : streetLine2 as String?,
    );
  }
}

class CreateAddressInputMockData {
  CreateAddressInputMockData._();

  static CreateAddressInput single({int seed = 0, int depth = 0}) {
    return CreateAddressInput.fromTrusted(
      city: 'city-${seed}',
      company: 'company-${seed}',
      countryCode: 'countrycode-${seed}',
      defaultBillingAddress: seed.isEven,
      defaultShippingAddress: (seed + 645) % 2 == 0,
      fullName: 'fullname-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      postalCode: 'postalcode-${seed}',
      province: 'province-${seed}',
      streetLine1: 'streetline1-${seed}',
      streetLine2: 'streetline2-${seed}',
    );
  }

  static CreateAddressInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateAddressInput> list({int count = 10}) {
    return List<CreateAddressInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CreateAddressInputWireFixtures {
  CreateAddressInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateAddressInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['city'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['company'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('countryCode'));
    maps.add(Map<String, Object?>.of(base)..['countryCode'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['defaultBillingAddress'] = 'not-a-bool',
    );
    maps.add(
      Map<String, Object?>.of(base)..['defaultShippingAddress'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..['fullName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['phoneNumber'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['postalCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['province'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('streetLine1'));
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

/// Typed lenses over [CreateAddressInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateAddressInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateAddressInputLenses {
  const CreateAddressInputLenses();

  ZorphyLens<CreateAddressInput, String?> get city =>
      const ZorphyLens<CreateAddressInput, String?>(
        path: CreateAddressInput.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static String? _getCity(CreateAddressInput root) => root.city;

  static CreateAddressInput _setCity(CreateAddressInput root, String? value) =>
      root.copyWith(city: value);

  ZorphyLens<CreateAddressInput, String?> get company =>
      const ZorphyLens<CreateAddressInput, String?>(
        path: CreateAddressInput.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static String? _getCompany(CreateAddressInput root) => root.company;

  static CreateAddressInput _setCompany(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(company: value);

  ZorphyLens<CreateAddressInput, String> get countryCode =>
      const ZorphyLens<CreateAddressInput, String>(
        path: CreateAddressInput.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String _getCountryCode(CreateAddressInput root) => root.countryCode;

  static CreateAddressInput _setCountryCode(
    CreateAddressInput root,
    String value,
  ) => root.copyWith(countryCode: value);

  ZorphyLens<CreateAddressInput, Object?> get customFields =>
      const ZorphyLens<CreateAddressInput, Object?>(
        path: CreateAddressInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(CreateAddressInput root) => root.customFields;

  static CreateAddressInput _setCustomFields(
    CreateAddressInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<CreateAddressInput, bool?> get defaultBillingAddress =>
      const ZorphyLens<CreateAddressInput, bool?>(
        path: CreateAddressInput.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static bool? _getDefaultBillingAddress(CreateAddressInput root) =>
      root.defaultBillingAddress;

  static CreateAddressInput _setDefaultBillingAddress(
    CreateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);

  ZorphyLens<CreateAddressInput, bool?> get defaultShippingAddress =>
      const ZorphyLens<CreateAddressInput, bool?>(
        path: CreateAddressInput.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static bool? _getDefaultShippingAddress(CreateAddressInput root) =>
      root.defaultShippingAddress;

  static CreateAddressInput _setDefaultShippingAddress(
    CreateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  ZorphyLens<CreateAddressInput, String?> get fullName =>
      const ZorphyLens<CreateAddressInput, String?>(
        path: CreateAddressInput.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(CreateAddressInput root) => root.fullName;

  static CreateAddressInput _setFullName(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(fullName: value);

  ZorphyLens<CreateAddressInput, String?> get phoneNumber =>
      const ZorphyLens<CreateAddressInput, String?>(
        path: CreateAddressInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(CreateAddressInput root) => root.phoneNumber;

  static CreateAddressInput _setPhoneNumber(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<CreateAddressInput, String?> get postalCode =>
      const ZorphyLens<CreateAddressInput, String?>(
        path: CreateAddressInput.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static String? _getPostalCode(CreateAddressInput root) => root.postalCode;

  static CreateAddressInput _setPostalCode(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(postalCode: value);

  ZorphyLens<CreateAddressInput, String?> get province =>
      const ZorphyLens<CreateAddressInput, String?>(
        path: CreateAddressInput.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static String? _getProvince(CreateAddressInput root) => root.province;

  static CreateAddressInput _setProvince(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(province: value);

  ZorphyLens<CreateAddressInput, String> get streetLine1 =>
      const ZorphyLens<CreateAddressInput, String>(
        path: CreateAddressInput.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static String _getStreetLine1(CreateAddressInput root) => root.streetLine1;

  static CreateAddressInput _setStreetLine1(
    CreateAddressInput root,
    String value,
  ) => root.copyWith(streetLine1: value);

  ZorphyLens<CreateAddressInput, String?> get streetLine2 =>
      const ZorphyLens<CreateAddressInput, String?>(
        path: CreateAddressInput.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static String? _getStreetLine2(CreateAddressInput root) => root.streetLine2;

  static CreateAddressInput _setStreetLine2(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine2: value);
}

/// Typed field descriptors over [CreateAddressInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateAddressInputFields.all`.
abstract final class CreateAddressInputFields {
  static const ZorphyField<CreateAddressInput, String?> city =
      ZorphyField<CreateAddressInput, String?>(
        name: 'city',
        jsonKey: 'city',
        pointer: CreateAddressInput.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static const ZorphyField<CreateAddressInput, String?> company =
      ZorphyField<CreateAddressInput, String?>(
        name: 'company',
        jsonKey: 'company',
        pointer: CreateAddressInput.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static const ZorphyField<CreateAddressInput, String> countryCode =
      ZorphyField<CreateAddressInput, String>(
        name: 'countryCode',
        jsonKey: 'countryCode',
        pointer: CreateAddressInput.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static const ZorphyField<CreateAddressInput, Object?> customFields =
      ZorphyField<CreateAddressInput, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: CreateAddressInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<CreateAddressInput, bool?> defaultBillingAddress =
      ZorphyField<CreateAddressInput, bool?>(
        name: 'defaultBillingAddress',
        jsonKey: 'defaultBillingAddress',
        pointer: CreateAddressInput.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static const ZorphyField<CreateAddressInput, bool?> defaultShippingAddress =
      ZorphyField<CreateAddressInput, bool?>(
        name: 'defaultShippingAddress',
        jsonKey: 'defaultShippingAddress',
        pointer: CreateAddressInput.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static const ZorphyField<CreateAddressInput, String?> fullName =
      ZorphyField<CreateAddressInput, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: CreateAddressInput.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<CreateAddressInput, String?> phoneNumber =
      ZorphyField<CreateAddressInput, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: CreateAddressInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<CreateAddressInput, String?> postalCode =
      ZorphyField<CreateAddressInput, String?>(
        name: 'postalCode',
        jsonKey: 'postalCode',
        pointer: CreateAddressInput.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static const ZorphyField<CreateAddressInput, String?> province =
      ZorphyField<CreateAddressInput, String?>(
        name: 'province',
        jsonKey: 'province',
        pointer: CreateAddressInput.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static const ZorphyField<CreateAddressInput, String> streetLine1 =
      ZorphyField<CreateAddressInput, String>(
        name: 'streetLine1',
        jsonKey: 'streetLine1',
        pointer: CreateAddressInput.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static const ZorphyField<CreateAddressInput, String?> streetLine2 =
      ZorphyField<CreateAddressInput, String?>(
        name: 'streetLine2',
        jsonKey: 'streetLine2',
        pointer: CreateAddressInput.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static final List<ZorphyField<CreateAddressInput, Object?>> all =
      List.unmodifiable([
        city.asObject,
        company.asObject,
        countryCode.asObject,
        customFields.asObject,
        defaultBillingAddress.asObject,
        defaultShippingAddress.asObject,
        fullName.asObject,
        phoneNumber.asObject,
        postalCode.asObject,
        province.asObject,
        streetLine1.asObject,
        streetLine2.asObject,
      ]);

  static String? _getCity(CreateAddressInput root) => root.city;

  static CreateAddressInput _setCity(CreateAddressInput root, String? value) =>
      root.copyWith(city: value);

  static String? _getCompany(CreateAddressInput root) => root.company;

  static CreateAddressInput _setCompany(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(company: value);

  static String _getCountryCode(CreateAddressInput root) => root.countryCode;

  static CreateAddressInput _setCountryCode(
    CreateAddressInput root,
    String value,
  ) => root.copyWith(countryCode: value);

  static Object? _getCustomFields(CreateAddressInput root) => root.customFields;

  static CreateAddressInput _setCustomFields(
    CreateAddressInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  static bool? _getDefaultBillingAddress(CreateAddressInput root) =>
      root.defaultBillingAddress;

  static CreateAddressInput _setDefaultBillingAddress(
    CreateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);

  static bool? _getDefaultShippingAddress(CreateAddressInput root) =>
      root.defaultShippingAddress;

  static CreateAddressInput _setDefaultShippingAddress(
    CreateAddressInput root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  static String? _getFullName(CreateAddressInput root) => root.fullName;

  static CreateAddressInput _setFullName(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(fullName: value);

  static String? _getPhoneNumber(CreateAddressInput root) => root.phoneNumber;

  static CreateAddressInput _setPhoneNumber(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String? _getPostalCode(CreateAddressInput root) => root.postalCode;

  static CreateAddressInput _setPostalCode(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(postalCode: value);

  static String? _getProvince(CreateAddressInput root) => root.province;

  static CreateAddressInput _setProvince(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(province: value);

  static String _getStreetLine1(CreateAddressInput root) => root.streetLine1;

  static CreateAddressInput _setStreetLine1(
    CreateAddressInput root,
    String value,
  ) => root.copyWith(streetLine1: value);

  static String? _getStreetLine2(CreateAddressInput root) => root.streetLine2;

  static CreateAddressInput _setStreetLine2(
    CreateAddressInput root,
    String? value,
  ) => root.copyWith(streetLine2: value);
}

/// The reflection-free value descriptor for [CreateAddressInput] (arrrrny/zorphy#1167).
final class _CreateAddressInputDescriptor
    implements ZorphyValueDescriptor<CreateAddressInput> {
  const _CreateAddressInputDescriptor._();

  static final List<ZorphyDescriptorField<CreateAddressInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'city',
      (entity) => entity.city,
      (entity, value) => entity.copyWith(city: value as String?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'company',
      (entity) => entity.company,
      (entity, value) => entity.copyWith(company: value as String?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'defaultBillingAddress',
      (entity) => entity.defaultBillingAddress,
      (entity, value) => entity.copyWith(defaultBillingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'defaultShippingAddress',
      (entity) => entity.defaultShippingAddress,
      (entity, value) =>
          entity.copyWith(defaultShippingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'fullName',
      (entity) => entity.fullName,
      (entity, value) => entity.copyWith(fullName: value as String?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'postalCode',
      (entity) => entity.postalCode,
      (entity, value) => entity.copyWith(postalCode: value as String?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'province',
      (entity) => entity.province,
      (entity, value) => entity.copyWith(province: value as String?),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'streetLine1',
      (entity) => entity.streetLine1,
      (entity, value) => entity.copyWith(streetLine1: value as String),
    )),
    (ZorphyDescriptorField<CreateAddressInput, Object?>(
      'streetLine2',
      (entity) => entity.streetLine2,
      (entity, value) => entity.copyWith(streetLine2: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CreateAddressInput.cityPointer,
    CreateAddressInput.companyPointer,
    CreateAddressInput.countryCodePointer,
    CreateAddressInput.customFieldsPointer,
    CreateAddressInput.defaultBillingAddressPointer,
    CreateAddressInput.defaultShippingAddressPointer,
    CreateAddressInput.fullNamePointer,
    CreateAddressInput.phoneNumberPointer,
    CreateAddressInput.postalCodePointer,
    CreateAddressInput.provincePointer,
    CreateAddressInput.streetLine1Pointer,
    CreateAddressInput.streetLine2Pointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CreateAddressInput.cityPointer,
    CreateAddressInput.companyPointer,
    CreateAddressInput.countryCodePointer,
    CreateAddressInput.customFieldsPointer,
    CreateAddressInput.defaultBillingAddressPointer,
    CreateAddressInput.defaultShippingAddressPointer,
    CreateAddressInput.fullNamePointer,
    CreateAddressInput.phoneNumberPointer,
    CreateAddressInput.postalCodePointer,
    CreateAddressInput.provincePointer,
    CreateAddressInput.streetLine1Pointer,
    CreateAddressInput.streetLine2Pointer,
  ];

  String get typeName {
    return 'CreateAddressInput';
  }

  List<ZorphyDescriptorField<CreateAddressInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'company',
        (entity) => entity.company,
        (entity, value) => entity.copyWith(company: value as String?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'defaultBillingAddress',
        (entity) => entity.defaultBillingAddress,
        (entity, value) =>
            entity.copyWith(defaultBillingAddress: value as bool?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'defaultShippingAddress',
        (entity) => entity.defaultShippingAddress,
        (entity, value) =>
            entity.copyWith(defaultShippingAddress: value as bool?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'postalCode',
        (entity) => entity.postalCode,
        (entity, value) => entity.copyWith(postalCode: value as String?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'province',
        (entity) => entity.province,
        (entity, value) => entity.copyWith(province: value as String?),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'streetLine1',
        (entity) => entity.streetLine1,
        (entity, value) => entity.copyWith(streetLine1: value as String),
      ),
      ZorphyDescriptorField<CreateAddressInput, Object?>(
        'streetLine2',
        (entity) => entity.streetLine2,
        (entity, value) => entity.copyWith(streetLine2: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(CreateAddressInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CreateAddressInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateAddressInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CreateAddressInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CreateAddressInput, Object?>?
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
