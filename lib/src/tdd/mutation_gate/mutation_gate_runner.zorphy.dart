// dart format width=80
part of 'mutation_gate_runner.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class MutationSurvivor implements ZorphyValueBase {
  const MutationSurvivor.fromTrusted({
    required this.file,
    required this.line,
    required this.operator,
    required this.timeout,
  });

  final String file;

  final int line;

  final String operator;

  final bool timeout;

  static const MutationSurvivorLenses lenses = MutationSurvivorLenses();

  MutationSurvivorCopyWith get copyWith => _MutationSurvivorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MutationSurvivor &&
        this.file == other.file &&
        this.line == other.line &&
        this.operator == other.operator &&
        this.timeout == other.timeout;
  }

  @override
  int get hashCode => Object.hashAll([file, line, operator, timeout]);

  @override
  String toString() =>
      'MutationSurvivor(file: ${file}, line: ${line}, operator: ${operator}, timeout: ${timeout})';

  static ZorphyBoundaryResult<MutationSurvivor> fromWire(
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
      return BoundaryErr<MutationSurvivor>(
        targetType: 'MutationSurvivor',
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
        if (!<String>{'file', 'line', 'operator', 'timeout'}.contains(key)) {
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
    final Object? raw_file = rawMap['file'];
    final String? _file = _boundaryAs<String>(raw_file, '/file', violations);
    final Object? raw_line = rawMap['line'];
    final int? _line = _boundaryAs<int>(raw_line, '/line', violations);
    final Object? raw_operator = rawMap['operator'];
    final String? _operator = _boundaryAs<String>(
      raw_operator,
      '/operator',
      violations,
    );
    final Object? raw_timeout = rawMap['timeout'];
    final bool? _timeout = _boundaryAs<bool>(
      raw_timeout,
      '/timeout',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<MutationSurvivor>(
        targetType: 'MutationSurvivor',
        violations: violations,
      );
    }
    return BoundaryOk<MutationSurvivor>(
      MutationSurvivor.fromTrusted(
        file: _file!,
        line: _line!,
        operator: _operator!,
        timeout: _timeout!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth 64 while encoding MutationSurvivor',
      );
    }
    final map = <String, Object?>{};
    map['file'] = this.file;
    map['line'] = this.line;
    map['operator'] = this.operator;
    map['timeout'] = this.timeout;
    return map;
  }

  static ZorphyBoundaryResult<MutationSurvivor> fromJson(
    Map<String, dynamic> json,
  ) {
    return MutationSurvivor.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [MutationSurvivor].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<MutationSurvivor, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      '/file' => ZorphyLens<MutationSurvivor, Object?>(
        path: '/file',
        get: (root) => root.file,
        set: (root, value) => root.copyWith(file: value as String),
      ),
      '/line' => ZorphyLens<MutationSurvivor, Object?>(
        path: '/line',
        get: (root) => root.line,
        set: (root, value) => root.copyWith(line: value as int),
      ),
      '/operator' => ZorphyLens<MutationSurvivor, Object?>(
        path: '/operator',
        get: (root) => root.operator,
        set: (root, value) => root.copyWith(operator: value as String),
      ),
      '/timeout' => ZorphyLens<MutationSurvivor, Object?>(
        path: '/timeout',
        get: (root) => root.timeout,
        set: (root, value) => root.copyWith(timeout: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class MutationSurvivorCopyWith {
  MutationSurvivor call({
    String? file,
    int? line,
    String? operator,
    bool? timeout,
  });
}

final class _MutationSurvivorCopyWith implements MutationSurvivorCopyWith {
  const _MutationSurvivorCopyWith(this._value);

  final MutationSurvivor _value;

  @override
  MutationSurvivor call({
    Object? file,
    Object? line,
    Object? operator,
    Object? timeout,
  }) {
    _value;
    return MutationSurvivor.fromTrusted(
      file: file == null ? _value.file : file as String,
      line: line == null ? _value.line : line as int,
      operator: operator == null ? _value.operator : operator as String,
      timeout: timeout == null ? _value.timeout : timeout as bool,
    );
  }
}

class MutationSurvivorMockData {
  MutationSurvivorMockData._();

  static MutationSurvivor single({int seed = 0}) {
    return MutationSurvivor.fromTrusted(
      file: 'file-${seed}',
      line: seed % 97 + 844,
      operator: 'operator-${seed}',
      timeout: (seed + 945) % 2 == 0,
    );
  }

  static List<MutationSurvivor> list({int count = 10}) {
    return List<MutationSurvivor>.generate(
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

/// Typed lenses over [MutationSurvivor] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `MutationSurvivor.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class MutationSurvivorLenses {
  const MutationSurvivorLenses();

  ZorphyLens<MutationSurvivor, String> get file =>
      const ZorphyLens<MutationSurvivor, String>(
        path: '/file',
        get: _getFile,
        set: _setFile,
      );

  static String _getFile(MutationSurvivor root) => root.file;

  static MutationSurvivor _setFile(MutationSurvivor root, String value) =>
      root.copyWith(file: value);

  ZorphyLens<MutationSurvivor, int> get line =>
      const ZorphyLens<MutationSurvivor, int>(
        path: '/line',
        get: _getLine,
        set: _setLine,
      );

  static int _getLine(MutationSurvivor root) => root.line;

  static MutationSurvivor _setLine(MutationSurvivor root, int value) =>
      root.copyWith(line: value);

  ZorphyLens<MutationSurvivor, String> get operator =>
      const ZorphyLens<MutationSurvivor, String>(
        path: '/operator',
        get: _getOperator,
        set: _setOperator,
      );

  static String _getOperator(MutationSurvivor root) => root.operator;

  static MutationSurvivor _setOperator(MutationSurvivor root, String value) =>
      root.copyWith(operator: value);

  ZorphyLens<MutationSurvivor, bool> get timeout =>
      const ZorphyLens<MutationSurvivor, bool>(
        path: '/timeout',
        get: _getTimeout,
        set: _setTimeout,
      );

  static bool _getTimeout(MutationSurvivor root) => root.timeout;

  static MutationSurvivor _setTimeout(MutationSurvivor root, bool value) =>
      root.copyWith(timeout: value);
}

/// Typed field descriptors over [MutationSurvivor] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `MutationSurvivorFields.all`.
abstract final class MutationSurvivorFields {
  static const ZorphyField<MutationSurvivor, String> file =
      ZorphyField<MutationSurvivor, String>(
        name: 'file',
        jsonKey: 'file',
        pointer: '/file',
        get: _getFile,
        set: _setFile,
      );

  static const ZorphyField<MutationSurvivor, int> line =
      ZorphyField<MutationSurvivor, int>(
        name: 'line',
        jsonKey: 'line',
        pointer: '/line',
        get: _getLine,
        set: _setLine,
      );

  static const ZorphyField<MutationSurvivor, String> operator =
      ZorphyField<MutationSurvivor, String>(
        name: 'operator',
        jsonKey: 'operator',
        pointer: '/operator',
        get: _getOperator,
        set: _setOperator,
      );

  static const ZorphyField<MutationSurvivor, bool> timeout =
      ZorphyField<MutationSurvivor, bool>(
        name: 'timeout',
        jsonKey: 'timeout',
        pointer: '/timeout',
        get: _getTimeout,
        set: _setTimeout,
      );

  static final List<ZorphyField<MutationSurvivor, Object?>> all =
      List.unmodifiable([
        file.asObject,
        line.asObject,
        operator.asObject,
        timeout.asObject,
      ]);

  static String _getFile(MutationSurvivor root) => root.file;

  static MutationSurvivor _setFile(MutationSurvivor root, String value) =>
      root.copyWith(file: value);

  static int _getLine(MutationSurvivor root) => root.line;

  static MutationSurvivor _setLine(MutationSurvivor root, int value) =>
      root.copyWith(line: value);

  static String _getOperator(MutationSurvivor root) => root.operator;

  static MutationSurvivor _setOperator(MutationSurvivor root, String value) =>
      root.copyWith(operator: value);

  static bool _getTimeout(MutationSurvivor root) => root.timeout;

  static MutationSurvivor _setTimeout(MutationSurvivor root, bool value) =>
      root.copyWith(timeout: value);
}
