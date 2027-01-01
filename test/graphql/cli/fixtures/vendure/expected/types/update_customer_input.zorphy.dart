// dart format width=80
part of 'update_customer_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateCustomerInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerInput.fromTrusted({
    this.customFields,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.title,
  });

  final Object? customFields;

  final String? firstName;

  final String? lastName;

  final String? phoneNumber;

  final String? title;

  static const UpdateCustomerInputLenses lenses = UpdateCustomerInputLenses();

  static const ZorphyValueDescriptor<UpdateCustomerInput> descriptor =
      _UpdateCustomerInputDescriptor._();

  static const String customFieldsPointer = '/customFields';

  static const String firstNamePointer = '/firstName';

  static const String lastNamePointer = '/lastName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String titlePointer = '/title';

  UpdateCustomerInputCopyWith get copyWith =>
      _UpdateCustomerInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerInput &&
        this.customFields == other.customFields &&
        this.firstName == other.firstName &&
        this.lastName == other.lastName &&
        this.phoneNumber == other.phoneNumber &&
        this.title == other.title;
  }

  @override
  int get hashCode =>
      Object.hashAll([customFields, firstName, lastName, phoneNumber, title]);

  @override
  String toString() =>
      'UpdateCustomerInput(customFields: ${customFields}, firstName: ${firstName}, lastName: ${lastName}, phoneNumber: ${phoneNumber}, title: ${title})';

  static ZorphyBoundaryResult<UpdateCustomerInput> fromWire(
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
      return BoundaryErr<UpdateCustomerInput>(
        targetType: 'UpdateCustomerInput',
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
      return BoundaryErr<UpdateCustomerInput>(
        targetType: 'UpdateCustomerInput',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerInput>(
      UpdateCustomerInput.fromTrusted(
        customFields: _customFields,
        firstName: _firstName,
        lastName: _lastName,
        phoneNumber: _phoneNumber,
        title: _title,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerInput',
      );
    }
    final map = <String, Object?>{};
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    final _firstName = this.firstName;
    if (_firstName != null) {
      map['firstName'] = _firstName;
    }
    final _lastName = this.lastName;
    if (_lastName != null) {
      map['lastName'] = _lastName;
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

  static ZorphyBoundaryResult<UpdateCustomerInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      customFieldsPointer => ZorphyLens<UpdateCustomerInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      firstNamePointer => ZorphyLens<UpdateCustomerInput, Object?>(
        path: firstNamePointer,
        get: (root) => root.firstName,
        set: (root, value) => root.copyWith(firstName: value as String?),
      ),
      lastNamePointer => ZorphyLens<UpdateCustomerInput, Object?>(
        path: lastNamePointer,
        get: (root) => root.lastName,
        set: (root, value) => root.copyWith(lastName: value as String?),
      ),
      phoneNumberPointer => ZorphyLens<UpdateCustomerInput, Object?>(
        path: phoneNumberPointer,
        get: (root) => root.phoneNumber,
        set: (root, value) => root.copyWith(phoneNumber: value as String?),
      ),
      titlePointer => ZorphyLens<UpdateCustomerInput, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerInputCopyWith {
  UpdateCustomerInput call({
    Object? customFields = _sentinel,
    Object? firstName = _sentinel,
    Object? lastName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
  });
}

final class _UpdateCustomerInputCopyWith
    implements UpdateCustomerInputCopyWith {
  const _UpdateCustomerInputCopyWith(this._value);

  final UpdateCustomerInput _value;

  @override
  UpdateCustomerInput call({
    Object? customFields = _sentinel,
    Object? firstName = _sentinel,
    Object? lastName = _sentinel,
    Object? phoneNumber = _sentinel,
    Object? title = _sentinel,
  }) {
    _value;
    return UpdateCustomerInput.fromTrusted(
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      firstName: _zorphyCopyWithIdentical(firstName, _sentinel)
          ? _value.firstName
          : firstName as String?,
      lastName: _zorphyCopyWithIdentical(lastName, _sentinel)
          ? _value.lastName
          : lastName as String?,
      phoneNumber: _zorphyCopyWithIdentical(phoneNumber, _sentinel)
          ? _value.phoneNumber
          : phoneNumber as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
    );
  }
}

class UpdateCustomerInputMockData {
  UpdateCustomerInputMockData._();

  static UpdateCustomerInput single({int seed = 0, int depth = 0}) {
    return UpdateCustomerInput.fromTrusted(
      firstName: 'firstname-${seed}',
      lastName: 'lastname-${seed}',
      phoneNumber: 'phonenumber-${seed}',
      title: 'title-${seed}',
    );
  }

  static UpdateCustomerInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerInput> list({int count = 10}) {
    return List<UpdateCustomerInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerInputWireFixtures {
  UpdateCustomerInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['firstName'] = 12345);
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

/// Typed lenses over [UpdateCustomerInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerInputLenses {
  const UpdateCustomerInputLenses();

  ZorphyLens<UpdateCustomerInput, Object?> get customFields =>
      const ZorphyLens<UpdateCustomerInput, Object?>(
        path: UpdateCustomerInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(UpdateCustomerInput root) =>
      root.customFields;

  static UpdateCustomerInput _setCustomFields(
    UpdateCustomerInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<UpdateCustomerInput, String?> get firstName =>
      const ZorphyLens<UpdateCustomerInput, String?>(
        path: UpdateCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static String? _getFirstName(UpdateCustomerInput root) => root.firstName;

  static UpdateCustomerInput _setFirstName(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<UpdateCustomerInput, String?> get lastName =>
      const ZorphyLens<UpdateCustomerInput, String?>(
        path: UpdateCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static String? _getLastName(UpdateCustomerInput root) => root.lastName;

  static UpdateCustomerInput _setLastName(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<UpdateCustomerInput, String?> get phoneNumber =>
      const ZorphyLens<UpdateCustomerInput, String?>(
        path: UpdateCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(UpdateCustomerInput root) => root.phoneNumber;

  static UpdateCustomerInput _setPhoneNumber(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<UpdateCustomerInput, String?> get title =>
      const ZorphyLens<UpdateCustomerInput, String?>(
        path: UpdateCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(UpdateCustomerInput root) => root.title;

  static UpdateCustomerInput _setTitle(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}

/// Typed field descriptors over [UpdateCustomerInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerInputFields.all`.
abstract final class UpdateCustomerInputFields {
  static const ZorphyField<UpdateCustomerInput, Object?> customFields =
      ZorphyField<UpdateCustomerInput, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: UpdateCustomerInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<UpdateCustomerInput, String?> firstName =
      ZorphyField<UpdateCustomerInput, String?>(
        name: 'firstName',
        jsonKey: 'firstName',
        pointer: UpdateCustomerInput.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static const ZorphyField<UpdateCustomerInput, String?> lastName =
      ZorphyField<UpdateCustomerInput, String?>(
        name: 'lastName',
        jsonKey: 'lastName',
        pointer: UpdateCustomerInput.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static const ZorphyField<UpdateCustomerInput, String?> phoneNumber =
      ZorphyField<UpdateCustomerInput, String?>(
        name: 'phoneNumber',
        jsonKey: 'phoneNumber',
        pointer: UpdateCustomerInput.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static const ZorphyField<UpdateCustomerInput, String?> title =
      ZorphyField<UpdateCustomerInput, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: UpdateCustomerInput.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static final List<ZorphyField<UpdateCustomerInput, Object?>> all =
      List.unmodifiable([
        customFields.asObject,
        firstName.asObject,
        lastName.asObject,
        phoneNumber.asObject,
        title.asObject,
      ]);

  static Object? _getCustomFields(UpdateCustomerInput root) =>
      root.customFields;

  static UpdateCustomerInput _setCustomFields(
    UpdateCustomerInput root,
    Object? value,
  ) => root.copyWith(customFields: value);

  static String? _getFirstName(UpdateCustomerInput root) => root.firstName;

  static UpdateCustomerInput _setFirstName(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(firstName: value);

  static String? _getLastName(UpdateCustomerInput root) => root.lastName;

  static UpdateCustomerInput _setLastName(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(lastName: value);

  static String? _getPhoneNumber(UpdateCustomerInput root) => root.phoneNumber;

  static UpdateCustomerInput _setPhoneNumber(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String? _getTitle(UpdateCustomerInput root) => root.title;

  static UpdateCustomerInput _setTitle(
    UpdateCustomerInput root,
    String? value,
  ) => root.copyWith(title: value);
}

/// The reflection-free value descriptor for [UpdateCustomerInput] (arrrrny/zorphy#1167).
final class _UpdateCustomerInputDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerInput> {
  const _UpdateCustomerInputDescriptor._();

  static final List<ZorphyDescriptorField<UpdateCustomerInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerInput, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<UpdateCustomerInput, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as String?),
    )),
    (ZorphyDescriptorField<UpdateCustomerInput, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as String?),
    )),
    (ZorphyDescriptorField<UpdateCustomerInput, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<UpdateCustomerInput, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerInput.customFieldsPointer,
    UpdateCustomerInput.firstNamePointer,
    UpdateCustomerInput.lastNamePointer,
    UpdateCustomerInput.phoneNumberPointer,
    UpdateCustomerInput.titlePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerInput.customFieldsPointer,
    UpdateCustomerInput.firstNamePointer,
    UpdateCustomerInput.lastNamePointer,
    UpdateCustomerInput.phoneNumberPointer,
    UpdateCustomerInput.titlePointer,
  ];

  String get typeName {
    return 'UpdateCustomerInput';
  }

  List<ZorphyDescriptorField<UpdateCustomerInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerInput, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<UpdateCustomerInput, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) => entity.copyWith(firstName: value as String?),
      ),
      ZorphyDescriptorField<UpdateCustomerInput, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as String?),
      ),
      ZorphyDescriptorField<UpdateCustomerInput, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<UpdateCustomerInput, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerInput, Object?>?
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
