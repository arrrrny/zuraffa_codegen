// dart format width=80
part of 'proof_diagnostic.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class ProofDiagnostic implements ZorphyValueBase {
  const ProofDiagnostic.fromTrusted({
    required this.code,
    required this.severity,
    required this.filePath,
    required this.line,
    required this.column,
    required this.message,
    required this.fixHint,
  });

  final String code;

  final ProofSeverity severity;

  final String filePath;

  final int line;

  final int column;

  final String message;

  final String fixHint;

  static const ProofDiagnosticLenses lenses = ProofDiagnosticLenses();

  ProofDiagnosticCopyWith get copyWith => _ProofDiagnosticCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProofDiagnostic &&
        this.code == other.code &&
        this.severity == other.severity &&
        this.filePath == other.filePath &&
        this.line == other.line &&
        this.column == other.column &&
        this.message == other.message &&
        this.fixHint == other.fixHint;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    severity,
    filePath,
    line,
    column,
    message,
    fixHint,
  ]);

  @override
  String toString() =>
      'ProofDiagnostic(code: ${code}, severity: ${severity}, filePath: ${filePath}, line: ${line}, column: ${column}, message: ${message}, fixHint: ${fixHint})';

  static ZorphyBoundaryResult<ProofDiagnostic> fromWire(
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
      return BoundaryErr<ProofDiagnostic>(
        targetType: 'ProofDiagnostic',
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
          'code',
          'severity',
          'filePath',
          'line',
          'column',
          'message',
          'fixHint',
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(raw_code, '/code', violations);
    final Object? raw_severity = rawMap['severity'];
    final ProofSeverity? _severity = ZorphyPatchWire.enumByName<ProofSeverity>(
      ProofSeverity.values,
      raw_severity,
      '/severity',
      violations,
    );
    final Object? raw_filePath = rawMap['filePath'];
    final String? _filePath = _boundaryAs<String>(
      raw_filePath,
      '/filePath',
      violations,
    );
    final Object? raw_line = rawMap['line'];
    final int? _line = _boundaryAs<int>(raw_line, '/line', violations);
    final Object? raw_column = rawMap['column'];
    final int? _column = _boundaryAs<int>(raw_column, '/column', violations);
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      '/message',
      violations,
    );
    final Object? raw_fixHint = rawMap['fixHint'];
    final String? _fixHint = _boundaryAs<String>(
      raw_fixHint,
      '/fixHint',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProofDiagnostic>(
        targetType: 'ProofDiagnostic',
        violations: violations,
      );
    }
    return BoundaryOk<ProofDiagnostic>(
      ProofDiagnostic.fromTrusted(
        code: _code!,
        severity: _severity!,
        filePath: _filePath!,
        line: _line!,
        column: _column!,
        message: _message!,
        fixHint: _fixHint!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth 64 while encoding ProofDiagnostic',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    map['severity'] = this.severity.name;
    map['filePath'] = this.filePath;
    map['line'] = this.line;
    map['column'] = this.column;
    map['message'] = this.message;
    map['fixHint'] = this.fixHint;
    return map;
  }

  static ZorphyBoundaryResult<ProofDiagnostic> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProofDiagnostic.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProofDiagnostic].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProofDiagnostic, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      '/code' => ZorphyLens<ProofDiagnostic, Object?>(
        path: '/code',
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      '/severity' => ZorphyLens<ProofDiagnostic, Object?>(
        path: '/severity',
        get: (root) => root.severity,
        set: (root, value) => root.copyWith(severity: value as ProofSeverity),
      ),
      '/filePath' => ZorphyLens<ProofDiagnostic, Object?>(
        path: '/filePath',
        get: (root) => root.filePath,
        set: (root, value) => root.copyWith(filePath: value as String),
      ),
      '/line' => ZorphyLens<ProofDiagnostic, Object?>(
        path: '/line',
        get: (root) => root.line,
        set: (root, value) => root.copyWith(line: value as int),
      ),
      '/column' => ZorphyLens<ProofDiagnostic, Object?>(
        path: '/column',
        get: (root) => root.column,
        set: (root, value) => root.copyWith(column: value as int),
      ),
      '/message' => ZorphyLens<ProofDiagnostic, Object?>(
        path: '/message',
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      '/fixHint' => ZorphyLens<ProofDiagnostic, Object?>(
        path: '/fixHint',
        get: (root) => root.fixHint,
        set: (root, value) => root.copyWith(fixHint: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ProofDiagnosticCopyWith {
  ProofDiagnostic call({
    String? code,
    ProofSeverity? severity,
    String? filePath,
    int? line,
    int? column,
    String? message,
    String? fixHint,
  });
}

final class _ProofDiagnosticCopyWith implements ProofDiagnosticCopyWith {
  const _ProofDiagnosticCopyWith(this._value);

  final ProofDiagnostic _value;

  @override
  ProofDiagnostic call({
    Object? code,
    Object? severity,
    Object? filePath,
    Object? line,
    Object? column,
    Object? message,
    Object? fixHint,
  }) {
    _value;
    return ProofDiagnostic.fromTrusted(
      code: code == null ? _value.code : code as String,
      severity: severity == null ? _value.severity : severity as ProofSeverity,
      filePath: filePath == null ? _value.filePath : filePath as String,
      line: line == null ? _value.line : line as int,
      column: column == null ? _value.column : column as int,
      message: message == null ? _value.message : message as String,
      fixHint: fixHint == null ? _value.fixHint : fixHint as String,
    );
  }
}

class ProofDiagnosticMockData {
  ProofDiagnosticMockData._();

  static ProofDiagnostic single({int seed = 0}) {
    return ProofDiagnostic.fromTrusted(
      code: 'code-${seed}',
      severity: ProofSeverity.values[seed % ProofSeverity.values.length],
      filePath: 'filepath-${seed}',
      line: seed % 97 + 844,
      column: seed % 97 + 134,
      message: 'message-${seed}',
      fixHint: 'fixhint-${seed}',
    );
  }

  static List<ProofDiagnostic> list({int count = 10}) {
    return List<ProofDiagnostic>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ProofDiagnostic] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProofDiagnostic.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProofDiagnosticLenses {
  const ProofDiagnosticLenses();

  ZorphyLens<ProofDiagnostic, String> get code =>
      const ZorphyLens<ProofDiagnostic, String>(
        path: '/code',
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ProofDiagnostic root) => root.code;

  static ProofDiagnostic _setCode(ProofDiagnostic root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<ProofDiagnostic, ProofSeverity> get severity =>
      const ZorphyLens<ProofDiagnostic, ProofSeverity>(
        path: '/severity',
        get: _getSeverity,
        set: _setSeverity,
      );

  static ProofSeverity _getSeverity(ProofDiagnostic root) => root.severity;

  static ProofDiagnostic _setSeverity(
    ProofDiagnostic root,
    ProofSeverity value,
  ) => root.copyWith(severity: value);

  ZorphyLens<ProofDiagnostic, String> get filePath =>
      const ZorphyLens<ProofDiagnostic, String>(
        path: '/filePath',
        get: _getFilePath,
        set: _setFilePath,
      );

  static String _getFilePath(ProofDiagnostic root) => root.filePath;

  static ProofDiagnostic _setFilePath(ProofDiagnostic root, String value) =>
      root.copyWith(filePath: value);

  ZorphyLens<ProofDiagnostic, int> get line =>
      const ZorphyLens<ProofDiagnostic, int>(
        path: '/line',
        get: _getLine,
        set: _setLine,
      );

  static int _getLine(ProofDiagnostic root) => root.line;

  static ProofDiagnostic _setLine(ProofDiagnostic root, int value) =>
      root.copyWith(line: value);

  ZorphyLens<ProofDiagnostic, int> get column =>
      const ZorphyLens<ProofDiagnostic, int>(
        path: '/column',
        get: _getColumn,
        set: _setColumn,
      );

  static int _getColumn(ProofDiagnostic root) => root.column;

  static ProofDiagnostic _setColumn(ProofDiagnostic root, int value) =>
      root.copyWith(column: value);

  ZorphyLens<ProofDiagnostic, String> get message =>
      const ZorphyLens<ProofDiagnostic, String>(
        path: '/message',
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(ProofDiagnostic root) => root.message;

  static ProofDiagnostic _setMessage(ProofDiagnostic root, String value) =>
      root.copyWith(message: value);

  ZorphyLens<ProofDiagnostic, String> get fixHint =>
      const ZorphyLens<ProofDiagnostic, String>(
        path: '/fixHint',
        get: _getFixHint,
        set: _setFixHint,
      );

  static String _getFixHint(ProofDiagnostic root) => root.fixHint;

  static ProofDiagnostic _setFixHint(ProofDiagnostic root, String value) =>
      root.copyWith(fixHint: value);
}

/// Typed field descriptors over [ProofDiagnostic] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProofDiagnosticFields.all`.
abstract final class ProofDiagnosticFields {
  static const ZorphyField<ProofDiagnostic, String> code =
      ZorphyField<ProofDiagnostic, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: '/code',
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ProofDiagnostic, ProofSeverity> severity =
      ZorphyField<ProofDiagnostic, ProofSeverity>(
        name: 'severity',
        jsonKey: 'severity',
        pointer: '/severity',
        get: _getSeverity,
        set: _setSeverity,
      );

  static const ZorphyField<ProofDiagnostic, String> filePath =
      ZorphyField<ProofDiagnostic, String>(
        name: 'filePath',
        jsonKey: 'filePath',
        pointer: '/filePath',
        get: _getFilePath,
        set: _setFilePath,
      );

  static const ZorphyField<ProofDiagnostic, int> line =
      ZorphyField<ProofDiagnostic, int>(
        name: 'line',
        jsonKey: 'line',
        pointer: '/line',
        get: _getLine,
        set: _setLine,
      );

  static const ZorphyField<ProofDiagnostic, int> column =
      ZorphyField<ProofDiagnostic, int>(
        name: 'column',
        jsonKey: 'column',
        pointer: '/column',
        get: _getColumn,
        set: _setColumn,
      );

  static const ZorphyField<ProofDiagnostic, String> message =
      ZorphyField<ProofDiagnostic, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: '/message',
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<ProofDiagnostic, String> fixHint =
      ZorphyField<ProofDiagnostic, String>(
        name: 'fixHint',
        jsonKey: 'fixHint',
        pointer: '/fixHint',
        get: _getFixHint,
        set: _setFixHint,
      );

  static final List<ZorphyField<ProofDiagnostic, Object?>> all =
      List.unmodifiable([
        code.asObject,
        severity.asObject,
        filePath.asObject,
        line.asObject,
        column.asObject,
        message.asObject,
        fixHint.asObject,
      ]);

  static String _getCode(ProofDiagnostic root) => root.code;

  static ProofDiagnostic _setCode(ProofDiagnostic root, String value) =>
      root.copyWith(code: value);

  static ProofSeverity _getSeverity(ProofDiagnostic root) => root.severity;

  static ProofDiagnostic _setSeverity(
    ProofDiagnostic root,
    ProofSeverity value,
  ) => root.copyWith(severity: value);

  static String _getFilePath(ProofDiagnostic root) => root.filePath;

  static ProofDiagnostic _setFilePath(ProofDiagnostic root, String value) =>
      root.copyWith(filePath: value);

  static int _getLine(ProofDiagnostic root) => root.line;

  static ProofDiagnostic _setLine(ProofDiagnostic root, int value) =>
      root.copyWith(line: value);

  static int _getColumn(ProofDiagnostic root) => root.column;

  static ProofDiagnostic _setColumn(ProofDiagnostic root, int value) =>
      root.copyWith(column: value);

  static String _getMessage(ProofDiagnostic root) => root.message;

  static ProofDiagnostic _setMessage(ProofDiagnostic root, String value) =>
      root.copyWith(message: value);

  static String _getFixHint(ProofDiagnostic root) => root.fixHint;

  static ProofDiagnostic _setFixHint(ProofDiagnostic root, String value) =>
      root.copyWith(fixHint: value);
}
