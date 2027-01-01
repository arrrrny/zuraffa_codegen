// dart format width=80
part of 'create_customer_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CreateCustomerInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CreateCustomerInput.fromTrusted({
    this.customFields,
    required this.emailAddress,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.title,
  });

  final Object? customFields;

  final String emailAddress;

  final String firstName;

  final String lastName;

  final String? phoneNumber;

  final String? title;

  static const CreateCustomerInputLenses lenses = CreateCustomerInputLenses();

  static const ZorphyValueDescriptor<CreateCustomerInput> descriptor =
      _CreateCustomerInputDescriptor._();

  static const String customFieldsPointer = '/customFields';

  static const String emailAddressPointer = '/emailAddress';

  static const String firstNamePointer = '/firstName';

  static const String lastNamePointer = '/lastName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String titlePointer = '/title';

  CreateCustomerInputCopyWith get copyWith =>
      _CreateCustomerInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateCustomerInput &&
        this.customFields == other.customFields &&
        this.emailAddress == other.emailAddress &&
        this.firstName == other.firstName &&
        this.lastName == other.lastName &&
        this.phoneNumber == other.phoneNumber &&
        this.title == other.title;
  }

  @override
  int get hashCode => Object.hashAll([
    customFields,
    emailAddress,
    firstName,
    lastName,
    phoneNumber,
    title,
  ]);

  @override
  String toString() =>
      'CreateCustomerInput(customFields: ${customFields}, emailAddress: ${emailAddress}, firstName: ${firstName}, lastName: ${lastName}, phoneNumber: ${phoneNumber}, title: ${title})';

  static ZorphyBoundaryResult<CreateCustomerInput> fromWire(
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
      return BoundaryErr<CreateCustomerInput>(
        targetType: 'CreateCustomerInput',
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
          'customFields',
          'emailAddress',
          'firstName',
          'lastName',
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
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_emailAddress = rawMap['emailAddress'];
    final String? _emailAddress = _boundaryAs<String>(
      raw_emailAddress,
      emailAddressPointer,
      violations,
    );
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
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CreateCustomerInput>(
        targetType: 'CreateCustomerInput',
        violations: violations,
      );
    }
    return BoundaryOk<CreateCustomerInput>(
      CreateCustomerInput.fromTrusted(
        customFields: _customFields,
        emailAddress: _emailAddress!,
        firstName: _firstName!,
        lastName: _lastName!,
        phoneNumber: _phoneNumber,
        title: _title,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CreateCustomerInput',
      );
    }
    final map = <String, Object?>{};
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['emailAddress'] = this.emailAddress;
    map['firstName'] = this.firstName;
    map['lastName'] = this.lastName;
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

  static ZorphyBoundaryResult<CreateCustomerInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return CreateCustomerInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateCustomerInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CreateCustomerInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      customFieldsPointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      emailAddressPointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: emailAddressPointer,
        get: (root) => root.emailAddress,
        set: (root, value) => root.copyWith(emailAddress: value as String),
      ),
      firstNamePointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) => root.copyWith(firstName: value as String),
      ),
      lastNamePointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) => root.copyWith(lastName: value as String),
      ),
      phoneNumberPointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      titlePointer => ZorphyLens<CreateCustomerInput, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CreateCustomerInputCopyWith {
  CreateCustomerInput call({
    Object? customFields = _sentinel,
    String? emailAddress,
    String? firstName,
    String? lastName,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
  });
}

final class _CreateCustomerInputCopyWith
    implements CreateCustomerInputCopyWith {
  const _CreateCustomerInputCopyWith(this._value);

  final CreateCustomerInput _value;

  @override
  CreateCustomerInput call({
    Object? customFields = _sentinel,
    Object? emailAddress,
    Object? firstName,
    Object? lastName,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
  }) {
    _value;
    return CreateCustomerInput.fromTrusted(
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      emailAddress: emailAddress == null
          ? _value.emailAddress
          : emailAddress as String,
      firstName: firstName == null ? _value.firstName : firstName as String,
      lastName: lastName == null ? _value.lastName : lastName as String,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
    );
  }
}

class CreateCustomerInputMockData {
  CreateCustomerInputMockData._();

  static CreateCustomerInput single({int seed = 0, int depth = 0}) {
    return CreateCustomerInput.fromTrusted(
      emailAddress: 'emailaddress-${seed}',
      firstName: 'firstname-${seed}',
      lastName: 'lastname-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      title: 'title-${seed}',
    );
  }

