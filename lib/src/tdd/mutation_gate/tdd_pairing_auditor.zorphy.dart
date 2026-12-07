// dart format width=80
part of 'tdd_pairing_auditor.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class PairingFinding implements ZorphyValueBase {
  const PairingFinding.fromTrusted({
    required this.source,
    required this.severity,
    required this.message,
  });

  final String source;

  final PairingSeverity severity;

  final String message;

  static const PairingFindingLenses lenses = PairingFindingLenses();

  PairingFindingCopyWith get copyWith => _PairingFindingCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PairingFinding &&
        this.source == other.source &&
        this.severity == other.severity &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([source, severity, message]);

  @override
  String toString() =>
      'PairingFinding(source: ${source}, severity: ${severity}, message: ${message})';

  static ZorphyBoundaryResult<PairingFinding> fromWire(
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
      return BoundaryErr<PairingFinding>(
        targetType: 'PairingFinding',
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
        if (!<String>{'source', 'severity', 'message'}.contains(key)) {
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
    final Object? raw_source = rawMap['source'];
    final String? _source = _boundaryAs<String>(
      raw_source,
      '/source',
      violations,
    );
    final Object? raw_severity = rawMap['severity'];
    final PairingSeverity? _severity =
        ZorphyPatchWire.enumByName<PairingSeverity>(
          PairingSeverity.values,
          raw_severity,
          '/severity',
          violations,
        );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      '/message',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<PairingFinding>(
        targetType: 'PairingFinding',
        violations: violations,
      );
    }
    return BoundaryOk<PairingFinding>(
      PairingFinding.fromTrusted(
        source: _source!,
        severity: _severity!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth 64 while encoding PairingFinding',
      );
    }
    final map = <String, Object?>{};
    map['source'] = this.source;
    map['severity'] = this.severity.name;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<PairingFinding> fromJson(
    Map<String, dynamic> json,
  ) {
    return PairingFinding.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PairingFinding].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PairingFinding, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      '/source' => ZorphyLens<PairingFinding, Object?>(
        path: '/source',
        get: (root) => root.source,
        set: (root, value) => root.copyWith(source: value as String),
      ),
      '/severity' => ZorphyLens<PairingFinding, Object?>(
        path: '/severity',
        get: (root) => root.severity,
        set: (root, value) => root.copyWith(severity: value as PairingSeverity),
      ),
      '/message' => ZorphyLens<PairingFinding, Object?>(
        path: '/message',
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PairingFindingCopyWith {
  PairingFinding call({
    String? source,
    PairingSeverity? severity,
    String? message,
  });
}

final class _PairingFindingCopyWith implements PairingFindingCopyWith {
  const _PairingFindingCopyWith(this._value);

  final PairingFinding _value;

  @override
  PairingFinding call({Object? source, Object? severity, Object? message}) {
    _value;
    return PairingFinding.fromTrusted(
      source: source == null ? _value.source : source as String,
      severity: severity == null
          ? _value.severity
          : severity as PairingSeverity,
      message: message == null ? _value.message : message as String,
    );
  }
}

class PairingFindingMockData {
  PairingFindingMockData._();

  static PairingFinding single({int seed = 0}) {
    return PairingFinding.fromTrusted(
      source: 'source-${seed}',
      severity: PairingSeverity.values[seed % PairingSeverity.values.length],
      message: 'message-${seed}',
    );
  }

  static List<PairingFinding> list({int count = 10}) {
    return List<PairingFinding>.generate(count, (index) => single(seed: index));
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

/// Typed lenses over [PairingFinding] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PairingFinding.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PairingFindingLenses {
  const PairingFindingLenses();

  ZorphyLens<PairingFinding, String> get source =>
      const ZorphyLens<PairingFinding, String>(
        path: '/source',
        get: _getSource,
        set: _setSource,
      );

  static String _getSource(PairingFinding root) => root.source;

  static PairingFinding _setSource(PairingFinding root, String value) =>
      root.copyWith(source: value);

  ZorphyLens<PairingFinding, PairingSeverity> get severity =>
      const ZorphyLens<PairingFinding, PairingSeverity>(
        path: '/severity',
        get: _getSeverity,
        set: _setSeverity,
      );

  static PairingSeverity _getSeverity(PairingFinding root) => root.severity;

  static PairingFinding _setSeverity(
    PairingFinding root,
    PairingSeverity value,
  ) => root.copyWith(severity: value);

  ZorphyLens<PairingFinding, String> get message =>
      const ZorphyLens<PairingFinding, String>(
        path: '/message',
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(PairingFinding root) => root.message;

  static PairingFinding _setMessage(PairingFinding root, String value) =>
      root.copyWith(message: value);
}

/// Typed field descriptors over [PairingFinding] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PairingFindingFields.all`.
abstract final class PairingFindingFields {
  static const ZorphyField<PairingFinding, String> source =
      ZorphyField<PairingFinding, String>(
        name: 'source',
        jsonKey: 'source',
        pointer: '/source',
        get: _getSource,
        set: _setSource,
      );

  static const ZorphyField<PairingFinding, PairingSeverity> severity =
      ZorphyField<PairingFinding, PairingSeverity>(
        name: 'severity',
        jsonKey: 'severity',
        pointer: '/severity',
        get: _getSeverity,
        set: _setSeverity,
      );

  static const ZorphyField<PairingFinding, String> message =
      ZorphyField<PairingFinding, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: '/message',
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<PairingFinding, Object?>> all =
      List.unmodifiable([source.asObject, severity.asObject, message.asObject]);

  static String _getSource(PairingFinding root) => root.source;

  static PairingFinding _setSource(PairingFinding root, String value) =>
      root.copyWith(source: value);

  static PairingSeverity _getSeverity(PairingFinding root) => root.severity;

  static PairingFinding _setSeverity(
    PairingFinding root,
    PairingSeverity value,
  ) => root.copyWith(severity: value);

  static String _getMessage(PairingFinding root) => root.message;

  static PairingFinding _setMessage(PairingFinding root, String value) =>
      root.copyWith(message: value);
}
