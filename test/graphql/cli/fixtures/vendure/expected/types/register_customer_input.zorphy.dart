// dart format width=80
part of 'register_customer_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class RegisterCustomerInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RegisterCustomerInput.fromTrusted({
    required this.emailAddress,
    this.firstName,
    this.lastName,
    this.password,
    this.phoneNumber,
    this.title,
  });

  final String emailAddress;

  final String? firstName;

  final String? lastName;

  final String? password;

  final String? phoneNumber;

  final String? title;

  static const RegisterCustomerInputLenses lenses =
      RegisterCustomerInputLenses();

  static const ZorphyValueDescriptor<RegisterCustomerInput> descriptor =
      _RegisterCustomerInputDescriptor._();

  static const String emailAddressPointer = '/emailAddress';

  static const String firstNamePointer = '/firstName';

  static const String lastNamePointer = '/lastName';

  static const String passwordPointer = '/password';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String titlePointer = '/title';

  RegisterCustomerInputCopyWith get copyWith =>
      _RegisterCustomerInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterCustomerInput &&
        this.emailAddress == other.emailAddress &&
        this.firstName == other.firstName &&
        this.lastName == other.lastName &&
        this.password == other.password &&
        this.phoneNumber == other.phoneNumber &&
        this.title == other.title;
  }

  @override
  int get hashCode => Object.hashAll([
    emailAddress,
    firstName,
    lastName,
    password,
    phoneNumber,
    title,
  ]);

  @override
  String toString() =>
      'RegisterCustomerInput(emailAddress: ${emailAddress}, firstName: ${firstName}, lastName: ${lastName}, password: ${password}, phoneNumber: ${phoneNumber}, title: ${title})';

  static ZorphyBoundaryResult<RegisterCustomerInput> fromWire(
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
      return BoundaryErr<RegisterCustomerInput>(
        targetType: 'RegisterCustomerInput',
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
          'emailAddress',
          'firstName',
          'lastName',
          'password',
          'phoneNumber',
          'title',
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
    final Object? raw_emailAddress = rawMap['emailAddress'];
    final String? _emailAddress = _boundaryAs<String>(
      raw_emailAddress,
      emailAddressPointer,
      violations,
    );
    final Object? raw_firstName = rawMap['firstName'];
    String? _firstName;
    if (raw_firstName != null) {
      _firstName = _boundaryAs<String>(
        raw_firstName,
        firstNamePointer,
        violations,
      );
    }
    final Object? raw_lastName = rawMap['lastName'];
    String? _lastName;
    if (raw_lastName != null) {
      _lastName = _boundaryAs<String>(
        raw_lastName,
        lastNamePointer,
        violations,
      );
    }
    final Object? raw_password = rawMap['password'];
    String? _password;
    if (raw_password != null) {
      _password = _boundaryAs<String>(
        raw_password,
        passwordPointer,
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
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RegisterCustomerInput>(
        targetType: 'RegisterCustomerInput',
        violations: violations,
      );
    }
    return BoundaryOk<RegisterCustomerInput>(
      RegisterCustomerInput.fromTrusted(
        emailAddress: _emailAddress!,
        firstName: _firstName,
        lastName: _lastName,
        password: _password,
        phoneNumber: _phoneNumber,
        title: _title,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RegisterCustomerInput',
      );
    }
    final map = <String, Object?>{};
    map['emailAddress'] = this.emailAddress;
    final _firstName = this.firstName;
    if (_firstName != null) {
      map['firstName'] = _firstName;
    }
    final _lastName = this.lastName;
    if (_lastName != null) {
      map['lastName'] = _lastName;
    }
    final _password = this.password;
    if (_password != null) {
      map['password'] = _password;
    }
    final _phoneNumber = this.phoneNumber;
    if (_phoneNumber != null) {
      map['phoneNumber'] = _phoneNumber;
    }
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    return map;
  }

  static ZorphyBoundaryResult<RegisterCustomerInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return RegisterCustomerInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RegisterCustomerInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RegisterCustomerInput, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      emailAddressPointer => ZorphyLens<RegisterCustomerInput, Object?>(
        path: emailAddressPointer,
        get: (root) => root.emailAddress,
        set: (root, value) => root.copyWith(emailAddress: value as String),
      ),
      firstNamePointer => ZorphyLens<RegisterCustomerInput, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) => root.copyWith(firstName: value as String?),
      ),
      lastNamePointer => ZorphyLens<RegisterCustomerInput, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) => root.copyWith(lastName: value as String?),
      ),
      passwordPointer => ZorphyLens<RegisterCustomerInput, Object?>(
        path: passwordPointer,
        get: (root) => root.password,
        set: (root, value) => root.copyWith(password: value as String?),
      ),
      phoneNumberPointer => ZorphyLens<RegisterCustomerInput, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      titlePointer => ZorphyLens<RegisterCustomerInput, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class RegisterCustomerInputCopyWith {
  RegisterCustomerInput call({
    String? emailAddress,
    Object? firstName = _sentinel,
    Object? lastName = _sentinel,
    Object? password = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
  });
}

