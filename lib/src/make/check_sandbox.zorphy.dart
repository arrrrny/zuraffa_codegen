// dart format width=80
part of 'check_sandbox.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CheckOutcome
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const CheckOutcome({
    required this.ok,
    required this.report,
    this.sandboxPath,
  });

  const CheckOutcome.fromTrusted({
    required this.ok,
    required this.report,
    this.sandboxPath,
  });

  final bool ok;

  final String report;

  final String? sandboxPath;

  static const CheckOutcomeLenses lenses = CheckOutcomeLenses();

  static const ZorphyValueDescriptor<CheckOutcome> descriptor =
      _CheckOutcomeDescriptor._();

  static const String okPointer = '/ok';

  static const String reportPointer = '/report';

  static const String sandboxPathPointer = '/sandboxPath';

  CheckOutcomeCopyWith get copyWith => _CheckOutcomeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CheckOutcome &&
        this.ok == other.ok &&
        this.report == other.report &&
        this.sandboxPath == other.sandboxPath;
  }

  @override
  int get hashCode => Object.hashAll([ok, report, sandboxPath]);

  @override
  String toString() =>
      'CheckOutcome(ok: ${ok}, report: ${report}, sandboxPath: ${sandboxPath})';

  static ZorphyBoundaryResult<CheckOutcome> fromWire(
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
      return BoundaryErr<CheckOutcome>(
        targetType: 'CheckOutcome',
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
        if (!<String>{'ok', 'report', 'sandboxPath'}.contains(key)) {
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
    final Object? raw_ok = rawMap['ok'];
    final bool? _ok = _boundaryAs<bool>(raw_ok, okPointer, violations);
    final Object? raw_report = rawMap['report'];
    final String? _report = _boundaryAs<String>(
      raw_report,
      reportPointer,
      violations,
    );
    final Object? raw_sandboxPath = rawMap['sandboxPath'];
    String? _sandboxPath;
    if (raw_sandboxPath != null) {
      _sandboxPath = _boundaryAs<String>(
        raw_sandboxPath,
        sandboxPathPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CheckOutcome>(
        targetType: 'CheckOutcome',
        violations: violations,
      );
    }
    return BoundaryOk<CheckOutcome>(
      CheckOutcome.fromTrusted(
        ok: _ok!,
        report: _report!,
        sandboxPath: _sandboxPath,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CheckOutcome',
      );
    }
    final map = <String, Object?>{};
    map['ok'] = this.ok;
    map['report'] = this.report;
    final _sandboxPath = this.sandboxPath;
    if (_sandboxPath != null) {
      map['sandboxPath'] = _sandboxPath;
    }
    return map;
  }

  static ZorphyBoundaryResult<CheckOutcome> fromJson(
    Map<String, dynamic> json,
  ) {
    return CheckOutcome.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CheckOutcome].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CheckOutcome, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      okPointer => ZorphyLens<CheckOutcome, Object?>(
        path: okPointer,
        get: (root) => root.ok,
        set: (root, value) => root.copyWith(ok: value as bool),
      ),
      reportPointer => ZorphyLens<CheckOutcome, Object?>(
        path: reportPointer,
        get: (root) => root.report,
        set: (root, value) => root.copyWith(report: value as String),
      ),
      sandboxPathPointer => ZorphyLens<CheckOutcome, Object?>(
        path: sandboxPathPointer,
        get: (root) => root.sandboxPath,
        set: (root, value) => root.copyWith(sandboxPath: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CheckOutcomeCopyWith {
  CheckOutcome call({
    bool? ok,
    String? report,
    Object? sandboxPath = _sentinel,
  });
}

final class _CheckOutcomeCopyWith implements CheckOutcomeCopyWith {
  const _CheckOutcomeCopyWith(this._value);

  final CheckOutcome _value;

  @override
  CheckOutcome call({
    Object? ok,
    Object? report,
    Object? sandboxPath = _sentinel,
  }) {
    _value;
    return CheckOutcome.fromTrusted(
      ok: ok == null ? _value.ok : ok as bool,
      report: report == null ? _value.report : report as String,
      sandboxPath: _zorphyCopyWithIdentical(sandboxPath, _sentinel)
          ? _value.sandboxPath
          : sandboxPath as String?,
    );
  }
}

class CheckOutcomeMockData {
  CheckOutcomeMockData._();

  static CheckOutcome single({int seed = 0, int depth = 0}) {
    return CheckOutcome.fromTrusted(
      ok: seed.isEven,
      report: 'report-${seed}',
      sandboxPath: 'sandboxpath-${seed}',
    );
  }

  static CheckOutcome? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CheckOutcome> list({int count = 10}) {
    return List<CheckOutcome>.generate(count, (index) => single(seed: index));
  }
}

class CheckOutcomeWireFixtures {
  CheckOutcomeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CheckOutcomeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('ok'));
    maps.add(Map<String, Object?>.of(base)..['ok'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('report'));
    maps.add(Map<String, Object?>.of(base)..['report'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['sandboxPath'] = 12345);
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

/// Typed lenses over [CheckOutcome] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CheckOutcome.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CheckOutcomeLenses {
  const CheckOutcomeLenses();

  ZorphyLens<CheckOutcome, bool> get ok => const ZorphyLens<CheckOutcome, bool>(
    path: CheckOutcome.okPointer,
    get: _getOk,
    set: _setOk,
  );

  static bool _getOk(CheckOutcome root) => root.ok;

  static CheckOutcome _setOk(CheckOutcome root, bool value) =>
      root.copyWith(ok: value);

  ZorphyLens<CheckOutcome, String> get report =>
      const ZorphyLens<CheckOutcome, String>(
        path: CheckOutcome.reportPointer,
        get: _getReport,
        set: _setReport,
      );

  static String _getReport(CheckOutcome root) => root.report;

  static CheckOutcome _setReport(CheckOutcome root, String value) =>
      root.copyWith(report: value);

  ZorphyLens<CheckOutcome, String?> get sandboxPath =>
      const ZorphyLens<CheckOutcome, String?>(
        path: CheckOutcome.sandboxPathPointer,
        get: _getSandboxPath,
        set: _setSandboxPath,
      );

  static String? _getSandboxPath(CheckOutcome root) => root.sandboxPath;

  static CheckOutcome _setSandboxPath(CheckOutcome root, String? value) =>
      root.copyWith(sandboxPath: value);
}

/// Typed field descriptors over [CheckOutcome] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CheckOutcomeFields.all`.
abstract final class CheckOutcomeFields {
  static const ZorphyField<CheckOutcome, bool> ok =
      ZorphyField<CheckOutcome, bool>(
        name: 'ok',
        jsonKey: 'ok',
        pointer: CheckOutcome.okPointer,
        get: _getOk,
        set: _setOk,
      );

  static const ZorphyField<CheckOutcome, String> report =
      ZorphyField<CheckOutcome, String>(
        name: 'report',
        jsonKey: 'report',
        pointer: CheckOutcome.reportPointer,
        get: _getReport,
        set: _setReport,
      );

  static const ZorphyField<CheckOutcome, String?> sandboxPath =
      ZorphyField<CheckOutcome, String?>(
        name: 'sandboxPath',
        jsonKey: 'sandboxPath',
        pointer: CheckOutcome.sandboxPathPointer,
        get: _getSandboxPath,
        set: _setSandboxPath,
      );

  static final List<ZorphyField<CheckOutcome, Object?>> all = List.unmodifiable(
    [ok.asObject, report.asObject, sandboxPath.asObject],
  );

  static bool _getOk(CheckOutcome root) => root.ok;

  static CheckOutcome _setOk(CheckOutcome root, bool value) =>
      root.copyWith(ok: value);

  static String _getReport(CheckOutcome root) => root.report;

  static CheckOutcome _setReport(CheckOutcome root, String value) =>
      root.copyWith(report: value);

  static String? _getSandboxPath(CheckOutcome root) => root.sandboxPath;

  static CheckOutcome _setSandboxPath(CheckOutcome root, String? value) =>
      root.copyWith(sandboxPath: value);
}

/// The reflection-free value descriptor for [CheckOutcome] (arrrrny/zorphy#1167).
final class _CheckOutcomeDescriptor
    implements ZorphyValueDescriptor<CheckOutcome> {
  const _CheckOutcomeDescriptor._();

  static final List<ZorphyDescriptorField<CheckOutcome, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CheckOutcome, Object?>(
      'ok',
      (entity) => entity.ok,
      (entity, value) => entity.copyWith(ok: value as bool),
    )),
    (ZorphyDescriptorField<CheckOutcome, Object?>(
      'report',
      (entity) => entity.report,
      (entity, value) => entity.copyWith(report: value as String),
    )),
    (ZorphyDescriptorField<CheckOutcome, Object?>(
      'sandboxPath',
      (entity) => entity.sandboxPath,
      (entity, value) => entity.copyWith(sandboxPath: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CheckOutcome.okPointer,
    CheckOutcome.reportPointer,
    CheckOutcome.sandboxPathPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CheckOutcome.okPointer,
    CheckOutcome.reportPointer,
    CheckOutcome.sandboxPathPointer,
  ];

  String get typeName {
    return 'CheckOutcome';
  }

  List<ZorphyDescriptorField<CheckOutcome, Object?>> get fields {
    return [
      ZorphyDescriptorField<CheckOutcome, Object?>(
        'ok',
        (entity) => entity.ok,
        (entity, value) => entity.copyWith(ok: value as bool),
      ),
      ZorphyDescriptorField<CheckOutcome, Object?>(
        'report',
        (entity) => entity.report,
        (entity, value) => entity.copyWith(report: value as String),
      ),
      ZorphyDescriptorField<CheckOutcome, Object?>(
        'sandboxPath',
        (entity) => entity.sandboxPath,
        (entity, value) => entity.copyWith(sandboxPath: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(CheckOutcome entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CheckOutcome> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CheckOutcome.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CheckOutcome, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CheckOutcome, Object?>? _descriptorByPointer(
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
