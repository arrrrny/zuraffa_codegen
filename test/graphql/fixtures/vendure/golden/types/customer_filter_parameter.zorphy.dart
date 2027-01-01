// dart format width=80
part of 'customer_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CustomerFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomerFilterParameter.fromTrusted({
    this.createdAt,
    this.emailAddress,
    this.firstName,
    this.id,
    this.lastName,
    this.phoneNumber,
    this.title,
    this.updatedAt,
  });

  final DateOperators? createdAt;

  final StringOperators? emailAddress;

  final StringOperators? firstName;

  final IDOperators? id;

  final StringOperators? lastName;

  final StringOperators? phoneNumber;

  final StringOperators? title;

  final DateOperators? updatedAt;

  static const CustomerFilterParameterLenses lenses =
      CustomerFilterParameterLenses();

  static const ZorphyValueDescriptor<CustomerFilterParameter> descriptor =
      _CustomerFilterParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String emailAddressPointer = '/emailAddress';

  static const String firstNamePointer = '/firstName';

  static const String idPointer = '/id';

  static const String lastNamePointer = '/lastName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String titlePointer = '/title';

  static const String updatedAtPointer = '/updatedAt';

  CustomerFilterParameterCopyWith get copyWith =>
      _CustomerFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerFilterParameter &&
        this.createdAt == other.createdAt &&
        this.emailAddress == other.emailAddress &&
        this.firstName == other.firstName &&
        this.id == other.id &&
        this.lastName == other.lastName &&
        this.phoneNumber == other.phoneNumber &&
        this.title == other.title &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    emailAddress,
    firstName,
    id,
    lastName,
    phoneNumber,
    title,
    updatedAt,
  ]);

  @override
  String toString() =>
      'CustomerFilterParameter(createdAt: ${createdAt}, emailAddress: ${emailAddress}, firstName: ${firstName}, id: ${id}, lastName: ${lastName}, phoneNumber: ${phoneNumber}, title: ${title}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<CustomerFilterParameter> fromWire(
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
      return BoundaryErr<CustomerFilterParameter>(
        targetType: 'CustomerFilterParameter',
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
          'createdAt',
          'emailAddress',
          'firstName',
          'id',
          'lastName',
          'phoneNumber',
          'title',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    DateOperators? _createdAt;
    if (raw_createdAt != null) {
      final map_createdAt = _boundaryObject(
        raw_createdAt,
        createdAtPointer,
        violations,
      );
      if (map_createdAt != null) {
        DateOperators.fromWire(
          map_createdAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _createdAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, createdAtPointer),
          ),
        );
      }
    }
    final Object? raw_emailAddress = rawMap['emailAddress'];
    StringOperators? _emailAddress;
    if (raw_emailAddress != null) {
      final map_emailAddress = _boundaryObject(
        raw_emailAddress,
        emailAddressPointer,
        violations,
      );
      if (map_emailAddress != null) {
        StringOperators.fromWire(
          map_emailAddress,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _emailAddress = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, emailAddressPointer),
          ),
        );
      }
    }
    final Object? raw_firstName = rawMap['firstName'];
    StringOperators? _firstName;
    if (raw_firstName != null) {
      final map_firstName = _boundaryObject(
        raw_firstName,
        firstNamePointer,
        violations,
      );
      if (map_firstName != null) {
        StringOperators.fromWire(
          map_firstName,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _firstName = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, firstNamePointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    IDOperators? _id;
    if (raw_id != null) {
      final map_id = _boundaryObject(raw_id, idPointer, violations);
      if (map_id != null) {
        IDOperators.fromWire(
          map_id,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _id = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, idPointer)),
        );
      }
    }
    final Object? raw_lastName = rawMap['lastName'];
    StringOperators? _lastName;
    if (raw_lastName != null) {
      final map_lastName = _boundaryObject(
        raw_lastName,
        lastNamePointer,
        violations,
      );
      if (map_lastName != null) {
        StringOperators.fromWire(
          map_lastName,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _lastName = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, lastNamePointer),
          ),
        );
      }
    }
    final Object? raw_phoneNumber = rawMap['phoneNumber'];
    StringOperators? _phoneNumber;
    if (raw_phoneNumber != null) {
      final map_phoneNumber = _boundaryObject(
        raw_phoneNumber,
        phoneNumberPointer,
        violations,
      );
      if (map_phoneNumber != null) {
        StringOperators.fromWire(
          map_phoneNumber,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _phoneNumber = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, phoneNumberPointer),
          ),
        );
      }
    }
    final Object? raw_title = rawMap['title'];
    StringOperators? _title;
    if (raw_title != null) {
      final map_title = _boundaryObject(raw_title, titlePointer, violations);
      if (map_title != null) {
        StringOperators.fromWire(
          map_title,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _title = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, titlePointer),
          ),
        );
      }
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    DateOperators? _updatedAt;
    if (raw_updatedAt != null) {
      final map_updatedAt = _boundaryObject(
        raw_updatedAt,
        updatedAtPointer,
        violations,
      );
      if (map_updatedAt != null) {
        DateOperators.fromWire(
          map_updatedAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _updatedAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, updatedAtPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomerFilterParameter>(
        targetType: 'CustomerFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<CustomerFilterParameter>(
      CustomerFilterParameter.fromTrusted(
        createdAt: _createdAt,
        emailAddress: _emailAddress,
        firstName: _firstName,
        id: _id,
        lastName: _lastName,
        phoneNumber: _phoneNumber,
        title: _title,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomerFilterParameter',
      );
    }
    final map = <String, Object?>{};
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _emailAddress = this.emailAddress;
    if (_emailAddress != null) {
      map['emailAddress'] = _emailAddress.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _firstName = this.firstName;
    if (_firstName != null) {
      map['firstName'] = _firstName.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _lastName = this.lastName;
    if (_lastName != null) {
      map['lastName'] = _lastName.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<CustomerFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomerFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomerFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomerFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      emailAddressPointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: emailAddressPointer,
        get: (root) => root.emailAddress,
        set: (root, value) =>
            root.copyWith(emailAddress: value as StringOperators?),
      ),
      firstNamePointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) =>
            root.copyWith(firstName: value as StringOperators?),
      ),
      idPointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IDOperators?),
      ),
      lastNamePointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) =>
            root.copyWith(lastName: value as StringOperators?),
      ),
      phoneNumberPointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) =>
            root.copyWith(phoneNumber: value as StringOperators?),
      ),
      titlePointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<CustomerFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class CustomerFilterParameterCopyWith {
  CustomerFilterParameter call({
    Object? createdAt = _sentinel,
    Object? emailAddress = _sentinel,
    Object? firstName = _sentinel,
    Object? id = _sentinel,
    Object? lastName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _CustomerFilterParameterCopyWith
    implements CustomerFilterParameterCopyWith {
  const _CustomerFilterParameterCopyWith(this._value);

  final CustomerFilterParameter _value;

  @override
  CustomerFilterParameter call({
    Object? createdAt = _sentinel,
    Object? emailAddress = _sentinel,
    Object? firstName = _sentinel,
    Object? id = _sentinel,
    Object? lastName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return CustomerFilterParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      emailAddress: _zorphyCopyWithIdentical(emailAddress, _sentinel)
          ? _value.emailAddress
          : emailAddress as StringOperators?,
      firstName: _zorphyCopyWithIdentical(firstName, _sentinel)
          ? _value.firstName
          : firstName as StringOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IDOperators?,
      lastName: _zorphyCopyWithIdentical(lastName, _sentinel)
          ? _value.lastName
          : lastName as StringOperators?,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as StringOperators?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class CustomerFilterParameterMockData {
  CustomerFilterParameterMockData._();

  static CustomerFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomerFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomerFilterParameter.fromTrusted(
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      emailAddress: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      firstName: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      id: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      lastName: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      phoneNumber: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      title: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomerFilterParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomerFilterParameter> list({int count = 10}) {
    return List<CustomerFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomerFilterParameterWireFixtures {
  CustomerFilterParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomerFilterParameterMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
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

/// Typed lenses over [CustomerFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomerFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomerFilterParameterLenses {
  const CustomerFilterParameterLenses();

  ZorphyLens<CustomerFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<CustomerFilterParameter, DateOperators?>(
        path: CustomerFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(CustomerFilterParameter root) =>
      root.createdAt;

  static CustomerFilterParameter _setCreatedAt(
    CustomerFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<CustomerFilterParameter, StringOperators?> get emailAddress =>
      const ZorphyLens<CustomerFilterParameter, StringOperators?>(
        path: CustomerFilterParameter.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static StringOperators? _getEmailAddress(CustomerFilterParameter root) =>
      root.emailAddress;

  static CustomerFilterParameter _setEmailAddress(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(emailAddress: value);

  ZorphyLens<CustomerFilterParameter, StringOperators?> get firstName =>
      const ZorphyLens<CustomerFilterParameter, StringOperators?>(
        path: CustomerFilterParameter.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static StringOperators? _getFirstName(CustomerFilterParameter root) =>
      root.firstName;

  static CustomerFilterParameter _setFirstName(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<CustomerFilterParameter, IDOperators?> get id =>
      const ZorphyLens<CustomerFilterParameter, IDOperators?>(
        path: CustomerFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IDOperators? _getId(CustomerFilterParameter root) => root.id;

  static CustomerFilterParameter _setId(
    CustomerFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<CustomerFilterParameter, StringOperators?> get lastName =>
      const ZorphyLens<CustomerFilterParameter, StringOperators?>(
        path: CustomerFilterParameter.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static StringOperators? _getLastName(CustomerFilterParameter root) =>
      root.lastName;

  static CustomerFilterParameter _setLastName(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<CustomerFilterParameter, StringOperators?> get phoneNumber =>
      const ZorphyLens<CustomerFilterParameter, StringOperators?>(
        path: CustomerFilterParameter.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static StringOperators? _getPhoneNumber(CustomerFilterParameter root) =>
      root.phoneNumber;

  static CustomerFilterParameter _setPhoneNumber(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<CustomerFilterParameter, StringOperators?> get title =>
      const ZorphyLens<CustomerFilterParameter, StringOperators?>(
        path: CustomerFilterParameter.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static StringOperators? _getTitle(CustomerFilterParameter root) => root.title;

  static CustomerFilterParameter _setTitle(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(title: value);

  ZorphyLens<CustomerFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<CustomerFilterParameter, DateOperators?>(
        path: CustomerFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(CustomerFilterParameter root) =>
      root.updatedAt;

  static CustomerFilterParameter _setUpdatedAt(
    CustomerFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [CustomerFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomerFilterParameterFields.all`.
abstract final class CustomerFilterParameterFields {
  static const ZorphyField<CustomerFilterParameter, DateOperators?> createdAt =
      ZorphyField<CustomerFilterParameter, DateOperators?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: CustomerFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<CustomerFilterParameter, StringOperators?>
  emailAddress = ZorphyField<CustomerFilterParameter, StringOperators?>(
    name: 'emailAddress',
    jsonKey: 'emailAddress',
    pointer: CustomerFilterParameter.emailAddressPointer,
    get: _getEmailAddress,
    set: _setEmailAddress,
  );

  static const ZorphyField<CustomerFilterParameter, StringOperators?>
  firstName = ZorphyField<CustomerFilterParameter, StringOperators?>(
    name: 'firstName',
    jsonKey: 'firstName',
    pointer: CustomerFilterParameter.firstNamePointer,
    get: _getFirstName,
    set: _setFirstName,
  );

  static const ZorphyField<CustomerFilterParameter, IDOperators?> id =
      ZorphyField<CustomerFilterParameter, IDOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CustomerFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CustomerFilterParameter, StringOperators?> lastName =
      ZorphyField<CustomerFilterParameter, StringOperators?>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: CustomerFilterParameter.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<CustomerFilterParameter, StringOperators?>
  phoneNumber = ZorphyField<CustomerFilterParameter, StringOperators?>(
    name: 'phoneNumber',
    jsonKey: 'phoneNumber',
    pointer: CustomerFilterParameter.phoneNumberPointer,
    get: _getPhoneNumber,
    set: _setPhoneNumber,
  );

  static const ZorphyField<CustomerFilterParameter, StringOperators?> title =
      ZorphyField<CustomerFilterParameter, StringOperators?>(
        name: 'title',
        jsonKey: 'title',
        pointer: CustomerFilterParameter.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<CustomerFilterParameter, DateOperators?> updatedAt =
      ZorphyField<CustomerFilterParameter, DateOperators?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: CustomerFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<CustomerFilterParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        emailAddress.asObject,
        firstName.asObject,
        id.asObject,
        lastName.asObject,
        phoneNumber.asObject,
        title.asObject,
        updatedAt.asObject,
      ]);

  static DateOperators? _getCreatedAt(CustomerFilterParameter root) =>
      root.createdAt;

  static CustomerFilterParameter _setCreatedAt(
    CustomerFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static StringOperators? _getEmailAddress(CustomerFilterParameter root) =>
      root.emailAddress;

  static CustomerFilterParameter _setEmailAddress(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(emailAddress: value);

  static StringOperators? _getFirstName(CustomerFilterParameter root) =>
      root.firstName;

  static CustomerFilterParameter _setFirstName(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(firstName: value);

  static IDOperators? _getId(CustomerFilterParameter root) => root.id;

  static CustomerFilterParameter _setId(
    CustomerFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getLastName(CustomerFilterParameter root) =>
      root.lastName;

  static CustomerFilterParameter _setLastName(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(lastName: value);

  static StringOperators? _getPhoneNumber(CustomerFilterParameter root) =>
      root.phoneNumber;

  static CustomerFilterParameter _setPhoneNumber(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(phoneNumber: value);

  static StringOperators? _getTitle(CustomerFilterParameter root) => root.title;

  static CustomerFilterParameter _setTitle(
    CustomerFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(title: value);

  static DateOperators? _getUpdatedAt(CustomerFilterParameter root) =>
      root.updatedAt;

  static CustomerFilterParameter _setUpdatedAt(
    CustomerFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [CustomerFilterParameter] (arrrrny/zorphy#1167).
final class _CustomerFilterParameterDescriptor
    implements ZorphyValueDescriptor<CustomerFilterParameter> {
  const _CustomerFilterParameterDescriptor._();

  static final List<ZorphyDescriptorField<CustomerFilterParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) =>
          entity.copyWith(emailAddress: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as IDOperators?),
    )),
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) =>
          entity.copyWith(phoneNumber: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CustomerFilterParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomerFilterParameter.createdAtPointer,
    CustomerFilterParameter.emailAddressPointer,
    CustomerFilterParameter.firstNamePointer,
    CustomerFilterParameter.idPointer,
    CustomerFilterParameter.lastNamePointer,
    CustomerFilterParameter.phoneNumberPointer,
    CustomerFilterParameter.titlePointer,
    CustomerFilterParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomerFilterParameter.createdAtPointer,
    CustomerFilterParameter.emailAddressPointer,
    CustomerFilterParameter.firstNamePointer,
    CustomerFilterParameter.idPointer,
    CustomerFilterParameter.lastNamePointer,
    CustomerFilterParameter.phoneNumberPointer,
    CustomerFilterParameter.titlePointer,
    CustomerFilterParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'CustomerFilterParameter';
  }

  List<ZorphyDescriptorField<CustomerFilterParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) =>
            entity.copyWith(emailAddress: value as StringOperators?),
      ),
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) =>
            entity.copyWith(firstName: value as StringOperators?),
      ),
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as IDOperators?),
      ),
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as StringOperators?),
      ),
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) =>
            entity.copyWith(phoneNumber: value as StringOperators?),
      ),
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as StringOperators?),
      ),
      ZorphyDescriptorField<CustomerFilterParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomerFilterParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomerFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomerFilterParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomerFilterParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CustomerFilterParameter, Object?>?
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
