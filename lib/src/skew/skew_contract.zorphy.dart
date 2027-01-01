// dart format width=80
part of 'skew_contract.dart';

// ignore_for_file: type=lint
final class SkewResult implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SkewResult({
    required this.ok,
    required this.outcome,
    required this.report,
  });

  const SkewResult.fromTrusted({
    required this.ok,
    required this.outcome,
    required this.report,
  });

  final bool ok;

  final SkewOutcome outcome;

  final String report;

  static const SkewResultLenses lenses = SkewResultLenses();

  static const ZorphyValueDescriptor<SkewResult> descriptor =
      _SkewResultDescriptor._();

  static const String okPointer = '/ok';

  static const String outcomePointer = '/outcome';

  static const String reportPointer = '/report';

  SkewResultCopyWith get copyWith => _SkewResultCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkewResult &&
        this.ok == other.ok &&
        this.outcome == other.outcome &&
        this.report == other.report;
  }

  @override
  int get hashCode => Object.hashAll([ok, outcome, report]);

  @override
  String toString() =>
      'SkewResult(ok: ${ok}, outcome: ${outcome}, report: ${report})';

  static ZorphyBoundaryResult<SkewResult> fromWire(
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
      return BoundaryErr<SkewResult>(
        targetType: 'SkewResult',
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
        if (!<String>{'ok', 'outcome', 'report'}.contains(key)) {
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
    final Object? raw_outcome = rawMap['outcome'];
    final SkewOutcome? _outcome = ZorphyPatchWire.enumByName<SkewOutcome>(
      SkewOutcome.values,
      raw_outcome,
      outcomePointer,
      violations,
    );
    final Object? raw_report = rawMap['report'];
    final String? _report = _boundaryAs<String>(
      raw_report,
      reportPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SkewResult>(
        targetType: 'SkewResult',
        violations: violations,
      );
    }
    return BoundaryOk<SkewResult>(
      SkewResult.fromTrusted(ok: _ok!, outcome: _outcome!, report: _report!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SkewResult',
      );
    }
    final map = <String, Object?>{};
    map['ok'] = this.ok;
    map['outcome'] = EnumName(this.outcome).name;
    map['report'] = this.report;
    return map;
  }

  static ZorphyBoundaryResult<SkewResult> fromJson(Map<String, dynamic> json) {
    return SkewResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SkewResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SkewResult, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      okPointer => ZorphyLens<SkewResult, Object?>(
        path: okPointer,
        get: (root) => root.ok,
        set: (root, value) => root.copyWith(ok: value as bool),
      ),
      outcomePointer => ZorphyLens<SkewResult, Object?>(
        path: outcomePointer,
        get: (root) => root.outcome,
        set: (root, value) => root.copyWith(outcome: value as SkewOutcome),
      ),
      reportPointer => ZorphyLens<SkewResult, Object?>(
        path: reportPointer,
        get: (root) => root.report,
        set: (root, value) => root.copyWith(report: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SkewResultCopyWith {
  SkewResult call({bool? ok, SkewOutcome? outcome, String? report});
}

final class _SkewResultCopyWith implements SkewResultCopyWith {
  const _SkewResultCopyWith(this._value);

  final SkewResult _value;

  @override
  SkewResult call({Object? ok, Object? outcome, Object? report}) {
    _value;
    return SkewResult.fromTrusted(
      ok: ok == null ? _value.ok : ok as bool,
      outcome: outcome == null ? _value.outcome : outcome as SkewOutcome,
      report: report == null ? _value.report : report as String,
    );
  }
}

class SkewResultMockData {
  SkewResultMockData._();

  static SkewResult single({int seed = 0, int depth = 0}) {
    return SkewResult.fromTrusted(
      ok: seed.isEven,
      outcome: SkewOutcome.values[seed % SkewOutcome.values.length],
      report: 'report-${seed}',
    );
  }

  static SkewResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SkewResult> list({int count = 10}) {
    return List<SkewResult>.generate(count, (index) => single(seed: index));
  }
}

class SkewResultWireFixtures {
  SkewResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SkewResultMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('ok'));
    maps.add(Map<String, Object?>.of(base)..['ok'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('outcome'));
    maps.add(Map<String, Object?>.of(base)..remove('report'));
    maps.add(Map<String, Object?>.of(base)..['report'] = 12345);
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

/// Typed lenses over [SkewResult] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SkewResult.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SkewResultLenses {
  const SkewResultLenses();

  ZorphyLens<SkewResult, bool> get ok => const ZorphyLens<SkewResult, bool>(
    path: SkewResult.okPointer,
    get: _getOk,
    set: _setOk,
  );

  static bool _getOk(SkewResult root) => root.ok;

  static SkewResult _setOk(SkewResult root, bool value) =>
      root.copyWith(ok: value);

  ZorphyLens<SkewResult, SkewOutcome> get outcome =>
      const ZorphyLens<SkewResult, SkewOutcome>(
        path: SkewResult.outcomePointer,
        get: _getOutcome,
        set: _setOutcome,
      );

  static SkewOutcome _getOutcome(SkewResult root) => root.outcome;

  static SkewResult _setOutcome(SkewResult root, SkewOutcome value) =>
      root.copyWith(outcome: value);

  ZorphyLens<SkewResult, String> get report =>
      const ZorphyLens<SkewResult, String>(
        path: SkewResult.reportPointer,
        get: _getReport,
        set: _setReport,
      );

  static String _getReport(SkewResult root) => root.report;

  static SkewResult _setReport(SkewResult root, String value) =>
      root.copyWith(report: value);
}

/// Typed field descriptors over [SkewResult] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SkewResultFields.all`.
abstract final class SkewResultFields {
  static const ZorphyField<SkewResult, bool> ok = ZorphyField<SkewResult, bool>(
    name: 'ok',
    jsonKey: 'ok',
    pointer: SkewResult.okPointer,
    get: _getOk,
    set: _setOk,
  );

  static const ZorphyField<SkewResult, SkewOutcome> outcome =
      ZorphyField<SkewResult, SkewOutcome>(
        name: 'outcome',
        jsonKey: 'outcome',
        pointer: SkewResult.outcomePointer,
        get: _getOutcome,
        set: _setOutcome,
      );

  static const ZorphyField<SkewResult, String> report =
      ZorphyField<SkewResult, String>(
        name: 'report',
        jsonKey: 'report',
        pointer: SkewResult.reportPointer,
        get: _getReport,
        set: _setReport,
      );

  static final List<ZorphyField<SkewResult, Object?>> all = List.unmodifiable([
    ok.asObject,
    outcome.asObject,
    report.asObject,
  ]);

  static bool _getOk(SkewResult root) => root.ok;

  static SkewResult _setOk(SkewResult root, bool value) =>
      root.copyWith(ok: value);

  static SkewOutcome _getOutcome(SkewResult root) => root.outcome;

  static SkewResult _setOutcome(SkewResult root, SkewOutcome value) =>
      root.copyWith(outcome: value);

  static String _getReport(SkewResult root) => root.report;

  static SkewResult _setReport(SkewResult root, String value) =>
      root.copyWith(report: value);
}

/// The reflection-free value descriptor for [SkewResult] (arrrrny/zorphy#1167).
final class _SkewResultDescriptor implements ZorphyValueDescriptor<SkewResult> {
  const _SkewResultDescriptor._();

  static final List<ZorphyDescriptorField<SkewResult, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SkewResult, Object?>(
      'ok',
      (entity) => entity.ok,
      (entity, value) => entity.copyWith(ok: value as bool),
    )),
    (ZorphyDescriptorField<SkewResult, Object?>(
      'outcome',
      (entity) => entity.outcome,
      (entity, value) => entity.copyWith(outcome: value as SkewOutcome),
    )),
    (ZorphyDescriptorField<SkewResult, Object?>(
      'report',
      (entity) => entity.report,
      (entity, value) => entity.copyWith(report: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SkewResult.okPointer,
    SkewResult.outcomePointer,
    SkewResult.reportPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SkewResult.okPointer,
    SkewResult.outcomePointer,
    SkewResult.reportPointer,
  ];

  String get typeName {
    return 'SkewResult';
  }

  List<ZorphyDescriptorField<SkewResult, Object?>> get fields {
    return [
      ZorphyDescriptorField<SkewResult, Object?>(
        'ok',
        (entity) => entity.ok,
        (entity, value) => entity.copyWith(ok: value as bool),
      ),
      ZorphyDescriptorField<SkewResult, Object?>(
        'outcome',
        (entity) => entity.outcome,
        (entity, value) => entity.copyWith(outcome: value as SkewOutcome),
      ),
      ZorphyDescriptorField<SkewResult, Object?>(
        'report',
        (entity) => entity.report,
        (entity, value) => entity.copyWith(report: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(SkewResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SkewResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SkewResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SkewResult, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SkewResult, Object?>? _descriptorByPointer(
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
