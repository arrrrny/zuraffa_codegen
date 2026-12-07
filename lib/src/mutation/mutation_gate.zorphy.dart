// dart format width=80
part of 'mutation_gate.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class ShardSpec implements ZorphyValueBase {
  const ShardSpec.fromTrusted({required this.index, required this.count});

  final int index;

  final int count;

  static const ShardSpecLenses lenses = ShardSpecLenses();

  ShardSpecCopyWith get copyWith => _ShardSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShardSpec &&
        this.index == other.index &&
        this.count == other.count;
  }

  @override
  int get hashCode => Object.hashAll([index, count]);

  @override
  String toString() => 'ShardSpec(index: ${index}, count: ${count})';

  static ZorphyBoundaryResult<ShardSpec> fromWire(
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
      return BoundaryErr<ShardSpec>(
        targetType: 'ShardSpec',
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
        if (!<String>{'index', 'count'}.contains(key)) {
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
    final Object? raw_index = rawMap['index'];
    final int? _index = _boundaryAs<int>(raw_index, '/index', violations);
    final Object? raw_count = rawMap['count'];
    final int? _count = _boundaryAs<int>(raw_count, '/count', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<ShardSpec>(
        targetType: 'ShardSpec',
        violations: violations,
      );
    }
    return BoundaryOk<ShardSpec>(
      ShardSpec.fromTrusted(index: _index!, count: _count!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth 64 while encoding ShardSpec',
      );
    }
    final map = <String, Object?>{};
    map['index'] = this.index;
    map['count'] = this.count;
    return map;
  }

  static ZorphyBoundaryResult<ShardSpec> fromJson(Map<String, dynamic> json) {
    return ShardSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ShardSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ShardSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      '/index' => ZorphyLens<ShardSpec, Object?>(
        path: '/index',
        get: (root) => root.index,
        set: (root, value) => root.copyWith(index: value as int),
      ),
      '/count' => ZorphyLens<ShardSpec, Object?>(
        path: '/count',
        get: (root) => root.count,
        set: (root, value) => root.copyWith(count: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class ShardSpecCopyWith {
  ShardSpec call({int? index, int? count});
}

final class _ShardSpecCopyWith implements ShardSpecCopyWith {
  const _ShardSpecCopyWith(this._value);

  final ShardSpec _value;

  @override
  ShardSpec call({Object? index, Object? count}) {
    _value;
    return ShardSpec.fromTrusted(
      index: index == null ? _value.index : index as int,
      count: count == null ? _value.count : count as int,
    );
  }
}

class ShardSpecMockData {
  ShardSpecMockData._();

  static ShardSpec single({int seed = 0}) {
    return ShardSpec.fromTrusted(index: seed % 97 + 66, count: seed % 97 + 343);
  }

  static List<ShardSpec> list({int count = 10}) {
    return List<ShardSpec>.generate(count, (index) => single(seed: index));
  }
}

final class Mutant implements ZorphyValueBase {
  const Mutant.fromTrusted({
    required this.file,
    required this.line,
    required this.from,
    required this.to,
  });

  final String file;

  final int line;

  final String from;

  final String to;

  static const MutantLenses lenses = MutantLenses();

  MutantCopyWith get copyWith => _MutantCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Mutant &&
        this.file == other.file &&
        this.line == other.line &&
        this.from == other.from &&
        this.to == other.to;
  }

  @override
  int get hashCode => Object.hashAll([file, line, from, to]);

  @override
  String toString() =>
      'Mutant(file: ${file}, line: ${line}, from: ${from}, to: ${to})';

  static ZorphyBoundaryResult<Mutant> fromWire(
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
      return BoundaryErr<Mutant>(
        targetType: 'Mutant',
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
        if (!<String>{'file', 'line', 'from', 'to'}.contains(key)) {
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
    final Object? raw_from = rawMap['from'];
    final String? _from = _boundaryAs<String>(raw_from, '/from', violations);
    final Object? raw_to = rawMap['to'];
    final String? _to = _boundaryAs<String>(raw_to, '/to', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<Mutant>(targetType: 'Mutant', violations: violations);
    }
    return BoundaryOk<Mutant>(
      Mutant.fromTrusted(file: _file!, line: _line!, from: _from!, to: _to!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth 64 while encoding Mutant',
      );
    }
    final map = <String, Object?>{};
    map['file'] = this.file;
    map['line'] = this.line;
    map['from'] = this.from;
    map['to'] = this.to;
    return map;
  }

  static ZorphyBoundaryResult<Mutant> fromJson(Map<String, dynamic> json) {
    return Mutant.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Mutant].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Mutant, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      '/file' => ZorphyLens<Mutant, Object?>(
        path: '/file',
        get: (root) => root.file,
        set: (root, value) => root.copyWith(file: value as String),
      ),
      '/line' => ZorphyLens<Mutant, Object?>(
        path: '/line',
        get: (root) => root.line,
        set: (root, value) => root.copyWith(line: value as int),
      ),
      '/from' => ZorphyLens<Mutant, Object?>(
        path: '/from',
        get: (root) => root.from,
        set: (root, value) => root.copyWith(from: value as String),
      ),
      '/to' => ZorphyLens<Mutant, Object?>(
        path: '/to',
        get: (root) => root.to,
        set: (root, value) => root.copyWith(to: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class MutantCopyWith {
  Mutant call({String? file, int? line, String? from, String? to});
}

final class _MutantCopyWith implements MutantCopyWith {
  const _MutantCopyWith(this._value);

  final Mutant _value;

  @override
  Mutant call({Object? file, Object? line, Object? from, Object? to}) {
    _value;
    return Mutant.fromTrusted(
      file: file == null ? _value.file : file as String,
      line: line == null ? _value.line : line as int,
      from: from == null ? _value.from : from as String,
      to: to == null ? _value.to : to as String,
    );
  }
}

class MutantMockData {
  MutantMockData._();

  static Mutant single({int seed = 0}) {
    return Mutant.fromTrusted(
      file: 'file-${seed}',
      line: seed % 97 + 844,
      from: 'from-${seed}',
      to: 'to-${seed}',
    );
  }

  static List<Mutant> list({int count = 10}) {
    return List<Mutant>.generate(count, (index) => single(seed: index));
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

/// Typed lenses over [ShardSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ShardSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ShardSpecLenses {
  const ShardSpecLenses();

  ZorphyLens<ShardSpec, int> get index => const ZorphyLens<ShardSpec, int>(
    path: '/index',
    get: _getIndex,
    set: _setIndex,
  );

  static int _getIndex(ShardSpec root) => root.index;

  static ShardSpec _setIndex(ShardSpec root, int value) =>
      root.copyWith(index: value);

  ZorphyLens<ShardSpec, int> get count => const ZorphyLens<ShardSpec, int>(
    path: '/count',
    get: _getCount,
    set: _setCount,
  );

  static int _getCount(ShardSpec root) => root.count;

  static ShardSpec _setCount(ShardSpec root, int value) =>
      root.copyWith(count: value);
}

/// Typed lenses over [Mutant] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Mutant.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class MutantLenses {
  const MutantLenses();

  ZorphyLens<Mutant, String> get file => const ZorphyLens<Mutant, String>(
    path: '/file',
    get: _getFile,
    set: _setFile,
  );

  static String _getFile(Mutant root) => root.file;

  static Mutant _setFile(Mutant root, String value) =>
      root.copyWith(file: value);

  ZorphyLens<Mutant, int> get line => const ZorphyLens<Mutant, int>(
    path: '/line',
    get: _getLine,
    set: _setLine,
  );

  static int _getLine(Mutant root) => root.line;

  static Mutant _setLine(Mutant root, int value) => root.copyWith(line: value);

  ZorphyLens<Mutant, String> get from => const ZorphyLens<Mutant, String>(
    path: '/from',
    get: _getFrom,
    set: _setFrom,
  );

  static String _getFrom(Mutant root) => root.from;

  static Mutant _setFrom(Mutant root, String value) =>
      root.copyWith(from: value);

  ZorphyLens<Mutant, String> get to =>
      const ZorphyLens<Mutant, String>(path: '/to', get: _getTo, set: _setTo);

  static String _getTo(Mutant root) => root.to;

  static Mutant _setTo(Mutant root, String value) => root.copyWith(to: value);
}

/// Typed field descriptors over [ShardSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ShardSpecFields.all`.
abstract final class ShardSpecFields {
  static const ZorphyField<ShardSpec, int> index = ZorphyField<ShardSpec, int>(
    name: 'index',
    jsonKey: 'index',
    pointer: '/index',
    get: _getIndex,
    set: _setIndex,
  );

  static const ZorphyField<ShardSpec, int> count = ZorphyField<ShardSpec, int>(
    name: 'count',
    jsonKey: 'count',
    pointer: '/count',
    get: _getCount,
    set: _setCount,
  );

  static final List<ZorphyField<ShardSpec, Object?>> all = List.unmodifiable([
    index.asObject,
    count.asObject,
  ]);

  static int _getIndex(ShardSpec root) => root.index;

  static ShardSpec _setIndex(ShardSpec root, int value) =>
      root.copyWith(index: value);

  static int _getCount(ShardSpec root) => root.count;

  static ShardSpec _setCount(ShardSpec root, int value) =>
      root.copyWith(count: value);
}

/// Typed field descriptors over [Mutant] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `MutantFields.all`.
abstract final class MutantFields {
  static const ZorphyField<Mutant, String> file = ZorphyField<Mutant, String>(
    name: 'file',
    jsonKey: 'file',
    pointer: '/file',
    get: _getFile,
    set: _setFile,
  );

  static const ZorphyField<Mutant, int> line = ZorphyField<Mutant, int>(
    name: 'line',
    jsonKey: 'line',
    pointer: '/line',
    get: _getLine,
    set: _setLine,
  );

  static const ZorphyField<Mutant, String> from = ZorphyField<Mutant, String>(
    name: 'from',
    jsonKey: 'from',
    pointer: '/from',
    get: _getFrom,
    set: _setFrom,
  );

  static const ZorphyField<Mutant, String> to = ZorphyField<Mutant, String>(
    name: 'to',
    jsonKey: 'to',
    pointer: '/to',
    get: _getTo,
    set: _setTo,
  );

  static final List<ZorphyField<Mutant, Object?>> all = List.unmodifiable([
    file.asObject,
    line.asObject,
    from.asObject,
    to.asObject,
  ]);

  static String _getFile(Mutant root) => root.file;

  static Mutant _setFile(Mutant root, String value) =>
      root.copyWith(file: value);

  static int _getLine(Mutant root) => root.line;

  static Mutant _setLine(Mutant root, int value) => root.copyWith(line: value);

  static String _getFrom(Mutant root) => root.from;

  static Mutant _setFrom(Mutant root, String value) =>
      root.copyWith(from: value);

  static String _getTo(Mutant root) => root.to;

  static Mutant _setTo(Mutant root, String value) => root.copyWith(to: value);
}
