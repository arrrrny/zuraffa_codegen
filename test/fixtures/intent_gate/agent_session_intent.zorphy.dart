// dart format width=80
part of 'agent_session_intent.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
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

sealed class AgentSessionIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  AgentSessionIntent({required this.sessionId});

  final String sessionId;

  static const ZorphyIntentDescriptor<AgentSessionIntent> descriptor =
      _AgentSessionIntentDescriptor._();

  static ZorphyBoundaryResult<AgentSessionIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'session_started':
          return SessionStarted.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AgentSessionIntent>>(
            (value) => BoundaryOk<AgentSessionIntent>(value),
            (error) => BoundaryErr<AgentSessionIntent>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'session_ended':
          return SessionEnded.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AgentSessionIntent>>(
            (value) => BoundaryOk<AgentSessionIntent>(value),
            (error) => BoundaryErr<AgentSessionIntent>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<AgentSessionIntent>(
      targetType: 'AgentSessionIntent',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: session_started, session_ended)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  String get intentName => r'agentSession';

  bool get replaySafe => false;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'agent_session_intent',
      'sessionId': this.sessionId,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'sessionId': this.sessionId});
}

class SessionStarted
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible,
        AgentSessionIntent {
  SessionStarted({required this.id, required this.sessionId});

  final String id;

  final String sessionId;

  static const ZorphyIntentDescriptor<SessionStarted> descriptor =
      _SessionStartedDescriptor._();

  static ZorphyBoundaryResult<SessionStarted> fromWire(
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
      return BoundaryErr<SessionStarted>(
        targetType: 'SessionStarted',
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
        if (!<String>{'id', 'sessionId', 'kind'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, '/id', violations);
    final Object? raw_sessionId = rawMap['sessionId'];
    final String? _sessionId = _boundaryAs<String>(
      raw_sessionId,
      '/sessionId',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SessionStarted>(
        targetType: 'SessionStarted',
        violations: violations,
      );
    }
    return BoundaryOk<SessionStarted>(
      SessionStarted(id: _id!, sessionId: _sessionId!),
    );
  }

  String get intentName => r'sessionStarted';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'session_started',
      'id': this.id,
      'sessionId': this.sessionId,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'id': this.id,
    'sessionId': this.sessionId,
  });
}

class SessionEnded
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible,
        AgentSessionIntent {
  SessionEnded({required this.reason, required this.sessionId});

  final String reason;

  final String sessionId;

  static const ZorphyIntentDescriptor<SessionEnded> descriptor =
      _SessionEndedDescriptor._();

  static ZorphyBoundaryResult<SessionEnded> fromWire(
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
      return BoundaryErr<SessionEnded>(
        targetType: 'SessionEnded',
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
        if (!<String>{'reason', 'sessionId', 'kind'}.contains(key)) {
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
    final Object? raw_reason = rawMap['reason'];
    final String? _reason = _boundaryAs<String>(
      raw_reason,
      '/reason',
      violations,
    );
    final Object? raw_sessionId = rawMap['sessionId'];
    final String? _sessionId = _boundaryAs<String>(
      raw_sessionId,
      '/sessionId',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SessionEnded>(
        targetType: 'SessionEnded',
        violations: violations,
      );
    }
    return BoundaryOk<SessionEnded>(
      SessionEnded(reason: _reason!, sessionId: _sessionId!),
    );
  }

  String get intentName => r'sessionEnded';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'session_ended',
      'reason': this.reason,
      'sessionId': this.sessionId,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'reason': this.reason,
    'sessionId': this.sessionId,
  });
}

class _AgentSessionIntentDescriptor
    implements ZorphyIntentDescriptor<AgentSessionIntent> {
  const _AgentSessionIntentDescriptor._();

  String get intentName => r'agentSession';

  bool get replaySafe => false;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<AgentSessionIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<AgentSessionIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    final Object? tag = raw['kind'];
    return AgentSessionIntent.fromWire(raw);
  }
}

class _SessionStartedDescriptor
    implements ZorphyIntentDescriptor<SessionStarted> {
  const _SessionStartedDescriptor._();

  String get intentName => r'sessionStarted';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<SessionStarted> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<SessionStarted> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return SessionStarted.fromWire(raw);
  }
}

class _SessionEndedDescriptor implements ZorphyIntentDescriptor<SessionEnded> {
  const _SessionEndedDescriptor._();

  String get intentName => r'sessionEnded';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<SessionEnded> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<SessionEnded> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return SessionEnded.fromWire(raw);
  }
}

class AgentSessionIntentMockData {
  AgentSessionIntentMockData._();

  static AgentSessionIntent single({int seed = 0, int depth = 0}) {
    return switch (seed % 2) {
      0 => SessionStartedMockData.single(seed: seed, depth: depth),
      1 => SessionEndedMockData.single(seed: seed, depth: depth),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static AgentSessionIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AgentSessionIntent> list({int count = 10}) {
    return List<AgentSessionIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AgentSessionIntentWireFixtures {
  AgentSessionIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AgentSessionIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('kind'),
    ); // missing discriminator
    maps.add(
      Map<String, Object?>.of(base)..['kind'] = '__unknown_discriminator__',
    ); // unknown discriminator
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sessionId'));
    maps.add(Map<String, Object?>.of(base)..['sessionId'] = 12345);
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('reason'));
    maps.add(Map<String, Object?>.of(base1)..['reason'] = 12345);
    maps.add(Map<String, Object?>.of(base1)..remove('sessionId'));
    maps.add(Map<String, Object?>.of(base1)..['sessionId'] = 12345);
    return maps;
  }
}

class SessionStartedMockData {
  SessionStartedMockData._();

  static SessionStarted single({int seed = 0, int depth = 0}) {
    return SessionStarted(id: 'id-${seed}', sessionId: 'sessionid-${seed}');
  }

  static SessionStarted? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SessionStarted> list({int count = 10}) {
    return List<SessionStarted>.generate(count, (index) => single(seed: index));
  }
}

class SessionStartedWireFixtures {
  SessionStartedWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SessionStartedMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sessionId'));
    maps.add(Map<String, Object?>.of(base)..['sessionId'] = 12345);
    return maps;
  }
}

class SessionEndedMockData {
  SessionEndedMockData._();

  static SessionEnded single({int seed = 0, int depth = 0}) {
    return SessionEnded(
      reason: 'reason-${seed}',
      sessionId: 'sessionid-${seed}',
    );
  }

  static SessionEnded? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SessionEnded> list({int count = 10}) {
    return List<SessionEnded>.generate(count, (index) => single(seed: index));
  }
}

class SessionEndedWireFixtures {
  SessionEndedWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SessionEndedMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('reason'));
    maps.add(Map<String, Object?>.of(base)..['reason'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sessionId'));
    maps.add(Map<String, Object?>.of(base)..['sessionId'] = 12345);
    return maps;
  }
}
