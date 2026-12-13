// dart format width=80
part of 'ping_intent.dart';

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

class Ping
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  Ping({required this.label});

  final String label;

  static const ZorphyIntentDescriptor<Ping> descriptor = _PingDescriptor._();

  static ZorphyBoundaryResult<Ping> fromWire(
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
      return BoundaryErr<Ping>(
        targetType: 'Ping',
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
        if (!<String>{'label', 'kind'}.contains(key)) {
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
    final Object? raw_label = rawMap['label'];
    final String? _label = _boundaryAs<String>(raw_label, '/label', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<Ping>(targetType: 'Ping', violations: violations);
    }
    return BoundaryOk<Ping>(Ping(label: _label!));
  }

  String get intentName => r'Ping';

  bool get replaySafe => false;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{'kind': 'ping', 'label': this.label};
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'label': this.label});
}

class _PingDescriptor implements ZorphyIntentDescriptor<Ping> {
  const _PingDescriptor._();

  String get intentName => r'Ping';

  bool get replaySafe => false;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<Ping> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<Ping> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return Ping.fromWire(raw);
  }
}

class PingMockData {
  PingMockData._();

  static Ping single({int seed = 0, int depth = 0}) {
    return Ping(label: 'label-${seed}');
  }

  static Ping? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Ping> list({int count = 10}) {
    return List<Ping>.generate(count, (index) => single(seed: index));
  }
}

class PingWireFixtures {
  PingWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PingMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('label'));
    maps.add(Map<String, Object?>.of(base)..['label'] = 12345);
    return maps;
  }
}
