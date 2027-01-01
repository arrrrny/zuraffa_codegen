// dart format width=80
part of 'request_password_reset_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class RequestPasswordResetVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestPasswordResetVariables.fromTrusted({required this.emailAddress});

  final String emailAddress;

  static const RequestPasswordResetVariablesLenses lenses =
      RequestPasswordResetVariablesLenses();

  static const ZorphyValueDescriptor<RequestPasswordResetVariables> descriptor =
      _RequestPasswordResetVariablesDescriptor._();

  static const String emailAddressPointer = '/emailAddress';

  RequestPasswordResetVariablesCopyWith get copyWith =>
      _RequestPasswordResetVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestPasswordResetVariables &&
        this.emailAddress == other.emailAddress;
  }

  @override
  int get hashCode => Object.hashAll([emailAddress]);

  @override
  String toString() =>
      'RequestPasswordResetVariables(emailAddress: ${emailAddress})';

  static ZorphyBoundaryResult<RequestPasswordResetVariables> fromWire(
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
      return BoundaryErr<RequestPasswordResetVariables>(
        targetType: 'RequestPasswordResetVariables',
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
      return BoundaryErr<RequestPasswordResetVariables>(
        targetType: 'RequestPasswordResetVariables',
        violations: violations,
      );
    }
    return BoundaryOk<RequestPasswordResetVariables>(
      RequestPasswordResetVariables.fromTrusted(emailAddress: _emailAddress!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestPasswordResetVariables',
      );
    }
    final map = <String, Object?>{};
    map['emailAddress'] = this.emailAddress;
    return map;
  }

  static ZorphyBoundaryResult<RequestPasswordResetVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return RequestPasswordResetVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestPasswordResetVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestPasswordResetVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      emailAddressPointer => ZorphyLens<RequestPasswordResetVariables, Object?>(
        path: emailAddressPointer,
        get: (root) => root.emailAddress,
        set: (root, value) => root.copyWith(emailAddress: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class RequestPasswordResetVariablesCopyWith {
  RequestPasswordResetVariables call({String? emailAddress});
}

final class _RequestPasswordResetVariablesCopyWith
    implements RequestPasswordResetVariablesCopyWith {
  const _RequestPasswordResetVariablesCopyWith(this._value);

  final RequestPasswordResetVariables _value;

  @override
  RequestPasswordResetVariables call({Object? emailAddress}) {
    _value;
    return RequestPasswordResetVariables.fromTrusted(
      emailAddress: emailAddress == null
          ? _value.emailAddress
          : emailAddress as String,
    );
  }
}

class RequestPasswordResetVariablesMockData {
  RequestPasswordResetVariablesMockData._();

  static RequestPasswordResetVariables single({int seed = 0, int depth = 0}) {
    return RequestPasswordResetVariables.fromTrusted(
      emailAddress: 'emailaddress-${seed}',
    );
  }

  static RequestPasswordResetVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestPasswordResetVariables> list({int count = 10}) {
    return List<RequestPasswordResetVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RequestPasswordResetVariablesWireFixtures {
  RequestPasswordResetVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestPasswordResetVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('emailAddress'));
    maps.add(Map<String, Object?>.of(base)..['emailAddress'] = 12345);
    return maps;
  }
}

final class RequestPasswordResetData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RequestPasswordResetData.fromTrusted({this.requestPasswordReset});

  final RequestPasswordResetResult? requestPasswordReset;

  static const RequestPasswordResetDataLenses lenses =
      RequestPasswordResetDataLenses();

  static const ZorphyValueDescriptor<RequestPasswordResetData> descriptor =
      _RequestPasswordResetDataDescriptor._();

  static const String requestPasswordResetPointer = '/requestPasswordReset';

  RequestPasswordResetDataCopyWith get copyWith =>
      _RequestPasswordResetDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RequestPasswordResetData &&
        this.requestPasswordReset == other.requestPasswordReset;
  }

  @override
  int get hashCode => Object.hashAll([requestPasswordReset]);

  @override
  String toString() =>
      'RequestPasswordResetData(requestPasswordReset: ${requestPasswordReset})';

  static ZorphyBoundaryResult<RequestPasswordResetData> fromWire(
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
      return BoundaryErr<RequestPasswordResetData>(
        targetType: 'RequestPasswordResetData',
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
        if (!<String>{'requestPasswordReset'}.contains(key)) {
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
    final Object? raw_requestPasswordReset = rawMap['requestPasswordReset'];
    RequestPasswordResetResult? _requestPasswordReset;
    if (raw_requestPasswordReset != null) {
      final map_requestPasswordReset = _boundaryObject(
        raw_requestPasswordReset,
        requestPasswordResetPointer,
        violations,
      );
      if (map_requestPasswordReset != null) {
        RequestPasswordResetResultGraphqlWire.fromWire(
          map_requestPasswordReset,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _requestPasswordReset = _boundaryAs<RequestPasswordResetResult>(
              value,
              requestPasswordResetPointer,
              violations,
            );
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, requestPasswordResetPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RequestPasswordResetData>(
        targetType: 'RequestPasswordResetData',
        violations: violations,
      );
    }
    return BoundaryOk<RequestPasswordResetData>(
      RequestPasswordResetData.fromTrusted(
        requestPasswordReset: _requestPasswordReset,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RequestPasswordResetData',
      );
    }
    final map = <String, Object?>{};
    final _requestPasswordReset = this.requestPasswordReset;
    if (_requestPasswordReset != null) {
      map['requestPasswordReset'] = _requestPasswordReset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<RequestPasswordResetData> fromJson(
    Map<String, dynamic> json,
  ) {
    return RequestPasswordResetData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RequestPasswordResetData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RequestPasswordResetData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      requestPasswordResetPointer =>
        ZorphyLens<RequestPasswordResetData, Object?>(
          path: requestPasswordResetPointer,
          get: (root) => root.requestPasswordReset,
          set: (root, value) => root.copyWith(
            requestPasswordReset: value as RequestPasswordResetResult?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RequestPasswordResetDataCopyWith {
  RequestPasswordResetData call({Object? requestPasswordReset = _sentinel});
}

final class _RequestPasswordResetDataCopyWith
    implements RequestPasswordResetDataCopyWith {
  const _RequestPasswordResetDataCopyWith(this._value);

  final RequestPasswordResetData _value;

  @override
  RequestPasswordResetData call({Object? requestPasswordReset = _sentinel}) {
    _value;
    return RequestPasswordResetData.fromTrusted(
      requestPasswordReset:
          _zorphyCopyWithIdentical(requestPasswordReset, _sentinel)
          ? _value.requestPasswordReset
          : requestPasswordReset as RequestPasswordResetResult?,
    );
  }
}

class RequestPasswordResetDataMockData {
  RequestPasswordResetDataMockData._();

  static RequestPasswordResetData single({int seed = 0, int depth = 0}) {
    return RequestPasswordResetData.fromTrusted();
  }

  static RequestPasswordResetData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RequestPasswordResetData> list({int count = 10}) {
    return List<RequestPasswordResetData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RequestPasswordResetDataWireFixtures {
  RequestPasswordResetDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RequestPasswordResetDataMockData.single(seed: seed).toWire();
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

/// Typed lenses over [RequestPasswordResetVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestPasswordResetVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestPasswordResetVariablesLenses {
  const RequestPasswordResetVariablesLenses();

  ZorphyLens<RequestPasswordResetVariables, String> get emailAddress =>
      const ZorphyLens<RequestPasswordResetVariables, String>(
        path: RequestPasswordResetVariables.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static String _getEmailAddress(RequestPasswordResetVariables root) =>
      root.emailAddress;

  static RequestPasswordResetVariables _setEmailAddress(
    RequestPasswordResetVariables root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// Typed lenses over [RequestPasswordResetData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RequestPasswordResetData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RequestPasswordResetDataLenses {
  const RequestPasswordResetDataLenses();

  ZorphyLens<RequestPasswordResetData, RequestPasswordResetResult?>
  get requestPasswordReset =>
      const ZorphyLens<RequestPasswordResetData, RequestPasswordResetResult?>(
        path: RequestPasswordResetData.requestPasswordResetPointer,
        get: _getRequestPasswordReset,
        set: _setRequestPasswordReset,
      );

  static RequestPasswordResetResult? _getRequestPasswordReset(
    RequestPasswordResetData root,
  ) => root.requestPasswordReset;

  static RequestPasswordResetData _setRequestPasswordReset(
    RequestPasswordResetData root,
    RequestPasswordResetResult? value,
  ) => root.copyWith(requestPasswordReset: value);
}

/// Typed field descriptors over [RequestPasswordResetVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestPasswordResetVariablesFields.all`.
abstract final class RequestPasswordResetVariablesFields {
  static const ZorphyField<RequestPasswordResetVariables, String> emailAddress =
      ZorphyField<RequestPasswordResetVariables, String>(
        name: 'emailAddress',
        jsonKey: 'emailAddress',
        pointer: RequestPasswordResetVariables.emailAddressPointer,
        get: _getEmailAddress,
        set: _setEmailAddress,
      );

  static final List<ZorphyField<RequestPasswordResetVariables, Object?>> all =
      List.unmodifiable([emailAddress.asObject]);

  static String _getEmailAddress(RequestPasswordResetVariables root) =>
      root.emailAddress;

  static RequestPasswordResetVariables _setEmailAddress(
    RequestPasswordResetVariables root,
    String value,
  ) => root.copyWith(emailAddress: value);
}

/// Typed field descriptors over [RequestPasswordResetData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RequestPasswordResetDataFields.all`.
abstract final class RequestPasswordResetDataFields {
  static const ZorphyField<
    RequestPasswordResetData,
    RequestPasswordResetResult?
  >
  requestPasswordReset =
      ZorphyField<RequestPasswordResetData, RequestPasswordResetResult?>(
        name: 'requestPasswordReset',
        jsonKey: 'requestPasswordReset',
        pointer: RequestPasswordResetData.requestPasswordResetPointer,
        get: _getRequestPasswordReset,
        set: _setRequestPasswordReset,
      );

  static final List<ZorphyField<RequestPasswordResetData, Object?>> all =
      List.unmodifiable([requestPasswordReset.asObject]);

  static RequestPasswordResetResult? _getRequestPasswordReset(
    RequestPasswordResetData root,
  ) => root.requestPasswordReset;

  static RequestPasswordResetData _setRequestPasswordReset(
    RequestPasswordResetData root,
    RequestPasswordResetResult? value,
  ) => root.copyWith(requestPasswordReset: value);
}

/// The reflection-free value descriptor for [RequestPasswordResetVariables] (arrrrny/zorphy#1167).
final class _RequestPasswordResetVariablesDescriptor
    implements ZorphyValueDescriptor<RequestPasswordResetVariables> {
  const _RequestPasswordResetVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<RequestPasswordResetVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<RequestPasswordResetVariables, Object?>(
      'emailAddress',
      (entity) => entity.emailAddress,
      (entity, value) => entity.copyWith(emailAddress: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RequestPasswordResetVariables.emailAddressPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestPasswordResetVariables.emailAddressPointer,
  ];

  String get typeName {
    return 'RequestPasswordResetVariables';
  }

  List<ZorphyDescriptorField<RequestPasswordResetVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<RequestPasswordResetVariables, Object?>(
        'emailAddress',
        (entity) => entity.emailAddress,
        (entity, value) => entity.copyWith(emailAddress: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(RequestPasswordResetVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestPasswordResetVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestPasswordResetVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RequestPasswordResetVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RequestPasswordResetVariables, Object?>?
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

/// The reflection-free value descriptor for [RequestPasswordResetData] (arrrrny/zorphy#1167).
final class _RequestPasswordResetDataDescriptor
    implements ZorphyValueDescriptor<RequestPasswordResetData> {
  const _RequestPasswordResetDataDescriptor._();

  static final List<ZorphyDescriptorField<RequestPasswordResetData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RequestPasswordResetData, Object?>(
      'requestPasswordReset',
      (entity) => entity.requestPasswordReset,
      (entity, value) => entity.copyWith(
        requestPasswordReset: value as RequestPasswordResetResult?,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RequestPasswordResetData.requestPasswordResetPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RequestPasswordResetData.requestPasswordResetPointer,
  ];

  String get typeName {
    return 'RequestPasswordResetData';
  }

  List<ZorphyDescriptorField<RequestPasswordResetData, Object?>> get fields {
    return [
      ZorphyDescriptorField<RequestPasswordResetData, Object?>(
        'requestPasswordReset',
        (entity) => entity.requestPasswordReset,
        (entity, value) => entity.copyWith(
          requestPasswordReset: value as RequestPasswordResetResult?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(RequestPasswordResetData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RequestPasswordResetData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RequestPasswordResetData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RequestPasswordResetData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RequestPasswordResetData, Object?>?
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