final class _RegisterCustomerInputCopyWith
    implements RegisterCustomerInputCopyWith {
  const _RegisterCustomerInputCopyWith(this._value);

  final RegisterCustomerInput _value;

  @override
  RegisterCustomerInput call({
    Object? emailAddress,
    Object? firstName = _sentinel,
    Object? lastName = _sentinel,
    Object? password = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
  }) {
    _value;
    return RegisterCustomerInput.fromTrusted(
      emailAddress: emailAddress == null
          ? _value.emailAddress
          : emailAddress as String,
      firstName: _zorphyCopyWithIdentical(firstName, _sentinel)
          ? _value.firstName
          : firstName as String?,
      lastName: _zorphyCopyWithIdentical(lastName, _sentinel)
          ? _value.lastName
          : lastName as String?,
      password: _zorphyCopyWithIdentical(password, _sentinel)
          ? _value.password
          : password as String?,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
    );
  }
}

class RegisterCustomerInputMockData {
  RegisterCustomerInputMockData._();

  static RegisterCustomerInput single({int seed = 0, int depth = 0}) {
    return RegisterCustomerInput.fromTrusted(
      emailAddress: 'emailaddress-${seed}',
      firstName: 'firstname-${seed}',
      lastName: 'lastname-${seed}',
      password: 'password-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      title: 'title-${seed}',
    );
  }

