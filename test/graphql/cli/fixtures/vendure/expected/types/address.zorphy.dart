// dart format width=80
part of 'address.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Address
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Address.fromTrusted({
    this.city,
    this.company,
    required this.country,
    required this.createdAt,
    this.customFields,
    this.defaultBillingAddress,
    this.defaultShippingAddress,
    this.fullName,
    required this.id,
    this.phoneNumber,
    this.postalCode,
    this.province,
    required this.streetLine1,
    this.streetLine2,
    required this.updatedAt,
  });

  final String? city;

  final String? company;

  final Country country;

  final DateTime createdAt;

  final Object? customFields;

  final bool? defaultBillingAddress;

  final bool? defaultShippingAddress;

  final String? fullName;

  final String id;

  final String? phoneNumber;

  final String? postalCode;

  final String? province;

  final String streetLine1;

  final String? streetLine2;

  final DateTime updatedAt;

  static const AddressLenses lenses = AddressLenses();

  static const ZorphySingleKeyDescriptor<Address> descriptor =
      _AddressDescriptor._();

  static const String cityPointer = '/city';

  static const String companyPointer = '/company';

  static const String countryPointer = '/country';

  static const String createdAtPointer = '/createdAt';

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

  static const String updatedAtPointer = '/updatedAt';

  AddressCopyWith get copyWith => _AddressCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Address &&
        this.city == other.city &&
        this.company == other.company &&
        this.country == other.country &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.defaultBillingAddress == other.defaultBillingAddress &&
        this.defaultShippingAddress == other.defaultShippingAddress &&
        this.fullName == other.fullName &&
        this.id == other.id &&
        this.phoneNumber == other.phoneNumber &&
        this.postalCode == other.postalCode &&
        this.province == other.province &&
        this.streetLine1 == other.streetLine1 &&
        this.streetLine2 == other.streetLine2 &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    city,
    company,
    country,
    createdAt,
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
    updatedAt,
  ]);

  @override
  String toString() =>
      'Address(city: ${city}, company: ${company}, country: ${country}, createdAt: ${createdAt}, customFields: ${customFields}, defaultBillingAddress: ${defaultBillingAddress}, defaultShippingAddress: ${defaultShippingAddress}, fullName: ${fullName}, id: ${id}, phoneNumber: ${phoneNumber}, postalCode: ${postalCode}, province: ${province}, streetLine1: ${streetLine1}, streetLine2: ${streetLine2}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Address> fromWire(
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
      return BoundaryErr<Address>(
        targetType: 'Address',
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
          'country',
          'createdAt',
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
    final Object? raw_country = rawMap['country'];
    Country? _country;
    final map_country = _boundaryObject(
      raw_country,
      countryPointer,
      violations,
    );
    if (map_country != null) {
      Country.fromWire(
        map_country,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _country = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, countryPointer),
        ),
      );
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
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Address>(
        targetType: 'Address',
        violations: violations,
      );
    }
    return BoundaryOk<Address>(
      Address.fromTrusted(
        city: _city,
        company: _company,
        country: _country!,
        createdAt: _createdAt!,
        customFields: _customFields,
        defaultBillingAddress: _defaultBillingAddress,
        defaultShippingAddress: _defaultShippingAddress,
        fullName: _fullName,
        id: _id!,
        phoneNumber: _phoneNumber,
        postalCode: _postalCode,
        province: _province,
        streetLine1: _streetLine1!,
        streetLine2: _streetLine2,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Address',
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
    map['country'] = this.country.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['createdAt'] = this.createdAt.toIso8601String();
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
    map['streetLine1'] = this.streetLine1;
    final _streetLine2 = this.streetLine2;
    if (_streetLine2 != null) {
      map['streetLine2'] = _streetLine2;
    }
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Address> fromJson(Map<String, dynamic> json) {
    return Address.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Address].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Address, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cityPointer => ZorphyLens<Address, Object?>(
        path: cityPointer,
        get: (root) => root.city,
        set: (root, value) => root.copyWith(city: value as String?),
      ),
      companyPointer => ZorphyLens<Address, Object?>(
        path: companyPointer,
        get: (root) => root.company,
        set: (root, value) => root.copyWith(company: value as String?),
      ),
      countryPointer => ZorphyLens<Address, Object?>(
        path: countryPointer,
        get: (root) => root.country,
        set: (root, value) => root.copyWith(country: value as Country),
      ),
      createdAtPointer => ZorphyLens<Address, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Address, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      defaultBillingAddressPointer => ZorphyLens<Address, Object?>(
        path: defaultBillingAddressPointer,
        get: (root) => root.defaultBillingAddress,
        set: (root, value) =>
            root.copyWith(defaultBillingAddress: value as bool?),
      ),
      defaultShippingAddressPointer => ZorphyLens<Address, Object?>(
        path: defaultShippingAddressPointer,
        get: (root) => root.defaultShippingAddress,
        set: (root, value) =>
            root.copyWith(defaultShippingAddress: value as bool?),
      ),
      fullNamePointer => ZorphyLens<Address, Object?>(
        path: fullNamePointer,
        get: (root) => root.fullName,
        set: (root, value) => root.copyWith(fullName: value as String?),
      ),
      idPointer => ZorphyLens<Address, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      phoneNumberPointer => ZorphyLens<Address, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      postalCodePointer => ZorphyLens<Address, Object?>(
        path: postalCodePointer,
        get: (root) => root.postalCode,
        set: (root, value) => root.copyWith(postalCode: value as String?),
      ),
      provincePointer => ZorphyLens<Address, Object?>(
        path: provincePointer,
        get: (root) => root.province,
        set: (root, value) => root.copyWith(province: value as String?),
      ),
      streetLine1Pointer => ZorphyLens<Address, Object?>(
        path: streetLine1Pointer,
        get: (root) => root.streetLine1,
        set: (root, value) => root.copyWith(streetLine1: value as String),
      ),
      streetLine2Pointer => ZorphyLens<Address, Object?>(
        path: streetLine2Pointer,
        get: (root) => root.streetLine2,
        set: (root, value) => root.copyWith(streetLine2: value as String?),
      ),
      updatedAtPointer => ZorphyLens<Address, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class AddressCopyWith {
  Address call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Country? country,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    Object? defaultBillingAddress = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? fullName = _sentinel,
    String? id,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    String? streetLine1,
    Object? streetLine2 = _sentinel,
    DateTime? updatedAt,
  });
}

