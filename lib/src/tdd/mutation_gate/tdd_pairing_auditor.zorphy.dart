// dart format width=80
part of 'tdd_pairing_auditor.dart';

// ignore_for_file: type=lint
final class PairingFinding
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const PairingFinding({
    required this.source,
    required this.severity,
    required this.message,
  });

  const PairingFinding.fromTrusted({
    required this.source,
    required this.severity,
    required this.message,
  });

  final String source;

  final PairingSeverity severity;

  final String message;

  static const PairingFindingLenses lenses = PairingFindingLenses();

  static const ZorphyValueDescriptor<PairingFinding> descriptor =
      _PairingFindingDescriptor._();

  static const String sourcePointer = '/source';

  static const String severityPointer = '/severity';

  static const String messagePointer = '/message';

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
      sourcePointer,
      violations,
    );
    final Object? raw_severity = rawMap['severity'];
    final PairingSeverity? _severity =
        ZorphyPatchWire.enumByName<PairingSeverity>(
          PairingSeverity.values,
          raw_severity,
          severityPointer,
          violations,
        );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PairingFinding',
      );
    }
    final map = <String, Object?>{};
    map['source'] = this.source;
    map['severity'] = EnumName(this.severity).name;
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
      sourcePointer => ZorphyLens<PairingFinding, Object?>(
        path: sourcePointer,
        get: (root) => root.source,
        set: (root, value) => root.copyWith(source: value as String),
      ),
      severityPointer => ZorphyLens<PairingFinding, Object?>(
        path: severityPointer,
        get: (root) => root.severity,
        set: (root, value) => root.copyWith(severity: value as PairingSeverity),
      ),
      messagePointer => ZorphyLens<PairingFinding, Object?>(
        path: messagePointer,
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

  static PairingFinding single({int seed = 0, int depth = 0}) {
    return PairingFinding.fromTrusted(
      source: 'source-${seed}',
      severity: PairingSeverity.values[seed % PairingSeverity.values.length],
      message: 'message-${seed}',
    );
  }

  static PairingFinding? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PairingFinding> list({int count = 10}) {
    return List<PairingFinding>.generate(count, (index) => single(seed: index));
  }
}

class PairingFindingWireFixtures {
  PairingFindingWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PairingFindingMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('source'));
    maps.add(Map<String, Object?>.of(base)..['source'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('severity'));
    maps.add(Map<String, Object?>.of(base)..remove('message'));
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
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

/// Typed lenses over [PairingFinding] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PairingFinding.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PairingFindingLenses {
  const PairingFindingLenses();

  ZorphyLens<PairingFinding, String> get source =>
      const ZorphyLens<PairingFinding, String>(
        path: PairingFinding.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static String _getSource(PairingFinding root) => root.source;

  static PairingFinding _setSource(PairingFinding root, String value) =>
      root.copyWith(source: value);

  ZorphyLens<PairingFinding, PairingSeverity> get severity =>
      const ZorphyLens<PairingFinding, PairingSeverity>(
        path: PairingFinding.severityPointer,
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
        path: PairingFinding.messagePointer,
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
        pointer: PairingFinding.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static const ZorphyField<PairingFinding, PairingSeverity> severity =
      ZorphyField<PairingFinding, PairingSeverity>(
        name: 'severity',
        jsonKey: 'severity',
        pointer: PairingFinding.severityPointer,
        get: _getSeverity,
        set: _setSeverity,
      );

  static const ZorphyField<PairingFinding, String> message =
      ZorphyField<PairingFinding, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: PairingFinding.messagePointer,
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

/// The reflection-free value descriptor for [PairingFinding] (arrrrny/zorphy#1167).
final class _PairingFindingDescriptor
    implements ZorphyValueDescriptor<PairingFinding> {
  const _PairingFindingDescriptor._();

  static final List<ZorphyDescriptorField<PairingFinding, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PairingFinding, Object?>(
      'source',
      (entity) => entity.source,
      (entity, value) => entity.copyWith(source: value as String),
    )),
    (ZorphyDescriptorField<PairingFinding, Object?>(
      'severity',
      (entity) => entity.severity,
      (entity, value) => entity.copyWith(severity: value as PairingSeverity),
    )),
    (ZorphyDescriptorField<PairingFinding, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PairingFinding.sourcePointer,
    PairingFinding.severityPointer,
    PairingFinding.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PairingFinding.sourcePointer,
    PairingFinding.severityPointer,
    PairingFinding.messagePointer,
  ];

  String get typeName {
    return 'PairingFinding';
  }

  List<ZorphyDescriptorField<PairingFinding, Object?>> get fields {
    return [
      ZorphyDescriptorField<PairingFinding, Object?>(
        'source',
        (entity) => entity.source,
        (entity, value) => entity.copyWith(source: value as String),
      ),
      ZorphyDescriptorField<PairingFinding, Object?>(
        'severity',
        (entity) => entity.severity,
        (entity, value) => entity.copyWith(severity: value as PairingSeverity),
      ),
      ZorphyDescriptorField<PairingFinding, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PairingFinding entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PairingFinding> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PairingFinding.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PairingFinding, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PairingFinding, Object?>? _descriptorByPointer(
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
