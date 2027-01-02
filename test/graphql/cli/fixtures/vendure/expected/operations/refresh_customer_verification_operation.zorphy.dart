// dart format width=80
part of 'refresh_customer_verification_operation.dart';

// ignore_for_file: type=lint
final class RefreshCustomerVerificationVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RefreshCustomerVerificationVariables.fromTrusted({
    required this.emailAddress,
  });

  final String emailAddress;

  static const RefreshCustomerVerificationVariablesLenses lenses =
      RefreshCustomerVerificationVariablesLenses();

  static const ZorphyValueDescriptor<RefreshCustomerVerificationVariables>
  descriptor = _RefreshCustomerVerificationVariablesDescriptor._();

  static const String emailAddressPointer = '/emailAddress';

  RefreshCustomerVerificationVariablesCopyWith get copyWith =>
      _RefreshCustomerVerificationVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RefreshCustomerVerificationVariables &&
        this.emailAddress == other.emailAddress;
  }

  @override
  int get hashCode => Object.hashAll([emailAddress]);

  @override
  String toString() =>
      'RefreshCustomerVerificationVariables(emailAddress: ${emailAddress})';

  static ZorphyBoundaryResult<RefreshCustomerVerificationVariables> fromWire(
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
      return BoundaryErr<RefreshCustomerVerificationVariables>(
        targetType: 'RefreshCustomerVerificationVariables',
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
        if (!<String>{'emailAddress'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<RefreshCustomerVerificationVariables>(
        targetType: 'RefreshCustomerVerificationVariables',
        violations: violations,
      );
    }
    return BoundaryOk<RefreshCustomerVerificationVariables>(
      RefreshCustomerVerificationVariables.fromTrusted(
        emailAddress: _emailAddress!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RefreshCustomerVerificationVariables',
      );
    }
    final map = <String, Object?>{};
    map['emailAddress'] = this.emailAddress;
    return map;
  }

  static ZorphyBoundaryResult<RefreshCustomerVerificationVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return RefreshCustomerVerificationVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RefreshCustomerVerificationVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RefreshCustomerVerificationVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      emailAddressPointer =>
        ZorphyLens<RefreshCustomerVerificationVariables, Object?>(
          path: emailAddressPointer,
          get: (root) => root.emailAddress,
          set: (root, value) => root.copyWith(emailAddress: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class RefreshCustomerVerificationVariablesCopyWith {
  RefreshCustomerVerificationVariables call({String? emailAddress});
}

final class _RefreshCustomerVerificationVariablesCopyWith
    implements RefreshCustomerVerificationVariablesCopyWith {
  const _RefreshCustomerVerificationVariablesCopyWith(this._value);

  final RefreshCustomerVerificationVariables _value;

  @override
  RefreshCustomerVerificationVariables call({Object? emailAddress}) {
    _value;
    return RefreshCustomerVerificationVariables.fromTrusted(
      emailAddress: emailAddress == null
          ? _value.emailAddress
          : emailAddress as String,
    );
  }
}

class RefreshCustomerVerificationVariablesMockData {
  RefreshCustomerVerificationVariablesMockData._();

  static RefreshCustomerVerificationVariables single({
    int seed = 0,
    int depth = 0,
  }) {
    return RefreshCustomerVerificationVariables.fromTrusted(
      emailAddress: 'emailaddress-${seed}',
    );
  }

  static RefreshCustomerVerificationVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RefreshCustomerVerificationVariables> list({int count = 10}) {
    return List<RefreshCustomerVerificationVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RefreshCustomerVerificationVariablesWireFixtures {
  RefreshCustomerVerificationVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RefreshCustomerVerificationVariablesMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('emailAddress'));
    maps.add(Map<String, Object?>.of(base)..['emailAddress'] = 12345);
    return maps;
  }
}

final class RefreshCustomerVerificationData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RefreshCustomerVerificationData.fromTrusted({
    required this.refreshCustomerVerification,
  });

  final RefreshCustomerVerificationResult refreshCustomerVerification;

  static const RefreshCustomerVerificationDataLenses lenses =
      RefreshCustomerVerificationDataLenses();

  static const ZorphyValueDescriptor<RefreshCustomerVerificationData>
  descriptor = _RefreshCustomerVerificationDataDescriptor._();

  static const String refreshCustomerVerificationPointer =
      '/refreshCustomerVerification';

  RefreshCustomerVerificationDataCopyWith get copyWith =>
      _RefreshCustomerVerificationDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RefreshCustomerVerificationData &&
        this.refreshCustomerVerification == other.refreshCustomerVerification;
  }

  @override
  int get hashCode => Object.hashAll([refreshCustomerVerification]);

  @override
  String toString() =>
      'RefreshCustomerVerificationData(refreshCustomerVerification: ${refreshCustomerVerification})';

  static ZorphyBoundaryResult<RefreshCustomerVerificationData> fromWire(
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
      return BoundaryErr<RefreshCustomerVerificationData>(
        targetType: 'RefreshCustomerVerificationData',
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
        if (!<String>{'refreshCustomerVerification'}.contains(key)) {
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
    final Object? raw_refreshCustomerVerification =
        rawMap['refreshCustomerVerification'];
    RefreshCustomerVerificationResult? _refreshCustomerVerification;
    final map_refreshCustomerVerification = _boundaryObject(
      raw_refreshCustomerVerification,
      refreshCustomerVerificationPointer,
      violations,
    );
    if (map_refreshCustomerVerification != null) {
      RefreshCustomerVerificationResultGraphqlWire.fromWire(
        map_refreshCustomerVerification,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _refreshCustomerVerification =
              _boundaryAs<RefreshCustomerVerificationResult>(
                value,
                refreshCustomerVerificationPointer,
                violations,
              );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, refreshCustomerVerificationPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RefreshCustomerVerificationData>(
        targetType: 'RefreshCustomerVerificationData',
        violations: violations,
      );
    }
    return BoundaryOk<RefreshCustomerVerificationData>(
      RefreshCustomerVerificationData.fromTrusted(
        refreshCustomerVerification: _refreshCustomerVerification!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RefreshCustomerVerificationData',
      );
    }
    final map = <String, Object?>{};
    map['refreshCustomerVerification'] = this.refreshCustomerVerification
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<RefreshCustomerVerificationData> fromJson(
    Map<String, dynamic> json,
  ) {
    return RefreshCustomerVerificationData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RefreshCustomerVerificationData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RefreshCustomerVerificationData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      refreshCustomerVerificationPointer =>
        ZorphyLens<RefreshCustomerVerificationData, Object?>(
          path: refreshCustomerVerificationPointer,
          get: (root) => root.refreshCustomerVerification,
          set: (root, value) => root.copyWith(
            refreshCustomerVerification:
                value as RefreshCustomerVerificationResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RefreshCustomerVerificationDataCopyWith {
  RefreshCustomerVerificationData call({
    RefreshCustomerVerificationResult? refreshCustomerVerification,
  });
}

final class _RefreshCustomerVerificationDataCopyWith
    implements RefreshCustomerVerificationDataCopyWith {
  const _RefreshCustomerVerificationDataCopyWith(this._value);

  final RefreshCustomerVerificationData _value;

  @override
  RefreshCustomerVerificationData call({Object? refreshCustomerVerification}) {
    _value;
    return RefreshCustomerVerificationData.fromTrusted(
      refreshCustomerVerification: refreshCustomerVerification == null
          ? _value.refreshCustomerVerification
          : refreshCustomerVerification as RefreshCustomerVerificationResult,
    );
  }
}

class RefreshCustomerVerificationDataMockData {
  RefreshCustomerVerificationDataMockData._();

  static RefreshCustomerVerificationData single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'RefreshCustomerVerificationDataMockData has no seedable value: refreshCustomerVerification is RefreshCustomerVerificationResult, which this emitter cannot seed',
    );
  }

  static RefreshCustomerVerificationData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RefreshCustomerVerificationData> list({int count = 10}) {
    return List<RefreshCustomerVerificationData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RefreshCustomerVerificationDataWireFixtures {
  RefreshCustomerVerificationDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RefreshCustomerVerificationDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('refreshCustomerVerification'),
    );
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

/// Typed lenses over [RefreshCustomerVerificationVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RefreshCustomerVerificationVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RefreshCustomerVerificationVariablesLenses {
  const RefreshCustomerVerificationVariablesLenses();

  ZorphyLens<RefreshCustomerVerificationVariables, String> get emailAddress =>
      const ZorphyLens<RefreshCustomerVerificationVariables, String>(
        path: RefreshCustomerVerificationVariables.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(RefreshCustomerVerificationVariables root) =>
      root.emailAddress;

  static RefreshCustomerVerificationVariables _setEmailAddress(
    RefreshCustomerVerificationVariables root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// Typed lenses over [RefreshCustomerVerificationData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RefreshCustomerVerificationData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RefreshCustomerVerificationDataLenses {
  const RefreshCustomerVerificationDataLenses();

  ZorphyLens<RefreshCustomerVerificationData, RefreshCustomerVerificationResult>
  get refreshCustomerVerification =>
      const ZorphyLens<
        RefreshCustomerVerificationData,
        RefreshCustomerVerificationResult
      >(
        path:
            RefreshCustomerVerificationData.refreshCustomerVerificationPointer,
        get: _getRefreshCustomerVerification,
        set: _setRefreshCustomerVerification,
      );

  static RefreshCustomerVerificationResult _getRefreshCustomerVerification(
    RefreshCustomerVerificationData root,
  ) => root.refreshCustomerVerification;

  static RefreshCustomerVerificationData _setRefreshCustomerVerification(
    RefreshCustomerVerificationData root,
    RefreshCustomerVerificationResult value,
  ) => root.copyWith(refreshCustomerVerification: value);
}

/// Typed field descriptors over [RefreshCustomerVerificationVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RefreshCustomerVerificationVariablesFields.all`.
abstract final class RefreshCustomerVerificationVariablesFields {
  static const ZorphyField<RefreshCustomerVerificationVariables, String>
  emailAddress = ZorphyField<RefreshCustomerVerificationVariables, String>(
    name: 'emailAddress',
    jsonKey: 'emailAddress',
    pointer: RefreshCustomerVerificationVariables.emailAddressPointer,
    get: _getEmailAddress,
    set: _setEmailAddress,
  );

  static final List<ZorphyField<RefreshCustomerVerificationVariables, Object?>>
  all = List.unmodifiable([emailAddress.asObject]);

  static String _getEmailAddress(RefreshCustomerVerificationVariables root) =>
      root.emailAddress;

  static RefreshCustomerVerificationVariables _setEmailAddress(
    RefreshCustomerVerificationVariables root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// Typed field descriptors over [RefreshCustomerVerificationData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RefreshCustomerVerificationDataFields.all`.
abstract final class RefreshCustomerVerificationDataFields {
  static const ZorphyField<
    RefreshCustomerVerificationData,
    RefreshCustomerVerificationResult
  >
  refreshCustomerVerification =
      ZorphyField<
        RefreshCustomerVerificationData,
        RefreshCustomerVerificationResult
      >(
        name: 'refreshCustomerVerification',
        jsonKey: 'refreshCustomerVerification',
        pointer:
            RefreshCustomerVerificationData.refreshCustomerVerificationPointer,
        get: _getRefreshCustomerVerification,
        set: _setRefreshCustomerVerification,
      );

  static final List<ZorphyField<RefreshCustomerVerificationData, Object?>> all =
      List.unmodifiable([refreshCustomerVerification.asObject]);

  static RefreshCustomerVerificationResult _getRefreshCustomerVerification(
    RefreshCustomerVerificationData root,
  ) => root.refreshCustomerVerification;

  static RefreshCustomerVerificationData _setRefreshCustomerVerification(
    RefreshCustomerVerificationData root,
    RefreshCustomerVerificationResult value,
  ) => root.copyWith(refreshCustomerVerification: value);
}

/// The reflection-free value descriptor for [RefreshCustomerVerificationVariables] (arrrrny/zorphy#1167).
final class _RefreshCustomerVerificationVariablesDescriptor
    implements ZorphyValueDescriptor<RefreshCustomerVerificationVariables> {
  const _RefreshCustomerVerificationVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<RefreshCustomerVerificationVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<RefreshCustomerVerificationVariables, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RefreshCustomerVerificationVariables.emailAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RefreshCustomerVerificationVariables.emailAddressPointer,
  ];

  String get typeName {
    return 'RefreshCustomerVerificationVariables';
  }

  List<ZorphyDescriptorField<RefreshCustomerVerificationVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<RefreshCustomerVerificationVariables, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(RefreshCustomerVerificationVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RefreshCustomerVerificationVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RefreshCustomerVerificationVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RefreshCustomerVerificationVariables, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RefreshCustomerVerificationVariables, Object?>?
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

/// The reflection-free value descriptor for [RefreshCustomerVerificationData] (arrrrny/zorphy#1167).
final class _RefreshCustomerVerificationDataDescriptor
    implements ZorphyValueDescriptor<RefreshCustomerVerificationData> {
  const _RefreshCustomerVerificationDataDescriptor._();

  static final List<
    ZorphyDescriptorField<RefreshCustomerVerificationData, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<RefreshCustomerVerificationData, Object?>(
      'refreshCustomerVerification',
      (entity) => entity.refreshCustomerVerification,
      (entity, value) => entity.copyWith(
        refreshCustomerVerification: value as RefreshCustomerVerificationResult,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RefreshCustomerVerificationData.refreshCustomerVerificationPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RefreshCustomerVerificationData.refreshCustomerVerificationPointer,
  ];

  String get typeName {
    return 'RefreshCustomerVerificationData';
  }

  List<ZorphyDescriptorField<RefreshCustomerVerificationData, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<RefreshCustomerVerificationData, Object?>(
        'refreshCustomerVerification',
        (entity) => entity.refreshCustomerVerification,
        (entity, value) => entity.copyWith(
          refreshCustomerVerification:
              value as RefreshCustomerVerificationResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(RefreshCustomerVerificationData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RefreshCustomerVerificationData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RefreshCustomerVerificationData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RefreshCustomerVerificationData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RefreshCustomerVerificationData, Object?>?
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
