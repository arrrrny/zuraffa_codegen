// dart format width=80
part of 'get_active_customer_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetActiveCustomerData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveCustomerData.fromTrusted({this.activeCustomer});

  final GetActiveCustomerDataActiveCustomer? activeCustomer;

  static const GetActiveCustomerDataLenses lenses =
      GetActiveCustomerDataLenses();

  static const ZorphyValueDescriptor<GetActiveCustomerData> descriptor =
      _GetActiveCustomerDataDescriptor._();

  static const String activeCustomerPointer = '/activeCustomer';

  GetActiveCustomerDataCopyWith get copyWith =>
      _GetActiveCustomerDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveCustomerData &&
        this.activeCustomer == other.activeCustomer;
  }

  @override
  int get hashCode => Object.hashAll([activeCustomer]);

  @override
  String toString() =>
      'GetActiveCustomerData(activeCustomer: ${activeCustomer})';

  static ZorphyBoundaryResult<GetActiveCustomerData> fromWire(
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
      return BoundaryErr<GetActiveCustomerData>(
        targetType: 'GetActiveCustomerData',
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
        if (!<String>{'activeCustomer'}.contains(key)) {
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
    final Object? raw_activeCustomer = rawMap['activeCustomer'];
    GetActiveCustomerDataActiveCustomer? _activeCustomer;
    if (raw_activeCustomer != null) {
      final map_activeCustomer = _boundaryObject(
        raw_activeCustomer,
        activeCustomerPointer,
        violations,
      );
      if (map_activeCustomer != null) {
        GetActiveCustomerDataActiveCustomer.fromWire(
          map_activeCustomer,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _activeCustomer = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, activeCustomerPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveCustomerData>(
        targetType: 'GetActiveCustomerData',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveCustomerData>(
      GetActiveCustomerData.fromTrusted(activeCustomer: _activeCustomer),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveCustomerData',
      );
    }
    final map = <String, Object?>{};
    final _activeCustomer = this.activeCustomer;
    if (_activeCustomer != null) {
      map['activeCustomer'] = _activeCustomer.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<GetActiveCustomerData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveCustomerData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveCustomerData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveCustomerData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/activeCustomer/')) {
        final nested = GetActiveCustomerDataActiveCustomer.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<GetActiveCustomerData, Object?>(
          path: activeCustomerPointer + nested.path,
          get: (root) {
            final activeCustomer = root.activeCustomer;
            return activeCustomer == null ? null : nested.get(activeCustomer);
          },
          set: (root, value) {
            final activeCustomer = root.activeCustomer;
            if (activeCustomer == null) return root;
            if (value == null) return root;
            return root.copyWith(
              activeCustomer: nested.set(activeCustomer, value),
            );
          },
        );
      }
    }
    return switch (pointer) {
      activeCustomerPointer => ZorphyLens<GetActiveCustomerData, Object?>(
        path: activeCustomerPointer,
        get: (root) => root.activeCustomer,
        set: (root, value) => root.copyWith(
          activeCustomer: value as GetActiveCustomerDataActiveCustomer?,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetActiveCustomerDataCopyWith {
  GetActiveCustomerData call({Object? activeCustomer = _sentinel});
}

final class _GetActiveCustomerDataCopyWith
    implements GetActiveCustomerDataCopyWith {
  const _GetActiveCustomerDataCopyWith(this._value);

  final GetActiveCustomerData _value;

  @override
  GetActiveCustomerData call({Object? activeCustomer = _sentinel}) {
    _value;
    return GetActiveCustomerData.fromTrusted(
      activeCustomer: _zorphyCopyWithIdentical(activeCustomer, _sentinel)
          ? _value.activeCustomer
          : activeCustomer as GetActiveCustomerDataActiveCustomer?,
    );
  }
}

class GetActiveCustomerDataMockData {
  GetActiveCustomerDataMockData._();

  static GetActiveCustomerData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveCustomerDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveCustomerData.fromTrusted(
      activeCustomer: GetActiveCustomerDataActiveCustomerMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetActiveCustomerData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveCustomerData> list({int count = 10}) {
    return List<GetActiveCustomerData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetActiveCustomerDataWireFixtures {
  GetActiveCustomerDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveCustomerDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
    return maps;
  }
}

final class GetActiveCustomerDataActiveCustomer
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveCustomerDataActiveCustomer.fromTrusted({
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

  static const GetActiveCustomerDataActiveCustomerLenses lenses =
      GetActiveCustomerDataActiveCustomerLenses();

  static const ZorphyValueDescriptor<GetActiveCustomerDataActiveCustomer>
  descriptor = _GetActiveCustomerDataActiveCustomerDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String titlePointer = '/title';

  static const String firstNamePointer = '/firstName';

  static const String lastNamePointer = '/lastName';

  static const String phoneNumberPointer = '/phoneNumber';

  static const String emailAddressPointer = '/emailAddress';

  GetActiveCustomerDataActiveCustomerCopyWith get copyWith =>
      _GetActiveCustomerDataActiveCustomerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveCustomerDataActiveCustomer &&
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
      'GetActiveCustomerDataActiveCustomer(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, title: ${title}, firstName: ${firstName}, lastName: ${lastName}, phoneNumber: ${phoneNumber}, emailAddress: ${emailAddress})';

  static ZorphyBoundaryResult<GetActiveCustomerDataActiveCustomer> fromWire(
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
      return BoundaryErr<GetActiveCustomerDataActiveCustomer>(
        targetType: 'GetActiveCustomerDataActiveCustomer',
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
      return BoundaryErr<GetActiveCustomerDataActiveCustomer>(
        targetType: 'GetActiveCustomerDataActiveCustomer',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveCustomerDataActiveCustomer>(
      GetActiveCustomerDataActiveCustomer.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveCustomerDataActiveCustomer',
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

  static ZorphyBoundaryResult<GetActiveCustomerDataActiveCustomer> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveCustomerDataActiveCustomer.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveCustomerDataActiveCustomer].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      titlePointer => ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      firstNamePointer =>
        ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
          path: firstNamePointer,
          get: (root) => root.firstName,
          set: (root, value) => root.copyWith(firstName: value as String),
        ),
      lastNamePointer =>
        ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
          path: lastNamePointer,
          get: (root) => root.lastName,
          set: (root, value) => root.copyWith(lastName: value as String),
        ),
      phoneNumberPointer =>
        ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
          path: phoneNumberPointer,
          get: (root) => root.phoneNumber,
          set: (root, value) => root.copyWith(phoneNumber: value as String?),
        ),
      emailAddressPointer =>
        ZorphyLens<GetActiveCustomerDataActiveCustomer, Object?>(
          path: emailAddressPointer,
          get: (root) => root.emailAddress,
          set: (root, value) => root.copyWith(emailAddress: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveCustomerDataActiveCustomerCopyWith {
  GetActiveCustomerDataActiveCustomer call({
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

final class _GetActiveCustomerDataActiveCustomerCopyWith
    implements GetActiveCustomerDataActiveCustomerCopyWith {
  const _GetActiveCustomerDataActiveCustomerCopyWith(this._value);

  final GetActiveCustomerDataActiveCustomer _value;

  @override
  GetActiveCustomerDataActiveCustomer call({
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
    return GetActiveCustomerDataActiveCustomer.fromTrusted(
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

class GetActiveCustomerDataActiveCustomerMockData {
  GetActiveCustomerDataActiveCustomerMockData._();

  static GetActiveCustomerDataActiveCustomer single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetActiveCustomerDataActiveCustomer.fromTrusted(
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

  static GetActiveCustomerDataActiveCustomer? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveCustomerDataActiveCustomer> list({int count = 10}) {
    return List<GetActiveCustomerDataActiveCustomer>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetActiveCustomerDataActiveCustomerWireFixtures {
  GetActiveCustomerDataActiveCustomerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveCustomerDataActiveCustomerMockData.single(seed: seed)
        .toWire();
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

/// Typed lenses over [GetActiveCustomerData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveCustomerData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveCustomerDataLenses {
  const GetActiveCustomerDataLenses();

  ZorphyLens<GetActiveCustomerData, GetActiveCustomerDataActiveCustomer?>
  get activeCustomer =>
      const ZorphyLens<
        GetActiveCustomerData,
        GetActiveCustomerDataActiveCustomer?
      >(
        path: GetActiveCustomerData.activeCustomerPointer,
        get: _getActiveCustomer,
        set: _setActiveCustomer,
      );

  static GetActiveCustomerDataActiveCustomer? _getActiveCustomer(
    GetActiveCustomerData root,
  ) => root.activeCustomer;

  static GetActiveCustomerData _setActiveCustomer(
    GetActiveCustomerData root,
    GetActiveCustomerDataActiveCustomer? value,
  ) => root.copyWith(activeCustomer: value);
}

/// Typed lenses over [GetActiveCustomerDataActiveCustomer] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveCustomerDataActiveCustomer.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveCustomerDataActiveCustomerLenses {
  const GetActiveCustomerDataActiveCustomerLenses();

  ZorphyLens<GetActiveCustomerDataActiveCustomer, String> get id =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, String>(
        path: GetActiveCustomerDataActiveCustomer.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetActiveCustomerDataActiveCustomer root) => root.id;

  static GetActiveCustomerDataActiveCustomer _setId(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveCustomerDataActiveCustomer, DateTime> get createdAt =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, DateTime>(
        path: GetActiveCustomerDataActiveCustomer.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetActiveCustomerDataActiveCustomer root) =>
      root.createdAt;

  static GetActiveCustomerDataActiveCustomer _setCreatedAt(
    GetActiveCustomerDataActiveCustomer root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveCustomerDataActiveCustomer, DateTime> get updatedAt =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, DateTime>(
        path: GetActiveCustomerDataActiveCustomer.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetActiveCustomerDataActiveCustomer root) =>
      root.updatedAt;

  static GetActiveCustomerDataActiveCustomer _setUpdatedAt(
    GetActiveCustomerDataActiveCustomer root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetActiveCustomerDataActiveCustomer, String?> get title =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, String?>(
        path: GetActiveCustomerDataActiveCustomer.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(GetActiveCustomerDataActiveCustomer root) =>
      root.title;

  static GetActiveCustomerDataActiveCustomer _setTitle(
    GetActiveCustomerDataActiveCustomer root,
    String? value,
  ) => root.copyWith(title: value);

  ZorphyLens<GetActiveCustomerDataActiveCustomer, String> get firstName =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, String>(
        path: GetActiveCustomerDataActiveCustomer.firstNamePointer,
        get: _getFirstName,
        set: _setFirstName,
      );

  static String _getFirstName(GetActiveCustomerDataActiveCustomer root) =>
      root.firstName;

  static GetActiveCustomerDataActiveCustomer _setFirstName(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(firstName: value);

  ZorphyLens<GetActiveCustomerDataActiveCustomer, String> get lastName =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, String>(
        path: GetActiveCustomerDataActiveCustomer.lastNamePointer,
        get: _getLastName,
        set: _setLastName,
      );

  static String _getLastName(GetActiveCustomerDataActiveCustomer root) =>
      root.lastName;

  static GetActiveCustomerDataActiveCustomer _setLastName(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(lastName: value);

  ZorphyLens<GetActiveCustomerDataActiveCustomer, String?> get phoneNumber =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, String?>(
        path: GetActiveCustomerDataActiveCustomer.phoneNumberPointer,
        get: _getPhoneNumber,
        set: _setPhoneNumber,
      );

  static String? _getPhoneNumber(GetActiveCustomerDataActiveCustomer root) =>
      root.phoneNumber;

  static GetActiveCustomerDataActiveCustomer _setPhoneNumber(
    GetActiveCustomerDataActiveCustomer root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  ZorphyLens<GetActiveCustomerDataActiveCustomer, String> get emailAddress =>
      const ZorphyLens<GetActiveCustomerDataActiveCustomer, String>(
        path: GetActiveCustomerDataActiveCustomer.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(GetActiveCustomerDataActiveCustomer root) =>
      root.emailAddress;

  static GetActiveCustomerDataActiveCustomer _setEmailAddress(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// Typed field descriptors over [GetActiveCustomerData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveCustomerDataFields.all`.
abstract final class GetActiveCustomerDataFields {
  static const ZorphyField<
    GetActiveCustomerData,
    GetActiveCustomerDataActiveCustomer?
  >
  activeCustomer =
      ZorphyField<GetActiveCustomerData, GetActiveCustomerDataActiveCustomer?>(
        name: 'activeCustomer',
        jsonKey: 'activeCustomer',
        pointer: GetActiveCustomerData.activeCustomerPointer,
        get: _getActiveCustomer,
        set: _setActiveCustomer,
      );

  static final List<ZorphyField<GetActiveCustomerData, Object?>> all =
      List.unmodifiable([activeCustomer.asObject]);

  static GetActiveCustomerDataActiveCustomer? _getActiveCustomer(
    GetActiveCustomerData root,
  ) => root.activeCustomer;

  static GetActiveCustomerData _setActiveCustomer(
    GetActiveCustomerData root,
    GetActiveCustomerDataActiveCustomer? value,
  ) => root.copyWith(activeCustomer: value);
}

/// Typed field descriptors over [GetActiveCustomerDataActiveCustomer] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveCustomerDataActiveCustomerFields.all`.
abstract final class GetActiveCustomerDataActiveCustomerFields {
  static const ZorphyField<GetActiveCustomerDataActiveCustomer, String> id =
      ZorphyField<GetActiveCustomerDataActiveCustomer, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveCustomerDataActiveCustomer.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetActiveCustomerDataActiveCustomer, DateTime>
  createdAt = ZorphyField<GetActiveCustomerDataActiveCustomer, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetActiveCustomerDataActiveCustomer.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetActiveCustomerDataActiveCustomer, DateTime>
  updatedAt = ZorphyField<GetActiveCustomerDataActiveCustomer, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetActiveCustomerDataActiveCustomer.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetActiveCustomerDataActiveCustomer, String?> title =
      ZorphyField<GetActiveCustomerDataActiveCustomer, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: GetActiveCustomerDataActiveCustomer.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<GetActiveCustomerDataActiveCustomer, String>
  firstName = ZorphyField<GetActiveCustomerDataActiveCustomer, String>(
    name: 'firstName',
    jsonKey: 'firstName',
    pointer: GetActiveCustomerDataActiveCustomer.firstNamePointer,
    get: _getFirstName,
    set: _setFirstName,
  );

  static const ZorphyField<GetActiveCustomerDataActiveCustomer, String>
  lastName = ZorphyField<GetActiveCustomerDataActiveCustomer, String>(
    name: 'lastName',
    jsonKey: 'lastName',
    pointer: GetActiveCustomerDataActiveCustomer.lastNamePointer,
    get: _getLastName,
    set: _setLastName,
  );

  static const ZorphyField<GetActiveCustomerDataActiveCustomer, String?>
  phoneNumber = ZorphyField<GetActiveCustomerDataActiveCustomer, String?>(
    name: 'phoneNumber',
    jsonKey: 'phoneNumber',
    pointer: GetActiveCustomerDataActiveCustomer.phoneNumberPointer,
    get: _getPhoneNumber,
    set: _setPhoneNumber,
  );

  static const ZorphyField<GetActiveCustomerDataActiveCustomer, String>
  emailAddress = ZorphyField<GetActiveCustomerDataActiveCustomer, String>(
    name: 'emailAddress',
    jsonKey: 'emailAddress',
    pointer: GetActiveCustomerDataActiveCustomer.emailAddressPointer,
    get: _getEmailAddress,
    set: _setEmailAddress,
  );

  static final List<ZorphyField<GetActiveCustomerDataActiveCustomer, Object?>>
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

  static String _getId(GetActiveCustomerDataActiveCustomer root) => root.id;

  static GetActiveCustomerDataActiveCustomer _setId(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetActiveCustomerDataActiveCustomer root) =>
      root.createdAt;

  static GetActiveCustomerDataActiveCustomer _setCreatedAt(
    GetActiveCustomerDataActiveCustomer root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetActiveCustomerDataActiveCustomer root) =>
      root.updatedAt;

  static GetActiveCustomerDataActiveCustomer _setUpdatedAt(
    GetActiveCustomerDataActiveCustomer root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String? _getTitle(GetActiveCustomerDataActiveCustomer root) =>
      root.title;

  static GetActiveCustomerDataActiveCustomer _setTitle(
    GetActiveCustomerDataActiveCustomer root,
    String? value,
  ) => root.copyWith(title: value);

  static String _getFirstName(GetActiveCustomerDataActiveCustomer root) =>
      root.firstName;

  static GetActiveCustomerDataActiveCustomer _setFirstName(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(firstName: value);

  static String _getLastName(GetActiveCustomerDataActiveCustomer root) =>
      root.lastName;

  static GetActiveCustomerDataActiveCustomer _setLastName(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(lastName: value);

  static String? _getPhoneNumber(GetActiveCustomerDataActiveCustomer root) =>
      root.phoneNumber;

  static GetActiveCustomerDataActiveCustomer _setPhoneNumber(
    GetActiveCustomerDataActiveCustomer root,
    String? value,
  ) => root.copyWith(phoneNumber: value);

  static String _getEmailAddress(GetActiveCustomerDataActiveCustomer root) =>
      root.emailAddress;

  static GetActiveCustomerDataActiveCustomer _setEmailAddress(
    GetActiveCustomerDataActiveCustomer root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// The reflection-free value descriptor for [GetActiveCustomerData] (arrrrny/zorphy#1167).
final class _GetActiveCustomerDataDescriptor
    implements ZorphyValueDescriptor<GetActiveCustomerData> {
  const _GetActiveCustomerDataDescriptor._();

  static final List<ZorphyDescriptorField<GetActiveCustomerData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'id',
      (entity) =>
          entity.activeCustomer != null ? entity.activeCustomer!.id : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                id: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'createdAt',
      (entity) => entity.activeCustomer != null
          ? entity.activeCustomer!.createdAt
          : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                createdAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'updatedAt',
      (entity) => entity.activeCustomer != null
          ? entity.activeCustomer!.updatedAt
          : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                updatedAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'title',
      (entity) =>
          entity.activeCustomer != null ? entity.activeCustomer!.title : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                title: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'firstName',
      (entity) => entity.activeCustomer != null
          ? entity.activeCustomer!.firstName
          : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                firstName: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'lastName',
      (entity) => entity.activeCustomer != null
          ? entity.activeCustomer!.lastName
          : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                lastName: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'phoneNumber',
      (entity) => entity.activeCustomer != null
          ? entity.activeCustomer!.phoneNumber
          : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                phoneNumber: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveCustomerData, Object?>(
      'emailAddress',
      (entity) => entity.activeCustomer != null
          ? entity.activeCustomer!.emailAddress
          : null,
      (entity, value) => entity.activeCustomer != null
          ? entity.copyWith(
              activeCustomer: entity.activeCustomer!.copyWith(
                emailAddress: value as String,
              ),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/activeCustomer/id',
    '/activeCustomer/createdAt',
    '/activeCustomer/updatedAt',
    '/activeCustomer/title',
    '/activeCustomer/firstName',
    '/activeCustomer/lastName',
    '/activeCustomer/phoneNumber',
    '/activeCustomer/emailAddress',
  ];

  static final List<String> _descriptorWirePointers = [
    '/activeCustomer/id',
    '/activeCustomer/createdAt',
    '/activeCustomer/updatedAt',
    '/activeCustomer/title',
    '/activeCustomer/firstName',
    '/activeCustomer/lastName',
    '/activeCustomer/phoneNumber',
    '/activeCustomer/emailAddress',
  ];

  String get typeName {
    return 'GetActiveCustomerData';
  }

  List<ZorphyDescriptorField<GetActiveCustomerData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetActiveCustomerData, Object?>(
        'activeCustomer',
        (entity) => entity.activeCustomer,
        (entity, value) => entity.copyWith(
          activeCustomer: value as GetActiveCustomerDataActiveCustomer?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveCustomerData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveCustomerData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveCustomerData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetActiveCustomerData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetActiveCustomerData, Object?>?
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

/// The reflection-free value descriptor for [GetActiveCustomerDataActiveCustomer] (arrrrny/zorphy#1167).
final class _GetActiveCustomerDataActiveCustomerDescriptor
    implements ZorphyValueDescriptor<GetActiveCustomerDataActiveCustomer> {
  const _GetActiveCustomerDataActiveCustomerDescriptor._();

  static final List<
    ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'title',
      (entity) => entity.title,
      (entity, value) => entity.copyWith(title: value as String?),
    )),
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'firstName',
      (entity) => entity.firstName,
      (entity, value) => entity.copyWith(firstName: value as String),
    )),
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'lastName',
      (entity) => entity.lastName,
      (entity, value) => entity.copyWith(lastName: value as String),
    )),
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'phoneNumber',
      (entity) => entity.phoneNumber,
      (entity, value) => entity.copyWith(phoneNumber: value as String?),
    )),
    (ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveCustomerDataActiveCustomer.idPointer,
    GetActiveCustomerDataActiveCustomer.createdAtPointer,
    GetActiveCustomerDataActiveCustomer.updatedAtPointer,
    GetActiveCustomerDataActiveCustomer.titlePointer,
    GetActiveCustomerDataActiveCustomer.firstNamePointer,
    GetActiveCustomerDataActiveCustomer.lastNamePointer,
    GetActiveCustomerDataActiveCustomer.phoneNumberPointer,
    GetActiveCustomerDataActiveCustomer.emailAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveCustomerDataActiveCustomer.idPointer,
    GetActiveCustomerDataActiveCustomer.createdAtPointer,
    GetActiveCustomerDataActiveCustomer.updatedAtPointer,
    GetActiveCustomerDataActiveCustomer.titlePointer,
    GetActiveCustomerDataActiveCustomer.firstNamePointer,
    GetActiveCustomerDataActiveCustomer.lastNamePointer,
    GetActiveCustomerDataActiveCustomer.phoneNumberPointer,
    GetActiveCustomerDataActiveCustomer.emailAddressPointer,
  ];

  String get typeName {
    return 'GetActiveCustomerDataActiveCustomer';
  }

  List<ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String?),
      ),
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'firstName',
        (entity) => entity.firstName,
        (entity, value) => entity.copyWith(firstName: value as String),
      ),
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'lastName',
        (entity) => entity.lastName,
        (entity, value) => entity.copyWith(lastName: value as String),
      ),
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'phoneNumber',
        (entity) => entity.phoneNumber,
        (entity, value) => entity.copyWith(phoneNumber: value as String?),
      ),
      ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveCustomerDataActiveCustomer entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveCustomerDataActiveCustomer> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveCustomerDataActiveCustomer.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetActiveCustomerDataActiveCustomer, Object?>?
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