final class _AddressCopyWith implements AddressCopyWith {
  const _AddressCopyWith(this._value);

  final Address _value;

  @override
  Address call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Object? country,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? defaultBillingAddress = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? fullName = _sentinel,
    Object? id,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    Object? streetLine1,
    Object? streetLine2 = _sentinel,
    Object? updatedAt,
  }) {
    _value;
    return Address.fromTrusted(
      city: _zorphyCopyWithIdentical(city, _sentinel)
          ? _value.city
          : city as String?,
      company: _zorphyCopyWithIdentical(company, _sentinel)
          ? _value.company
          : company as String?,
      country: country == null ? _value.country : country as Country,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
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
      streetLine1: streetLine1 == null
          ? _value.streetLine1
          : streetLine1 as String,
      streetLine2: _zorphyCopyWithIdentical(streetLine2, _sentinel)
          ? _value.streetLine2
          : streetLine2 as String?,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class AddressPatch implements ZorphyPatch<Address> {
  AddressPatch({
    PatchValue<String?> city = const PatchValue.unchanged(),
    PatchValue<String?> company = const PatchValue.unchanged(),
    PatchValue<Country> country = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<bool?> defaultBillingAddress = const PatchValue.unchanged(),
    PatchValue<bool?> defaultShippingAddress = const PatchValue.unchanged(),
    PatchValue<String?> fullName = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String?> phoneNumber = const PatchValue.unchanged(),
    PatchValue<String?> postalCode = const PatchValue.unchanged(),
    PatchValue<String?> province = const PatchValue.unchanged(),
    PatchValue<String> streetLine1 = const PatchValue.unchanged(),
    PatchValue<String?> streetLine2 = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : city = city,
       company = company,
       country = country,
       createdAt = createdAt,
       customFields = customFields,
       defaultBillingAddress = defaultBillingAddress,
       defaultShippingAddress = defaultShippingAddress,
       fullName = fullName,
       id = id,
       phoneNumber = phoneNumber,
       postalCode = postalCode,
       province = province,
       streetLine1 = streetLine1,
       streetLine2 = streetLine2,
       updatedAt = updatedAt;

  final PatchValue<String?> city;

  final PatchValue<String?> company;

  final PatchValue<Country> country;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<bool?> defaultBillingAddress;

  final PatchValue<bool?> defaultShippingAddress;

  final PatchValue<String?> fullName;

  final PatchValue<String> id;

  final PatchValue<String?> phoneNumber;

  final PatchValue<String?> postalCode;

  final PatchValue<String?> province;

  final PatchValue<String> streetLine1;

  final PatchValue<String?> streetLine2;

  final PatchValue<DateTime> updatedAt;

  AddressPatch withCity(String? value) {
    return AddressPatch(
      city: PatchValue.set(value),
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withCompany(String? value) {
    return AddressPatch(
      city: this.city,
      company: PatchValue.set(value),
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withCountry(Country value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withCreatedAt(DateTime value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withCustomFields(Object? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withDefaultBillingAddress(bool? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: PatchValue.set(value),
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withDefaultShippingAddress(bool? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: PatchValue.set(value),
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withFullName(String? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: PatchValue.set(value),
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withId(String value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: PatchValue.set(value),
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withPhoneNumber(String? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: PatchValue.set(value),
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withPostalCode(String? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: PatchValue.set(value),
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withProvince(String? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: PatchValue.set(value),
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withStreetLine1(String value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: PatchValue.set(value),
      streetLine2: this.streetLine2,
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withStreetLine2(String? value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  AddressPatch withUpdatedAt(DateTime value) {
    return AddressPatch(
      city: this.city,
      company: this.company,
      country: this.country,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultBillingAddress: this.defaultBillingAddress,
      defaultShippingAddress: this.defaultShippingAddress,
      fullName: this.fullName,
      id: this.id,
      phoneNumber: this.phoneNumber,
      postalCode: this.postalCode,
      province: this.province,
      streetLine1: this.streetLine1,
      streetLine2: this.streetLine2,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return city.isUnchanged &&
        company.isUnchanged &&
        country.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        defaultBillingAddress.isUnchanged &&
        defaultShippingAddress.isUnchanged &&
        fullName.isUnchanged &&
        id.isUnchanged &&
        phoneNumber.isUnchanged &&
        postalCode.isUnchanged &&
        province.isUnchanged &&
        streetLine1.isUnchanged &&
        streetLine2.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.city.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.cityPointer
            : '${Address.cityPointer}$pointer',
      );
    }
    for (final pointer in this.company.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.companyPointer
            : '${Address.companyPointer}$pointer',
      );
    }
    for (final pointer in this.country.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.countryPointer
            : '${Address.countryPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.createdAtPointer
            : '${Address.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.customFieldsPointer
            : '${Address.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.defaultBillingAddress.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.defaultBillingAddressPointer
            : '${Address.defaultBillingAddressPointer}$pointer',
      );
    }
    for (final pointer in this.defaultShippingAddress.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.defaultShippingAddressPointer
            : '${Address.defaultShippingAddressPointer}$pointer',
      );
    }
    for (final pointer in this.fullName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.fullNamePointer
            : '${Address.fullNamePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Address.idPointer : '${Address.idPointer}$pointer',
      );
    }
    for (final pointer in this.phoneNumber.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.phoneNumberPointer
            : '${Address.phoneNumberPointer}$pointer',
      );
    }
    for (final pointer in this.postalCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.postalCodePointer
            : '${Address.postalCodePointer}$pointer',
      );
    }
    for (final pointer in this.province.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.provincePointer
            : '${Address.provincePointer}$pointer',
      );
    }
    for (final pointer in this.streetLine1.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.streetLine1Pointer
            : '${Address.streetLine1Pointer}$pointer',
      );
    }
    for (final pointer in this.streetLine2.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.streetLine2Pointer
            : '${Address.streetLine2Pointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Address.updatedAtPointer
            : '${Address.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Address apply(covariant Address target) {
    if (isEmpty) return target;
    return target.copyWith(
      city: this.city.isUnchanged ? target.city : this.city.valueOrNull,
      company: this.company.isUnchanged
          ? target.company
          : this.company.valueOrNull,
      country: this.country.isUnchanged
          ? target.country
          : this.country.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      defaultBillingAddress: this.defaultBillingAddress.isUnchanged
          ? target.defaultBillingAddress
          : this.defaultBillingAddress.valueOrNull,
      defaultShippingAddress: this.defaultShippingAddress.isUnchanged
          ? target.defaultShippingAddress
          : this.defaultShippingAddress.valueOrNull,
      fullName: this.fullName.isUnchanged
          ? target.fullName
          : this.fullName.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      phoneNumber: this.phoneNumber.isUnchanged
          ? target.phoneNumber
          : this.phoneNumber.valueOrNull,
      postalCode: this.postalCode.isUnchanged
          ? target.postalCode
          : this.postalCode.valueOrNull,
      province: this.province.isUnchanged
          ? target.province
          : this.province.valueOrNull,
      streetLine1: this.streetLine1.isUnchanged
          ? target.streetLine1
          : this.streetLine1.valueOrNull,
      streetLine2: this.streetLine2.isUnchanged
          ? target.streetLine2
          : this.streetLine2.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  AddressPatch compose(ZorphyPatch<Address> next) {
    if (next.isEmpty) return this;
    if (next is! AddressPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'AddressPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return AddressPatch(
      city: next.city.isUnchanged ? this.city : next.city,
      company: next.company.isUnchanged ? this.company : next.company,
      country: next.country.isUnchanged ? this.country : next.country,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      defaultBillingAddress: next.defaultBillingAddress.isUnchanged
          ? this.defaultBillingAddress
          : next.defaultBillingAddress,
      defaultShippingAddress: next.defaultShippingAddress.isUnchanged
          ? this.defaultShippingAddress
          : next.defaultShippingAddress,
      fullName: next.fullName.isUnchanged ? this.fullName : next.fullName,
      id: next.id.isUnchanged ? this.id : next.id,
      phoneNumber: next.phoneNumber.isUnchanged
          ? this.phoneNumber
          : next.phoneNumber,
      postalCode: next.postalCode.isUnchanged
          ? this.postalCode
          : next.postalCode,
      province: next.province.isUnchanged ? this.province : next.province,
      streetLine1: next.streetLine1.isUnchanged
          ? this.streetLine1
          : next.streetLine1,
      streetLine2: next.streetLine2.isUnchanged
          ? this.streetLine2
          : next.streetLine2,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  AddressPatch invert(Address before) {
    return AddressPatch(
      city: this.city.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.city),
      company: this.company.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.company),
      country: this.country.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.country),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      defaultBillingAddress: this.defaultBillingAddress.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultBillingAddress),
      defaultShippingAddress: this.defaultShippingAddress.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultShippingAddress),
      fullName: this.fullName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.fullName),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      phoneNumber: this.phoneNumber.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.phoneNumber),
      postalCode: this.postalCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.postalCode),
      province: this.province.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.province),
      streetLine1: this.streetLine1.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.streetLine1),
      streetLine2: this.streetLine2.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.streetLine2),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.city.isSet) wire['city'] = this.city.valueOrNull;
    if (this.company.isSet) wire['company'] = this.company.valueOrNull;
    if (this.country.isSet)
      wire['country'] = this.country.valueOrNull?.toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.defaultBillingAddress.isSet)
      wire['defaultBillingAddress'] = this.defaultBillingAddress.valueOrNull;
    if (this.defaultShippingAddress.isSet)
      wire['defaultShippingAddress'] = this.defaultShippingAddress.valueOrNull;
    if (this.fullName.isSet) wire['fullName'] = this.fullName.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.phoneNumber.isSet)
      wire['phoneNumber'] = this.phoneNumber.valueOrNull;
    if (this.postalCode.isSet) wire['postalCode'] = this.postalCode.valueOrNull;
    if (this.province.isSet) wire['province'] = this.province.valueOrNull;
    if (this.streetLine1.isSet)
      wire['streetLine1'] = this.streetLine1.valueOrNull;
    if (this.streetLine2.isSet)
      wire['streetLine2'] = this.streetLine2.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Address',
      'patchKind': 'Address',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static AddressPatch diff(Address previous, Address next) {
    if (identical(previous, next)) return AddressPatch();
    final patch_city = previous.city != next.city
        ? PatchValue<String?>.set(next.city)
        : const PatchValue<String?>.unchanged();
    final patch_company = previous.company != next.company
        ? PatchValue<String?>.set(next.company)
        : const PatchValue<String?>.unchanged();
    final patch_country = previous.country != next.country
        ? PatchValue<Country>.set(next.country)
        : const PatchValue<Country>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_defaultBillingAddress =
        previous.defaultBillingAddress != next.defaultBillingAddress
        ? PatchValue<bool?>.set(next.defaultBillingAddress)
        : const PatchValue<bool?>.unchanged();
    final patch_defaultShippingAddress =
        previous.defaultShippingAddress != next.defaultShippingAddress
        ? PatchValue<bool?>.set(next.defaultShippingAddress)
        : const PatchValue<bool?>.unchanged();
    final patch_fullName = previous.fullName != next.fullName
        ? PatchValue<String?>.set(next.fullName)
        : const PatchValue<String?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_phoneNumber = previous.phoneNumber != next.phoneNumber
        ? PatchValue<String?>.set(next.phoneNumber)
        : const PatchValue<String?>.unchanged();
    final patch_postalCode = previous.postalCode != next.postalCode
        ? PatchValue<String?>.set(next.postalCode)
        : const PatchValue<String?>.unchanged();
    final patch_province = previous.province != next.province
        ? PatchValue<String?>.set(next.province)
        : const PatchValue<String?>.unchanged();
    final patch_streetLine1 = previous.streetLine1 != next.streetLine1
        ? PatchValue<String>.set(next.streetLine1)
        : const PatchValue<String>.unchanged();
    final patch_streetLine2 = previous.streetLine2 != next.streetLine2
        ? PatchValue<String?>.set(next.streetLine2)
        : const PatchValue<String?>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return AddressPatch(
      city: patch_city,
      company: patch_company,
      country: patch_country,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      defaultBillingAddress: patch_defaultBillingAddress,
      defaultShippingAddress: patch_defaultShippingAddress,
      fullName: patch_fullName,
      id: patch_id,
      phoneNumber: patch_phoneNumber,
      postalCode: patch_postalCode,
      province: patch_province,
      streetLine1: patch_streetLine1,
      streetLine2: patch_streetLine2,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<AddressPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String?>? cityValue;
    if (ops != null && ops.containsKey('city')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['city'],
        '$prefix/city',
        violations,
      );
      cityValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final cityDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/city',
          violations,
        );
        return cityDecoded == null
            ? null
            : PatchValue<String?>.set(cityDecoded);
      })();
    }
    PatchValue<String?>? companyValue;
    if (ops != null && ops.containsKey('company')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['company'],
        '$prefix/company',
        violations,
      );
      companyValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final companyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/company',
          violations,
        );
        return companyDecoded == null
            ? null
            : PatchValue<String?>.set(companyDecoded);
      })();
    }
    PatchValue<Country>? countryValue;
    if (ops != null && ops.containsKey('country')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['country'],
        '$prefix/country',
        violations,
      );
      countryValue = (() {
        final countryDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/country',
            violations,
          );
          return map == null
              ? null
              : Country.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Country?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/country'),
                  );
                  return null;
                });
        })();
        return countryDecoded == null
            ? null
            : PatchValue<Country>.set(countryDecoded);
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
    PatchValue<bool?>? defaultBillingAddressValue;
    if (ops != null && ops.containsKey('defaultBillingAddress')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultBillingAddress'],
        '$prefix/defaultBillingAddress',
        violations,
      );
      defaultBillingAddressValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final defaultBillingAddressDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/defaultBillingAddress',
          violations,
        );
        return defaultBillingAddressDecoded == null
            ? null
            : PatchValue<bool?>.set(defaultBillingAddressDecoded);
      })();
    }
    PatchValue<bool?>? defaultShippingAddressValue;
    if (ops != null && ops.containsKey('defaultShippingAddress')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultShippingAddress'],
        '$prefix/defaultShippingAddress',
        violations,
      );
      defaultShippingAddressValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final defaultShippingAddressDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/defaultShippingAddress',
          violations,
        );
        return defaultShippingAddressDecoded == null
            ? null
            : PatchValue<bool?>.set(defaultShippingAddressDecoded);
      })();
    }
    PatchValue<String?>? fullNameValue;
    if (ops != null && ops.containsKey('fullName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['fullName'],
        '$prefix/fullName',
        violations,
      );
      fullNameValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final fullNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/fullName',
          violations,
        );
        return fullNameDecoded == null
            ? null
            : PatchValue<String?>.set(fullNameDecoded);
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
    PatchValue<String?>? phoneNumberValue;
    if (ops != null && ops.containsKey('phoneNumber')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['phoneNumber'],
        '$prefix/phoneNumber',
        violations,
      );
      phoneNumberValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final phoneNumberDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/phoneNumber',
          violations,
        );
        return phoneNumberDecoded == null
            ? null
            : PatchValue<String?>.set(phoneNumberDecoded);
      })();
    }
    PatchValue<String?>? postalCodeValue;
    if (ops != null && ops.containsKey('postalCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['postalCode'],
        '$prefix/postalCode',
        violations,
      );
      postalCodeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final postalCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/postalCode',
          violations,
        );
        return postalCodeDecoded == null
            ? null
            : PatchValue<String?>.set(postalCodeDecoded);
      })();
    }
    PatchValue<String?>? provinceValue;
    if (ops != null && ops.containsKey('province')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['province'],
        '$prefix/province',
        violations,
      );
      provinceValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final provinceDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/province',
          violations,
        );
        return provinceDecoded == null
            ? null
            : PatchValue<String?>.set(provinceDecoded);
      })();
    }
    PatchValue<String>? streetLine1Value;
    if (ops != null && ops.containsKey('streetLine1')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['streetLine1'],
        '$prefix/streetLine1',
        violations,
      );
      streetLine1Value = (() {
        final streetLine1Decoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/streetLine1',
          violations,
        );
        return streetLine1Decoded == null
            ? null
            : PatchValue<String>.set(streetLine1Decoded);
      })();
    }
    PatchValue<String?>? streetLine2Value;
    if (ops != null && ops.containsKey('streetLine2')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['streetLine2'],
        '$prefix/streetLine2',
        violations,
      );
      streetLine2Value = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final streetLine2Decoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/streetLine2',
          violations,
        );
        return streetLine2Decoded == null
            ? null
            : PatchValue<String?>.set(streetLine2Decoded);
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
      return BoundaryErr<AddressPatch>(
        targetType: 'AddressPatch',
        violations: violations,
      );
    }
    return BoundaryOk<AddressPatch>(
      AddressPatch(
        city: cityValue ?? const PatchValue<String?>.unchanged(),
        company: companyValue ?? const PatchValue<String?>.unchanged(),
        country: countryValue ?? const PatchValue<Country>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        defaultBillingAddress:
            defaultBillingAddressValue ?? const PatchValue<bool?>.unchanged(),
        defaultShippingAddress:
            defaultShippingAddressValue ?? const PatchValue<bool?>.unchanged(),
        fullName: fullNameValue ?? const PatchValue<String?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        phoneNumber: phoneNumberValue ?? const PatchValue<String?>.unchanged(),
        postalCode: postalCodeValue ?? const PatchValue<String?>.unchanged(),
        province: provinceValue ?? const PatchValue<String?>.unchanged(),
        streetLine1: streetLine1Value ?? const PatchValue<String>.unchanged(),
        streetLine2: streetLine2Value ?? const PatchValue<String?>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class AddressMockData {
  AddressMockData._();

  static Address single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddressMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Address.fromTrusted(
      city: 'city-${seed}',
      company: 'company-${seed}',
      country: CountryMockData.single(seed: seed, depth: depth + 1),
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      defaultBillingAddress: seed.isEven,
      defaultShippingAddress: (seed + 645) % 2 == 0,
      fullName: 'fullname-${seed}',
      id: 'id-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      postalCode: 'postalcode-${seed}',
      province: 'province-${seed}',
      streetLine1: 'streetline1-${seed}',
      streetLine2: 'streetline2-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Address? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Address> list({int count = 10}) {
    return List<Address>.generate(count, (index) => single(seed: index));
  }

  static AddressPatch samplePatch() {
    var patch = AddressPatch();
    patch = patch.withCity('city-${0}');
    patch = patch.withCompany('company-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDefaultBillingAddress(0.isEven);
    patch = patch.withDefaultShippingAddress((0 + 645) % 2 == 0);
    patch = patch.withFullName('fullname-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withPhoneNumber('phonenumber-${0}');
    patch = patch.withPostalCode('postalcode-${0}');
    patch = patch.withProvince('province-${0}');
    patch = patch.withStreetLine1('streetline1-${0}');
    patch = patch.withStreetLine2('streetline2-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class AddressWireFixtures {
  AddressWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddressMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['city'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['company'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('country'));
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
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
    maps.add(Map<String, Object?>.of(base)..remove('streetLine1'));
    maps.add(Map<String, Object?>.of(base)..['streetLine1'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['streetLine2'] = 12345);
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

/// Typed lenses over [Address] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Address.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddressLenses {
  const AddressLenses();

  ZorphyLens<Address, String?> get city => const ZorphyLens<Address, String?>(
    path: Address.cityPointer,
    get: _getCity,
    set: _setCity,
  );

  static String? _getCity(Address root) => root.city;

  static Address _setCity(Address root, String? value) =>
      root.copyWith(city: value);

  ZorphyLens<Address, String?> get company =>
      const ZorphyLens<Address, String?>(
        path: Address.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static String? _getCompany(Address root) => root.company;

  static Address _setCompany(Address root, String? value) =>
      root.copyWith(company: value);

  ZorphyLens<Address, Country> get country =>
      const ZorphyLens<Address, Country>(
        path: Address.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static Country _getCountry(Address root) => root.country;

  static Address _setCountry(Address root, Country value) =>
      root.copyWith(country: value);

  ZorphyLens<Address, DateTime> get createdAt =>
      const ZorphyLens<Address, DateTime>(
        path: Address.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Address root) => root.createdAt;

  static Address _setCreatedAt(Address root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Address, Object?> get customFields =>
      const ZorphyLens<Address, Object?>(
        path: Address.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Address root) => root.customFields;

  static Address _setCustomFields(Address root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Address, bool?> get defaultBillingAddress =>
      const ZorphyLens<Address, bool?>(
        path: Address.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static bool? _getDefaultBillingAddress(Address root) =>
      root.defaultBillingAddress;

  static Address _setDefaultBillingAddress(Address root, bool? value) =>
      root.copyWith(defaultBillingAddress: value);

  ZorphyLens<Address, bool?> get defaultShippingAddress =>
      const ZorphyLens<Address, bool?>(
        path: Address.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static bool? _getDefaultShippingAddress(Address root) =>
      root.defaultShippingAddress;

  static Address _setDefaultShippingAddress(Address root, bool? value) =>
      root.copyWith(defaultShippingAddress: value);

  ZorphyLens<Address, String?> get fullName =>
      const ZorphyLens<Address, String?>(
        path: Address.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(Address root) => root.fullName;

  static Address _setFullName(Address root, String? value) =>
      root.copyWith(fullName: value);

  ZorphyLens<Address, String> get id => const ZorphyLens<Address, String>(
    path: Address.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Address root) => root.id;

  static Address _setId(Address root, String value) => root.copyWith(id: value);

  ZorphyLens<Address, String?> get phoneNumber =>
      const ZorphyLens<Address, String?>(
        path: Address.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(Address root) => root.phoneNumber;

  static Address _setPhoneNumber(Address root, String? value) =>
      root.copyWith(phoneNumber: value);

  ZorphyLens<Address, String?> get postalCode =>
      const ZorphyLens<Address, String?>(
        path: Address.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static String? _getPostalCode(Address root) => root.postalCode;

  static Address _setPostalCode(Address root, String? value) =>
      root.copyWith(postalCode: value);

  ZorphyLens<Address, String?> get province =>
      const ZorphyLens<Address, String?>(
        path: Address.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static String? _getProvince(Address root) => root.province;

  static Address _setProvince(Address root, String? value) =>
      root.copyWith(province: value);

  ZorphyLens<Address, String> get streetLine1 =>
      const ZorphyLens<Address, String>(
        path: Address.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static String _getStreetLine1(Address root) => root.streetLine1;

  static Address _setStreetLine1(Address root, String value) =>
      root.copyWith(streetLine1: value);

  ZorphyLens<Address, String?> get streetLine2 =>
      const ZorphyLens<Address, String?>(
        path: Address.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static String? _getStreetLine2(Address root) => root.streetLine2;

  static Address _setStreetLine2(Address root, String? value) =>
      root.copyWith(streetLine2: value);

  ZorphyLens<Address, DateTime> get updatedAt =>
      const ZorphyLens<Address, DateTime>(
        path: Address.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Address root) => root.updatedAt;

  static Address _setUpdatedAt(Address root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Address] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddressFields.all`.
abstract final class AddressFields {
  static const ZorphyField<Address, String?> city =
      ZorphyField<Address, String?>(
        name: 'city',
        jsonKey: 'city',
        pointer: Address.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static const ZorphyField<Address, String?> company =
      ZorphyField<Address, String?>(
        name: 'company',
        jsonKey: 'company',
        pointer: Address.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static const ZorphyField<Address, Country> country =
      ZorphyField<Address, Country>(
        name: 'country',
        jsonKey: 'country',
        pointer: Address.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static const ZorphyField<Address, DateTime> createdAt =
      ZorphyField<Address, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Address.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Address, Object?> customFields =
      ZorphyField<Address, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Address.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Address, bool?> defaultBillingAddress =
      ZorphyField<Address, bool?>(
        name: 'defaultBillingAddress',
        jsonKey: 'defaultBillingAddress',
        pointer: Address.defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static const ZorphyField<Address, bool?> defaultShippingAddress =
      ZorphyField<Address, bool?>(
        name: 'defaultShippingAddress',
        jsonKey: 'defaultShippingAddress',
        pointer: Address.defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static const ZorphyField<Address, String?> fullName =
      ZorphyField<Address, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: Address.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<Address, String> id = ZorphyField<Address, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Address.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Address, String?> phoneNumber =
      ZorphyField<Address, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: Address.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<Address, String?> postalCode =
      ZorphyField<Address, String?>(
        name: 'postalCode',
        jsonKey: 'postalCode',
        pointer: Address.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static const ZorphyField<Address, String?> province =
      ZorphyField<Address, String?>(
        name: 'province',
        jsonKey: 'province',
        pointer: Address.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static const ZorphyField<Address, String> streetLine1 =
      ZorphyField<Address, String>(
        name: 'streetLine1',
        jsonKey: 'streetLine1',
        pointer: Address.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static const ZorphyField<Address, String?> streetLine2 =
      ZorphyField<Address, String?>(
        name: 'streetLine2',
        jsonKey: 'streetLine2',
        pointer: Address.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static const ZorphyField<Address, DateTime> updatedAt =
      ZorphyField<Address, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Address.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Address, Object?>> all = List.unmodifiable([
    city.asObject,
    company.asObject,
    country.asObject,
    createdAt.asObject,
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
    updatedAt.asObject,
  ]);

  static String? _getCity(Address root) => root.city;

  static Address _setCity(Address root, String? value) =>
      root.copyWith(city: value);

  static String? _getCompany(Address root) => root.company;

  static Address _setCompany(Address root, String? value) =>
      root.copyWith(company: value);

  static Country _getCountry(Address root) => root.country;

  static Address _setCountry(Address root, Country value) =>
      root.copyWith(country: value);

  static DateTime _getCreatedAt(Address root) => root.createdAt;

  static Address _setCreatedAt(Address root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Address root) => root.customFields;

  static Address _setCustomFields(Address root, Object? value) =>
      root.copyWith(customFields: value);

  static bool? _getDefaultBillingAddress(Address root) =>
      root.defaultBillingAddress;

  static Address _setDefaultBillingAddress(Address root, bool? value) =>
      root.copyWith(defaultBillingAddress: value);

  static bool? _getDefaultShippingAddress(Address root) =>
      root.defaultShippingAddress;

  static Address _setDefaultShippingAddress(Address root, bool? value) =>
      root.copyWith(defaultShippingAddress: value);

  static String? _getFullName(Address root) => root.fullName;

  static Address _setFullName(Address root, String? value) =>
      root.copyWith(fullName: value);

  static String _getId(Address root) => root.id;

  static Address _setId(Address root, String value) => root.copyWith(id: value);

  static String? _getPhoneNumber(Address root) => root.phoneNumber;

  static Address _setPhoneNumber(Address root, String? value) =>
      root.copyWith(phoneNumber: value);

  static String? _getPostalCode(Address root) => root.postalCode;

  static Address _setPostalCode(Address root, String? value) =>
      root.copyWith(postalCode: value);

  static String? _getProvince(Address root) => root.province;

  static Address _setProvince(Address root, String? value) =>
      root.copyWith(province: value);

  static String _getStreetLine1(Address root) => root.streetLine1;

  static Address _setStreetLine1(Address root, String value) =>
      root.copyWith(streetLine1: value);

  static String? _getStreetLine2(Address root) => root.streetLine2;

  static Address _setStreetLine2(Address root, String? value) =>
      root.copyWith(streetLine2: value);

  static DateTime _getUpdatedAt(Address root) => root.updatedAt;

  static Address _setUpdatedAt(Address root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Address] (issue #251).
final class _AddressDescriptor
    implements
        ZorphySingleKeyDescriptor<Address>,
        ZorphyPatchWireDecodable<Address>,
        ZorphyKeyMapDigestible<Address>,
        ZorphySingleKeyDigestible<Address> {
  const _AddressDescriptor._();

  static final List<ZorphyDescriptorField<Address, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Address, Object?>(
      'city',
      (entity) => entity.city,
      (entity, value) => entity.copyWith(city: value as String?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'company',
      (entity) => entity.company,
      (entity, value) => entity.copyWith(company: value as String?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'country',
      (entity) => entity.country,
      (entity, value) => entity.copyWith(country: value as Country),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'defaultBillingAddress',
      (entity) => entity.defaultBillingAddress,
      (entity, value) => entity.copyWith(defaultBillingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'defaultShippingAddress',
      (entity) => entity.defaultShippingAddress,
      (entity, value) =>
          entity.copyWith(defaultShippingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'fullName',
      (entity) => entity.fullName,
      (entity, value) => entity.copyWith(fullName: value as String?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'postalCode',
      (entity) => entity.postalCode,
      (entity, value) => entity.copyWith(postalCode: value as String?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'province',
      (entity) => entity.province,
      (entity, value) => entity.copyWith(province: value as String?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'streetLine1',
      (entity) => entity.streetLine1,
      (entity, value) => entity.copyWith(streetLine1: value as String),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'streetLine2',
      (entity) => entity.streetLine2,
      (entity, value) => entity.copyWith(streetLine2: value as String?),
    )),
    (ZorphyDescriptorField<Address, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Address.cityPointer,
    Address.companyPointer,
    Address.countryPointer,
    Address.createdAtPointer,
    Address.customFieldsPointer,
    Address.defaultBillingAddressPointer,
    Address.defaultShippingAddressPointer,
    Address.fullNamePointer,
    Address.idPointer,
    Address.phoneNumberPointer,
    Address.postalCodePointer,
    Address.provincePointer,
    Address.streetLine1Pointer,
    Address.streetLine2Pointer,
    Address.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Address.cityPointer,
    Address.companyPointer,
    Address.countryPointer,
    Address.createdAtPointer,
    Address.customFieldsPointer,
    Address.defaultBillingAddressPointer,
    Address.defaultShippingAddressPointer,
    Address.fullNamePointer,
    Address.idPointer,
    Address.phoneNumberPointer,
    Address.postalCodePointer,
    Address.provincePointer,
    Address.streetLine1Pointer,
    Address.streetLine2Pointer,
    Address.updatedAtPointer,
  ];

  String get typeName {
    return 'Address';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Address, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Address, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Address, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Address entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Address entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Address',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Address entity) {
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

  Object? keyComponent(Address entity, String field) {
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
          path: Address.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Address',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Address, Object?>> get fields {
    return [
      ZorphyDescriptorField<Address, Object?>(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'company',
        (entity) => entity.company,
        (entity, value) => entity.copyWith(company: value as String?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'country',
        (entity) => entity.country,
        (entity, value) => entity.copyWith(country: value as Country),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'defaultBillingAddress',
        (entity) => entity.defaultBillingAddress,
        (entity, value) =>
            entity.copyWith(defaultBillingAddress: value as bool?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'defaultShippingAddress',
        (entity) => entity.defaultShippingAddress,
        (entity, value) =>
            entity.copyWith(defaultShippingAddress: value as bool?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'postalCode',
        (entity) => entity.postalCode,
        (entity, value) => entity.copyWith(postalCode: value as String?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'province',
        (entity) => entity.province,
        (entity, value) => entity.copyWith(province: value as String?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'streetLine1',
        (entity) => entity.streetLine1,
        (entity, value) => entity.copyWith(streetLine1: value as String),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'streetLine2',
        (entity) => entity.streetLine2,
        (entity, value) => entity.copyWith(streetLine2: value as String?),
      ),
      ZorphyDescriptorField<Address, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Address>> get indexes {
    return const <ZorphyIndex<Address>>[];
  }

  ZorphyPatch<Address> diff(Address previous, Address next) {
    return AddressPatch.diff(previous, next);
  }

  Address applyPatch(Address entity, ZorphyPatch<Address> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Address entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Address> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Address.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Address>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return AddressPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Address>>>(
          (value) => BoundaryOk<ZorphyPatch<Address>>(value),
          (error) => BoundaryErr<ZorphyPatch<Address>>(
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

  Object principalKeyOf(Address entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Address, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Address> a, ZorphyPatch<Address> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Address> composePatches(
    ZorphyPatch<Address> base,
    ZorphyPatch<Address> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Address, Object?>? _descriptorByPointer(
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