  static RegisterCustomerInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RegisterCustomerInput> list({int count = 10}) {
    return List<RegisterCustomerInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RegisterCustomerInputWireFixtures {
  RegisterCustomerInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RegisterCustomerInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('emailAddress'));
    maps.add(Map<String, Object?>.of(base)..['emailAddress'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['firstName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['lastName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['password'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['phoneNumber'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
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

/// Typed lenses over [RegisterCustomerInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RegisterCustomerInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RegisterCustomerInputLenses {
  const RegisterCustomerInputLenses();

  ZorphyLens<RegisterCustomerInput, String> get emailAddress =>
      const ZorphyLens<RegisterCustomerInput, String>(
        path: RegisterCustomerInput.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(RegisterCustomerInput root) =>
      root.emailAddress;

  static RegisterCustomerInput _setEmailAddress(
    RegisterCustomerInput root,
    String value,
  ) => root.copyWith(emailAddress: value);

  ZorphyLens<RegisterCustomerInput, String?> get firstName =>
      const ZorphyLens<RegisterCustomerInput, String?>(
        path: RegisterCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static String? _getFirstName(RegisterCustomerInput root) => root.firstName;

  static RegisterCustomerInput _setFirstName(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<RegisterCustomerInput, String?> get lastName =>
      const ZorphyLens<RegisterCustomerInput, String?>(
        path: RegisterCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static String? _getLastName(RegisterCustomerInput root) => root.lastName;

  static RegisterCustomerInput _setLastName(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<RegisterCustomerInput, String?> get password =>
      const ZorphyLens<RegisterCustomerInput, String?>(
        path: RegisterCustomerInput.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static String? _getPassword(RegisterCustomerInput root) => root.password;

  static RegisterCustomerInput _setPassword(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(password: value);

  ZorphyLens<RegisterCustomerInput, String?> get phoneNumber =>
      const ZorphyLens<RegisterCustomerInput, String?>(
        path: RegisterCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(RegisterCustomerInput root) =>
      root.phoneNumber;

  static RegisterCustomerInput _setPhoneNumber(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<RegisterCustomerInput, String?> get title =>
      const ZorphyLens<RegisterCustomerInput, String?>(
        path: RegisterCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(RegisterCustomerInput root) => root.title;

  static RegisterCustomerInput _setTitle(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}

/// Typed field descriptors over [RegisterCustomerInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RegisterCustomerInputFields.all`.
abstract final class RegisterCustomerInputFields {
  static const ZorphyField<RegisterCustomerInput, String> emailAddress =
      ZorphyField<RegisterCustomerInput, String>(
        name: 'emailAddress',
        jsonKey: 'emailAddress',
        pointer: RegisterCustomerInput.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static const ZorphyField<RegisterCustomerInput, String?> firstName =
      ZorphyField<RegisterCustomerInput, String?>(
        name: 'firstName',
        jsonKey: 'firstName',
        pointer: RegisterCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static const ZorphyField<RegisterCustomerInput, String?> lastName =
      ZorphyField<RegisterCustomerInput, String?>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: RegisterCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<RegisterCustomerInput, String?> password =
      ZorphyField<RegisterCustomerInput, String?>(
        name: 'password',
        jsonKey: 'password',
        pointer: RegisterCustomerInput.passwordPointer,
        get: _getPassword,
        set: _setPassword,
      );

  static const ZorphyField<RegisterCustomerInput, String?> phoneNumber =
      ZorphyField<RegisterCustomerInput, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: RegisterCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<RegisterCustomerInput, String?> title =
      ZorphyField<RegisterCustomerInput, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: RegisterCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static final List<ZorphyField<RegisterCustomerInput, Object?>> all =
      List.unmodifiable([
        emailAddress.asObject,
        firstName.asObject,
        lastName.asObject,
        password.asObject,
        phoneNumber.asObject,
        title.asObject,
      ]);

  static String _getEmailAddress(RegisterCustomerInput root) =>
      root.emailAddress;

  static RegisterCustomerInput _setEmailAddress(
    RegisterCustomerInput root,
    String value,
  ) => root.copyWith(emailAddress: value);

  static String? _getFirstName(RegisterCustomerInput root) => root.firstName;

  static RegisterCustomerInput _setFirstName(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(firstName: value);

  static String? _getLastName(RegisterCustomerInput root) => root.lastName;

  static RegisterCustomerInput _setLastName(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(lastName: value);

  static String? _getPassword(RegisterCustomerInput root) => root.password;

  static RegisterCustomerInput _setPassword(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(password: value);

  static String? _getPhoneNumber(RegisterCustomerInput root) =>
      root.phoneNumber;

  static RegisterCustomerInput _setPhoneNumber(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String? _getTitle(RegisterCustomerInput root) => root.title;

  static RegisterCustomerInput _setTitle(
    RegisterCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}

/// The reflection-free value descriptor for [RegisterCustomerInput] (arrrrny/zorphy#1167).
final class _RegisterCustomerInputDescriptor
    implements ZorphyValueDescriptor<RegisterCustomerInput> {
  const _RegisterCustomerInputDescriptor._();

  static final List<ZorphyDescriptorField<RegisterCustomerInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RegisterCustomerInput, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as String),
    )),
    (ZorphyDescriptorField<RegisterCustomerInput, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as String?),
    )),
    (ZorphyDescriptorField<RegisterCustomerInput, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as String?),
    )),
    (ZorphyDescriptorField<RegisterCustomerInput, Object?>(
      'password',
      (entity) => entity.password,
      (entity, value) => entity.copyWith(password: value as String?),
    )),
    (ZorphyDescriptorField<RegisterCustomerInput, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<RegisterCustomerInput, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RegisterCustomerInput.emailAddressPointer,
    RegisterCustomerInput.firstNamePointer,
    RegisterCustomerInput.lastNamePointer,
    RegisterCustomerInput.passwordPointer,
    RegisterCustomerInput.phoneNumberPointer,
    RegisterCustomerInput.titlePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RegisterCustomerInput.emailAddressPointer,
    RegisterCustomerInput.firstNamePointer,
    RegisterCustomerInput.lastNamePointer,
    RegisterCustomerInput.passwordPointer,
    RegisterCustomerInput.phoneNumberPointer,
    RegisterCustomerInput.titlePointer,
  ];

  String get typeName {
    return 'RegisterCustomerInput';
  }

  List<ZorphyDescriptorField<RegisterCustomerInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<RegisterCustomerInput, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as String),
      ),
      ZorphyDescriptorField<RegisterCustomerInput, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) => entity.copyWith(firstName: value as String?),
      ),
      ZorphyDescriptorField<RegisterCustomerInput, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as String?),
      ),
      ZorphyDescriptorField<RegisterCustomerInput, Object?>(
        'password',
        (entity) => entity.password,
        (entity, value) => entity.copyWith(password: value as String?),
      ),
      ZorphyDescriptorField<RegisterCustomerInput, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<RegisterCustomerInput, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(RegisterCustomerInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RegisterCustomerInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RegisterCustomerInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RegisterCustomerInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RegisterCustomerInput, Object?>?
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
