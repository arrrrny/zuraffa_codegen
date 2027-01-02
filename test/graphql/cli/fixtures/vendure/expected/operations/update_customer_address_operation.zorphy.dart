// dart format width=80
part of 'update_customer_address_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateCustomerAddressVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerAddressVariables.fromTrusted({required this.input});

  final UpdateAddressInput input;

  static const UpdateCustomerAddressVariablesLenses lenses =
      UpdateCustomerAddressVariablesLenses();

  static const ZorphyValueDescriptor<UpdateCustomerAddressVariables>
  descriptor = _UpdateCustomerAddressVariablesDescriptor._();

  static const String inputPointer = '/input';

  UpdateCustomerAddressVariablesCopyWith get copyWith =>
      _UpdateCustomerAddressVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerAddressVariables && this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'UpdateCustomerAddressVariables(input: ${input})';

  static ZorphyBoundaryResult<UpdateCustomerAddressVariables> fromWire(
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
      return BoundaryErr<UpdateCustomerAddressVariables>(
        targetType: 'UpdateCustomerAddressVariables',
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
    UpdateAddressInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      UpdateAddressInput.fromWire(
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
      return BoundaryErr<UpdateCustomerAddressVariables>(
        targetType: 'UpdateCustomerAddressVariables',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerAddressVariables>(
      UpdateCustomerAddressVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerAddressVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerAddressVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerAddressVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerAddressVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerAddressVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<UpdateCustomerAddressVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) => root.copyWith(input: value as UpdateAddressInput),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerAddressVariablesCopyWith {
  UpdateCustomerAddressVariables call({UpdateAddressInput? input});
}

final class _UpdateCustomerAddressVariablesCopyWith
    implements UpdateCustomerAddressVariablesCopyWith {
  const _UpdateCustomerAddressVariablesCopyWith(this._value);

  final UpdateCustomerAddressVariables _value;

  @override
  UpdateCustomerAddressVariables call({Object? input}) {
    _value;
    return UpdateCustomerAddressVariables.fromTrusted(
      input: input == null ? _value.input : input as UpdateAddressInput,
    );
  }
}

class UpdateCustomerAddressVariablesMockData {
  UpdateCustomerAddressVariablesMockData._();

  static UpdateCustomerAddressVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerAddressVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerAddressVariables.fromTrusted(
      input: UpdateAddressInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static UpdateCustomerAddressVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerAddressVariables> list({int count = 10}) {
    return List<UpdateCustomerAddressVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerAddressVariablesWireFixtures {
  UpdateCustomerAddressVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerAddressVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class UpdateCustomerAddressData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerAddressData.fromTrusted({
    required this.updateCustomerAddress,
  });

  final UpdateCustomerAddressDataUpdateCustomerAddress updateCustomerAddress;

  static const UpdateCustomerAddressDataLenses lenses =
      UpdateCustomerAddressDataLenses();

  static const ZorphyValueDescriptor<UpdateCustomerAddressData> descriptor =
      _UpdateCustomerAddressDataDescriptor._();

  static const String updateCustomerAddressPointer = '/updateCustomerAddress';

  UpdateCustomerAddressDataCopyWith get copyWith =>
      _UpdateCustomerAddressDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerAddressData &&
        this.updateCustomerAddress == other.updateCustomerAddress;
  }

  @override
  int get hashCode => Object.hashAll([updateCustomerAddress]);

  @override
  String toString() =>
      'UpdateCustomerAddressData(updateCustomerAddress: ${updateCustomerAddress})';

  static ZorphyBoundaryResult<UpdateCustomerAddressData> fromWire(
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
      return BoundaryErr<UpdateCustomerAddressData>(
        targetType: 'UpdateCustomerAddressData',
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
        if (!<String>{'updateCustomerAddress'}.contains(key)) {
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
    final Object? raw_updateCustomerAddress = rawMap['updateCustomerAddress'];
    UpdateCustomerAddressDataUpdateCustomerAddress? _updateCustomerAddress;
    final map_updateCustomerAddress = _boundaryObject(
      raw_updateCustomerAddress,
      updateCustomerAddressPointer,
      violations,
    );
    if (map_updateCustomerAddress != null) {
      UpdateCustomerAddressDataUpdateCustomerAddress.fromWire(
        map_updateCustomerAddress,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _updateCustomerAddress = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, updateCustomerAddressPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerAddressData>(
        targetType: 'UpdateCustomerAddressData',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerAddressData>(
      UpdateCustomerAddressData.fromTrusted(
        updateCustomerAddress: _updateCustomerAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerAddressData',
      );
    }
    final map = <String, Object?>{};
    map['updateCustomerAddress'] = this.updateCustomerAddress.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerAddressData> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerAddressData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerAddressData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerAddressData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/updateCustomerAddress/')) {
        final nested =
            UpdateCustomerAddressDataUpdateCustomerAddress.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
              UpdateCustomerAddressData,
              UpdateCustomerAddressDataUpdateCustomerAddress
            >(
              path: updateCustomerAddressPointer,
              get: (root) => root.updateCustomerAddress,
              set: (root, value) => root.copyWith(updateCustomerAddress: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      updateCustomerAddressPointer =>
        ZorphyLens<UpdateCustomerAddressData, Object?>(
          path: updateCustomerAddressPointer,
          get: (root) => root.updateCustomerAddress,
          set: (root, value) => root.copyWith(
            updateCustomerAddress:
                value as UpdateCustomerAddressDataUpdateCustomerAddress,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerAddressDataCopyWith {
  UpdateCustomerAddressData call({
    UpdateCustomerAddressDataUpdateCustomerAddress? updateCustomerAddress,
  });
}

final class _UpdateCustomerAddressDataCopyWith
    implements UpdateCustomerAddressDataCopyWith {
  const _UpdateCustomerAddressDataCopyWith(this._value);

  final UpdateCustomerAddressData _value;

  @override
  UpdateCustomerAddressData call({Object? updateCustomerAddress}) {
    _value;
    return UpdateCustomerAddressData.fromTrusted(
      updateCustomerAddress: updateCustomerAddress == null
          ? _value.updateCustomerAddress
          : updateCustomerAddress
                as UpdateCustomerAddressDataUpdateCustomerAddress,
    );
  }
}

class UpdateCustomerAddressDataMockData {
  UpdateCustomerAddressDataMockData._();

  static UpdateCustomerAddressData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerAddressDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerAddressData.fromTrusted(
      updateCustomerAddress:
          UpdateCustomerAddressDataUpdateCustomerAddressMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static UpdateCustomerAddressData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerAddressData> list({int count = 10}) {
    return List<UpdateCustomerAddressData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerAddressDataWireFixtures {
  UpdateCustomerAddressDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerAddressDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('updateCustomerAddress'));
    return maps;
  }
}

final class UpdateCustomerAddressDataUpdateCustomerAddress
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerAddressDataUpdateCustomerAddress.fromTrusted({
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

  final UpdateCustomerAddressDataUpdateCustomerAddressCountry country;

  final String? phoneNumber;

  final bool? defaultShippingAddress;

  final bool? defaultBillingAddress;

  static const UpdateCustomerAddressDataUpdateCustomerAddressLenses lenses =
      UpdateCustomerAddressDataUpdateCustomerAddressLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerAddressDataUpdateCustomerAddress
  >
  descriptor = _UpdateCustomerAddressDataUpdateCustomerAddressDescriptor._();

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

  UpdateCustomerAddressDataUpdateCustomerAddressCopyWith get copyWith =>
      _UpdateCustomerAddressDataUpdateCustomerAddressCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerAddressDataUpdateCustomerAddress &&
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
      'UpdateCustomerAddressDataUpdateCustomerAddress(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, fullName: ${fullName}, company: ${company}, streetLine1: ${streetLine1}, streetLine2: ${streetLine2}, city: ${city}, province: ${province}, postalCode: ${postalCode}, country: ${country}, phoneNumber: ${phoneNumber}, defaultShippingAddress: ${defaultShippingAddress}, defaultBillingAddress: ${defaultBillingAddress})';

  static ZorphyBoundaryResult<UpdateCustomerAddressDataUpdateCustomerAddress>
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
      return BoundaryErr<UpdateCustomerAddressDataUpdateCustomerAddress>(
        targetType: 'UpdateCustomerAddressDataUpdateCustomerAddress',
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
    UpdateCustomerAddressDataUpdateCustomerAddressCountry? _country;
    final map_country = _boundaryObject(
      raw_country,
      countryPointer,
      violations,
    );
    if (map_country != null) {
      UpdateCustomerAddressDataUpdateCustomerAddressCountry.fromWire(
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
      return BoundaryErr<UpdateCustomerAddressDataUpdateCustomerAddress>(
        targetType: 'UpdateCustomerAddressDataUpdateCustomerAddress',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerAddressDataUpdateCustomerAddress>(
      UpdateCustomerAddressDataUpdateCustomerAddress.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerAddressDataUpdateCustomerAddress',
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

  static ZorphyBoundaryResult<UpdateCustomerAddressDataUpdateCustomerAddress>
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerAddressDataUpdateCustomerAddress.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerAddressDataUpdateCustomerAddress].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/country/')) {
        final nested =
            UpdateCustomerAddressDataUpdateCustomerAddressCountry.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
              UpdateCustomerAddressDataUpdateCustomerAddress,
              UpdateCustomerAddressDataUpdateCustomerAddressCountry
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
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      fullNamePointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: fullNamePointer,
          get: (root) => root.fullName,
          set: (root, value) => root.copyWith(fullName: value as String?),
        ),
      companyPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: companyPointer,
          get: (root) => root.company,
          set: (root, value) => root.copyWith(company: value as String?),
        ),
      streetLine1Pointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: streetLine1Pointer,
          get: (root) => root.streetLine1,
          set: (root, value) => root.copyWith(streetLine1: value as String),
        ),
      streetLine2Pointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: streetLine2Pointer,
          get: (root) => root.streetLine2,
          set: (root, value) => root.copyWith(streetLine2: value as String?),
        ),
      cityPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: cityPointer,
          get: (root) => root.city,
          set: (root, value) => root.copyWith(city: value as String?),
        ),
      provincePointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: provincePointer,
          get: (root) => root.province,
          set: (root, value) => root.copyWith(province: value as String?),
        ),
      postalCodePointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: postalCodePointer,
          get: (root) => root.postalCode,
          set: (root, value) => root.copyWith(postalCode: value as String?),
        ),
      countryPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: countryPointer,
          get: (root) => root.country,
          set: (root, value) => root.copyWith(
            country:
                value as UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          ),
        ),
      phoneNumberPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: phoneNumberPointer,
          get: (root) => root.phoneNumber,
          set: (root, value) => root.copyWith(phoneNumber: value as String?),
        ),
      defaultShippingAddressPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: defaultShippingAddressPointer,
          get: (root) => root.defaultShippingAddress,
          set: (root, value) =>
              root.copyWith(defaultShippingAddress: value as bool?),
        ),
      defaultBillingAddressPointer =>
        ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>(
          path: defaultBillingAddressPointer,
          get: (root) => root.defaultBillingAddress,
          set: (root, value) =>
              root.copyWith(defaultBillingAddress: value as bool?),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerAddressDataUpdateCustomerAddressCopyWith {
  UpdateCustomerAddressDataUpdateCustomerAddress call({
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
    UpdateCustomerAddressDataUpdateCustomerAddressCountry? country,
    Object? phoneNumber = _sentinel,
    Object? defaultShippingAddress = _sentinel,
    Object? defaultBillingAddress = _sentinel,
  });
}

final class _UpdateCustomerAddressDataUpdateCustomerAddressCopyWith
    implements UpdateCustomerAddressDataUpdateCustomerAddressCopyWith {
  const _UpdateCustomerAddressDataUpdateCustomerAddressCopyWith(this._value);

  final UpdateCustomerAddressDataUpdateCustomerAddress _value;

  @override
  UpdateCustomerAddressDataUpdateCustomerAddress call({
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
    return UpdateCustomerAddressDataUpdateCustomerAddress.fromTrusted(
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
          : country as UpdateCustomerAddressDataUpdateCustomerAddressCountry,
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

class UpdateCustomerAddressDataUpdateCustomerAddressMockData {
  UpdateCustomerAddressDataUpdateCustomerAddressMockData._();

  static UpdateCustomerAddressDataUpdateCustomerAddress single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerAddressDataUpdateCustomerAddressMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerAddressDataUpdateCustomerAddress.fromTrusted(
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
          UpdateCustomerAddressDataUpdateCustomerAddressCountryMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
      phoneNumber: 'phonenumber-${seed}',
      defaultShippingAddress: (seed + 645) % 2 == 0,
      defaultBillingAddress: seed.isEven,
    );
  }

  static UpdateCustomerAddressDataUpdateCustomerAddress? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerAddressDataUpdateCustomerAddress> list({
    int count = 10,
  }) {
    return List<UpdateCustomerAddressDataUpdateCustomerAddress>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerAddressDataUpdateCustomerAddressWireFixtures {
  UpdateCustomerAddressDataUpdateCustomerAddressWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerAddressDataUpdateCustomerAddressMockData.single(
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

final class UpdateCustomerAddressDataUpdateCustomerAddressCountry
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UpdateCustomerAddressDataUpdateCustomerAddressCountry.fromTrusted({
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
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
    >
    translations,
  }) : translations =
           List<
             UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
           >.unmodifiable(translations);

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String type;

  final String name;

  final bool enabled;

  final UpdateCustomerAddressDataUpdateCustomerAddressCountryParent? parent;

  final String? parentId;

  final List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
  translations;

  static const UpdateCustomerAddressDataUpdateCustomerAddressCountryLenses
  lenses = UpdateCustomerAddressDataUpdateCustomerAddressCountryLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry
  >
  descriptor =
      _UpdateCustomerAddressDataUpdateCustomerAddressCountryDescriptor._();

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

  UpdateCustomerAddressDataUpdateCustomerAddressCountryCopyWith get copyWith =>
      _UpdateCustomerAddressDataUpdateCustomerAddressCountryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerAddressDataUpdateCustomerAddressCountry &&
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
      'UpdateCustomerAddressDataUpdateCustomerAddressCountry(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, type: ${type}, name: ${name}, enabled: ${enabled}, parent: ${parent}, parentId: ${parentId}, translations: ${translations})';

  static ZorphyBoundaryResult<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry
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
      return BoundaryErr<UpdateCustomerAddressDataUpdateCustomerAddressCountry>(
        targetType: 'UpdateCustomerAddressDataUpdateCustomerAddressCountry',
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
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent? _parent;
    if (raw_parent != null) {
      final map_parent = _boundaryObject(raw_parent, parentPointer, violations);
      if (map_parent != null) {
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.fromWire(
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
    List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>?
    _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.fromWire(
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
      return BoundaryErr<UpdateCustomerAddressDataUpdateCustomerAddressCountry>(
        targetType: 'UpdateCustomerAddressDataUpdateCustomerAddressCountry',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerAddressDataUpdateCustomerAddressCountry>(
      UpdateCustomerAddressDataUpdateCustomerAddressCountry.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerAddressDataUpdateCustomerAddressCountry',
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
    UpdateCustomerAddressDataUpdateCustomerAddressCountry
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountry.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerAddressDataUpdateCustomerAddressCountry].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    Object?
  >?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/parent/')) {
        final nested =
            UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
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
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      codePointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      typePointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      namePointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      enabledPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: enabledPointer,
          get: (root) => root.enabled,
          set: (root, value) => root.copyWith(enabled: value as bool),
        ),
      parentPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: parentPointer,
          get: (root) => root.parent,
          set: (root, value) => root.copyWith(
            parent:
                value
                    as UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?,
          ),
        ),
      parentIdPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: parentIdPointer,
          get: (root) => root.parentId,
          set: (root, value) => root.copyWith(parentId: value as String?),
        ),
      translationsPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry,
          Object?
        >(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<
                      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerAddressDataUpdateCustomerAddressCountryCopyWith {
  UpdateCustomerAddressDataUpdateCustomerAddressCountry call({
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
    List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>?
    translations,
  });
}

final class _UpdateCustomerAddressDataUpdateCustomerAddressCountryCopyWith
    implements UpdateCustomerAddressDataUpdateCustomerAddressCountryCopyWith {
  const _UpdateCustomerAddressDataUpdateCustomerAddressCountryCopyWith(
    this._value,
  );

  final UpdateCustomerAddressDataUpdateCustomerAddressCountry _value;

  @override
  UpdateCustomerAddressDataUpdateCustomerAddressCountry call({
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
    return UpdateCustomerAddressDataUpdateCustomerAddressCountry.fromTrusted(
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
                as UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?,
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as String?,
      translations: translations == null
          ? _value.translations
          : translations
                as List<
                  UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                >,
    );
  }
}

class UpdateCustomerAddressDataUpdateCustomerAddressCountryMockData {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryMockData._();

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerAddressDataUpdateCustomerAddressCountryMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerAddressDataUpdateCustomerAddressCountry.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      type: 'type-${seed}',
      name: 'name-${seed}',
      enabled: (seed + 465) % 2 == 0,
      parent:
          UpdateCustomerAddressDataUpdateCustomerAddressCountryParentMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      parentId: 'parentid-${seed}',
      translations: [
        ?UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerAddressDataUpdateCustomerAddressCountry> list({
    int count = 10,
  }) {
    return List<UpdateCustomerAddressDataUpdateCustomerAddressCountry>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerAddressDataUpdateCustomerAddressCountryWireFixtures {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryMockData.single(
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

final class UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.fromTrusted({
    required this.id,
    required this.code,
  });

  final String id;

  final String code;

  static const UpdateCustomerAddressDataUpdateCustomerAddressCountryParentLenses
  lenses = UpdateCustomerAddressDataUpdateCustomerAddressCountryParentLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
  >
  descriptor =
      _UpdateCustomerAddressDataUpdateCustomerAddressCountryParentDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  UpdateCustomerAddressDataUpdateCustomerAddressCountryParentCopyWith
  get copyWith =>
      _UpdateCustomerAddressDataUpdateCustomerAddressCountryParentCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is UpdateCustomerAddressDataUpdateCustomerAddressCountryParent &&
        this.id == other.id &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([id, code]);

  @override
  String toString() =>
      'UpdateCustomerAddressDataUpdateCustomerAddressCountryParent(id: ${id}, code: ${code})';

  static ZorphyBoundaryResult<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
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
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
      >(
        targetType:
            'UpdateCustomerAddressDataUpdateCustomerAddressCountryParent',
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
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
      >(
        targetType:
            'UpdateCustomerAddressDataUpdateCustomerAddressCountryParent',
        violations: violations,
      );
    }
    return BoundaryOk<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
    >(
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.fromTrusted(
        id: _id!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerAddressDataUpdateCustomerAddressCountryParent',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerAddressDataUpdateCustomerAddressCountryParent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      codePointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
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

abstract interface class UpdateCustomerAddressDataUpdateCustomerAddressCountryParentCopyWith {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryParent call({
    String? id,
    String? code,
  });
}

final class _UpdateCustomerAddressDataUpdateCustomerAddressCountryParentCopyWith
    implements
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParentCopyWith {
  const _UpdateCustomerAddressDataUpdateCustomerAddressCountryParentCopyWith(
    this._value,
  );

  final UpdateCustomerAddressDataUpdateCustomerAddressCountryParent _value;

  @override
  UpdateCustomerAddressDataUpdateCustomerAddressCountryParent call({
    Object? id,
    Object? code,
  }) {
    _value;
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
    );
  }
}

class UpdateCustomerAddressDataUpdateCustomerAddressCountryParentMockData {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryParentMockData._();

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
    );
  }

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerAddressDataUpdateCustomerAddressCountryParent>
  list({int count = 10}) {
    return List<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
    >.generate(count, (index) => single(seed: index));
  }
}

class UpdateCustomerAddressDataUpdateCustomerAddressCountryParentWireFixtures {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryParentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryParentMockData.single(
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

final class UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.fromTrusted({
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

  static const UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsLenses
  lenses =
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  >
  descriptor =
      _UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsCopyWith
  get copyWith =>
      _UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations &&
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
      'UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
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
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
      >(
        targetType:
            'UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations',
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
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
      >(
        targetType:
            'UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
    >(
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations',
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
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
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

abstract interface class UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsCopyWith {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsCopyWith
    implements
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsCopyWith {
  const _UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsCopyWith(
    this._value,
  );

  final UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _value;

  @override
  UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.fromTrusted(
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

class UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsMockData {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsMockData._();

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  single({int seed = 0, int depth = 0}) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
  list({int count = 10}) {
    return List<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
    >.generate(count, (index) => single(seed: index));
  }
}

class UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsWireFixtures {
  UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsMockData.single(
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

/// Typed lenses over [UpdateCustomerAddressVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerAddressVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerAddressVariablesLenses {
  const UpdateCustomerAddressVariablesLenses();

  ZorphyLens<UpdateCustomerAddressVariables, UpdateAddressInput> get input =>
      const ZorphyLens<UpdateCustomerAddressVariables, UpdateAddressInput>(
        path: UpdateCustomerAddressVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static UpdateAddressInput _getInput(UpdateCustomerAddressVariables root) =>
      root.input;

  static UpdateCustomerAddressVariables _setInput(
    UpdateCustomerAddressVariables root,
    UpdateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [UpdateCustomerAddressData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerAddressData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerAddressDataLenses {
  const UpdateCustomerAddressDataLenses();

  ZorphyLens<
    UpdateCustomerAddressData,
    UpdateCustomerAddressDataUpdateCustomerAddress
  >
  get updateCustomerAddress =>
      const ZorphyLens<
        UpdateCustomerAddressData,
        UpdateCustomerAddressDataUpdateCustomerAddress
      >(
        path: UpdateCustomerAddressData.updateCustomerAddressPointer,
        get: _getUpdateCustomerAddress,
        set: _setUpdateCustomerAddress,
      );

  static UpdateCustomerAddressDataUpdateCustomerAddress
  _getUpdateCustomerAddress(UpdateCustomerAddressData root) =>
      root.updateCustomerAddress;

  static UpdateCustomerAddressData _setUpdateCustomerAddress(
    UpdateCustomerAddressData root,
    UpdateCustomerAddressDataUpdateCustomerAddress value,
  ) => root.copyWith(updateCustomerAddress: value);
}

/// Typed lenses over [UpdateCustomerAddressDataUpdateCustomerAddress] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerAddressDataUpdateCustomerAddress.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerAddressDataUpdateCustomerAddressLenses {
  const UpdateCustomerAddressDataUpdateCustomerAddressLenses();

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String> get id =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateCustomerAddressDataUpdateCustomerAddress root) =>
      root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setId(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, DateTime>
  get createdAt =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        DateTime
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.createdAt;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, DateTime>
  get updatedAt =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        DateTime
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.updatedAt;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>
  get fullName =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static String? _getFullName(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.fullName;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setFullName(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(fullName: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>
  get company =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static String? _getCompany(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.company;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCompany(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(company: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String>
  get streetLine1 =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static String _getStreetLine1(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.streetLine1;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setStreetLine1(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String value,
  ) => root.copyWith(streetLine1: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>
  get streetLine2 =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static String? _getStreetLine2(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.streetLine2;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setStreetLine2(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(streetLine2: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>
  get city =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.cityPointer,
        get: _getCity,
        set: _setCity,
      );

  static String? _getCity(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.city;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCity(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(city: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>
  get province =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static String? _getProvince(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.province;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setProvince(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(province: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>
  get postalCode =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static String? _getPostalCode(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.postalCode;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setPostalCode(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(postalCode: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry
  >
  get country =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        UpdateCustomerAddressDataUpdateCustomerAddressCountry
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _getCountry(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.country;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCountry(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry value,
  ) => root.copyWith(country: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>
  get phoneNumber =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.phoneNumber;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setPhoneNumber(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, bool?>
  get defaultShippingAddress =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, bool?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress
            .defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static bool? _getDefaultShippingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.defaultShippingAddress;

  static UpdateCustomerAddressDataUpdateCustomerAddress
  _setDefaultShippingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, bool?>
  get defaultBillingAddress =>
      const ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddress, bool?>(
        path: UpdateCustomerAddressDataUpdateCustomerAddress
            .defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static bool? _getDefaultBillingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.defaultBillingAddress;

  static UpdateCustomerAddressDataUpdateCustomerAddress
  _setDefaultBillingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);
}

/// Typed lenses over [UpdateCustomerAddressDataUpdateCustomerAddressCountry] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerAddressDataUpdateCustomerAddressCountry.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerAddressDataUpdateCustomerAddressCountryLenses {
  const UpdateCustomerAddressDataUpdateCustomerAddressCountryLenses();

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, String>
  get id =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, DateTime>
  get createdAt =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        DateTime
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.createdAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, DateTime>
  get updatedAt =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        DateTime
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.updatedAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        LanguageCode
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.languageCode;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, String>
  get code =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.code;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, String>
  get type =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.type;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setType(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, String>
  get name =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.name;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, bool>
  get enabled =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        bool
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.enabled;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setEnabled(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    bool value,
  ) => root.copyWith(enabled: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?
  >
  get parent =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?
      >(
        path:
            UpdateCustomerAddressDataUpdateCustomerAddressCountry.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?
  _getParent(UpdateCustomerAddressDataUpdateCustomerAddressCountry root) =>
      root.parent;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setParent(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent? value,
  ) => root.copyWith(parent: value);

  ZorphyLens<UpdateCustomerAddressDataUpdateCustomerAddressCountry, String?>
  get parentId =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String?
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String? _getParentId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.parentId;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setParentId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String? value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
  >
  get translations =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
  _getTranslations(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.translations;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setTranslations(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
    value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [UpdateCustomerAddressDataUpdateCustomerAddressCountryParent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerAddressDataUpdateCustomerAddressCountryParentLenses {
  const UpdateCustomerAddressDataUpdateCustomerAddressCountryParentLenses();

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
    String
  >
  get id =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
  ) => root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent _setId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
    String
  >
  get code =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
            .codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
  ) => root.code;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent _setCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed lenses over [UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsLenses {
  const UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsLenses();

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    String
  >
  get id =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        LanguageCode
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.languageCode;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    String
  >
  get name =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        String
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.name;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    DateTime
  >
  get createdAt =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        DateTime
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.createdAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    DateTime
  >
  get updatedAt =>
      const ZorphyLens<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        DateTime
      >(
        path: UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.updatedAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [UpdateCustomerAddressVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerAddressVariablesFields.all`.
abstract final class UpdateCustomerAddressVariablesFields {
  static const ZorphyField<UpdateCustomerAddressVariables, UpdateAddressInput>
  input = ZorphyField<UpdateCustomerAddressVariables, UpdateAddressInput>(
    name: 'input',
    jsonKey: 'input',
    pointer: UpdateCustomerAddressVariables.inputPointer,
    get: _getInput,
    set: _setInput,
  );

  static final List<ZorphyField<UpdateCustomerAddressVariables, Object?>> all =
      List.unmodifiable([input.asObject]);

  static UpdateAddressInput _getInput(UpdateCustomerAddressVariables root) =>
      root.input;

  static UpdateCustomerAddressVariables _setInput(
    UpdateCustomerAddressVariables root,
    UpdateAddressInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [UpdateCustomerAddressData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerAddressDataFields.all`.
abstract final class UpdateCustomerAddressDataFields {
  static const ZorphyField<
    UpdateCustomerAddressData,
    UpdateCustomerAddressDataUpdateCustomerAddress
  >
  updateCustomerAddress =
      ZorphyField<
        UpdateCustomerAddressData,
        UpdateCustomerAddressDataUpdateCustomerAddress
      >(
        name: 'updateCustomerAddress',
        jsonKey: 'updateCustomerAddress',
        pointer: UpdateCustomerAddressData.updateCustomerAddressPointer,
        get: _getUpdateCustomerAddress,
        set: _setUpdateCustomerAddress,
      );

  static final List<ZorphyField<UpdateCustomerAddressData, Object?>> all =
      List.unmodifiable([updateCustomerAddress.asObject]);

  static UpdateCustomerAddressDataUpdateCustomerAddress
  _getUpdateCustomerAddress(UpdateCustomerAddressData root) =>
      root.updateCustomerAddress;

  static UpdateCustomerAddressData _setUpdateCustomerAddress(
    UpdateCustomerAddressData root,
    UpdateCustomerAddressDataUpdateCustomerAddress value,
  ) => root.copyWith(updateCustomerAddress: value);
}

/// Typed field descriptors over [UpdateCustomerAddressDataUpdateCustomerAddress] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerAddressDataUpdateCustomerAddressFields.all`.
abstract final class UpdateCustomerAddressDataUpdateCustomerAddressFields {
  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String
  >
  id = ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: UpdateCustomerAddressDataUpdateCustomerAddress.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    DateTime
  >
  createdAt =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddress.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    DateTime
  >
  updatedAt =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddress.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String?
  >
  fullName =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        name: 'fullName',
        jsonKey: 'fullName',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddress.fullNamePointer,
        get: _getFullName,
        set: _setFullName,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String?
  >
  company =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        name: 'company',
        jsonKey: 'company',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddress.companyPointer,
        get: _getCompany,
        set: _setCompany,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String
  >
  streetLine1 =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String>(
        name: 'streetLine1',
        jsonKey: 'streetLine1',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddress.streetLine1Pointer,
        get: _getStreetLine1,
        set: _setStreetLine1,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String?
  >
  streetLine2 =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        name: 'streetLine2',
        jsonKey: 'streetLine2',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddress.streetLine2Pointer,
        get: _getStreetLine2,
        set: _setStreetLine2,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String?
  >
  city = ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
    name: 'city',
    jsonKey: 'city',
    pointer: UpdateCustomerAddressDataUpdateCustomerAddress.cityPointer,
    get: _getCity,
    set: _setCity,
  );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String?
  >
  province =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        name: 'province',
        jsonKey: 'province',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddress.provincePointer,
        get: _getProvince,
        set: _setProvince,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String?
  >
  postalCode =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        name: 'postalCode',
        jsonKey: 'postalCode',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddress.postalCodePointer,
        get: _getPostalCode,
        set: _setPostalCode,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry
  >
  country =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        UpdateCustomerAddressDataUpdateCustomerAddressCountry
      >(
        name: 'country',
        jsonKey: 'country',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddress.countryPointer,
        get: _getCountry,
        set: _setCountry,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    String?
  >
  phoneNumber =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddress.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    bool?
  >
  defaultShippingAddress =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, bool?>(
        name: 'defaultShippingAddress',
        jsonKey: 'defaultShippingAddress',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddress
            .defaultShippingAddressPointer,
        get: _getDefaultShippingAddress,
        set: _setDefaultShippingAddress,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    bool?
  >
  defaultBillingAddress =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, bool?>(
        name: 'defaultBillingAddress',
        jsonKey: 'defaultBillingAddress',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddress
            .defaultBillingAddressPointer,
        get: _getDefaultBillingAddress,
        set: _setDefaultBillingAddress,
      );

  static final List<
    ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddress, Object?>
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

  static String _getId(UpdateCustomerAddressDataUpdateCustomerAddress root) =>
      root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setId(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.createdAt;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.updatedAt;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String? _getFullName(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.fullName;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setFullName(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(fullName: value);

  static String? _getCompany(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.company;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCompany(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(company: value);

  static String _getStreetLine1(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.streetLine1;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setStreetLine1(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String value,
  ) => root.copyWith(streetLine1: value);

  static String? _getStreetLine2(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.streetLine2;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setStreetLine2(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(streetLine2: value);

  static String? _getCity(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.city;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCity(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(city: value);

  static String? _getProvince(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.province;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setProvince(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(province: value);

  static String? _getPostalCode(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.postalCode;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setPostalCode(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(postalCode: value);

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _getCountry(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.country;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setCountry(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry value,
  ) => root.copyWith(country: value);

  static String? _getPhoneNumber(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.phoneNumber;

  static UpdateCustomerAddressDataUpdateCustomerAddress _setPhoneNumber(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static bool? _getDefaultShippingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.defaultShippingAddress;

  static UpdateCustomerAddressDataUpdateCustomerAddress
  _setDefaultShippingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultShippingAddress: value);

  static bool? _getDefaultBillingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
  ) => root.defaultBillingAddress;

  static UpdateCustomerAddressDataUpdateCustomerAddress
  _setDefaultBillingAddress(
    UpdateCustomerAddressDataUpdateCustomerAddress root,
    bool? value,
  ) => root.copyWith(defaultBillingAddress: value);
}

/// Typed field descriptors over [UpdateCustomerAddressDataUpdateCustomerAddressCountry] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerAddressDataUpdateCustomerAddressCountryFields.all`.
abstract final class UpdateCustomerAddressDataUpdateCustomerAddressCountryFields {
  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    String
  >
  id =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountry.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    DateTime
  >
  createdAt =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    DateTime
  >
  updatedAt =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    String
  >
  code =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        name: 'code',
        jsonKey: 'code',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountry.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    String
  >
  type =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        name: 'type',
        jsonKey: 'type',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountry.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    String
  >
  name =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountry.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    bool
  >
  enabled =
      ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddressCountry, bool>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?
  >
  parent =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?
      >(
        name: 'parent',
        jsonKey: 'parent',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountry.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    String?
  >
  parentId =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        String?
      >(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
  >
  translations =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountry
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<UpdateCustomerAddressDataUpdateCustomerAddressCountry, Object?>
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
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.createdAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.updatedAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.languageCode;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.code;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(code: value);

  static String _getType(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.type;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setType(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(type: value);

  static String _getName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.name;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String value,
  ) => root.copyWith(name: value);

  static bool _getEnabled(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.enabled;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setEnabled(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    bool value,
  ) => root.copyWith(enabled: value);

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?
  _getParent(UpdateCustomerAddressDataUpdateCustomerAddressCountry root) =>
      root.parent;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setParent(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent? value,
  ) => root.copyWith(parent: value);

  static String? _getParentId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.parentId;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setParentId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    String? value,
  ) => root.copyWith(parentId: value);

  static List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
  _getTranslations(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
  ) => root.translations;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountry _setTranslations(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry root,
    List<UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations>
    value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [UpdateCustomerAddressDataUpdateCustomerAddressCountryParent] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerAddressDataUpdateCustomerAddressCountryParentFields.all`.
abstract final class UpdateCustomerAddressDataUpdateCustomerAddressCountryParentFields {
  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
    String
  >
  id =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
    String
  >
  code =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
        String
      >(
        name: 'code',
        jsonKey: 'code',
        pointer: UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
            .codePointer,
        get: _getCode,
        set: _setCode,
      );

  static final List<
    ZorphyField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
      Object?
    >
  >
  all = List.unmodifiable([id.asObject, code.asObject]);

  static String _getId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
  ) => root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent _setId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
  ) => root.code;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryParent _setCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsFields.all`.
abstract final class UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsFields {
  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    String
  >
  id =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    String
  >
  name =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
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
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.id;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setId(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.languageCode;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setLanguageCode(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.name;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setName(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.createdAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setCreatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
  ) => root.updatedAt;

  static UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  _setUpdatedAt(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [UpdateCustomerAddressVariables] (arrrrny/zorphy#1167).
final class _UpdateCustomerAddressVariablesDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerAddressVariables> {
  const _UpdateCustomerAddressVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerAddressVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerAddressVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as UpdateAddressInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerAddressVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerAddressVariables.inputPointer,
  ];

  String get typeName {
    return 'UpdateCustomerAddressVariables';
  }

  List<ZorphyDescriptorField<UpdateCustomerAddressVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerAddressVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as UpdateAddressInput),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerAddressVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerAddressVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerAddressVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerAddressVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerAddressVariables, Object?>?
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

/// The reflection-free value descriptor for [UpdateCustomerAddressData] (arrrrny/zorphy#1167).
final class _UpdateCustomerAddressDataDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerAddressData> {
  const _UpdateCustomerAddressDataDescriptor._();

  static final List<ZorphyDescriptorField<UpdateCustomerAddressData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'id',
      (entity) => entity.updateCustomerAddress.id,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          id: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'createdAt',
      (entity) => entity.updateCustomerAddress.createdAt,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          createdAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'updatedAt',
      (entity) => entity.updateCustomerAddress.updatedAt,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          updatedAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'fullName',
      (entity) => entity.updateCustomerAddress.fullName,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          fullName: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'company',
      (entity) => entity.updateCustomerAddress.company,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          company: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'streetLine1',
      (entity) => entity.updateCustomerAddress.streetLine1,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          streetLine1: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'streetLine2',
      (entity) => entity.updateCustomerAddress.streetLine2,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          streetLine2: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'city',
      (entity) => entity.updateCustomerAddress.city,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          city: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'province',
      (entity) => entity.updateCustomerAddress.province,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          province: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'postalCode',
      (entity) => entity.updateCustomerAddress.postalCode,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          postalCode: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'id',
      (entity) => entity.updateCustomerAddress.country.id,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            id: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'createdAt',
      (entity) => entity.updateCustomerAddress.country.createdAt,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            createdAt: value as DateTime,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'updatedAt',
      (entity) => entity.updateCustomerAddress.country.updatedAt,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            updatedAt: value as DateTime,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'languageCode',
      (entity) => entity.updateCustomerAddress.country.languageCode,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            languageCode: value as LanguageCode,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'code',
      (entity) => entity.updateCustomerAddress.country.code,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            code: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'type',
      (entity) => entity.updateCustomerAddress.country.type,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            type: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'name',
      (entity) => entity.updateCustomerAddress.country.name,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            name: value as String,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'enabled',
      (entity) => entity.updateCustomerAddress.country.enabled,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            enabled: value as bool,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'id',
      (entity) => entity.updateCustomerAddress.country.parent != null
          ? entity.updateCustomerAddress.country.parent!.id
          : null,
      (entity, value) => entity.updateCustomerAddress.country.parent != null
          ? entity.copyWith(
              updateCustomerAddress: entity.updateCustomerAddress.copyWith(
                country: entity.updateCustomerAddress.country.copyWith(
                  parent: entity.updateCustomerAddress.country.parent!.copyWith(
                    id: value as String,
                  ),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'code',
      (entity) => entity.updateCustomerAddress.country.parent != null
          ? entity.updateCustomerAddress.country.parent!.code
          : null,
      (entity, value) => entity.updateCustomerAddress.country.parent != null
          ? entity.copyWith(
              updateCustomerAddress: entity.updateCustomerAddress.copyWith(
                country: entity.updateCustomerAddress.country.copyWith(
                  parent: entity.updateCustomerAddress.country.parent!.copyWith(
                    code: value as String,
                  ),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'parentId',
      (entity) => entity.updateCustomerAddress.country.parentId,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            parentId: value as String?,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'translations',
      (entity) => entity.updateCustomerAddress.country.translations,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          country: entity.updateCustomerAddress.country.copyWith(
            translations:
                value
                    as List<
                      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                    >,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'phoneNumber',
      (entity) => entity.updateCustomerAddress.phoneNumber,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          phoneNumber: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'defaultShippingAddress',
      (entity) => entity.updateCustomerAddress.defaultShippingAddress,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          defaultShippingAddress: value as bool?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
      'defaultBillingAddress',
      (entity) => entity.updateCustomerAddress.defaultBillingAddress,
      (entity, value) => entity.copyWith(
        updateCustomerAddress: entity.updateCustomerAddress.copyWith(
          defaultBillingAddress: value as bool?,
        ),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/updateCustomerAddress/id',
    '/updateCustomerAddress/createdAt',
    '/updateCustomerAddress/updatedAt',
    '/updateCustomerAddress/fullName',
    '/updateCustomerAddress/company',
    '/updateCustomerAddress/streetLine1',
    '/updateCustomerAddress/streetLine2',
    '/updateCustomerAddress/city',
    '/updateCustomerAddress/province',
    '/updateCustomerAddress/postalCode',
    '/updateCustomerAddress/country/id',
    '/updateCustomerAddress/country/createdAt',
    '/updateCustomerAddress/country/updatedAt',
    '/updateCustomerAddress/country/languageCode',
    '/updateCustomerAddress/country/code',
    '/updateCustomerAddress/country/type',
    '/updateCustomerAddress/country/name',
    '/updateCustomerAddress/country/enabled',
    '/updateCustomerAddress/country/parent/id',
    '/updateCustomerAddress/country/parent/code',
    '/updateCustomerAddress/country/parentId',
    '/updateCustomerAddress/country/translations',
    '/updateCustomerAddress/phoneNumber',
    '/updateCustomerAddress/defaultShippingAddress',
    '/updateCustomerAddress/defaultBillingAddress',
  ];

  static final List<String> _descriptorWirePointers = [
    '/updateCustomerAddress/id',
    '/updateCustomerAddress/createdAt',
    '/updateCustomerAddress/updatedAt',
    '/updateCustomerAddress/fullName',
    '/updateCustomerAddress/company',
    '/updateCustomerAddress/streetLine1',
    '/updateCustomerAddress/streetLine2',
    '/updateCustomerAddress/city',
    '/updateCustomerAddress/province',
    '/updateCustomerAddress/postalCode',
    '/updateCustomerAddress/country/id',
    '/updateCustomerAddress/country/createdAt',
    '/updateCustomerAddress/country/updatedAt',
    '/updateCustomerAddress/country/languageCode',
    '/updateCustomerAddress/country/code',
    '/updateCustomerAddress/country/type',
    '/updateCustomerAddress/country/name',
    '/updateCustomerAddress/country/enabled',
    '/updateCustomerAddress/country/parent/id',
    '/updateCustomerAddress/country/parent/code',
    '/updateCustomerAddress/country/parentId',
    '/updateCustomerAddress/country/translations',
    '/updateCustomerAddress/phoneNumber',
    '/updateCustomerAddress/defaultShippingAddress',
    '/updateCustomerAddress/defaultBillingAddress',
  ];

  String get typeName {
    return 'UpdateCustomerAddressData';
  }

  List<ZorphyDescriptorField<UpdateCustomerAddressData, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerAddressData, Object?>(
        'updateCustomerAddress',
        (entity) => entity.updateCustomerAddress,
        (entity, value) => entity.copyWith(
          updateCustomerAddress:
              value as UpdateCustomerAddressDataUpdateCustomerAddress,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerAddressData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerAddressData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerAddressData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerAddressData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerAddressData, Object?>?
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

/// The reflection-free value descriptor for [UpdateCustomerAddressDataUpdateCustomerAddress] (arrrrny/zorphy#1167).
final class _UpdateCustomerAddressDataUpdateCustomerAddressDescriptor
    implements
        ZorphyValueDescriptor<UpdateCustomerAddressDataUpdateCustomerAddress> {
  const _UpdateCustomerAddressDataUpdateCustomerAddressDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'fullName',
      (entity) => entity.fullName,
      (entity, value) => entity.copyWith(fullName: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'company',
      (entity) => entity.company,
      (entity, value) => entity.copyWith(company: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'streetLine1',
      (entity) => entity.streetLine1,
      (entity, value) => entity.copyWith(streetLine1: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'streetLine2',
      (entity) => entity.streetLine2,
      (entity, value) => entity.copyWith(streetLine2: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'city',
      (entity) => entity.city,
      (entity, value) => entity.copyWith(city: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'province',
      (entity) => entity.province,
      (entity, value) => entity.copyWith(province: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'postalCode',
      (entity) => entity.postalCode,
      (entity, value) => entity.copyWith(postalCode: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'id',
      (entity) => entity.country.id,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(id: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'createdAt',
      (entity) => entity.country.createdAt,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'updatedAt',
      (entity) => entity.country.updatedAt,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'languageCode',
      (entity) => entity.country.languageCode,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(languageCode: value as LanguageCode),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'code',
      (entity) => entity.country.code,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(code: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'type',
      (entity) => entity.country.type,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(type: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'name',
      (entity) => entity.country.name,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(name: value as String),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'enabled',
      (entity) => entity.country.enabled,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(enabled: value as bool),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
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
      UpdateCustomerAddressDataUpdateCustomerAddress,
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
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'parentId',
      (entity) => entity.country.parentId,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(parentId: value as String?),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'translations',
      (entity) => entity.country.translations,
      (entity, value) => entity.copyWith(
        country: entity.country.copyWith(
          translations:
              value
                  as List<
                    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                  >,
        ),
      ),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'defaultShippingAddress',
      (entity) => entity.defaultShippingAddress,
      (entity, value) =>
          entity.copyWith(defaultShippingAddress: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >(
      'defaultBillingAddress',
      (entity) => entity.defaultBillingAddress,
      (entity, value) => entity.copyWith(defaultBillingAddress: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerAddressDataUpdateCustomerAddress.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.createdAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.updatedAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.fullNamePointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.companyPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.streetLine1Pointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.streetLine2Pointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.cityPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.provincePointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.postalCodePointer,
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
    UpdateCustomerAddressDataUpdateCustomerAddress.phoneNumberPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress
        .defaultShippingAddressPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.defaultBillingAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerAddressDataUpdateCustomerAddress.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.createdAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.updatedAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.fullNamePointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.companyPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.streetLine1Pointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.streetLine2Pointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.cityPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.provincePointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.postalCodePointer,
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
    UpdateCustomerAddressDataUpdateCustomerAddress.phoneNumberPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress
        .defaultShippingAddressPointer,
    UpdateCustomerAddressDataUpdateCustomerAddress.defaultBillingAddressPointer,
  ];

  String get typeName {
    return 'UpdateCustomerAddressDataUpdateCustomerAddress';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddress,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'fullName',
        (entity) => entity.fullName,
        (entity, value) => entity.copyWith(fullName: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'company',
        (entity) => entity.company,
        (entity, value) => entity.copyWith(company: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'streetLine1',
        (entity) => entity.streetLine1,
        (entity, value) => entity.copyWith(streetLine1: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'streetLine2',
        (entity) => entity.streetLine2,
        (entity, value) => entity.copyWith(streetLine2: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'city',
        (entity) => entity.city,
        (entity, value) => entity.copyWith(city: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'province',
        (entity) => entity.province,
        (entity, value) => entity.copyWith(province: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'postalCode',
        (entity) => entity.postalCode,
        (entity, value) => entity.copyWith(postalCode: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'country',
        (entity) => entity.country,
        (entity, value) => entity.copyWith(
          country:
              value as UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        ),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
        Object?
      >(
        'defaultShippingAddress',
        (entity) => entity.defaultShippingAddress,
        (entity, value) =>
            entity.copyWith(defaultShippingAddress: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddress,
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
    UpdateCustomerAddressDataUpdateCustomerAddress entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerAddressDataUpdateCustomerAddress> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerAddressDataUpdateCustomerAddress.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddress,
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

/// The reflection-free value descriptor for [UpdateCustomerAddressDataUpdateCustomerAddressCountry] (arrrrny/zorphy#1167).
final class _UpdateCustomerAddressDataUpdateCustomerAddressCountryDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerAddressDataUpdateCustomerAddressCountry
        > {
  const _UpdateCustomerAddressDataUpdateCustomerAddressCountryDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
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
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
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
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value
                as List<
                  UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.createdAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.updatedAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.languageCodePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.codePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.typePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.namePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.enabledPointer,
    '/parent/id',
    '/parent/code',
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.parentIdPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.createdAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.updatedAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.languageCodePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.codePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.typePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.namePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.enabledPointer,
    '/parent/id',
    '/parent/code',
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.parentIdPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountry.translationsPointer,
  ];

  String get typeName {
    return 'UpdateCustomerAddressDataUpdateCustomerAddressCountry';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountry,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'parent',
        (entity) => entity.parent,
        (entity, value) => entity.copyWith(
          parent:
              value
                  as UpdateCustomerAddressDataUpdateCustomerAddressCountryParent?,
        ),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountry,
        Object?
      >(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value
                  as List<
                    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateCustomerAddressDataUpdateCustomerAddressCountry entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerAddressDataUpdateCustomerAddressCountry>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountry.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountry,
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

/// The reflection-free value descriptor for [UpdateCustomerAddressDataUpdateCustomerAddressCountryParent] (arrrrny/zorphy#1167).
final class _UpdateCustomerAddressDataUpdateCustomerAddressCountryParentDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
        > {
  const _UpdateCustomerAddressDataUpdateCustomerAddressCountryParentDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.codePointer,
  ];

  String get typeName {
    return 'UpdateCustomerAddressDataUpdateCustomerAddressCountryParent';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryParent.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryParent,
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

/// The reflection-free value descriptor for [UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations] (arrrrny/zorphy#1167).
final class _UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        > {
  const _UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .languageCodePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .namePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .createdAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.idPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .languageCodePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .namePointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .createdAtPointer,
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
        .updatedAtPointer,
  ];

  String get typeName {
    return 'UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerAddressDataUpdateCustomerAddressCountryTranslations,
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
