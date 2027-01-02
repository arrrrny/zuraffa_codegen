// dart format width=80
part of 'update_customer_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateCustomerVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerVariables.fromTrusted({required this.input});

  final UpdateCustomerInput input;

  static const UpdateCustomerVariablesLenses lenses =
      UpdateCustomerVariablesLenses();

  static const ZorphyValueDescriptor<UpdateCustomerVariables> descriptor =
      _UpdateCustomerVariablesDescriptor._();

  static const String inputPointer = '/input';

  UpdateCustomerVariablesCopyWith get copyWith =>
      _UpdateCustomerVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerVariables && this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'UpdateCustomerVariables(input: ${input})';

  static ZorphyBoundaryResult<UpdateCustomerVariables> fromWire(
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
      return BoundaryErr<UpdateCustomerVariables>(
        targetType: 'UpdateCustomerVariables',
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
    UpdateCustomerInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      UpdateCustomerInput.fromWire(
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
      return BoundaryErr<UpdateCustomerVariables>(
        targetType: 'UpdateCustomerVariables',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerVariables>(
      UpdateCustomerVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<UpdateCustomerVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) =>
            root.copyWith(input: value as UpdateCustomerInput),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerVariablesCopyWith {
  UpdateCustomerVariables call({UpdateCustomerInput? input});
}

final class _UpdateCustomerVariablesCopyWith
    implements UpdateCustomerVariablesCopyWith {
  const _UpdateCustomerVariablesCopyWith(this._value);

  final UpdateCustomerVariables _value;

  @override
  UpdateCustomerVariables call({Object? input}) {
    _value;
    return UpdateCustomerVariables.fromTrusted(
      input: input == null ? _value.input : input as UpdateCustomerInput,
    );
  }
}

class UpdateCustomerVariablesMockData {
  UpdateCustomerVariablesMockData._();

  static UpdateCustomerVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerVariables.fromTrusted(
      input: UpdateCustomerInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static UpdateCustomerVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerVariables> list({int count = 10}) {
    return List<UpdateCustomerVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerVariablesWireFixtures {
  UpdateCustomerVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class UpdateCustomerData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerData.fromTrusted({required this.updateCustomer});

  final UpdateCustomerDataUpdateCustomer updateCustomer;

  static const UpdateCustomerDataLenses lenses = UpdateCustomerDataLenses();

  static const ZorphyValueDescriptor<UpdateCustomerData> descriptor =
      _UpdateCustomerDataDescriptor._();

  static const String updateCustomerPointer = '/updateCustomer';

  UpdateCustomerDataCopyWith get copyWith => _UpdateCustomerDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerData &&
        this.updateCustomer == other.updateCustomer;
  }

  @override
  int get hashCode => Object.hashAll([updateCustomer]);

  @override
  String toString() => 'UpdateCustomerData(updateCustomer: ${updateCustomer})';

  static ZorphyBoundaryResult<UpdateCustomerData> fromWire(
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
      return BoundaryErr<UpdateCustomerData>(
        targetType: 'UpdateCustomerData',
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
        if (!<String>{'updateCustomer'}.contains(key)) {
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
    final Object? raw_updateCustomer = rawMap['updateCustomer'];
    UpdateCustomerDataUpdateCustomer? _updateCustomer;
    final map_updateCustomer = _boundaryObject(
      raw_updateCustomer,
      updateCustomerPointer,
      violations,
    );
    if (map_updateCustomer != null) {
      UpdateCustomerDataUpdateCustomer.fromWire(
        map_updateCustomer,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _updateCustomer = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, updateCustomerPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerData>(
        targetType: 'UpdateCustomerData',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerData>(
      UpdateCustomerData.fromTrusted(updateCustomer: _updateCustomer!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerData',
      );
    }
    final map = <String, Object?>{};
    map['updateCustomer'] = this.updateCustomer.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerData> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/updateCustomer/')) {
        final nested = UpdateCustomerDataUpdateCustomer.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<UpdateCustomerData, UpdateCustomerDataUpdateCustomer>(
          path: updateCustomerPointer,
          get: (root) => root.updateCustomer,
          set: (root, value) => root.copyWith(updateCustomer: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      updateCustomerPointer => ZorphyLens<UpdateCustomerData, Object?>(
        path: updateCustomerPointer,
        get: (root) => root.updateCustomer,
        set: (root, value) => root.copyWith(
          updateCustomer: value as UpdateCustomerDataUpdateCustomer,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerDataCopyWith {
  UpdateCustomerData call({UpdateCustomerDataUpdateCustomer? updateCustomer});
}

final class _UpdateCustomerDataCopyWith implements UpdateCustomerDataCopyWith {
  const _UpdateCustomerDataCopyWith(this._value);

  final UpdateCustomerData _value;

  @override
  UpdateCustomerData call({Object? updateCustomer}) {
    _value;
    return UpdateCustomerData.fromTrusted(
      updateCustomer: updateCustomer == null
          ? _value.updateCustomer
          : updateCustomer as UpdateCustomerDataUpdateCustomer,
    );
  }
}

class UpdateCustomerDataMockData {
  UpdateCustomerDataMockData._();

  static UpdateCustomerData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerData.fromTrusted(
      updateCustomer: UpdateCustomerDataUpdateCustomerMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateCustomerData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerData> list({int count = 10}) {
    return List<UpdateCustomerData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerDataWireFixtures {
  UpdateCustomerDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('updateCustomer'));
    return maps;
  }
}

final class UpdateCustomerDataUpdateCustomer
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerDataUpdateCustomer.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.title,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    required this.emailAddress,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String? title;

  final String firstName;

  final String lastName;

  final String? phoneNumber;

  final String emailAddress;

  static const UpdateCustomerDataUpdateCustomerLenses lenses =
      UpdateCustomerDataUpdateCustomerLenses();

  static const ZorphyValueDescriptor<UpdateCustomerDataUpdateCustomer>
  descriptor = _UpdateCustomerDataUpdateCustomerDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String titlePointer = '/title';

  static const String firstNamePointer = '/firstName';

  static const String lastNamePointer = '/lastName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String emailAddressPointer = '/emailAddress';

  UpdateCustomerDataUpdateCustomerCopyWith get copyWith =>
      _UpdateCustomerDataUpdateCustomerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerDataUpdateCustomer &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.title == other.title &&
        this.firstName == other.firstName &&
        this.lastName == other.lastName &&
        this.phoneNumber == other.phoneNumber &&
        this.emailAddress == other.emailAddress;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    title,
    firstName,
    lastName,
    phoneNumber,
    emailAddress,
  ]);

  @override
  String toString() =>
      'UpdateCustomerDataUpdateCustomer(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, title: ${title}, firstName: ${firstName}, lastName: ${lastName}, phoneNumber: ${phoneNumber}, emailAddress: ${emailAddress})';

  static ZorphyBoundaryResult<UpdateCustomerDataUpdateCustomer> fromWire(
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
      return BoundaryErr<UpdateCustomerDataUpdateCustomer>(
        targetType: 'UpdateCustomerDataUpdateCustomer',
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
          'title',
          'firstName',
          'lastName',
          'phoneNumber',
          'emailAddress',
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
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    final Object? raw_firstName = rawMap['firstName'];
    final String? _firstName = _boundaryAs<String>(
      raw_firstName,
      firstNamePointer,
      violations,
    );
    final Object? raw_lastName = rawMap['lastName'];
    final String? _lastName = _boundaryAs<String>(
      raw_lastName,
      lastNamePointer,
      violations,
    );
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    String? _phoneNumber;
    if (raw_phoneNumber != null) {
      _phoneNumber = _boundaryAs<String>(
        raw_phoneNumber,
        phoneNumberPointer,
        violations,
      );
    }
    final Object? raw_emailAddress = rawMap['emailAddress'];
    final String? _emailAddress = _boundaryAs<String>(
      raw_emailAddress,
      emailAddressPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerDataUpdateCustomer>(
        targetType: 'UpdateCustomerDataUpdateCustomer',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerDataUpdateCustomer>(
      UpdateCustomerDataUpdateCustomer.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        title: _title,
        firstName: _firstName!,
        lastName: _lastName!,
        phoneNumber: _phoneNumber,
        emailAddress: _emailAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerDataUpdateCustomer',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    map['firstName'] = this.firstName;
    map['lastName'] = this.lastName;
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber;
    }
    map['emailAddress'] = this.emailAddress;
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerDataUpdateCustomer> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerDataUpdateCustomer.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerDataUpdateCustomer].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      titlePointer => ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      firstNamePointer => ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) => root.copyWith(firstName: value as String),
      ),
      lastNamePointer => ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) => root.copyWith(lastName: value as String),
      ),
      phoneNumberPointer =>
        ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
          path: phoneNumberPointer,
          get: (root) => root.phoneNumber,
          set: (root, value) => root.copyWith(phoneNumber: value as String?),
        ),
      emailAddressPointer =>
        ZorphyLens<UpdateCustomerDataUpdateCustomer, Object?>(
          path: emailAddressPointer,
          get: (root) => root.emailAddress,
          set: (root, value) => root.copyWith(emailAddress: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerDataUpdateCustomerCopyWith {
  UpdateCustomerDataUpdateCustomer call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? title = _sentinel,
    String? firstName,
    String? lastName,
    Object? phoneNumber = _sentinel,
    String? emailAddress,
  });
}

final class _UpdateCustomerDataUpdateCustomerCopyWith
    implements UpdateCustomerDataUpdateCustomerCopyWith {
  const _UpdateCustomerDataUpdateCustomerCopyWith(this._value);

  final UpdateCustomerDataUpdateCustomer _value;

  @override
  UpdateCustomerDataUpdateCustomer call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? title = _sentinel,
    Object? firstName,
    Object? lastName,
    Object? phoneNumber = _sentinel,
    Object? emailAddress,
  }) {
    _value;
    return UpdateCustomerDataUpdateCustomer.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
      firstName: firstName == null ? _value.firstName : firstName as String,
      lastName: lastName == null ? _value.lastName : lastName as String,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      emailAddress: emailAddress == null
          ? _value.emailAddress
          : emailAddress as String,
    );
  }
}

class UpdateCustomerDataUpdateCustomerMockData {
  UpdateCustomerDataUpdateCustomerMockData._();

  static UpdateCustomerDataUpdateCustomer single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateCustomerDataUpdateCustomer.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      title: 'title-${seed}',
      firstName: 'firstname-${seed}',
      lastName: 'lastname-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      emailAddress: 'emailaddress-${seed}',
    );
  }

  static UpdateCustomerDataUpdateCustomer? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerDataUpdateCustomer> list({int count = 10}) {
    return List<UpdateCustomerDataUpdateCustomer>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerDataUpdateCustomerWireFixtures {
  UpdateCustomerDataUpdateCustomerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerDataUpdateCustomerMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('firstName'));
    maps.add(Map<String, Object?>.of(base)..['firstName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('lastName'));
    maps.add(Map<String, Object?>.of(base)..['lastName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['phoneNumber'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('emailAddress'));
    maps.add(Map<String, Object?>.of(base)..['emailAddress'] = 12345);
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

/// Typed lenses over [UpdateCustomerVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerVariablesLenses {
  const UpdateCustomerVariablesLenses();

  ZorphyLens<UpdateCustomerVariables, UpdateCustomerInput> get input =>
      const ZorphyLens<UpdateCustomerVariables, UpdateCustomerInput>(
        path: UpdateCustomerVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static UpdateCustomerInput _getInput(UpdateCustomerVariables root) =>
      root.input;

  static UpdateCustomerVariables _setInput(
    UpdateCustomerVariables root,
    UpdateCustomerInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [UpdateCustomerData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerDataLenses {
  const UpdateCustomerDataLenses();

  ZorphyLens<UpdateCustomerData, UpdateCustomerDataUpdateCustomer>
  get updateCustomer =>
      const ZorphyLens<UpdateCustomerData, UpdateCustomerDataUpdateCustomer>(
        path: UpdateCustomerData.updateCustomerPointer,
        get: _getUpdateCustomer,
        set: _setUpdateCustomer,
      );

  static UpdateCustomerDataUpdateCustomer _getUpdateCustomer(
    UpdateCustomerData root,
  ) => root.updateCustomer;

  static UpdateCustomerData _setUpdateCustomer(
    UpdateCustomerData root,
    UpdateCustomerDataUpdateCustomer value,
  ) => root.copyWith(updateCustomer: value);
}

/// Typed lenses over [UpdateCustomerDataUpdateCustomer] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerDataUpdateCustomer.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerDataUpdateCustomerLenses {
  const UpdateCustomerDataUpdateCustomerLenses();

  ZorphyLens<UpdateCustomerDataUpdateCustomer, String> get id =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, String>(
        path: UpdateCustomerDataUpdateCustomer.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateCustomerDataUpdateCustomer root) => root.id;

  static UpdateCustomerDataUpdateCustomer _setId(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateCustomerDataUpdateCustomer, DateTime> get createdAt =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, DateTime>(
        path: UpdateCustomerDataUpdateCustomer.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(UpdateCustomerDataUpdateCustomer root) =>
      root.createdAt;

  static UpdateCustomerDataUpdateCustomer _setCreatedAt(
    UpdateCustomerDataUpdateCustomer root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<UpdateCustomerDataUpdateCustomer, DateTime> get updatedAt =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, DateTime>(
        path: UpdateCustomerDataUpdateCustomer.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(UpdateCustomerDataUpdateCustomer root) =>
      root.updatedAt;

  static UpdateCustomerDataUpdateCustomer _setUpdatedAt(
    UpdateCustomerDataUpdateCustomer root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<UpdateCustomerDataUpdateCustomer, String?> get title =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, String?>(
        path: UpdateCustomerDataUpdateCustomer.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(UpdateCustomerDataUpdateCustomer root) => root.title;

  static UpdateCustomerDataUpdateCustomer _setTitle(
    UpdateCustomerDataUpdateCustomer root,
    String? value,
  ) => root.copyWith(title: value);

  ZorphyLens<UpdateCustomerDataUpdateCustomer, String> get firstName =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, String>(
        path: UpdateCustomerDataUpdateCustomer.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static String _getFirstName(UpdateCustomerDataUpdateCustomer root) =>
      root.firstName;

  static UpdateCustomerDataUpdateCustomer _setFirstName(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<UpdateCustomerDataUpdateCustomer, String> get lastName =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, String>(
        path: UpdateCustomerDataUpdateCustomer.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static String _getLastName(UpdateCustomerDataUpdateCustomer root) =>
      root.lastName;

  static UpdateCustomerDataUpdateCustomer _setLastName(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<UpdateCustomerDataUpdateCustomer, String?> get phoneNumber =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, String?>(
        path: UpdateCustomerDataUpdateCustomer.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(UpdateCustomerDataUpdateCustomer root) =>
      root.phoneNumber;

  static UpdateCustomerDataUpdateCustomer _setPhoneNumber(
    UpdateCustomerDataUpdateCustomer root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<UpdateCustomerDataUpdateCustomer, String> get emailAddress =>
      const ZorphyLens<UpdateCustomerDataUpdateCustomer, String>(
        path: UpdateCustomerDataUpdateCustomer.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(UpdateCustomerDataUpdateCustomer root) =>
      root.emailAddress;

  static UpdateCustomerDataUpdateCustomer _setEmailAddress(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// Typed field descriptors over [UpdateCustomerVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerVariablesFields.all`.
abstract final class UpdateCustomerVariablesFields {
  static const ZorphyField<UpdateCustomerVariables, UpdateCustomerInput> input =
      ZorphyField<UpdateCustomerVariables, UpdateCustomerInput>(
        name: 'input',
        jsonKey: 'input',
        pointer: UpdateCustomerVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static final List<ZorphyField<UpdateCustomerVariables, Object?>> all =
      List.unmodifiable([input.asObject]);

  static UpdateCustomerInput _getInput(UpdateCustomerVariables root) =>
      root.input;

  static UpdateCustomerVariables _setInput(
    UpdateCustomerVariables root,
    UpdateCustomerInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [UpdateCustomerData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerDataFields.all`.
abstract final class UpdateCustomerDataFields {
  static const ZorphyField<UpdateCustomerData, UpdateCustomerDataUpdateCustomer>
  updateCustomer =
      ZorphyField<UpdateCustomerData, UpdateCustomerDataUpdateCustomer>(
        name: 'updateCustomer',
        jsonKey: 'updateCustomer',
        pointer: UpdateCustomerData.updateCustomerPointer,
        get: _getUpdateCustomer,
        set: _setUpdateCustomer,
      );

  static final List<ZorphyField<UpdateCustomerData, Object?>> all =
      List.unmodifiable([updateCustomer.asObject]);

  static UpdateCustomerDataUpdateCustomer _getUpdateCustomer(
    UpdateCustomerData root,
  ) => root.updateCustomer;

  static UpdateCustomerData _setUpdateCustomer(
    UpdateCustomerData root,
    UpdateCustomerDataUpdateCustomer value,
  ) => root.copyWith(updateCustomer: value);
}

/// Typed field descriptors over [UpdateCustomerDataUpdateCustomer] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerDataUpdateCustomerFields.all`.
abstract final class UpdateCustomerDataUpdateCustomerFields {
  static const ZorphyField<UpdateCustomerDataUpdateCustomer, String> id =
      ZorphyField<UpdateCustomerDataUpdateCustomer, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UpdateCustomerDataUpdateCustomer.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UpdateCustomerDataUpdateCustomer, DateTime>
  createdAt = ZorphyField<UpdateCustomerDataUpdateCustomer, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: UpdateCustomerDataUpdateCustomer.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<UpdateCustomerDataUpdateCustomer, DateTime>
  updatedAt = ZorphyField<UpdateCustomerDataUpdateCustomer, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: UpdateCustomerDataUpdateCustomer.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<UpdateCustomerDataUpdateCustomer, String?> title =
      ZorphyField<UpdateCustomerDataUpdateCustomer, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: UpdateCustomerDataUpdateCustomer.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<UpdateCustomerDataUpdateCustomer, String> firstName =
      ZorphyField<UpdateCustomerDataUpdateCustomer, String>(
        name: 'firstName',
        jsonKey: 'firstName',
        pointer: UpdateCustomerDataUpdateCustomer.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static const ZorphyField<UpdateCustomerDataUpdateCustomer, String> lastName =
      ZorphyField<UpdateCustomerDataUpdateCustomer, String>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: UpdateCustomerDataUpdateCustomer.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<UpdateCustomerDataUpdateCustomer, String?>
  phoneNumber = ZorphyField<UpdateCustomerDataUpdateCustomer, String?>(
    name: 'phoneNumber',
    jsonKey: 'phoneNumber',
    pointer: UpdateCustomerDataUpdateCustomer.phoneNumberPointer,
    get: _getPhoneNumber,
    set: _setPhoneNumber,
  );

  static const ZorphyField<UpdateCustomerDataUpdateCustomer, String>
  emailAddress = ZorphyField<UpdateCustomerDataUpdateCustomer, String>(
    name: 'emailAddress',
    jsonKey: 'emailAddress',
    pointer: UpdateCustomerDataUpdateCustomer.emailAddressPointer,
    get: _getEmailAddress,
    set: _setEmailAddress,
  );

  static final List<ZorphyField<UpdateCustomerDataUpdateCustomer, Object?>>
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    title.asObject,
    firstName.asObject,
    lastName.asObject,
    phoneNumber.asObject,
    emailAddress.asObject,
  ]);

  static String _getId(UpdateCustomerDataUpdateCustomer root) => root.id;

  static UpdateCustomerDataUpdateCustomer _setId(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(UpdateCustomerDataUpdateCustomer root) =>
      root.createdAt;

  static UpdateCustomerDataUpdateCustomer _setCreatedAt(
    UpdateCustomerDataUpdateCustomer root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(UpdateCustomerDataUpdateCustomer root) =>
      root.updatedAt;

  static UpdateCustomerDataUpdateCustomer _setUpdatedAt(
    UpdateCustomerDataUpdateCustomer root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String? _getTitle(UpdateCustomerDataUpdateCustomer root) => root.title;

  static UpdateCustomerDataUpdateCustomer _setTitle(
    UpdateCustomerDataUpdateCustomer root,
    String? value,
  ) => root.copyWith(title: value);

  static String _getFirstName(UpdateCustomerDataUpdateCustomer root) =>
      root.firstName;

  static UpdateCustomerDataUpdateCustomer _setFirstName(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(firstName: value);

  static String _getLastName(UpdateCustomerDataUpdateCustomer root) =>
      root.lastName;

  static UpdateCustomerDataUpdateCustomer _setLastName(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(lastName: value);

  static String? _getPhoneNumber(UpdateCustomerDataUpdateCustomer root) =>
      root.phoneNumber;

  static UpdateCustomerDataUpdateCustomer _setPhoneNumber(
    UpdateCustomerDataUpdateCustomer root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String _getEmailAddress(UpdateCustomerDataUpdateCustomer root) =>
      root.emailAddress;

  static UpdateCustomerDataUpdateCustomer _setEmailAddress(
    UpdateCustomerDataUpdateCustomer root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// The reflection-free value descriptor for [UpdateCustomerVariables] (arrrrny/zorphy#1167).
final class _UpdateCustomerVariablesDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerVariables> {
  const _UpdateCustomerVariablesDescriptor._();

  static final List<ZorphyDescriptorField<UpdateCustomerVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as UpdateCustomerInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerVariables.inputPointer,
  ];

  String get typeName {
    return 'UpdateCustomerVariables';
  }

  List<ZorphyDescriptorField<UpdateCustomerVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as UpdateCustomerInput),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerVariables, Object?>?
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

/// The reflection-free value descriptor for [UpdateCustomerData] (arrrrny/zorphy#1167).
final class _UpdateCustomerDataDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerData> {
  const _UpdateCustomerDataDescriptor._();

  static final List<ZorphyDescriptorField<UpdateCustomerData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'id',
      (entity) => entity.updateCustomer.id,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(id: value as String),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'createdAt',
      (entity) => entity.updateCustomer.createdAt,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(
          createdAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'updatedAt',
      (entity) => entity.updateCustomer.updatedAt,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(
          updatedAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'title',
      (entity) => entity.updateCustomer.title,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(title: value as String?),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'firstName',
      (entity) => entity.updateCustomer.firstName,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(
          firstName: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'lastName',
      (entity) => entity.updateCustomer.lastName,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(
          lastName: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'phoneNumber',
      (entity) => entity.updateCustomer.phoneNumber,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(
          phoneNumber: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateCustomerData, Object?>(
      'emailAddress',
      (entity) => entity.updateCustomer.emailAddress,
      (entity, value) => entity.copyWith(
        updateCustomer: entity.updateCustomer.copyWith(
          emailAddress: value as String,
        ),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/updateCustomer/id',
    '/updateCustomer/createdAt',
    '/updateCustomer/updatedAt',
    '/updateCustomer/title',
    '/updateCustomer/firstName',
    '/updateCustomer/lastName',
    '/updateCustomer/phoneNumber',
    '/updateCustomer/emailAddress',
  ];

  static final List<String> _descriptorWirePointers = [
    '/updateCustomer/id',
    '/updateCustomer/createdAt',
    '/updateCustomer/updatedAt',
    '/updateCustomer/title',
    '/updateCustomer/firstName',
    '/updateCustomer/lastName',
    '/updateCustomer/phoneNumber',
    '/updateCustomer/emailAddress',
  ];

  String get typeName {
    return 'UpdateCustomerData';
  }

  List<ZorphyDescriptorField<UpdateCustomerData, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerData, Object?>(
        'updateCustomer',
        (entity) => entity.updateCustomer,
        (entity, value) => entity.copyWith(
          updateCustomer: value as UpdateCustomerDataUpdateCustomer,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerData, Object?>?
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

/// The reflection-free value descriptor for [UpdateCustomerDataUpdateCustomer] (arrrrny/zorphy#1167).
final class _UpdateCustomerDataUpdateCustomerDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerDataUpdateCustomer> {
  const _UpdateCustomerDataUpdateCustomerDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as String?),
    )),
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as String),
    )),
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as String),
    )),
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerDataUpdateCustomer.idPointer,
    UpdateCustomerDataUpdateCustomer.createdAtPointer,
    UpdateCustomerDataUpdateCustomer.updatedAtPointer,
    UpdateCustomerDataUpdateCustomer.titlePointer,
    UpdateCustomerDataUpdateCustomer.firstNamePointer,
    UpdateCustomerDataUpdateCustomer.lastNamePointer,
    UpdateCustomerDataUpdateCustomer.phoneNumberPointer,
    UpdateCustomerDataUpdateCustomer.emailAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerDataUpdateCustomer.idPointer,
    UpdateCustomerDataUpdateCustomer.createdAtPointer,
    UpdateCustomerDataUpdateCustomer.updatedAtPointer,
    UpdateCustomerDataUpdateCustomer.titlePointer,
    UpdateCustomerDataUpdateCustomer.firstNamePointer,
    UpdateCustomerDataUpdateCustomer.lastNamePointer,
    UpdateCustomerDataUpdateCustomer.phoneNumberPointer,
    UpdateCustomerDataUpdateCustomer.emailAddressPointer,
  ];

  String get typeName {
    return 'UpdateCustomerDataUpdateCustomer';
  }

  List<ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String?),
      ),
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) => entity.copyWith(firstName: value as String),
      ),
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as String),
      ),
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerDataUpdateCustomer entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerDataUpdateCustomer> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerDataUpdateCustomer.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerDataUpdateCustomer, Object?>?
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
