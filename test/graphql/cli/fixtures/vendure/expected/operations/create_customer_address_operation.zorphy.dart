// dart format width=80
part of 'create_customer_address_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CreateCustomerAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CreateCustomerAddressVariables.fromTrusted({required this.input});

  final CreateAddressInput input;

  static const CreateCustomerAddressVariablesLenses lenses =
      CreateCustomerAddressVariablesLenses();

  static const ZorphyValueDescriptor<CreateCustomerAddressVariables>
  descriptor = _CreateCustomerAddressVariablesDescriptor._();

  static const String inputPointer = '/input';

  CreateCustomerAddressVariablesCopyWith get copyWith =>
      _CreateCustomerAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateCustomerAddressVariables && this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'CreateCustomerAddressVariables(input: ${input})';

  static ZorphyBoundaryResult<CreateCustomerAddressVariables> fromWire(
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
      return BoundaryErr<CreateCustomerAddressVariables>(
        targetType: 'CreateCustomerAddressVariables',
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
        if (!<String>{'input'}.contains(key)) {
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
    final Object? raw_input = rawMap['input'];
    CreateAddressInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      CreateAddressInput.fromWire(
        map_input,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _input = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, inputPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CreateCustomerAddressVariables>(
        targetType: 'CreateCustomerAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<CreateCustomerAddressVariables>(
      CreateCustomerAddressVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<CreateCustomerAddressVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return CreateCustomerAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CreateCustomerAddressVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<CreateCustomerAddressVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) => root.copyWith(input: value as CreateAddressInput),
      ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerAddressVariablesCopyWith {
  CreateCustomerAddressVariables call({CreateAddressInput? input});
}

final class _CreateCustomerAddressVariablesCopyWith
    implements CreateCustomerAddressVariablesCopyWith {
  const _CreateCustomerAddressVariablesCopyWith(this._value);

  final CreateCustomerAddressVariables _value;

  @override
  CreateCustomerAddressVariables call({Object? input}) {
    _value;
    return CreateCustomerAddressVariables.fromTrusted(
      input: input == null ? _value.input : input as CreateAddressInput,
    );
  }
}

class CreateCustomerAddressVariablesMockData {
  CreateCustomerAddressVariablesMockData._();

  static CreateCustomerAddressVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CreateCustomerAddressVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CreateCustomerAddressVariables.fromTrusted(
      input: CreateAddressInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static CreateCustomerAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerAddressVariables> list({int count = 10}) {
    return List<CreateCustomerAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CreateCustomerAddressVariablesWireFixtures {
  CreateCustomerAddressVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateCustomerAddressVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class CreateCustomerAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CreateCustomerAddressData.fromTrusted({
    required this.createCustomerAddress,
  });

  final CreateCustomerAddressDataCreateCustomerAddress createCustomerAddress;

  static const CreateCustomerAddressDataLenses lenses =
      CreateCustomerAddressDataLenses();

  static const ZorphyValueDescriptor<CreateCustomerAddressData> descriptor =
      _CreateCustomerAddressDataDescriptor._();

  static const String createCustomerAddressPointer = '/createCustomerAddress';

  CreateCustomerAddressDataCopyWith get copyWith =>
      _CreateCustomerAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateCustomerAddressData &&
        this.createCustomerAddress == other.createCustomerAddress;
  }

  @override
  int get hashCode => Object.hashAll([createCustomerAddress]);

  @override
  String toString() =>
      'CreateCustomerAddressData(createCustomerAddress: ${createCustomerAddress})';

  static ZorphyBoundaryResult<CreateCustomerAddressData> fromWire(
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
      return BoundaryErr<CreateCustomerAddressData>(
        targetType: 'CreateCustomerAddressData',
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
        if (!<String>{'createCustomerAddress'}.contains(key)) {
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
    final Object? raw_createCustomerAddress = rawMap['createCustomerAddress'];
    CreateCustomerAddressDataCreateCustomerAddress? _createCustomerAddress;
    final map_createCustomerAddress = _boundaryObject(
      raw_createCustomerAddress,
      createCustomerAddressPointer,
      violations,
    );
    if (map_createCustomerAddress != null) {
      CreateCustomerAddressDataCreateCustomerAddress.fromWire(
        map_createCustomerAddress,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _createCustomerAddress = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, createCustomerAddressPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CreateCustomerAddressData>(
        targetType: 'CreateCustomerAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<CreateCustomerAddressData>(
      CreateCustomerAddressData.fromTrusted(
        createCustomerAddress: _createCustomerAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerAddressData',
      );
    }
    final map = <String, Object?>{};
    map['createCustomerAddress'] = this.createCustomerAddress.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CreateCustomerAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return CreateCustomerAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CreateCustomerAddressData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/createCustomerAddress/')) {
        final nested =
            CreateCustomerAddressDataCreateCustomerAddress.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
              CreateCustomerAddressData,
              CreateCustomerAddressDataCreateCustomerAddress
            >(
              path: createCustomerAddressPointer,
              get: (root) => root.createCustomerAddress,
              set: (root, value) => root.copyWith(createCustomerAddress: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      createCustomerAddressPointer =>
        ZorphyLens<CreateCustomerAddressData, Object?>(
          path: createCustomerAddressPointer,
          get: (root) => root.createCustomerAddress,
          set: (root, value) => root.copyWith(
            createCustomerAddress:
                value as CreateCustomerAddressDataCreateCustomerAddress,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerAddressDataCopyWith {
  CreateCustomerAddressData call({
    CreateCustomerAddressDataCreateCustomerAddress? createCustomerAddress,
  });
}

final class _CreateCustomerAddressDataCopyWith
    implements CreateCustomerAddressDataCopyWith {
  const _CreateCustomerAddressDataCopyWith(this._value);

  final CreateCustomerAddressData _value;

  @override
  CreateCustomerAddressData call({Object? createCustomerAddress}) {
    _value;
    return CreateCustomerAddressData.fromTrusted(
      createCustomerAddress: createCustomerAddress == null
          ? _value.createCustomerAddress
          : createCustomerAddress
                as CreateCustomerAddressDataCreateCustomerAddress,
    );
  }
}

class CreateCustomerAddressDataMockData {
  CreateCustomerAddressDataMockData._();

  static CreateCustomerAddressData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CreateCustomerAddressDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CreateCustomerAddressData.fromTrusted(
      createCustomerAddress:
          CreateCustomerAddressDataCreateCustomerAddressMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static CreateCustomerAddressData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerAddressData> list({int count = 10}) {
    return List<CreateCustomerAddressData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CreateCustomerAddressDataWireFixtures {
  CreateCustomerAddressDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateCustomerAddressDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createCustomerAddress'));
    return maps;
  }
}

final class CreateCustomerAddressDataCreateCustomerAddress
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CreateCustomerAddressDataCreateCustomerAddress.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.fullName,
    this.company,
    required this.streetLine1,
    this.streetLine2,
    this.city,
    this.province,
    this.postalCode,
    required this.country,
    this.phoneNumber,
    this.defaultShippingAddress,
    this.defaultBillingAddress,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String? fullName;

  final String? company;

  final String streetLine1;

  final String? streetLine2;

  final String? city;

  final String? province;

  final String? postalCode;

  final CreateCustomerAddressDataCreateCustomerAddressCountry country;

  final String? phoneNumber;

  final bool? defaultShippingAddress;

  final bool? defaultBillingAddress;

  static const CreateCustomerAddressDataCreateCustomerAddressLenses lenses =
      CreateCustomerAddressDataCreateCustomerAddressLenses();

  static const ZorphyValueDescriptor<
    CreateCustomerAddressDataCreateCustomerAddress
  >
  descriptor = _CreateCustomerAddressDataCreateCustomerAddressDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String fullNamePointer = '/fullName';

  static const String companyPointer = '/company';

  static const String streetLine1Pointer = '/streetLine1';

  static const String streetLine2Pointer = '/streetLine2';

  static const String cityPointer = '/city';

  static const String provincePointer = '/province';

  static const String postalCodePointer = '/postalCode';

  static const String countryPointer = '/country';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String defaultShippingAddressPointer = '/defaultShippingAddress';

  static const String defaultBillingAddressPointer = '/defaultBillingAddress';

  CreateCustomerAddressDataCreateCustomerAddressCopyWith get copyWith =>
      _CreateCustomerAddressDataCreateCustomerAddressCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateCustomerAddressDataCreateCustomerAddress &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.fullName == other.fullName &&
        this.company == other.company &&
        this.streetLine1 == other.streetLine1 &&
        this.streetLine2 == other.streetLine2 &&
        this.city == other.city &&
        this.province == other.province &&
        this.postalCode == other.postalCode &&
        this.country == other.country &&
        this.phoneNumber == other.phoneNumber &&
        this.defaultShippingAddress == other.defaultShippingAddress &&
        this.defaultBillingAddress == other.defaultBillingAddress;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    fullName,
    company,
    streetLine1,
    streetLine2,
    city,
    province,
    postalCode,
    country,
    phoneNumber,
    defaultShippingAddress,
    defaultBillingAddress,
  ]);

  @override
  String toString() =>
      'CreateCustomerAddressDataCreateCustomerAddress(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, fullName: ${fullName}, company: ${company}, streetLine1: ${streetLine1}, streetLine2: ${streetLine2}, city: ${city}, province: ${province}, postalCode: ${postalCode}, country: ${country}, phoneNumber: ${phoneNumber}, defaultShippingAddress: ${defaultShippingAddress}, defaultBillingAddress: ${defaultBillingAddress})';

  static ZorphyBoundaryResult<CreateCustomerAddressDataCreateCustomerAddress>
  fromWire(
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
      return BoundaryErr<CreateCustomerAddressDataCreateCustomerAddress>(
        targetType: 'CreateCustomerAddressDataCreateCustomerAddress',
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
          'id',
          'createdAt',
          'updatedAt',
          'fullName',
          'company',
          'streetLine1',
          'streetLine2',
          'city',
          'province',
          'postalCode',
          'country',
          'phoneNumber',
          'defaultShippingAddress',
          'defaultBillingAddress',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_fullName = rawMap['fullName'];
    String? _fullName;
    if (raw_fullName != null) {
      _fullName = _boundaryAs<String>(
        raw_fullName,
        fullNamePointer,
        violations,
      );
    }
    final Object? raw_company = rawMap['company'];
    String? _company;
    if (raw_company != null) {
      _company = _boundaryAs<String>(raw_company, companyPointer, violations);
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
    final Object? raw_city = rawMap['city'];
    String? _city;
    if (raw_city != null) {
      _city = _boundaryAs<String>(raw_city, cityPointer, violations);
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
    final Object? raw_postalCode = rawMap['postalCode'];
    String? _postalCode;
    if (raw_postalCode != null) {
      _postalCode = _boundaryAs<String>(
        raw_postalCode,
        postalCodePointer,
        violations,
      );
    }
    final Object? raw_country = rawMap['country'];
    CreateCustomerAddressDataCreateCustomerAddressCountry? _country;
    final map_country = _boundaryObject(
      raw_country,
      countryPointer,
      violations,
    );
    if (map_country != null) {
      CreateCustomerAddressDataCreateCustomerAddressCountry.fromWire(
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
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    String? _phoneNumber;
    if (raw_phoneNumber != null) {
      _phoneNumber = _boundaryAs<String>(
        raw_phoneNumber,
        phoneNumberPointer,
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
    final Object? raw_defaultBillingAddress = rawMap['defaultBillingAddress'];
    bool? _defaultBillingAddress;
    if (raw_defaultBillingAddress != null) {
      _defaultBillingAddress = _boundaryAs<bool>(
        raw_defaultBillingAddress,
        defaultBillingAddressPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CreateCustomerAddressDataCreateCustomerAddress>(
        targetType: 'CreateCustomerAddressDataCreateCustomerAddress',
        violations: violations,
      );
    }
    return BoundaryOk<CreateCustomerAddressDataCreateCustomerAddress>(
      CreateCustomerAddressDataCreateCustomerAddress.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        fullName: _fullName,
        company: _company,
        streetLine1: _streetLine1!,
        streetLine2: _streetLine2,
        city: _city,
        province: _province,
        postalCode: _postalCode,
        country: _country!,
        phoneNumber: _phoneNumber,
        defaultShippingAddress: _defaultShippingAddress,
        defaultBillingAddress: _defaultBillingAddress,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerAddressDataCreateCustomerAddress',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    final _fullName = this.fullName;
    if (_fullName != null) {
      map['fullName'] = _fullName;
    }
    final _company = this.company;
    if (_company != null) {
      map['company'] = _company;
    }
    map['streetLine1'] = this.streetLine1;
    final _streetLine2 = this.streetLine2;
    if (_streetLine2 != null) {
      map['streetLine2'] = _streetLine2;
    }
    final _city = this.city;
    if (_city != null) {
      map['city'] = _city;
    }
    final _province = this.province;
    if (_province != null) {
      map['province'] = _province;
    }
    final _postalCode = this.postalCode;
    if (_postalCode != null) {
      map['postalCode'] = _postalCode;
    }
    map['country'] = this.country.toWire(depth: depth + 1, maxDepth: maxDepth);
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber;
    }
    final _defaultShippingAddress = this.defaultShippingAddress;
    if (_defaultShippingAddress != null) {
      map['defaultShippingAddress'] = _defaultShippingAddress;
    }
    final _defaultBillingAddress = this.defaultBillingAddress;
    if (_defaultBillingAddress != null) {
      map['defaultBillingAddress'] = _defaultBillingAddress;
    }
    return map;
  }

  static ZorphyBoundaryResult<CreateCustomerAddressDataCreateCustomerAddress>
  fromJson(Map<String, dynamic> json) {
    return CreateCustomerAddressDataCreateCustomerAddress.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerAddressDataCreateCustomerAddress].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/country/')) {
        final nested =
            CreateCustomerAddressDataCreateCustomerAddressCountry.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
              CreateCustomerAddressDataCreateCustomerAddress,
              CreateCustomerAddressDataCreateCustomerAddressCountry
            >(
              path: countryPointer,
              get: (root) => root.country,
              set: (root, value) => root.copyWith(country: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      fullNamePointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: fullNamePointer,
          get: (root) => root.fullName,
          set: (root, value) => root.copyWith(fullName: value as String?),
        ),
      companyPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: companyPointer,
          get: (root) => root.company,
          set: (root, value) => root.copyWith(company: value as String?),
        ),
      streetLine1Pointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: streetLine1Pointer,
          get: (root) => root.streetLine1,
          set: (root, value) => root.copyWith(streetLine1: value as String),
        ),
      streetLine2Pointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: streetLine2Pointer,
          get: (root) => root.streetLine2,
          set: (root, value) => root.copyWith(streetLine2: value as String?),
        ),
      cityPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: cityPointer,
          get: (root) => root.city,
          set: (root, value) => root.copyWith(city: value as String?),
        ),
      provincePointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: provincePointer,
          get: (root) => root.province,
          set: (root, value) => root.copyWith(province: value as String?),
        ),
      postalCodePointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: postalCodePointer,
          get: (root) => root.postalCode,
          set: (root, value) => root.copyWith(postalCode: value as String?),
        ),
      countryPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: countryPointer,
          get: (root) => root.country,
          set: (root, value) => root.copyWith(
            country:
                value as CreateCustomerAddressDataCreateCustomerAddressCountry,
          ),
        ),
      phoneNumberPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: phoneNumberPointer,
          get: (root) => root.phoneNumber,
          set: (root, value) => root.copyWith(phoneNumber: value as String?),
        ),
      defaultShippingAddressPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: defaultShippingAddressPointer,
          get: (root) => root.defaultShippingAddress,
          set: (root, value) =>
              root.copyWith(defaultShippingAddress: value as bool?),
        ),
      defaultBillingAddressPointer =>
        ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, Object?>(
          path: defaultBillingAddressPointer,
          get: (root) => root.defaultBillingAddress,
          set: (root, value) =>
              root.copyWith(defaultBillingAddress: value as bool?),
        ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerAddressDataCreateCustomerAddressCopyWith {
  CreateCustomerAddressDataCreateCustomerAddress call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? fullName = _sentinel,
    Object? company = _sentinel,
    String? streetLine1,
    Object? streetLine2 = _sentinel,
    Object? city = _sentinel,
    Object? province = _sentinel,
    Object? postalCode = _sentinel,
    CreateCustomerAddressDataCreateCustomerAddressCountry? country,
    Object? phoneNumber = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? defaultBillingAddress = _sentinel,
  });
}

final class _CreateCustomerAddressDataCreateCustomerAddressCopyWith
    implements CreateCustomerAddressDataCreateCustomerAddressCopyWith {
  const _CreateCustomerAddressDataCreateCustomerAddressCopyWith(this._value);

  final CreateCustomerAddressDataCreateCustomerAddress _value;

  @override
  CreateCustomerAddressDataCreateCustomerAddress call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? fullName = _sentinel,
    Object? company = _sentinel,
    Object? streetLine1,
    Object? streetLine2 = _sentinel,
    Object? city = _sentinel,
    Object? province = _sentinel,
    Object? postalCode = _sentinel,
    Object? country,
    Object? phoneNumber = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? defaultBillingAddress = _sentinel,
  }) {
    _value;
    return CreateCustomerAddressDataCreateCustomerAddress.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      fullName: _zorphyCopyWithIdentical(fullName, _sentinel)
          ? _value.fullName
          : fullName as String?,
      company: _zorphyCopyWithIdentical(company, _sentinel)
          ? _value.company
          : company as String?,
      streetLine1: streetLine1 == null
          ? _value.streetLine1
          : streetLine1 as String,
      streetLine2: _zorphyCopyWithIdentical(streetLine2, _sentinel)
          ? _value.streetLine2
          : streetLine2 as String?,
      city: _zorphyCopyWithIdentical(city, _sentinel)
          ? _value.city
          : city as String?,
      province: _zorphyCopyWithIdentical(province, _sentinel)
          ? _value.province
          : province as String?,
      postalCode: _zorphyCopyWithIdentical(postalCode, _sentinel)
          ? _value.postalCode
          : postalCode as String?,
      country: country == null
          ? _value.country
          : country as CreateCustomerAddressDataCreateCustomerAddressCountry,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      defaultShippingAddress:
          _zorphyCopyWithIdentical(defaultShippingAddress, _sentinel)
          ? _value.defaultShippingAddress
          : defaultShippingAddress as bool?,
      defaultBillingAddress:
          _zorphyCopyWithIdentical(defaultBillingAddress, _sentinel)
          ? _value.defaultBillingAddress
          : defaultBillingAddress as bool?,
    );
  }
}

class CreateCustomerAddressDataCreateCustomerAddressMockData {
  CreateCustomerAddressDataCreateCustomerAddressMockData._();

  static CreateCustomerAddressDataCreateCustomerAddress single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CreateCustomerAddressDataCreateCustomerAddressMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CreateCustomerAddressDataCreateCustomerAddress.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      fullName: 'fullname-${seed}',
      company: 'company-${seed}',
      streetLine1: 'streetline1-${seed}',
      streetLine2: 'streetline2-${seed}',
      city: 'city-${seed}',
      province: 'province-${seed}',
      postalCode: 'postalcode-${seed}',
      country:
          CreateCustomerAddressDataCreateCustomerAddressCountryMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
      phoneNumber: 'phonenumber-${seed}',
      defaultShippingAddress: (seed + 645) % 2 == 0,
      defaultBillingAddress: seed.isEven,
    );
  }

  static CreateCustomerAddressDataCreateCustomerAddress? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerAddressDataCreateCustomerAddress> list({
    int count = 10,
  }) {
    return List<CreateCustomerAddressDataCreateCustomerAddress>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CreateCustomerAddressDataCreateCustomerAddressWireFixtures {
  CreateCustomerAddressDataCreateCustomerAddressWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateCustomerAddressDataCreateCustomerAddressMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['fullName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['company'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('streetLine1'));
    maps.add(Map<String, Object?>.of(base)..['streetLine1'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['streetLine2'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['city'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['province'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['postalCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('country'));
    maps.add(Map<String, Object?>.of(base)..['phoneNumber'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['defaultShippingAddress'] = 'not-a-bool',
    );
    maps.add(
      Map<String, Object?>.of(base)..['defaultBillingAddress'] = 'not-a-bool',
    );
    return maps;
  }
}

final class CreateCustomerAddressDataCreateCustomerAddressCountry
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  CreateCustomerAddressDataCreateCustomerAddressCountry.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.code,
    required this.type,
    required this.name,
    required this.enabled,
    this.parent,
    this.parentId,
    required List<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
    >
    translations,
  }) : translations =
           List<
             CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
           >.unmodifiable(translations);

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String type;

  final String name;

  final bool enabled;

  final CreateCustomerAddressDataCreateCustomerAddressCountryParent? parent;

  final String? parentId;

  final List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
  translations;

  static const CreateCustomerAddressDataCreateCustomerAddressCountryLenses
  lenses = CreateCustomerAddressDataCreateCustomerAddressCountryLenses();

  static const ZorphyValueDescriptor<
    CreateCustomerAddressDataCreateCustomerAddressCountry
  >
  descriptor =
      _CreateCustomerAddressDataCreateCustomerAddressCountryDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String typePointer = '/type';

  static const String namePointer = '/name';

  static const String enabledPointer = '/enabled';

  static const String parentPointer = '/parent';

  static const String parentIdPointer = '/parentId';

  static const String translationsPointer = '/translations';

  CreateCustomerAddressDataCreateCustomerAddressCountryCopyWith get copyWith =>
      _CreateCustomerAddressDataCreateCustomerAddressCountryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateCustomerAddressDataCreateCustomerAddressCountry &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.code == other.code &&
        this.type == other.type &&
        this.name == other.name &&
        this.enabled == other.enabled &&
        this.parent == other.parent &&
        this.parentId == other.parentId &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    code,
    type,
    name,
    enabled,
    parent,
    parentId,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'CreateCustomerAddressDataCreateCustomerAddressCountry(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, type: ${type}, name: ${name}, enabled: ${enabled}, parent: ${parent}, parentId: ${parentId}, translations: ${translations})';

  static ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountry
  >
  fromWire(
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
      return BoundaryErr<CreateCustomerAddressDataCreateCustomerAddressCountry>(
        targetType: 'CreateCustomerAddressDataCreateCustomerAddressCountry',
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
          'id',
          'createdAt',
          'updatedAt',
          'languageCode',
          'code',
          'type',
          'name',
          'enabled',
          'parent',
          'parentId',
          'translations',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_parent = rawMap['parent'];
    CreateCustomerAddressDataCreateCustomerAddressCountryParent? _parent;
    if (raw_parent != null) {
      final map_parent = _boundaryObject(raw_parent, parentPointer, violations);
      if (map_parent != null) {
        CreateCustomerAddressDataCreateCustomerAddressCountryParent.fromWire(
          map_parent,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _parent = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, parentPointer),
          ),
        );
      }
    }
    final Object? raw_parentId = rawMap['parentId'];
    String? _parentId;
    if (raw_parentId != null) {
      _parentId = _boundaryAs<String>(
        raw_parentId,
        parentIdPointer,
        violations,
      );
    }
    final Object? raw_translations = rawMap['translations'];
    List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>?
    _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CreateCustomerAddressDataCreateCustomerAddressCountry>(
        targetType: 'CreateCustomerAddressDataCreateCustomerAddressCountry',
        violations: violations,
      );
    }
    return BoundaryOk<CreateCustomerAddressDataCreateCustomerAddressCountry>(
      CreateCustomerAddressDataCreateCustomerAddressCountry.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        code: _code!,
        type: _type!,
        name: _name!,
        enabled: _enabled!,
        parent: _parent,
        parentId: _parentId,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerAddressDataCreateCustomerAddressCountry',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['code'] = this.code;
    map['type'] = this.type;
    map['name'] = this.name;
    map['enabled'] = this.enabled;
    final _parent = this.parent;
    if (_parent != null) {
      map['parent'] = _parent.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId;
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountry
  >
  fromJson(Map<String, dynamic> json) {
    return CreateCustomerAddressDataCreateCustomerAddressCountry.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerAddressDataCreateCustomerAddressCountry].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    Object?
  >?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/parent/')) {
        final nested =
            CreateCustomerAddressDataCreateCustomerAddressCountryParent.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: parentPointer + nested.path,
          get: (root) {
            final parent = root.parent;
            return parent == null ? null : nested.get(parent);
          },
          set: (root, value) {
            final parent = root.parent;
            if (parent == null) return root;
            if (value == null) return root;
            return root.copyWith(parent: nested.set(parent, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      codePointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      typePointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      namePointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      enabledPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: enabledPointer,
          get: (root) => root.enabled,
          set: (root, value) => root.copyWith(enabled: value as bool),
        ),
      parentPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: parentPointer,
          get: (root) => root.parent,
          set: (root, value) => root.copyWith(
            parent:
                value
                    as CreateCustomerAddressDataCreateCustomerAddressCountryParent?,
          ),
        ),
      parentIdPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: parentIdPointer,
          get: (root) => root.parentId,
          set: (root, value) => root.copyWith(parentId: value as String?),
        ),
      translationsPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountry,
          Object?
        >(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<
                      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerAddressDataCreateCustomerAddressCountryCopyWith {
  CreateCustomerAddressDataCreateCustomerAddressCountry call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? type,
    String? name,
    bool? enabled,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>?
    translations,
  });
}

final class _CreateCustomerAddressDataCreateCustomerAddressCountryCopyWith
    implements CreateCustomerAddressDataCreateCustomerAddressCountryCopyWith {
  const _CreateCustomerAddressDataCreateCustomerAddressCountryCopyWith(
    this._value,
  );

  final CreateCustomerAddressDataCreateCustomerAddressCountry _value;

  @override
  CreateCustomerAddressDataCreateCustomerAddressCountry call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? type,
    Object? name,
    Object? enabled,
    Object? parent = _sentinel,
    Object? parentId = _sentinel,
    Object? translations,
  }) {
    _value;
    return CreateCustomerAddressDataCreateCustomerAddressCountry.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      code: code == null ? _value.code : code as String,
      type: type == null ? _value.type : type as String,
      name: name == null ? _value.name : name as String,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      parent: _zorphyCopyWithIdentical(parent, _sentinel)
          ? _value.parent
          : parent
                as CreateCustomerAddressDataCreateCustomerAddressCountryParent?,
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as String?,
      translations: translations == null
          ? _value.translations
          : translations
                as List<
                  CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                >,
    );
  }
}

class CreateCustomerAddressDataCreateCustomerAddressCountryMockData {
  CreateCustomerAddressDataCreateCustomerAddressCountryMockData._();

  static CreateCustomerAddressDataCreateCustomerAddressCountry single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CreateCustomerAddressDataCreateCustomerAddressCountryMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CreateCustomerAddressDataCreateCustomerAddressCountry.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      type: 'type-${seed}',
      name: 'name-${seed}',
      enabled: (seed + 465) % 2 == 0,
      parent:
          CreateCustomerAddressDataCreateCustomerAddressCountryParentMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      parentId: 'parentid-${seed}',
      translations: [
        ?CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static CreateCustomerAddressDataCreateCustomerAddressCountry? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerAddressDataCreateCustomerAddressCountry> list({
    int count = 10,
  }) {
    return List<CreateCustomerAddressDataCreateCustomerAddressCountry>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CreateCustomerAddressDataCreateCustomerAddressCountryWireFixtures {
  CreateCustomerAddressDataCreateCustomerAddressCountryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class CreateCustomerAddressDataCreateCustomerAddressCountryParent
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CreateCustomerAddressDataCreateCustomerAddressCountryParent.fromTrusted({
    required this.id,
    required this.code,
  });

  final String id;

  final String code;

  static const CreateCustomerAddressDataCreateCustomerAddressCountryParentLenses
  lenses = CreateCustomerAddressDataCreateCustomerAddressCountryParentLenses();

  static const ZorphyValueDescriptor<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent
  >
  descriptor =
      _CreateCustomerAddressDataCreateCustomerAddressCountryParentDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  CreateCustomerAddressDataCreateCustomerAddressCountryParentCopyWith
  get copyWith =>
      _CreateCustomerAddressDataCreateCustomerAddressCountryParentCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is CreateCustomerAddressDataCreateCustomerAddressCountryParent &&
        this.id == other.id &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([id, code]);

  @override
  String toString() =>
      'CreateCustomerAddressDataCreateCustomerAddressCountryParent(id: ${id}, code: ${code})';

  static ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent
  >
  fromWire(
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
      return BoundaryErr<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent
      >(
        targetType:
            'CreateCustomerAddressDataCreateCustomerAddressCountryParent',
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
        if (!<String>{'id', 'code'}.contains(key)) {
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent
      >(
        targetType:
            'CreateCustomerAddressDataCreateCustomerAddressCountryParent',
        violations: violations,
      );
    }
    return BoundaryOk<
      CreateCustomerAddressDataCreateCustomerAddressCountryParent
    >(
      CreateCustomerAddressDataCreateCustomerAddressCountryParent.fromTrusted(
        id: _id!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerAddressDataCreateCustomerAddressCountryParent',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent
  >
  fromJson(Map<String, dynamic> json) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryParent.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerAddressDataCreateCustomerAddressCountryParent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountryParent,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      codePointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountryParent,
          Object?
        >(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerAddressDataCreateCustomerAddressCountryParentCopyWith {
  CreateCustomerAddressDataCreateCustomerAddressCountryParent call({
    String? id,
    String? code,
  });
}

final class _CreateCustomerAddressDataCreateCustomerAddressCountryParentCopyWith
    implements
        CreateCustomerAddressDataCreateCustomerAddressCountryParentCopyWith {
  const _CreateCustomerAddressDataCreateCustomerAddressCountryParentCopyWith(
    this._value,
  );

  final CreateCustomerAddressDataCreateCustomerAddressCountryParent _value;

  @override
  CreateCustomerAddressDataCreateCustomerAddressCountryParent call({
    Object? id,
    Object? code,
  }) {
    _value;
    return CreateCustomerAddressDataCreateCustomerAddressCountryParent.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
    );
  }
}

class CreateCustomerAddressDataCreateCustomerAddressCountryParentMockData {
  CreateCustomerAddressDataCreateCustomerAddressCountryParentMockData._();

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent single({
    int seed = 0,
    int depth = 0,
  }) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryParent.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
    );
  }

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerAddressDataCreateCustomerAddressCountryParent>
  list({int count = 10}) {
    return List<
      CreateCustomerAddressDataCreateCustomerAddressCountryParent
    >.generate(count, (index) => single(seed: index));
  }
}

class CreateCustomerAddressDataCreateCustomerAddressCountryParentWireFixtures {
  CreateCustomerAddressDataCreateCustomerAddressCountryParentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryParentMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    return maps;
  }
}

final class CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.fromTrusted({
    required this.id,
    required this.languageCode,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsLenses
  lenses =
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsLenses();

  static const ZorphyValueDescriptor<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  >
  descriptor =
      _CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsCopyWith
  get copyWith =>
      _CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is CreateCustomerAddressDataCreateCustomerAddressCountryTranslations &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, languageCode, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'CreateCustomerAddressDataCreateCustomerAddressCountryTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  >
  fromWire(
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
      return BoundaryErr<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
      >(
        targetType:
            'CreateCustomerAddressDataCreateCustomerAddressCountryTranslations',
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
          'id',
          'languageCode',
          'name',
          'createdAt',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
      >(
        targetType:
            'CreateCustomerAddressDataCreateCustomerAddressCountryTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
    >(
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.fromTrusted(
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerAddressDataCreateCustomerAddressCountryTranslations',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerAddressDataCreateCustomerAddressCountryTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsCopyWith {
  CreateCustomerAddressDataCreateCustomerAddressCountryTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsCopyWith
    implements
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsCopyWith {
  const _CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsCopyWith(
    this._value,
  );

  final CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _value;

  @override
  CreateCustomerAddressDataCreateCustomerAddressCountryTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.fromTrusted(
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsMockData {
  CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsMockData._();

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  single({int seed = 0, int depth = 0}) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
  list({int count = 10}) {
    return List<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
    >.generate(count, (index) => single(seed: index));
  }
}

class CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsWireFixtures {
  CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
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

/// Typed lenses over [CreateCustomerAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerAddressVariablesLenses {
  const CreateCustomerAddressVariablesLenses();

  ZorphyLens<CreateCustomerAddressVariables, CreateAddressInput> get input =>
      const ZorphyLens<CreateCustomerAddressVariables, CreateAddressInput>(
        path: CreateCustomerAddressVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static CreateAddressInput _getInput(CreateCustomerAddressVariables root) =>
      root.input;

  static CreateCustomerAddressVariables _setInput(
    CreateCustomerAddressVariables root,
    CreateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [CreateCustomerAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerAddressDataLenses {
  const CreateCustomerAddressDataLenses();

  ZorphyLens<
    CreateCustomerAddressData,
    CreateCustomerAddressDataCreateCustomerAddress
  >
  get createCustomerAddress =>
      const ZorphyLens<
        CreateCustomerAddressData,
        CreateCustomerAddressDataCreateCustomerAddress
      >(
        path: CreateCustomerAddressData.createCustomerAddressPointer,
        get: _getCreateCustomerAddress,
        set: _setCreateCustomerAddress,
      );

  static CreateCustomerAddressDataCreateCustomerAddress
  _getCreateCustomerAddress(CreateCustomerAddressData root) =>
      root.createCustomerAddress;

  static CreateCustomerAddressData _setCreateCustomerAddress(
    CreateCustomerAddressData root,
    CreateCustomerAddressDataCreateCustomerAddress value,
  ) => root.copyWith(createCustomerAddress: value);
}

/// Typed lenses over [CreateCustomerAddressDataCreateCustomerAddress] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerAddressDataCreateCustomerAddress.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerAddressDataCreateCustomerAddressLenses {
  const CreateCustomerAddressDataCreateCustomerAddressLenses();

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String> get id =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String>(
        path: CreateCustomerAddressDataCreateCustomerAddress.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(CreateCustomerAddressDataCreateCustomerAddress root) =>
      root.id;

  static CreateCustomerAddressDataCreateCustomerAddress _setId(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, DateTime>
  get createdAt =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddress,
        DateTime
      >(
        path: CreateCustomerAddressDataCreateCustomerAddress.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.createdAt;

  static CreateCustomerAddressDataCreateCustomerAddress _setCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, DateTime>
  get updatedAt =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddress,
        DateTime
      >(
        path: CreateCustomerAddressDataCreateCustomerAddress.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.updatedAt;

  static CreateCustomerAddressDataCreateCustomerAddress _setUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>
  get fullName =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        path: CreateCustomerAddressDataCreateCustomerAddress.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.fullName;

  static CreateCustomerAddressDataCreateCustomerAddress _setFullName(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(fullName: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>
  get company =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        path: CreateCustomerAddressDataCreateCustomerAddress.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static String? _getCompany(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.company;

  static CreateCustomerAddressDataCreateCustomerAddress _setCompany(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(company: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String>
  get streetLine1 =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String>(
        path: CreateCustomerAddressDataCreateCustomerAddress.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static String _getStreetLine1(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.streetLine1;

  static CreateCustomerAddressDataCreateCustomerAddress _setStreetLine1(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String value,
  ) => root.copyWith(streetLine1: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>
  get streetLine2 =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        path: CreateCustomerAddressDataCreateCustomerAddress.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static String? _getStreetLine2(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.streetLine2;

  static CreateCustomerAddressDataCreateCustomerAddress _setStreetLine2(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(streetLine2: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>
  get city =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        path: CreateCustomerAddressDataCreateCustomerAddress.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static String? _getCity(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.city;

  static CreateCustomerAddressDataCreateCustomerAddress _setCity(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(city: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>
  get province =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        path: CreateCustomerAddressDataCreateCustomerAddress.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static String? _getProvince(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.province;

  static CreateCustomerAddressDataCreateCustomerAddress _setProvince(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(province: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>
  get postalCode =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        path: CreateCustomerAddressDataCreateCustomerAddress.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static String? _getPostalCode(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.postalCode;

  static CreateCustomerAddressDataCreateCustomerAddress _setPostalCode(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(postalCode: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddress,
    CreateCustomerAddressDataCreateCustomerAddressCountry
  >
  get country =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddress,
        CreateCustomerAddressDataCreateCustomerAddressCountry
      >(
        path: CreateCustomerAddressDataCreateCustomerAddress.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static CreateCustomerAddressDataCreateCustomerAddressCountry _getCountry(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.country;

  static CreateCustomerAddressDataCreateCustomerAddress _setCountry(
    CreateCustomerAddressDataCreateCustomerAddress root,
    CreateCustomerAddressDataCreateCustomerAddressCountry value,
  ) => root.copyWith(country: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>
  get phoneNumber =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        path: CreateCustomerAddressDataCreateCustomerAddress.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.phoneNumber;

  static CreateCustomerAddressDataCreateCustomerAddress _setPhoneNumber(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, bool?>
  get defaultShippingAddress =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, bool?>(
        path: CreateCustomerAddressDataCreateCustomerAddress
            .defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static bool? _getDefaultShippingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.defaultShippingAddress;

  static CreateCustomerAddressDataCreateCustomerAddress
  _setDefaultShippingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, bool?>
  get defaultBillingAddress =>
      const ZorphyLens<CreateCustomerAddressDataCreateCustomerAddress, bool?>(
        path: CreateCustomerAddressDataCreateCustomerAddress
            .defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static bool? _getDefaultBillingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.defaultBillingAddress;

  static CreateCustomerAddressDataCreateCustomerAddress
  _setDefaultBillingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);
}

/// Typed lenses over [CreateCustomerAddressDataCreateCustomerAddressCountry] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerAddressDataCreateCustomerAddressCountry.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerAddressDataCreateCustomerAddressCountryLenses {
  const CreateCustomerAddressDataCreateCustomerAddressCountryLenses();

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, String>
  get id =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.id;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, DateTime>
  get createdAt =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        DateTime
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.createdAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, DateTime>
  get updatedAt =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        DateTime
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.updatedAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        LanguageCode
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.languageCode;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, String>
  get code =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.code;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, String>
  get type =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.type;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setType(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, String>
  get name =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.name;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setName(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, bool>
  get enabled =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        bool
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.enabled;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setEnabled(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    bool value,
  ) => root.copyWith(enabled: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    CreateCustomerAddressDataCreateCustomerAddressCountryParent?
  >
  get parent =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        CreateCustomerAddressDataCreateCustomerAddressCountryParent?
      >(
        path:
            CreateCustomerAddressDataCreateCustomerAddressCountry.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent?
  _getParent(CreateCustomerAddressDataCreateCustomerAddressCountry root) =>
      root.parent;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setParent(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    CreateCustomerAddressDataCreateCustomerAddressCountryParent? value,
  ) => root.copyWith(parent: value);

  ZorphyLens<CreateCustomerAddressDataCreateCustomerAddressCountry, String?>
  get parentId =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String?
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String? _getParentId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.parentId;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setParentId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String? value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
  >
  get translations =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountry
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
  _getTranslations(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.translations;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setTranslations(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
    value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [CreateCustomerAddressDataCreateCustomerAddressCountryParent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerAddressDataCreateCustomerAddressCountryParent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerAddressDataCreateCustomerAddressCountryParentLenses {
  const CreateCustomerAddressDataCreateCustomerAddressCountryParentLenses();

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent,
    String
  >
  get id =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountryParent
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
  ) => root.id;

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent _setId(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent,
    String
  >
  get code =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountryParent
            .codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
  ) => root.code;

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent _setCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed lenses over [CreateCustomerAddressDataCreateCustomerAddressCountryTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsLenses {
  const CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsLenses();

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    String
  >
  get id =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.id;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setId(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        LanguageCode
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.languageCode;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    String
  >
  get name =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        String
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.name;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setName(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    DateTime
  >
  get createdAt =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        DateTime
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.createdAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    DateTime
  >
  get updatedAt =>
      const ZorphyLens<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        DateTime
      >(
        path: CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.updatedAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [CreateCustomerAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerAddressVariablesFields.all`.
abstract final class CreateCustomerAddressVariablesFields {
  static const ZorphyField<CreateCustomerAddressVariables, CreateAddressInput>
  input = ZorphyField<CreateCustomerAddressVariables, CreateAddressInput>(
    name: 'input',
    jsonKey: 'input',
    pointer: CreateCustomerAddressVariables.inputPointer,
    get: _getInput,
    set: _setInput,
  );

  static final List<ZorphyField<CreateCustomerAddressVariables, Object?>> all =
      List.unmodifiable([input.asObject]);

  static CreateAddressInput _getInput(CreateCustomerAddressVariables root) =>
      root.input;

  static CreateCustomerAddressVariables _setInput(
    CreateCustomerAddressVariables root,
    CreateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [CreateCustomerAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerAddressDataFields.all`.
abstract final class CreateCustomerAddressDataFields {
  static const ZorphyField<
    CreateCustomerAddressData,
    CreateCustomerAddressDataCreateCustomerAddress
  >
  createCustomerAddress =
      ZorphyField<
        CreateCustomerAddressData,
        CreateCustomerAddressDataCreateCustomerAddress
      >(
        name: 'createCustomerAddress',
        jsonKey: 'createCustomerAddress',
        pointer: CreateCustomerAddressData.createCustomerAddressPointer,
        get: _getCreateCustomerAddress,
        set: _setCreateCustomerAddress,
      );

  static final List<ZorphyField<CreateCustomerAddressData, Object?>> all =
      List.unmodifiable([createCustomerAddress.asObject]);

  static CreateCustomerAddressDataCreateCustomerAddress
  _getCreateCustomerAddress(CreateCustomerAddressData root) =>
      root.createCustomerAddress;

  static CreateCustomerAddressData _setCreateCustomerAddress(
    CreateCustomerAddressData root,
    CreateCustomerAddressDataCreateCustomerAddress value,
  ) => root.copyWith(createCustomerAddress: value);
}

/// Typed field descriptors over [CreateCustomerAddressDataCreateCustomerAddress] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerAddressDataCreateCustomerAddressFields.all`.
abstract final class CreateCustomerAddressDataCreateCustomerAddressFields {
  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String
  >
  id = ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: CreateCustomerAddressDataCreateCustomerAddress.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    DateTime
  >
  createdAt =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddress.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    DateTime
  >
  updatedAt =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddress.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String?
  >
  fullName =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: CreateCustomerAddressDataCreateCustomerAddress.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String?
  >
  company =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        name: 'company',
        jsonKey: 'company',
        pointer: CreateCustomerAddressDataCreateCustomerAddress.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String
  >
  streetLine1 =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String>(
        name: 'streetLine1',
        jsonKey: 'streetLine1',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddress.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String?
  >
  streetLine2 =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        name: 'streetLine2',
        jsonKey: 'streetLine2',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddress.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String?
  >
  city = ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String?>(
    name: 'city',
    jsonKey: 'city',
    pointer: CreateCustomerAddressDataCreateCustomerAddress.cityPointer,
    get: _getCity,
    set: _setCity,
  );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String?
  >
  province =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        name: 'province',
        jsonKey: 'province',
        pointer: CreateCustomerAddressDataCreateCustomerAddress.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String?
  >
  postalCode =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        name: 'postalCode',
        jsonKey: 'postalCode',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddress.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    CreateCustomerAddressDataCreateCustomerAddressCountry
  >
  country =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddress,
        CreateCustomerAddressDataCreateCustomerAddressCountry
      >(
        name: 'country',
        jsonKey: 'country',
        pointer: CreateCustomerAddressDataCreateCustomerAddress.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    String?
  >
  phoneNumber =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddress.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    bool?
  >
  defaultShippingAddress =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, bool?>(
        name: 'defaultShippingAddress',
        jsonKey: 'defaultShippingAddress',
        pointer: CreateCustomerAddressDataCreateCustomerAddress
            .defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddress,
    bool?
  >
  defaultBillingAddress =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, bool?>(
        name: 'defaultBillingAddress',
        jsonKey: 'defaultBillingAddress',
        pointer: CreateCustomerAddressDataCreateCustomerAddress
            .defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static final List<
    ZorphyField<CreateCustomerAddressDataCreateCustomerAddress, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    fullName.asObject,
    company.asObject,
    streetLine1.asObject,
    streetLine2.asObject,
    city.asObject,
    province.asObject,
    postalCode.asObject,
    country.asObject,
    phoneNumber.asObject,
    defaultShippingAddress.asObject,
    defaultBillingAddress.asObject,
  ]);

  static String _getId(CreateCustomerAddressDataCreateCustomerAddress root) =>
      root.id;

  static CreateCustomerAddressDataCreateCustomerAddress _setId(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.createdAt;

  static CreateCustomerAddressDataCreateCustomerAddress _setCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.updatedAt;

  static CreateCustomerAddressDataCreateCustomerAddress _setUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String? _getFullName(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.fullName;

  static CreateCustomerAddressDataCreateCustomerAddress _setFullName(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(fullName: value);

  static String? _getCompany(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.company;

  static CreateCustomerAddressDataCreateCustomerAddress _setCompany(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(company: value);

  static String _getStreetLine1(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.streetLine1;

  static CreateCustomerAddressDataCreateCustomerAddress _setStreetLine1(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String value,
  ) => root.copyWith(streetLine1: value);

  static String? _getStreetLine2(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.streetLine2;

  static CreateCustomerAddressDataCreateCustomerAddress _setStreetLine2(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(streetLine2: value);

  static String? _getCity(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.city;

  static CreateCustomerAddressDataCreateCustomerAddress _setCity(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(city: value);

  static String? _getProvince(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.province;

  static CreateCustomerAddressDataCreateCustomerAddress _setProvince(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(province: value);

  static String? _getPostalCode(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.postalCode;

  static CreateCustomerAddressDataCreateCustomerAddress _setPostalCode(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(postalCode: value);

  static CreateCustomerAddressDataCreateCustomerAddressCountry _getCountry(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.country;

  static CreateCustomerAddressDataCreateCustomerAddress _setCountry(
    CreateCustomerAddressDataCreateCustomerAddress root,
    CreateCustomerAddressDataCreateCustomerAddressCountry value,
  ) => root.copyWith(country: value);

  static String? _getPhoneNumber(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.phoneNumber;

  static CreateCustomerAddressDataCreateCustomerAddress _setPhoneNumber(
    CreateCustomerAddressDataCreateCustomerAddress root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static bool? _getDefaultShippingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.defaultShippingAddress;

  static CreateCustomerAddressDataCreateCustomerAddress
  _setDefaultShippingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  static bool? _getDefaultBillingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
  ) => root.defaultBillingAddress;

  static CreateCustomerAddressDataCreateCustomerAddress
  _setDefaultBillingAddress(
    CreateCustomerAddressDataCreateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);
}

/// Typed field descriptors over [CreateCustomerAddressDataCreateCustomerAddressCountry] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerAddressDataCreateCustomerAddressCountryFields.all`.
abstract final class CreateCustomerAddressDataCreateCustomerAddressCountryFields {
  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    String
  >
  id =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountry.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    DateTime
  >
  createdAt =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountry
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    DateTime
  >
  updatedAt =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountry
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountry
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    String
  >
  code =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        name: 'code',
        jsonKey: 'code',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountry.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    String
  >
  type =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        name: 'type',
        jsonKey: 'type',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountry.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    String
  >
  name =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountry.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    bool
  >
  enabled =
      ZorphyField<CreateCustomerAddressDataCreateCustomerAddressCountry, bool>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountry
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    CreateCustomerAddressDataCreateCustomerAddressCountryParent?
  >
  parent =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        CreateCustomerAddressDataCreateCustomerAddressCountryParent?
      >(
        name: 'parent',
        jsonKey: 'parent',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountry.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    String?
  >
  parentId =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        String?
      >(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountry
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
  >
  translations =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountry
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<CreateCustomerAddressDataCreateCustomerAddressCountry, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    code.asObject,
    type.asObject,
    name.asObject,
    enabled.asObject,
    parent.asObject,
    parentId.asObject,
    translations.asObject,
  ]);

  static String _getId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.id;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.createdAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.updatedAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.languageCode;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.code;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setCode(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(code: value);

  static String _getType(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.type;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setType(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(type: value);

  static String _getName(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.name;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setName(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(name: value);

  static bool _getEnabled(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.enabled;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setEnabled(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    bool value,
  ) => root.copyWith(enabled: value);

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent?
  _getParent(CreateCustomerAddressDataCreateCustomerAddressCountry root) =>
      root.parent;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setParent(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    CreateCustomerAddressDataCreateCustomerAddressCountryParent? value,
  ) => root.copyWith(parent: value);

  static String? _getParentId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.parentId;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setParentId(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    String? value,
  ) => root.copyWith(parentId: value);

  static List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
  _getTranslations(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
  ) => root.translations;

  static CreateCustomerAddressDataCreateCustomerAddressCountry _setTranslations(
    CreateCustomerAddressDataCreateCustomerAddressCountry root,
    List<CreateCustomerAddressDataCreateCustomerAddressCountryTranslations>
    value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [CreateCustomerAddressDataCreateCustomerAddressCountryParent] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerAddressDataCreateCustomerAddressCountryParentFields.all`.
abstract final class CreateCustomerAddressDataCreateCustomerAddressCountryParentFields {
  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent,
    String
  >
  id =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountryParent
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent,
    String
  >
  code =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent,
        String
      >(
        name: 'code',
        jsonKey: 'code',
        pointer: CreateCustomerAddressDataCreateCustomerAddressCountryParent
            .codePointer,
        get: _getCode,
        set: _setCode,
      );

  static final List<
    ZorphyField<
      CreateCustomerAddressDataCreateCustomerAddressCountryParent,
      Object?
    >
  >
  all = List.unmodifiable([id.asObject, code.asObject]);

  static String _getId(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
  ) => root.id;

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent _setId(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
  ) => root.code;

  static CreateCustomerAddressDataCreateCustomerAddressCountryParent _setCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [CreateCustomerAddressDataCreateCustomerAddressCountryTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsFields.all`.
abstract final class CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsFields {
  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    String
  >
  id =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    String
  >
  name =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.id;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setId(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.languageCode;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setLanguageCode(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.name;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setName(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.createdAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setCreatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
  ) => root.updatedAt;

  static CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  _setUpdatedAt(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [CreateCustomerAddressVariables] (arrrrny/zorphy#1167).
final class _CreateCustomerAddressVariablesDescriptor
    implements ZorphyValueDescriptor<CreateCustomerAddressVariables> {
  const _CreateCustomerAddressVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<CreateCustomerAddressVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CreateCustomerAddressVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as CreateAddressInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CreateCustomerAddressVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CreateCustomerAddressVariables.inputPointer,
  ];

  String get typeName {
    return 'CreateCustomerAddressVariables';
  }

  List<ZorphyDescriptorField<CreateCustomerAddressVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<CreateCustomerAddressVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as CreateAddressInput),
      ),
    ];
  }

  Map<String, Object?> toWire(CreateCustomerAddressVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CreateCustomerAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateCustomerAddressVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CreateCustomerAddressVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CreateCustomerAddressVariables, Object?>?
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

/// The reflection-free value descriptor for [CreateCustomerAddressData] (arrrrny/zorphy#1167).
final class _CreateCustomerAddressDataDescriptor
    implements ZorphyValueDescriptor<CreateCustomerAddressData> {
  const _CreateCustomerAddressDataDescriptor._();

  static final List<ZorphyDescriptorField<CreateCustomerAddressData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'id',
      (entity) => entity.createCustomerAddress.id,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          id: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'createdAt',
      (entity) => entity.createCustomerAddress.createdAt,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          createdAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'updatedAt',
      (entity) => entity.createCustomerAddress.updatedAt,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          updatedAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'fullName',
      (entity) => entity.createCustomerAddress.fullName,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          fullName: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'company',
      (entity) => entity.createCustomerAddress.company,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          company: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'streetLine1',
      (entity) => entity.createCustomerAddress.streetLine1,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          streetLine1: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'streetLine2',
      (entity) => entity.createCustomerAddress.streetLine2,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          streetLine2: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'city',
      (entity) => entity.createCustomerAddress.city,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          city: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'province',
      (entity) => entity.createCustomerAddress.province,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          province: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'postalCode',
      (entity) => entity.createCustomerAddress.postalCode,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          postalCode: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'id',
      (entity) => entity.createCustomerAddress.country.id,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            id: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'createdAt',
      (entity) => entity.createCustomerAddress.country.createdAt,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            createdAt: value as DateTime,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'updatedAt',
      (entity) => entity.createCustomerAddress.country.updatedAt,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            updatedAt: value as DateTime,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'languageCode',
      (entity) => entity.createCustomerAddress.country.languageCode,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            languageCode: value as LanguageCode,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'code',
      (entity) => entity.createCustomerAddress.country.code,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            code: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'type',
      (entity) => entity.createCustomerAddress.country.type,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            type: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'name',
      (entity) => entity.createCustomerAddress.country.name,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            name: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'enabled',
      (entity) => entity.createCustomerAddress.country.enabled,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            enabled: value as bool,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'id',
      (entity) => entity.createCustomerAddress.country.parent != null
          ? entity.createCustomerAddress.country.parent!.id
          : null,
      (entity, value) => entity.createCustomerAddress.country.parent != null
          ? entity.copyWith(
              createCustomerAddress: entity.createCustomerAddress.copyWith(
                country: entity.createCustomerAddress.country.copyWith(
                  parent: entity.createCustomerAddress.country.parent!.copyWith(
                    id: value as String,
                  ),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'code',
      (entity) => entity.createCustomerAddress.country.parent != null
          ? entity.createCustomerAddress.country.parent!.code
          : null,
      (entity, value) => entity.createCustomerAddress.country.parent != null
          ? entity.copyWith(
              createCustomerAddress: entity.createCustomerAddress.copyWith(
                country: entity.createCustomerAddress.country.copyWith(
                  parent: entity.createCustomerAddress.country.parent!.copyWith(
                    code: value as String,
                  ),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'parentId',
      (entity) => entity.createCustomerAddress.country.parentId,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            parentId: value as String?,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'translations',
      (entity) => entity.createCustomerAddress.country.translations,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          country: entity.createCustomerAddress.country.copyWith(
            translations:
                value
                    as List<
                      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                    >,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'phoneNumber',
      (entity) => entity.createCustomerAddress.phoneNumber,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          phoneNumber: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'defaultShippingAddress',
      (entity) => entity.createCustomerAddress.defaultShippingAddress,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          defaultShippingAddress: value as bool?,
        ),
      ),
    )),
    (ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
      'defaultBillingAddress',
      (entity) => entity.createCustomerAddress.defaultBillingAddress,
      (entity, value) => entity.copyWith(
        createCustomerAddress: entity.createCustomerAddress.copyWith(
          defaultBillingAddress: value as bool?,
        ),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/createCustomerAddress/id',
    '/createCustomerAddress/createdAt',
    '/createCustomerAddress/updatedAt',
    '/createCustomerAddress/fullName',
    '/createCustomerAddress/company',
    '/createCustomerAddress/streetLine1',
    '/createCustomerAddress/streetLine2',
    '/createCustomerAddress/city',
    '/createCustomerAddress/province',
    '/createCustomerAddress/postalCode',
    '/createCustomerAddress/country/id',
    '/createCustomerAddress/country/createdAt',
    '/createCustomerAddress/country/updatedAt',
    '/createCustomerAddress/country/languageCode',
    '/createCustomerAddress/country/code',
    '/createCustomerAddress/country/type',
    '/createCustomerAddress/country/name',
    '/createCustomerAddress/country/enabled',
    '/createCustomerAddress/country/parent/id',
    '/createCustomerAddress/country/parent/code',
    '/createCustomerAddress/country/parentId',
    '/createCustomerAddress/country/translations',
    '/createCustomerAddress/phoneNumber',
    '/createCustomerAddress/defaultShippingAddress',
    '/createCustomerAddress/defaultBillingAddress',
  ];

  static final List<String> _descriptorWirePointers = [
    '/createCustomerAddress/id',
    '/createCustomerAddress/createdAt',
    '/createCustomerAddress/updatedAt',
    '/createCustomerAddress/fullName',
    '/createCustomerAddress/company',
    '/createCustomerAddress/streetLine1',
    '/createCustomerAddress/streetLine2',
    '/createCustomerAddress/city',
    '/createCustomerAddress/province',
    '/createCustomerAddress/postalCode',
    '/createCustomerAddress/country/id',
    '/createCustomerAddress/country/createdAt',
    '/createCustomerAddress/country/updatedAt',
    '/createCustomerAddress/country/languageCode',
    '/createCustomerAddress/country/code',
    '/createCustomerAddress/country/type',
    '/createCustomerAddress/country/name',
    '/createCustomerAddress/country/enabled',
    '/createCustomerAddress/country/parent/id',
    '/createCustomerAddress/country/parent/code',
    '/createCustomerAddress/country/parentId',
    '/createCustomerAddress/country/translations',
    '/createCustomerAddress/phoneNumber',
    '/createCustomerAddress/defaultShippingAddress',
    '/createCustomerAddress/defaultBillingAddress',
  ];

  String get typeName {
    return 'CreateCustomerAddressData';
  }

  List<ZorphyDescriptorField<CreateCustomerAddressData, Object?>> get fields {
    return [
      ZorphyDescriptorField<CreateCustomerAddressData, Object?>(
        'createCustomerAddress',
        (entity) => entity.createCustomerAddress,
        (entity, value) => entity.copyWith(
          createCustomerAddress:
              value as CreateCustomerAddressDataCreateCustomerAddress,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(CreateCustomerAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CreateCustomerAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateCustomerAddressData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CreateCustomerAddressData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CreateCustomerAddressData, Object?>?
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

/// The reflection-free value descriptor for [CreateCustomerAddressDataCreateCustomerAddress] (arrrrny/zorphy#1167).
final class _CreateCustomerAddressDataCreateCustomerAddressDescriptor
    implements
        ZorphyValueDescriptor<CreateCustomerAddressDataCreateCustomerAddress> {
  const _CreateCustomerAddressDataCreateCustomerAddressDescriptor._();

  static final List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'fullName',
      (entity) => entity.fullName,
      (entity, value) => entity.copyWith(fullName: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'company',
      (entity) => entity.company,
      (entity, value) => entity.copyWith(company: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'streetLine1',
      (entity) => entity.streetLine1,
      (entity, value) => entity.copyWith(streetLine1: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'streetLine2',
      (entity) => entity.streetLine2,
      (entity, value) => entity.copyWith(streetLine2: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'city',
      (entity) => entity.city,
      (entity, value) => entity.copyWith(city: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'province',
      (entity) => entity.province,
      (entity, value) => entity.copyWith(province: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'postalCode',
      (entity) => entity.postalCode,
      (entity, value) => entity.copyWith(postalCode: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'id',
      (entity) => entity.country.id,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(id: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'createdAt',
      (entity) => entity.country.createdAt,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'updatedAt',
      (entity) => entity.country.updatedAt,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'languageCode',
      (entity) => entity.country.languageCode,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(languageCode: value as LanguageCode),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'code',
      (entity) => entity.country.code,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(code: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'type',
      (entity) => entity.country.type,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(type: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'name',
      (entity) => entity.country.name,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(name: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'enabled',
      (entity) => entity.country.enabled,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(enabled: value as bool),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'id',
      (entity) =>
          entity.country.parent != null ? entity.country.parent!.id : null,
      (entity, value) => entity.country.parent != null
          ? entity.copyWith(
              country: entity.country.copyWith(
                parent: entity.country.parent!.copyWith(id: value as String),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'code',
      (entity) =>
          entity.country.parent != null ? entity.country.parent!.code : null,
      (entity, value) => entity.country.parent != null
          ? entity.copyWith(
              country: entity.country.copyWith(
                parent: entity.country.parent!.copyWith(code: value as String),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'parentId',
      (entity) => entity.country.parentId,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(parentId: value as String?),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'translations',
      (entity) => entity.country.translations,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(
          translations:
              value
                  as List<
                    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                  >,
        ),
      ),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'defaultShippingAddress',
      (entity) => entity.defaultShippingAddress,
      (entity, value) =>
          entity.copyWith(defaultShippingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >(
      'defaultBillingAddress',
      (entity) => entity.defaultBillingAddress,
      (entity, value) => entity.copyWith(defaultBillingAddress: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CreateCustomerAddressDataCreateCustomerAddress.idPointer,
    CreateCustomerAddressDataCreateCustomerAddress.createdAtPointer,
    CreateCustomerAddressDataCreateCustomerAddress.updatedAtPointer,
    CreateCustomerAddressDataCreateCustomerAddress.fullNamePointer,
    CreateCustomerAddressDataCreateCustomerAddress.companyPointer,
    CreateCustomerAddressDataCreateCustomerAddress.streetLine1Pointer,
    CreateCustomerAddressDataCreateCustomerAddress.streetLine2Pointer,
    CreateCustomerAddressDataCreateCustomerAddress.cityPointer,
    CreateCustomerAddressDataCreateCustomerAddress.provincePointer,
    CreateCustomerAddressDataCreateCustomerAddress.postalCodePointer,
    '/country/id',
    '/country/createdAt',
    '/country/updatedAt',
    '/country/languageCode',
    '/country/code',
    '/country/type',
    '/country/name',
    '/country/enabled',
    '/country/parent/id',
    '/country/parent/code',
    '/country/parentId',
    '/country/translations',
    CreateCustomerAddressDataCreateCustomerAddress.phoneNumberPointer,
    CreateCustomerAddressDataCreateCustomerAddress
        .defaultShippingAddressPointer,
    CreateCustomerAddressDataCreateCustomerAddress.defaultBillingAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CreateCustomerAddressDataCreateCustomerAddress.idPointer,
    CreateCustomerAddressDataCreateCustomerAddress.createdAtPointer,
    CreateCustomerAddressDataCreateCustomerAddress.updatedAtPointer,
    CreateCustomerAddressDataCreateCustomerAddress.fullNamePointer,
    CreateCustomerAddressDataCreateCustomerAddress.companyPointer,
    CreateCustomerAddressDataCreateCustomerAddress.streetLine1Pointer,
    CreateCustomerAddressDataCreateCustomerAddress.streetLine2Pointer,
    CreateCustomerAddressDataCreateCustomerAddress.cityPointer,
    CreateCustomerAddressDataCreateCustomerAddress.provincePointer,
    CreateCustomerAddressDataCreateCustomerAddress.postalCodePointer,
    '/country/id',
    '/country/createdAt',
    '/country/updatedAt',
    '/country/languageCode',
    '/country/code',
    '/country/type',
    '/country/name',
    '/country/enabled',
    '/country/parent/id',
    '/country/parent/code',
    '/country/parentId',
    '/country/translations',
    CreateCustomerAddressDataCreateCustomerAddress.phoneNumberPointer,
    CreateCustomerAddressDataCreateCustomerAddress
        .defaultShippingAddressPointer,
    CreateCustomerAddressDataCreateCustomerAddress.defaultBillingAddressPointer,
  ];

  String get typeName {
    return 'CreateCustomerAddressDataCreateCustomerAddress';
  }

  List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddress,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'company',
        (entity) => entity.company,
        (entity, value) => entity.copyWith(company: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'streetLine1',
        (entity) => entity.streetLine1,
        (entity, value) => entity.copyWith(streetLine1: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'streetLine2',
        (entity) => entity.streetLine2,
        (entity, value) => entity.copyWith(streetLine2: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'province',
        (entity) => entity.province,
        (entity, value) => entity.copyWith(province: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'postalCode',
        (entity) => entity.postalCode,
        (entity, value) => entity.copyWith(postalCode: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'country',
        (entity) => entity.country,
        (entity, value) => entity.copyWith(
          country:
              value as CreateCustomerAddressDataCreateCustomerAddressCountry,
        ),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'defaultShippingAddress',
        (entity) => entity.defaultShippingAddress,
        (entity, value) =>
            entity.copyWith(defaultShippingAddress: value as bool?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddress,
        Object?
      >(
        'defaultBillingAddress',
        (entity) => entity.defaultBillingAddress,
        (entity, value) =>
            entity.copyWith(defaultBillingAddress: value as bool?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CreateCustomerAddressDataCreateCustomerAddress entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CreateCustomerAddressDataCreateCustomerAddress> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateCustomerAddressDataCreateCustomerAddress.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddress,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddress,
    Object?
  >?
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

/// The reflection-free value descriptor for [CreateCustomerAddressDataCreateCustomerAddressCountry] (arrrrny/zorphy#1167).
final class _CreateCustomerAddressDataCreateCustomerAddressCountryDescriptor
    implements
        ZorphyValueDescriptor<
          CreateCustomerAddressDataCreateCustomerAddressCountry
        > {
  const _CreateCustomerAddressDataCreateCustomerAddressCountryDescriptor._();

  static final List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'id',
      (entity) => entity.parent != null ? entity.parent!.id : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'code',
      (entity) => entity.parent != null ? entity.parent!.code : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(code: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String?),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value
                as List<
                  CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CreateCustomerAddressDataCreateCustomerAddressCountry.idPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.createdAtPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.updatedAtPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.languageCodePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.codePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.typePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.namePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.enabledPointer,
    '/parent/id',
    '/parent/code',
    CreateCustomerAddressDataCreateCustomerAddressCountry.parentIdPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CreateCustomerAddressDataCreateCustomerAddressCountry.idPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.createdAtPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.updatedAtPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.languageCodePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.codePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.typePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.namePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.enabledPointer,
    '/parent/id',
    '/parent/code',
    CreateCustomerAddressDataCreateCustomerAddressCountry.parentIdPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountry.translationsPointer,
  ];

  String get typeName {
    return 'CreateCustomerAddressDataCreateCustomerAddressCountry';
  }

  List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountry,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'parent',
        (entity) => entity.parent,
        (entity, value) => entity.copyWith(
          parent:
              value
                  as CreateCustomerAddressDataCreateCustomerAddressCountryParent?,
        ),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String?),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountry,
        Object?
      >(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value
                  as List<
                    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CreateCustomerAddressDataCreateCustomerAddressCountry entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CreateCustomerAddressDataCreateCustomerAddressCountry>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateCustomerAddressDataCreateCustomerAddressCountry.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddressCountry,
    Object?
  >?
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

/// The reflection-free value descriptor for [CreateCustomerAddressDataCreateCustomerAddressCountryParent] (arrrrny/zorphy#1167).
final class _CreateCustomerAddressDataCreateCustomerAddressCountryParentDescriptor
    implements
        ZorphyValueDescriptor<
          CreateCustomerAddressDataCreateCustomerAddressCountryParent
        > {
  const _CreateCustomerAddressDataCreateCustomerAddressCountryParentDescriptor._();

  static final List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryParent,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryParent,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryParent,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CreateCustomerAddressDataCreateCustomerAddressCountryParent.idPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryParent.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CreateCustomerAddressDataCreateCustomerAddressCountryParent.idPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryParent.codePointer,
  ];

  String get typeName {
    return 'CreateCustomerAddressDataCreateCustomerAddressCountryParent';
  }

  List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryParent,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountryParent,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CreateCustomerAddressDataCreateCustomerAddressCountryParent entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryParent.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddressCountryParent,
    Object?
  >?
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

/// The reflection-free value descriptor for [CreateCustomerAddressDataCreateCustomerAddressCountryTranslations] (arrrrny/zorphy#1167).
final class _CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        > {
  const _CreateCustomerAddressDataCreateCustomerAddressCountryTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.idPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .languageCodePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .namePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .createdAtPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.idPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .languageCodePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .namePointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .createdAtPointer,
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
        .updatedAtPointer,
  ];

  String get typeName {
    return 'CreateCustomerAddressDataCreateCustomerAddressCountryTranslations';
  }

  List<
    ZorphyDescriptorField<
      CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateCustomerAddressDataCreateCustomerAddressCountryTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CreateCustomerAddressDataCreateCustomerAddressCountryTranslations,
    Object?
  >?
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
