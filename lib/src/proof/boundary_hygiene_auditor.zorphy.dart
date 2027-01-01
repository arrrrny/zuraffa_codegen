// dart format width=80
part of 'boundary_hygiene_auditor.dart';

// ignore_for_file: type=lint
final class BoundaryViolation
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const BoundaryViolation({
    required this.rule,
    required this.path,
    required this.message,
    this.line = 0,
    this.column = 0,
  });

  const BoundaryViolation.fromTrusted({
    required this.rule,
    required this.path,
    required this.message,
    this.line = 0,
    this.column = 0,
  });

  final BoundaryRule rule;

  final String path;

  final String message;

  final int line;

  final int column;

  static const BoundaryViolationLenses lenses = BoundaryViolationLenses();

  static const ZorphyValueDescriptor<BoundaryViolation> descriptor =
      _BoundaryViolationDescriptor._();

  static const String rulePointer = '/rule';

  static const String pathPointer = '/path';

  static const String messagePointer = '/message';

  static const String linePointer = '/line';

  static const String columnPointer = '/column';

  BoundaryViolationCopyWith get copyWith => _BoundaryViolationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BoundaryViolation &&
        this.rule == other.rule &&
        this.path == other.path &&
        this.message == other.message &&
        this.line == other.line &&
        this.column == other.column;
  }

  @override
  int get hashCode => Object.hashAll([rule, path, message, line, column]);

  @override
  String toString() =>
      'BoundaryViolation(rule: ${rule}, path: ${path}, message: ${message}, line: ${line}, column: ${column})';

  static ZorphyBoundaryResult<BoundaryViolation> fromWire(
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
      return BoundaryErr<BoundaryViolation>(
        targetType: 'BoundaryViolation',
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
          'rule',
          'path',
          'message',
          'line',
          'column',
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
    final Object? raw_rule = rawMap['rule'];
    final BoundaryRule? _rule = ZorphyPatchWire.enumByName<BoundaryRule>(
      BoundaryRule.values,
      raw_rule,
      rulePointer,
      violations,
    );
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    final Object? raw_line = rawMap['line'];
    int? _line;
    if (rawMap.containsKey('line')) {
      _line = _boundaryAs<int>(raw_line, linePointer, violations);
    }
    final Object? raw_column = rawMap['column'];
    int? _column;
    if (rawMap.containsKey('column')) {
      _column = _boundaryAs<int>(raw_column, columnPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<BoundaryViolation>(
        targetType: 'BoundaryViolation',
        violations: violations,
      );
    }
    return BoundaryOk<BoundaryViolation>(
      BoundaryViolation.fromTrusted(
        rule: _rule!,
        path: _path!,
        message: _message!,
        line: rawMap.containsKey('line') ? _line! : _zorphyDefault_line(),
        column: rawMap.containsKey('column')
            ? _column!
            : _zorphyDefault_column(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding BoundaryViolation',
      );
    }
    final map = <String, Object?>{};
    map['rule'] = EnumName(this.rule).name;
    map['path'] = this.path;
    map['message'] = this.message;
    map['line'] = this.line;
    map['column'] = this.column;
    return map;
  }

  static int _zorphyDefault_line() {
    return 0;
  }

  static int _zorphyDefault_column() {
    return 0;
  }

  static ZorphyBoundaryResult<BoundaryViolation> fromJson(
    Map<String, dynamic> json,
  ) {
    return BoundaryViolation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [BoundaryViolation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<BoundaryViolation, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      rulePointer => ZorphyLens<BoundaryViolation, Object?>(
        path: rulePointer,
        get: (root) => root.rule,
        set: (root, value) => root.copyWith(rule: value as BoundaryRule),
      ),
      pathPointer => ZorphyLens<BoundaryViolation, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      messagePointer => ZorphyLens<BoundaryViolation, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      linePointer => ZorphyLens<BoundaryViolation, Object?>(
        path: linePointer,
        get: (root) => root.line,
        set: (root, value) => root.copyWith(line: value as int),
      ),
      columnPointer => ZorphyLens<BoundaryViolation, Object?>(
        path: columnPointer,
        get: (root) => root.column,
        set: (root, value) => root.copyWith(column: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class BoundaryViolationCopyWith {
  BoundaryViolation call({
    BoundaryRule? rule,
    String? path,
    String? message,
    int? line,
    int? column,
  });
}

final class _BoundaryViolationCopyWith implements BoundaryViolationCopyWith {
  const _BoundaryViolationCopyWith(this._value);

  final BoundaryViolation _value;

  @override
  BoundaryViolation call({
    Object? rule,
    Object? path,
    Object? message,
    Object? line,
    Object? column,
  }) {
    _value;
    return BoundaryViolation.fromTrusted(
      rule: rule == null ? _value.rule : rule as BoundaryRule,
      path: path == null ? _value.path : path as String,
      message: message == null ? _value.message : message as String,
      line: line == null ? _value.line : line as int,
      column: column == null ? _value.column : column as int,
    );
  }
}

class BoundaryViolationMockData {
  BoundaryViolationMockData._();

  static BoundaryViolation single({int seed = 0, int depth = 0}) {
    return BoundaryViolation.fromTrusted(
      rule: BoundaryRule.values[seed % BoundaryRule.values.length],
      path: 'path-${seed}',
      message: 'message-${seed}',
      line: seed % 97 + 844,
      column: seed % 97 + 134,
    );
  }

  static BoundaryViolation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<BoundaryViolation> list({int count = 10}) {
    return List<BoundaryViolation>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class BoundaryViolationWireFixtures {
  BoundaryViolationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return BoundaryViolationMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('rule'));
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('message'));
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['line'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['column'] = 'not-an-int');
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

/// Typed lenses over [BoundaryViolation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `BoundaryViolation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class BoundaryViolationLenses {
  const BoundaryViolationLenses();

  ZorphyLens<BoundaryViolation, BoundaryRule> get rule =>
      const ZorphyLens<BoundaryViolation, BoundaryRule>(
        path: BoundaryViolation.rulePointer,
        get: _getRule,
        set: _setRule,
      );

  static BoundaryRule _getRule(BoundaryViolation root) => root.rule;

  static BoundaryViolation _setRule(
    BoundaryViolation root,
    BoundaryRule value,
  ) => root.copyWith(rule: value);

  ZorphyLens<BoundaryViolation, String> get path =>
      const ZorphyLens<BoundaryViolation, String>(
        path: BoundaryViolation.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(BoundaryViolation root) => root.path;

  static BoundaryViolation _setPath(BoundaryViolation root, String value) =>
      root.copyWith(path: value);

  ZorphyLens<BoundaryViolation, String> get message =>
      const ZorphyLens<BoundaryViolation, String>(
        path: BoundaryViolation.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(BoundaryViolation root) => root.message;

  static BoundaryViolation _setMessage(BoundaryViolation root, String value) =>
      root.copyWith(message: value);

  ZorphyLens<BoundaryViolation, int> get line =>
      const ZorphyLens<BoundaryViolation, int>(
        path: BoundaryViolation.linePointer,
        get: _getLine,
        set: _setLine,
      );

  static int _getLine(BoundaryViolation root) => root.line;

  static BoundaryViolation _setLine(BoundaryViolation root, int value) =>
      root.copyWith(line: value);

  ZorphyLens<BoundaryViolation, int> get column =>
      const ZorphyLens<BoundaryViolation, int>(
        path: BoundaryViolation.columnPointer,
        get: _getColumn,
        set: _setColumn,
      );

  static int _getColumn(BoundaryViolation root) => root.column;

  static BoundaryViolation _setColumn(BoundaryViolation root, int value) =>
      root.copyWith(column: value);
}

/// Typed field descriptors over [BoundaryViolation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `BoundaryViolationFields.all`.
abstract final class BoundaryViolationFields {
  static const ZorphyField<BoundaryViolation, BoundaryRule> rule =
      ZorphyField<BoundaryViolation, BoundaryRule>(
        name: 'rule',
        jsonKey: 'rule',
        pointer: BoundaryViolation.rulePointer,
        get: _getRule,
        set: _setRule,
      );

  static const ZorphyField<BoundaryViolation, String> path =
      ZorphyField<BoundaryViolation, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: BoundaryViolation.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<BoundaryViolation, String> message =
      ZorphyField<BoundaryViolation, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: BoundaryViolation.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<BoundaryViolation, int> line =
      ZorphyField<BoundaryViolation, int>(
        name: 'line',
        jsonKey: 'line',
        pointer: BoundaryViolation.linePointer,
        get: _getLine,
        set: _setLine,
      );

  static const ZorphyField<BoundaryViolation, int> column =
      ZorphyField<BoundaryViolation, int>(
        name: 'column',
        jsonKey: 'column',
        pointer: BoundaryViolation.columnPointer,
        get: _getColumn,
        set: _setColumn,
      );

  static final List<ZorphyField<BoundaryViolation, Object?>> all =
      List.unmodifiable([
        rule.asObject,
        path.asObject,
        message.asObject,
        line.asObject,
        column.asObject,
      ]);

  static BoundaryRule _getRule(BoundaryViolation root) => root.rule;

  static BoundaryViolation _setRule(
    BoundaryViolation root,
    BoundaryRule value,
  ) => root.copyWith(rule: value);

  static String _getPath(BoundaryViolation root) => root.path;

  static BoundaryViolation _setPath(BoundaryViolation root, String value) =>
      root.copyWith(path: value);

  static String _getMessage(BoundaryViolation root) => root.message;

  static BoundaryViolation _setMessage(BoundaryViolation root, String value) =>
      root.copyWith(message: value);

  static int _getLine(BoundaryViolation root) => root.line;

  static BoundaryViolation _setLine(BoundaryViolation root, int value) =>
      root.copyWith(line: value);

  static int _getColumn(BoundaryViolation root) => root.column;

  static BoundaryViolation _setColumn(BoundaryViolation root, int value) =>
      root.copyWith(column: value);
}

/// The reflection-free value descriptor for [BoundaryViolation] (arrrrny/zorphy#1167).
final class _BoundaryViolationDescriptor
    implements ZorphyValueDescriptor<BoundaryViolation> {
  const _BoundaryViolationDescriptor._();

  static final List<ZorphyDescriptorField<BoundaryViolation, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<BoundaryViolation, Object?>(
      'rule',
      (entity) => entity.rule,
      (entity, value) => entity.copyWith(rule: value as BoundaryRule),
    )),
    (ZorphyDescriptorField<BoundaryViolation, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
    (ZorphyDescriptorField<BoundaryViolation, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
    (ZorphyDescriptorField<BoundaryViolation, Object?>(
      'line',
      (entity) => entity.line,
      (entity, value) => entity.copyWith(line: value as int),
    )),
    (ZorphyDescriptorField<BoundaryViolation, Object?>(
      'column',
      (entity) => entity.column,
      (entity, value) => entity.copyWith(column: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    BoundaryViolation.rulePointer,
    BoundaryViolation.pathPointer,
    BoundaryViolation.messagePointer,
    BoundaryViolation.linePointer,
    BoundaryViolation.columnPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    BoundaryViolation.rulePointer,
    BoundaryViolation.pathPointer,
    BoundaryViolation.messagePointer,
    BoundaryViolation.linePointer,
    BoundaryViolation.columnPointer,
  ];

  String get typeName {
    return 'BoundaryViolation';
  }

  List<ZorphyDescriptorField<BoundaryViolation, Object?>> get fields {
    return [
      ZorphyDescriptorField<BoundaryViolation, Object?>(
        'rule',
        (entity) => entity.rule,
        (entity, value) => entity.copyWith(rule: value as BoundaryRule),
      ),
      ZorphyDescriptorField<BoundaryViolation, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
      ZorphyDescriptorField<BoundaryViolation, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
      ZorphyDescriptorField<BoundaryViolation, Object?>(
        'line',
        (entity) => entity.line,
        (entity, value) => entity.copyWith(line: value as int),
      ),
      ZorphyDescriptorField<BoundaryViolation, Object?>(
        'column',
        (entity) => entity.column,
        (entity, value) => entity.copyWith(column: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(BoundaryViolation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<BoundaryViolation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return BoundaryViolation.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<BoundaryViolation, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<BoundaryViolation, Object?>?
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
