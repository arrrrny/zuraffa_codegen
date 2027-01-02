// dart format width=80
part of 'logout_operation.dart';

// ignore_for_file: type=lint
final class LogoutData implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const LogoutData.fromTrusted({required this.logout});

  final LogoutDataLogout logout;

  static const LogoutDataLenses lenses = LogoutDataLenses();

  static const ZorphyValueDescriptor<LogoutData> descriptor =
      _LogoutDataDescriptor._();

  static const String logoutPointer = '/logout';

  LogoutDataCopyWith get copyWith => _LogoutDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LogoutData && this.logout == other.logout;
  }

  @override
  int get hashCode => Object.hashAll([logout]);

  @override
  String toString() => 'LogoutData(logout: ${logout})';

  static ZorphyBoundaryResult<LogoutData> fromWire(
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
      return BoundaryErr<LogoutData>(
        targetType: 'LogoutData',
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
        if (!<String>{'logout'}.contains(key)) {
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
    final Object? raw_logout = rawMap['logout'];
    LogoutDataLogout? _logout;
    final map_logout = _boundaryObject(raw_logout, logoutPointer, violations);
    if (map_logout != null) {
      LogoutDataLogout.fromWire(
        map_logout,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _logout = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, logoutPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<LogoutData>(
        targetType: 'LogoutData',
        violations: violations,
      );
    }
    return BoundaryOk<LogoutData>(LogoutData.fromTrusted(logout: _logout!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LogoutData',
      );
    }
    final map = <String, Object?>{};
    map['logout'] = this.logout.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<LogoutData> fromJson(Map<String, dynamic> json) {
    return LogoutData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LogoutData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LogoutData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/logout/')) {
        final nested = LogoutDataLogout.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<LogoutData, LogoutDataLogout>(
          path: logoutPointer,
          get: (root) => root.logout,
          set: (root, value) => root.copyWith(logout: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      logoutPointer => ZorphyLens<LogoutData, Object?>(
        path: logoutPointer,
        get: (root) => root.logout,
        set: (root, value) => root.copyWith(logout: value as LogoutDataLogout),
      ),
      _ => null,
    };
  }
}

abstract interface class LogoutDataCopyWith {
  LogoutData call({LogoutDataLogout? logout});
}

final class _LogoutDataCopyWith implements LogoutDataCopyWith {
  const _LogoutDataCopyWith(this._value);

  final LogoutData _value;

  @override
  LogoutData call({Object? logout}) {
    _value;
    return LogoutData.fromTrusted(
      logout: logout == null ? _value.logout : logout as LogoutDataLogout,
    );
  }
}

class LogoutDataMockData {
  LogoutDataMockData._();

  static LogoutData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'LogoutDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return LogoutData.fromTrusted(
      logout: LogoutDataLogoutMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static LogoutData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LogoutData> list({int count = 10}) {
    return List<LogoutData>.generate(count, (index) => single(seed: index));
  }
}

class LogoutDataWireFixtures {
  LogoutDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return LogoutDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('logout'));
    return maps;
  }
}

final class LogoutDataLogout
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const LogoutDataLogout.fromTrusted({required this.success});

  final bool success;

  static const LogoutDataLogoutLenses lenses = LogoutDataLogoutLenses();

  static const ZorphyValueDescriptor<LogoutDataLogout> descriptor =
      _LogoutDataLogoutDescriptor._();

  static const String successPointer = '/success';

  LogoutDataLogoutCopyWith get copyWith => _LogoutDataLogoutCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LogoutDataLogout && this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() => 'LogoutDataLogout(success: ${success})';

  static ZorphyBoundaryResult<LogoutDataLogout> fromWire(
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
      return BoundaryErr<LogoutDataLogout>(
        targetType: 'LogoutDataLogout',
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
        if (!<String>{'success'}.contains(key)) {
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
    final Object? raw_success = rawMap['success'];
    final bool? _success = _boundaryAs<bool>(
      raw_success,
      successPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<LogoutDataLogout>(
        targetType: 'LogoutDataLogout',
        violations: violations,
      );
    }
    return BoundaryOk<LogoutDataLogout>(
      LogoutDataLogout.fromTrusted(success: _success!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LogoutDataLogout',
      );
    }
    final map = <String, Object?>{};
    map['success'] = this.success;
    return map;
  }

  static ZorphyBoundaryResult<LogoutDataLogout> fromJson(
    Map<String, dynamic> json,
  ) {
    return LogoutDataLogout.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LogoutDataLogout].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LogoutDataLogout, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      successPointer => ZorphyLens<LogoutDataLogout, Object?>(
        path: successPointer,
        get: (root) => root.success,
        set: (root, value) => root.copyWith(success: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class LogoutDataLogoutCopyWith {
  LogoutDataLogout call({bool? success});
}

final class _LogoutDataLogoutCopyWith implements LogoutDataLogoutCopyWith {
  const _LogoutDataLogoutCopyWith(this._value);

  final LogoutDataLogout _value;

  @override
  LogoutDataLogout call({Object? success}) {
    _value;
    return LogoutDataLogout.fromTrusted(
      success: success == null ? _value.success : success as bool,
    );
  }
}

class LogoutDataLogoutMockData {
  LogoutDataLogoutMockData._();

  static LogoutDataLogout single({int seed = 0, int depth = 0}) {
    return LogoutDataLogout.fromTrusted(success: (seed + 611) % 2 == 0);
  }

  static LogoutDataLogout? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LogoutDataLogout> list({int count = 10}) {
    return List<LogoutDataLogout>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class LogoutDataLogoutWireFixtures {
  LogoutDataLogoutWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return LogoutDataLogoutMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('success'));
    maps.add(Map<String, Object?>.of(base)..['success'] = 'not-a-bool');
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

/// Typed lenses over [LogoutData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LogoutData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LogoutDataLenses {
  const LogoutDataLenses();

  ZorphyLens<LogoutData, LogoutDataLogout> get logout =>
      const ZorphyLens<LogoutData, LogoutDataLogout>(
        path: LogoutData.logoutPointer,
        get: _getLogout,
        set: _setLogout,
      );

  static LogoutDataLogout _getLogout(LogoutData root) => root.logout;

  static LogoutData _setLogout(LogoutData root, LogoutDataLogout value) =>
      root.copyWith(logout: value);
}

/// Typed lenses over [LogoutDataLogout] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LogoutDataLogout.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LogoutDataLogoutLenses {
  const LogoutDataLogoutLenses();

  ZorphyLens<LogoutDataLogout, bool> get success =>
      const ZorphyLens<LogoutDataLogout, bool>(
        path: LogoutDataLogout.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static bool _getSuccess(LogoutDataLogout root) => root.success;

  static LogoutDataLogout _setSuccess(LogoutDataLogout root, bool value) =>
      root.copyWith(success: value);
}

/// Typed field descriptors over [LogoutData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LogoutDataFields.all`.
abstract final class LogoutDataFields {
  static const ZorphyField<LogoutData, LogoutDataLogout> logout =
      ZorphyField<LogoutData, LogoutDataLogout>(
        name: 'logout',
        jsonKey: 'logout',
        pointer: LogoutData.logoutPointer,
        get: _getLogout,
        set: _setLogout,
      );

  static final List<ZorphyField<LogoutData, Object?>> all = List.unmodifiable([
    logout.asObject,
  ]);

  static LogoutDataLogout _getLogout(LogoutData root) => root.logout;

  static LogoutData _setLogout(LogoutData root, LogoutDataLogout value) =>
      root.copyWith(logout: value);
}

/// Typed field descriptors over [LogoutDataLogout] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LogoutDataLogoutFields.all`.
abstract final class LogoutDataLogoutFields {
  static const ZorphyField<LogoutDataLogout, bool> success =
      ZorphyField<LogoutDataLogout, bool>(
        name: 'success',
        jsonKey: 'success',
        pointer: LogoutDataLogout.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static final List<ZorphyField<LogoutDataLogout, Object?>> all =
      List.unmodifiable([success.asObject]);

  static bool _getSuccess(LogoutDataLogout root) => root.success;

  static LogoutDataLogout _setSuccess(LogoutDataLogout root, bool value) =>
      root.copyWith(success: value);
}

/// The reflection-free value descriptor for [LogoutData] (arrrrny/zorphy#1167).
final class _LogoutDataDescriptor implements ZorphyValueDescriptor<LogoutData> {
  const _LogoutDataDescriptor._();

  static final List<ZorphyDescriptorField<LogoutData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<LogoutData, Object?>(
      'success',
      (entity) => entity.logout.success,
      (entity, value) => entity.copyWith(
        logout: entity.logout.copyWith(success: value as bool),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = ['/logout/success'];

  static final List<String> _descriptorWirePointers = ['/logout/success'];

  String get typeName {
    return 'LogoutData';
  }

  List<ZorphyDescriptorField<LogoutData, Object?>> get fields {
    return [
      ZorphyDescriptorField<LogoutData, Object?>(
        'logout',
        (entity) => entity.logout,
        (entity, value) => entity.copyWith(logout: value as LogoutDataLogout),
      ),
    ];
  }

  Map<String, Object?> toWire(LogoutData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<LogoutData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return LogoutData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<LogoutData, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<LogoutData, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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

/// The reflection-free value descriptor for [LogoutDataLogout] (arrrrny/zorphy#1167).
final class _LogoutDataLogoutDescriptor
    implements ZorphyValueDescriptor<LogoutDataLogout> {
  const _LogoutDataLogoutDescriptor._();

  static final List<ZorphyDescriptorField<LogoutDataLogout, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<LogoutDataLogout, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [
    LogoutDataLogout.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    LogoutDataLogout.successPointer,
  ];

  String get typeName {
    return 'LogoutDataLogout';
  }

  List<ZorphyDescriptorField<LogoutDataLogout, Object?>> get fields {
    return [
      ZorphyDescriptorField<LogoutDataLogout, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(LogoutDataLogout entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<LogoutDataLogout> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return LogoutDataLogout.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<LogoutDataLogout, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<LogoutDataLogout, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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