  static CreateCustomerInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateCustomerInput> list({int count = 10}) {
    return List<CreateCustomerInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CreateCustomerInputWireFixtures {
  CreateCustomerInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateCustomerInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('emailAddress'));
    maps.add(Map<String, Object?>.of(base)..['emailAddress'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('firstName'));
    maps.add(Map<String, Object?>.of(base)..['firstName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('lastName'));
    maps.add(Map<String, Object?>.of(base)..['lastName'] = 12345);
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

/// Typed lenses over [CreateCustomerInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateCustomerInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateCustomerInputLenses {
  const CreateCustomerInputLenses();

  ZorphyLens<CreateCustomerInput, Object?> get customFields =>
      const ZorphyLens<CreateCustomerInput, Object?>(
        path: CreateCustomerInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(CreateCustomerInput root) =>
      root.customFields;

  static CreateCustomerInput _setCustomFields(
    CreateCustomerInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<CreateCustomerInput, String> get emailAddress =>
      const ZorphyLens<CreateCustomerInput, String>(
        path: CreateCustomerInput.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(CreateCustomerInput root) => root.emailAddress;

  static CreateCustomerInput _setEmailAddress(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(emailAddress: value);

  ZorphyLens<CreateCustomerInput, String> get firstName =>
      const ZorphyLens<CreateCustomerInput, String>(
        path: CreateCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static String _getFirstName(CreateCustomerInput root) => root.firstName;

  static CreateCustomerInput _setFirstName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<CreateCustomerInput, String> get lastName =>
      const ZorphyLens<CreateCustomerInput, String>(
        path: CreateCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static String _getLastName(CreateCustomerInput root) => root.lastName;

  static CreateCustomerInput _setLastName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<CreateCustomerInput, String?> get phoneNumber =>
      const ZorphyLens<CreateCustomerInput, String?>(
        path: CreateCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(CreateCustomerInput root) => root.phoneNumber;

  static CreateCustomerInput _setPhoneNumber(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<CreateCustomerInput, String?> get title =>
      const ZorphyLens<CreateCustomerInput, String?>(
        path: CreateCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(CreateCustomerInput root) => root.title;

  static CreateCustomerInput _setTitle(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}

/// Typed field descriptors over [CreateCustomerInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CreateCustomerInputFields.all`.
abstract final class CreateCustomerInputFields {
  static const ZorphyField<CreateCustomerInput, Object?> customFields =
      ZorphyField<CreateCustomerInput, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: CreateCustomerInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<CreateCustomerInput, String> emailAddress =
      ZorphyField<CreateCustomerInput, String>(
        name: 'emailAddress',
        jsonKey: 'emailAddress',
        pointer: CreateCustomerInput.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static const ZorphyField<CreateCustomerInput, String> firstName =
      ZorphyField<CreateCustomerInput, String>(
        name: 'firstName',
        jsonKey: 'firstName',
        pointer: CreateCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static const ZorphyField<CreateCustomerInput, String> lastName =
      ZorphyField<CreateCustomerInput, String>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: CreateCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<CreateCustomerInput, String?> phoneNumber =
      ZorphyField<CreateCustomerInput, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: CreateCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<CreateCustomerInput, String?> title =
      ZorphyField<CreateCustomerInput, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: CreateCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static final List<ZorphyField<CreateCustomerInput, Object?>> all =
      List.unmodifiable([
        customFields.asObject,
        emailAddress.asObject,
        firstName.asObject,
        lastName.asObject,
        phoneNumber.asObject,
        title.asObject,
      ]);

  static Object? _getCustomFields(CreateCustomerInput root) =>
      root.customFields;

  static CreateCustomerInput _setCustomFields(
    CreateCustomerInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  static String _getEmailAddress(CreateCustomerInput root) => root.emailAddress;

  static CreateCustomerInput _setEmailAddress(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(emailAddress: value);

  static String _getFirstName(CreateCustomerInput root) => root.firstName;

  static CreateCustomerInput _setFirstName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(firstName: value);

  static String _getLastName(CreateCustomerInput root) => root.lastName;

  static CreateCustomerInput _setLastName(
    CreateCustomerInput root,
    String value,
  ) => root.copyWith(lastName: value);

  static String? _getPhoneNumber(CreateCustomerInput root) => root.phoneNumber;

  static CreateCustomerInput _setPhoneNumber(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String? _getTitle(CreateCustomerInput root) => root.title;

  static CreateCustomerInput _setTitle(
    CreateCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}

/// The reflection-free value descriptor for [CreateCustomerInput] (arrrrny/zorphy#1167).
final class _CreateCustomerInputDescriptor
    implements ZorphyValueDescriptor<CreateCustomerInput> {
  const _CreateCustomerInputDescriptor._();

  static final List<ZorphyDescriptorField<CreateCustomerInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CreateCustomerInput, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<CreateCustomerInput, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as String),
    )),
    (ZorphyDescriptorField<CreateCustomerInput, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as String),
    )),
    (ZorphyDescriptorField<CreateCustomerInput, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as String),
    )),
    (ZorphyDescriptorField<CreateCustomerInput, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<CreateCustomerInput, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CreateCustomerInput.customFieldsPointer,
    CreateCustomerInput.emailAddressPointer,
    CreateCustomerInput.firstNamePointer,
    CreateCustomerInput.lastNamePointer,
    CreateCustomerInput.phoneNumberPointer,
    CreateCustomerInput.titlePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CreateCustomerInput.customFieldsPointer,
    CreateCustomerInput.emailAddressPointer,
    CreateCustomerInput.firstNamePointer,
    CreateCustomerInput.lastNamePointer,
    CreateCustomerInput.phoneNumberPointer,
    CreateCustomerInput.titlePointer,
  ];

  String get typeName {
    return 'CreateCustomerInput';
  }

  List<ZorphyDescriptorField<CreateCustomerInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<CreateCustomerInput, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<CreateCustomerInput, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as String),
      ),
      ZorphyDescriptorField<CreateCustomerInput, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) => entity.copyWith(firstName: value as String),
      ),
      ZorphyDescriptorField<CreateCustomerInput, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as String),
      ),
      ZorphyDescriptorField<CreateCustomerInput, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<CreateCustomerInput, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(CreateCustomerInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CreateCustomerInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CreateCustomerInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CreateCustomerInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CreateCustomerInput, Object?>?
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
