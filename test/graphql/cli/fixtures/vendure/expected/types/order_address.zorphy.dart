// dart format width=80
part of 'order_address.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class OrderAddress
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const OrderAddress.fromTrusted({
    this.city,
    this.company,
    this.country,
    this.countryCode,
    this.customFields,
    this.fullName,
    this.phoneNumber,
    this.postalCode,
    this.province,
    this.streetLine1,
    this.streetLine2,
  });

  final String? city;

  final String? company;

  final String? country;

  final String? countryCode;

  final Object? customFields;

  final String? fullName;

  final String? phoneNumber;

  final String? postalCode;

  final String? province;

  final String? streetLine1;

  final String? streetLine2;

  static const OrderAddressLenses lenses = OrderAddressLenses();

  static const ZorphyValueDescriptor<OrderAddress> descriptor =
      _OrderAddressDescriptor._();

  static const String cityPointer = '/city';

  static const String companyPointer = '/company';

  static const String countryPointer = '/country';

  static const String countryCodePointer = '/countryCode';

  static const String customFieldsPointer = '/customFields';

  static const String fullNamePointer = '/fullName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String postalCodePointer = '/postalCode';

  static const String provincePointer = '/province';

  static const String streetLine1Pointer = '/streetLine1';

  static const String streetLine2Pointer = '/streetLine2';

  OrderAddressCopyWith get copyWith => _OrderAddressCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderAddress &&
        this.city == other.city &&
        this.company == other.company &&
        this.country == other.country &&
        this.countryCode == other.countryCode &&
        this.customFields == other.customFields &&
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
    country,
    countryCode,
    customFields,
    fullName,
    phoneNumber,
    postalCode,
    province,
    streetLine1,
    streetLine2,
  ]);

  @override
  String toString() =>
      'OrderAddress(city: ${city}, company: ${company}, country: ${country}, countryCode: ${countryCode}, customFields: ${customFields}, fullName: ${fullName}, phoneNumber: ${phoneNumber}, postalCode: ${postalCode}, province: ${province}, streetLine1: ${streetLine1}, streetLine2: ${streetLine2})';

  static ZorphyBoundaryResult<OrderAddress> fromWire(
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
      return BoundaryErr<OrderAddress>(
        targetType: 'OrderAddress',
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
          'countryCode',
          'customFields',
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
    final Object? raw_country = rawMap['country'];
    String? _country;
    if (raw_country != null) {
      _country = _boundaryAs<String>(raw_country, countryPointer, violations);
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
      return BoundaryErr<OrderAddress>(
        targetType: 'OrderAddress',
        violations: violations,
      );
    }
    return BoundaryOk<OrderAddress>(
      OrderAddress.fromTrusted(
        city: _city,
        company: _company,
        country: _country,
        countryCode: _countryCode,
        customFields: _customFields,
        fullName: _fullName,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding OrderAddress',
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
    final _country = this.country;
    if (_country != null) {
      map['country'] = _country;
    }
    final _countryCode = this.countryCode;
    if (_countryCode != null) {
      map['countryCode'] = _countryCode;
    }
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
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

  static ZorphyBoundaryResult<OrderAddress> fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderAddress.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [OrderAddress].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<OrderAddress, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      cityPointer => ZorphyLens<OrderAddress, Object?>(
        path: cityPointer,
        get: (root) => root.city,
        set: (root, value) => root.copyWith(city: value as String?),
      ),
      companyPointer => ZorphyLens<OrderAddress, Object?>(
        path: companyPointer,
        get: (root) => root.company,
        set: (root, value) => root.copyWith(company: value as String?),
      ),
      countryPointer => ZorphyLens<OrderAddress, Object?>(
        path: countryPointer,
        get: (root) => root.country,
        set: (root, value) => root.copyWith(country: value as String?),
      ),
      countryCodePointer => ZorphyLens<OrderAddress, Object?>(
        path: countryCodePointer,
        get: (root) => root.countryCode,
        set: (root, value) => root.copyWith(countryCode: value as String?),
      ),
      customFieldsPointer => ZorphyLens<OrderAddress, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      fullNamePointer => ZorphyLens<OrderAddress, Object?>(
        path: fullNamePointer,
        get: (root) => root.fullName,
        set: (root, value) => root.copyWith(fullName: value as String?),
      ),
      phoneNumberPointer => ZorphyLens<OrderAddress, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      postalCodePointer => ZorphyLens<OrderAddress, Object?>(
        path: postalCodePointer,
        get: (root) => root.postalCode,
        set: (root, value) => root.copyWith(postalCode: value as String?),
      ),
      provincePointer => ZorphyLens<OrderAddress, Object?>(
        path: provincePointer,
        get: (root) => root.province,
        set: (root, value) => root.copyWith(province: value as String?),
      ),
      streetLine1Pointer => ZorphyLens<OrderAddress, Object?>(
        path: streetLine1Pointer,
        get: (root) => root.streetLine1,
        set: (root, value) => root.copyWith(streetLine1: value as String?),
      ),
      streetLine2Pointer => ZorphyLens<OrderAddress, Object?>(
        path: streetLine2Pointer,
        get: (root) => root.streetLine2,
        set: (root, value) => root.copyWith(streetLine2: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class OrderAddressCopyWith {
  OrderAddress call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Object? country = _sentinel,
    Object? countryCode = _sentinel,
    Object? customFields = _sentinel,
    Object? fullName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    Object? streetLine1 = _sentinel,
    Object? streetLine2 = _sentinel,
  });
}

final class _OrderAddressCopyWith implements OrderAddressCopyWith {
  const _OrderAddressCopyWith(this._value);

  final OrderAddress _value;

  @override
  OrderAddress call({
    Object? city = _sentinel,
    Object? company = _sentinel,
    Object? country = _sentinel,
    Object? countryCode = _sentinel,
    Object? customFields = _sentinel,
    Object? fullName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? postalCode = _sentinel,
    Object? province = _sentinel,
    Object? streetLine1 = _sentinel,
    Object? streetLine2 = _sentinel,
  }) {
    _value;
    return OrderAddress.fromTrusted(
      city: _zorphyCopyWithIdentical(city, _sentinel)
          ? _value.city
          : city as String?,
      company: _zorphyCopyWithIdentical(company, _sentinel)
          ? _value.company
          : company as String?,
      country: _zorphyCopyWithIdentical(country, _sentinel)
          ? _value.country
          : country as String?,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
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
      streetLine1: _zorphyCopyWithIdentical(streetLine1, _sentinel)
          ? _value.streetLine1
          : streetLine1 as String?,
      streetLine2: _zorphyCopyWithIdentical(streetLine2, _sentinel)
          ? _value.streetLine2
          : streetLine2 as String?,
    );
  }
}

class OrderAddressMockData {
  OrderAddressMockData._();

  static OrderAddress single({int seed = 0, int depth = 0}) {
    return OrderAddress.fromTrusted(
      city: 'city-${seed}',
      company: 'company-${seed}',
      country: 'country-${seed}',
      countryCode: 'countrycode-${seed}',
      fullName: 'fullname-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      postalCode: 'postalcode-${seed}',
      province: 'province-${seed}',
      streetLine1: 'streetline1-${seed}',
      streetLine2: 'streetline2-${seed}',
    );
  }

  static OrderAddress? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<OrderAddress> list({int count = 10}) {
    return List<OrderAddress>.generate(count, (index) => single(seed: index));
  }
}

class OrderAddressWireFixtures {
  OrderAddressWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return OrderAddressMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['city'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['company'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['country'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['countryCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['fullName'] = 12345);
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

/// Typed lenses over [OrderAddress] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `OrderAddress.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class OrderAddressLenses {
  const OrderAddressLenses();

  ZorphyLens<OrderAddress, String?> get city =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static String? _getCity(OrderAddress root) => root.city;

  static OrderAddress _setCity(OrderAddress root, String? value) =>
      root.copyWith(city: value);

  ZorphyLens<OrderAddress, String?> get company =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static String? _getCompany(OrderAddress root) => root.company;

  static OrderAddress _setCompany(OrderAddress root, String? value) =>
      root.copyWith(company: value);

  ZorphyLens<OrderAddress, String?> get country =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static String? _getCountry(OrderAddress root) => root.country;

  static OrderAddress _setCountry(OrderAddress root, String? value) =>
      root.copyWith(country: value);

  ZorphyLens<OrderAddress, String?> get countryCode =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(OrderAddress root) => root.countryCode;

  static OrderAddress _setCountryCode(OrderAddress root, String? value) =>
      root.copyWith(countryCode: value);

  ZorphyLens<OrderAddress, Object?> get customFields =>
      const ZorphyLens<OrderAddress, Object?>(
        path: OrderAddress.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(OrderAddress root) => root.customFields;

  static OrderAddress _setCustomFields(OrderAddress root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<OrderAddress, String?> get fullName =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(OrderAddress root) => root.fullName;

  static OrderAddress _setFullName(OrderAddress root, String? value) =>
      root.copyWith(fullName: value);

  ZorphyLens<OrderAddress, String?> get phoneNumber =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(OrderAddress root) => root.phoneNumber;

  static OrderAddress _setPhoneNumber(OrderAddress root, String? value) =>
      root.copyWith(phoneNumber: value);

  ZorphyLens<OrderAddress, String?> get postalCode =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static String? _getPostalCode(OrderAddress root) => root.postalCode;

  static OrderAddress _setPostalCode(OrderAddress root, String? value) =>
      root.copyWith(postalCode: value);

  ZorphyLens<OrderAddress, String?> get province =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static String? _getProvince(OrderAddress root) => root.province;

  static OrderAddress _setProvince(OrderAddress root, String? value) =>
      root.copyWith(province: value);

  ZorphyLens<OrderAddress, String?> get streetLine1 =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static String? _getStreetLine1(OrderAddress root) => root.streetLine1;

  static OrderAddress _setStreetLine1(OrderAddress root, String? value) =>
      root.copyWith(streetLine1: value);

  ZorphyLens<OrderAddress, String?> get streetLine2 =>
      const ZorphyLens<OrderAddress, String?>(
        path: OrderAddress.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static String? _getStreetLine2(OrderAddress root) => root.streetLine2;

  static OrderAddress _setStreetLine2(OrderAddress root, String? value) =>
      root.copyWith(streetLine2: value);
}

/// Typed field descriptors over [OrderAddress] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `OrderAddressFields.all`.
abstract final class OrderAddressFields {
  static const ZorphyField<OrderAddress, String?> city =
      ZorphyField<OrderAddress, String?>(
        name: 'city',
        jsonKey: 'city',
        pointer: OrderAddress.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static const ZorphyField<OrderAddress, String?> company =
      ZorphyField<OrderAddress, String?>(
        name: 'company',
        jsonKey: 'company',
        pointer: OrderAddress.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static const ZorphyField<OrderAddress, String?> country =
      ZorphyField<OrderAddress, String?>(
        name: 'country',
        jsonKey: 'country',
        pointer: OrderAddress.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static const ZorphyField<OrderAddress, String?> countryCode =
      ZorphyField<OrderAddress, String?>(
        name: 'countryCode',
        jsonKey: 'countryCode',
        pointer: OrderAddress.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static const ZorphyField<OrderAddress, Object?> customFields =
      ZorphyField<OrderAddress, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: OrderAddress.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<OrderAddress, String?> fullName =
      ZorphyField<OrderAddress, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: OrderAddress.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<OrderAddress, String?> phoneNumber =
      ZorphyField<OrderAddress, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: OrderAddress.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<OrderAddress, String?> postalCode =
      ZorphyField<OrderAddress, String?>(
        name: 'postalCode',
        jsonKey: 'postalCode',
        pointer: OrderAddress.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static const ZorphyField<OrderAddress, String?> province =
      ZorphyField<OrderAddress, String?>(
        name: 'province',
        jsonKey: 'province',
        pointer: OrderAddress.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static const ZorphyField<OrderAddress, String?> streetLine1 =
      ZorphyField<OrderAddress, String?>(
        name: 'streetLine1',
        jsonKey: 'streetLine1',
        pointer: OrderAddress.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static const ZorphyField<OrderAddress, String?> streetLine2 =
      ZorphyField<OrderAddress, String?>(
        name: 'streetLine2',
        jsonKey: 'streetLine2',
        pointer: OrderAddress.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static final List<ZorphyField<OrderAddress, Object?>> all = List.unmodifiable(
    [
      city.asObject,
      company.asObject,
      country.asObject,
      countryCode.asObject,
      customFields.asObject,
      fullName.asObject,
      phoneNumber.asObject,
      postalCode.asObject,
      province.asObject,
      streetLine1.asObject,
      streetLine2.asObject,
    ],
  );

  static String? _getCity(OrderAddress root) => root.city;

  static OrderAddress _setCity(OrderAddress root, String? value) =>
      root.copyWith(city: value);

  static String? _getCompany(OrderAddress root) => root.company;

  static OrderAddress _setCompany(OrderAddress root, String? value) =>
      root.copyWith(company: value);

  static String? _getCountry(OrderAddress root) => root.country;

  static OrderAddress _setCountry(OrderAddress root, String? value) =>
      root.copyWith(country: value);

  static String? _getCountryCode(OrderAddress root) => root.countryCode;

  static OrderAddress _setCountryCode(OrderAddress root, String? value) =>
      root.copyWith(countryCode: value);

  static Object? _getCustomFields(OrderAddress root) => root.customFields;

  static OrderAddress _setCustomFields(OrderAddress root, Object? value) =>
      root.copyWith(customFields: value);

  static String? _getFullName(OrderAddress root) => root.fullName;

  static OrderAddress _setFullName(OrderAddress root, String? value) =>
      root.copyWith(fullName: value);

  static String? _getPhoneNumber(OrderAddress root) => root.phoneNumber;

  static OrderAddress _setPhoneNumber(OrderAddress root, String? value) =>
      root.copyWith(phoneNumber: value);

  static String? _getPostalCode(OrderAddress root) => root.postalCode;

  static OrderAddress _setPostalCode(OrderAddress root, String? value) =>
      root.copyWith(postalCode: value);

  static String? _getProvince(OrderAddress root) => root.province;

  static OrderAddress _setProvince(OrderAddress root, String? value) =>
      root.copyWith(province: value);

  static String? _getStreetLine1(OrderAddress root) => root.streetLine1;

  static OrderAddress _setStreetLine1(OrderAddress root, String? value) =>
      root.copyWith(streetLine1: value);

  static String? _getStreetLine2(OrderAddress root) => root.streetLine2;

  static OrderAddress _setStreetLine2(OrderAddress root, String? value) =>
      root.copyWith(streetLine2: value);
}

/// The reflection-free value descriptor for [OrderAddress] (arrrrny/zorphy#1167).
final class _OrderAddressDescriptor
    implements ZorphyValueDescriptor<OrderAddress> {
  const _OrderAddressDescriptor._();

  static final List<ZorphyDescriptorField<OrderAddress, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'city',
      (entity) => entity.city,
      (entity, value) => entity.copyWith(city: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'company',
      (entity) => entity.company,
      (entity, value) => entity.copyWith(company: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'country',
      (entity) => entity.country,
      (entity, value) => entity.copyWith(country: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'fullName',
      (entity) => entity.fullName,
      (entity, value) => entity.copyWith(fullName: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'postalCode',
      (entity) => entity.postalCode,
      (entity, value) => entity.copyWith(postalCode: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'province',
      (entity) => entity.province,
      (entity, value) => entity.copyWith(province: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'streetLine1',
      (entity) => entity.streetLine1,
      (entity, value) => entity.copyWith(streetLine1: value as String?),
    )),
    (ZorphyDescriptorField<OrderAddress, Object?>(
      'streetLine2',
      (entity) => entity.streetLine2,
      (entity, value) => entity.copyWith(streetLine2: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    OrderAddress.cityPointer,
    OrderAddress.companyPointer,
    OrderAddress.countryPointer,
    OrderAddress.countryCodePointer,
    OrderAddress.customFieldsPointer,
    OrderAddress.fullNamePointer,
    OrderAddress.phoneNumberPointer,
    OrderAddress.postalCodePointer,
    OrderAddress.provincePointer,
    OrderAddress.streetLine1Pointer,
    OrderAddress.streetLine2Pointer,
  ];

  static final List<String> _descriptorWirePointers = [
    OrderAddress.cityPointer,
    OrderAddress.companyPointer,
    OrderAddress.countryPointer,
    OrderAddress.countryCodePointer,
    OrderAddress.customFieldsPointer,
    OrderAddress.fullNamePointer,
    OrderAddress.phoneNumberPointer,
    OrderAddress.postalCodePointer,
    OrderAddress.provincePointer,
    OrderAddress.streetLine1Pointer,
    OrderAddress.streetLine2Pointer,
  ];

  String get typeName {
    return 'OrderAddress';
  }

  List<ZorphyDescriptorField<OrderAddress, Object?>> get fields {
    return [
      ZorphyDescriptorField<OrderAddress, Object?>(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'company',
        (entity) => entity.company,
        (entity, value) => entity.copyWith(company: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'country',
        (entity) => entity.country,
        (entity, value) => entity.copyWith(country: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'postalCode',
        (entity) => entity.postalCode,
        (entity, value) => entity.copyWith(postalCode: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'province',
        (entity) => entity.province,
        (entity, value) => entity.copyWith(province: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'streetLine1',
        (entity) => entity.streetLine1,
        (entity, value) => entity.copyWith(streetLine1: value as String?),
      ),
      ZorphyDescriptorField<OrderAddress, Object?>(
        'streetLine2',
        (entity) => entity.streetLine2,
        (entity, value) => entity.copyWith(streetLine2: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(OrderAddress entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<OrderAddress> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return OrderAddress.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<OrderAddress, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<OrderAddress, Object?>? _descriptorByPointer(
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
