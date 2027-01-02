// dart format width=80
part of 'xray_vm_bridge.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class XrayVmLibrary
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const XrayVmLibrary({required this.id, required this.uri});

  const XrayVmLibrary.fromTrusted({required this.id, required this.uri});

  final String id;

  final String uri;

  static const XrayVmLibraryLenses lenses = XrayVmLibraryLenses();

  static const ZorphyValueDescriptor<XrayVmLibrary> descriptor =
      _XrayVmLibraryDescriptor._();

  static const String idPointer = '/id';

  static const String uriPointer = '/uri';

  XrayVmLibraryCopyWith get copyWith => _XrayVmLibraryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is XrayVmLibrary &&
        this.id == other.id &&
        this.uri == other.uri;
  }

  @override
  int get hashCode => Object.hashAll([id, uri]);

  @override
  String toString() => 'XrayVmLibrary(id: ${id}, uri: ${uri})';

  static ZorphyBoundaryResult<XrayVmLibrary> fromWire(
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
      return BoundaryErr<XrayVmLibrary>(
        targetType: 'XrayVmLibrary',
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
        if (!<String>{'id', 'uri'}.contains(key)) {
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
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_uri = rawMap['uri'];
    final String? _uri = _boundaryAs<String>(raw_uri, uriPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<XrayVmLibrary>(
        targetType: 'XrayVmLibrary',
        violations: violations,
      );
    }
    return BoundaryOk<XrayVmLibrary>(
      XrayVmLibrary.fromTrusted(id: _id!, uri: _uri!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding XrayVmLibrary',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['uri'] = this.uri;
    return map;
  }

  static ZorphyBoundaryResult<XrayVmLibrary> fromJson(
    Map<String, dynamic> json,
  ) {
    return XrayVmLibrary.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [XrayVmLibrary].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<XrayVmLibrary, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<XrayVmLibrary, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      uriPointer => ZorphyLens<XrayVmLibrary, Object?>(
        path: uriPointer,
        get: (root) => root.uri,
        set: (root, value) => root.copyWith(uri: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class XrayVmLibraryCopyWith {
  XrayVmLibrary call({String? id, String? uri});
}

final class _XrayVmLibraryCopyWith implements XrayVmLibraryCopyWith {
  const _XrayVmLibraryCopyWith(this._value);

  final XrayVmLibrary _value;

  @override
  XrayVmLibrary call({Object? id, Object? uri}) {
    _value;
    return XrayVmLibrary.fromTrusted(
      id: id == null ? _value.id : id as String,
      uri: uri == null ? _value.uri : uri as String,
    );
  }
}

class XrayVmLibraryMockData {
  XrayVmLibraryMockData._();

  static XrayVmLibrary single({int seed = 0, int depth = 0}) {
    return XrayVmLibrary.fromTrusted(id: 'id-${seed}', uri: 'uri-${seed}');
  }

  static XrayVmLibrary? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<XrayVmLibrary> list({int count = 10}) {
    return List<XrayVmLibrary>.generate(count, (index) => single(seed: index));
  }
}

class XrayVmLibraryWireFixtures {
  XrayVmLibraryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return XrayVmLibraryMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('uri'));
    maps.add(Map<String, Object?>.of(base)..['uri'] = 12345);
    return maps;
  }
}

final class XrayIntentOutcome
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const XrayIntentOutcome({
    required this.intent,
    required this.accepted,
    this.data,
    this.rejection,
    this.pending,
  });

  XrayIntentOutcome.fromTrusted({
    required this.intent,
    required this.accepted,
    Map<String, Object?>? data,
    this.rejection,
    this.pending,
  }) : data = data == null ? null : Map<String, Object?>.unmodifiable(data);

  final String intent;

  final bool accepted;

  final Map<String, Object?>? data;

  final String? rejection;

  final bool? pending;

  static const XrayIntentOutcomeLenses lenses = XrayIntentOutcomeLenses();

  static const ZorphyValueDescriptor<XrayIntentOutcome> descriptor =
      _XrayIntentOutcomeDescriptor._();

  static const String intentPointer = '/intent';

  static const String acceptedPointer = '/accepted';

  static const String dataPointer = '/data';

  static const String rejectionPointer = '/rejection';

  static const String pendingPointer = '/pending';

  XrayIntentOutcomeCopyWith get copyWith => _XrayIntentOutcomeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is XrayIntentOutcome &&
        this.intent == other.intent &&
        this.accepted == other.accepted &&
        ZorphyCollections.equals(this.data, other.data) &&
        this.rejection == other.rejection &&
        this.pending == other.pending;
  }

  @override
  int get hashCode => Object.hashAll([
    intent,
    accepted,
    ZorphyCollections.hash(data),
    rejection,
    pending,
  ]);

  @override
  String toString() =>
      'XrayIntentOutcome(intent: ${intent}, accepted: ${accepted}, data: ${data}, rejection: ${rejection}, pending: ${pending})';

  static ZorphyBoundaryResult<XrayIntentOutcome> fromWire(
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
      return BoundaryErr<XrayIntentOutcome>(
        targetType: 'XrayIntentOutcome',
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
          'intent',
          'accepted',
          'data',
          'rejection',
          'pending',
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
    final Object? raw_intent = rawMap['intent'];
    final String? _intent = _boundaryAs<String>(
      raw_intent,
      intentPointer,
      violations,
    );
    final Object? raw_accepted = rawMap['accepted'];
    final bool? _accepted = _boundaryAs<bool>(
      raw_accepted,
      acceptedPointer,
      violations,
    );
    final Object? raw_data = rawMap['data'];
    Map<String, Object?>? _data;
    if (raw_data != null) {
      final map_data = _boundaryObject(raw_data, dataPointer, violations);
      if (map_data != null) {
        final decoded_data = <String, Object?>{};
        for (final entry in map_data.entries) {
          final path_data =
              dataPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          if (map_data[entry.key] == null) {
            decoded_data[entry.key] = null;
          } else {
            final element_data = _boundaryAs<Object?>(
              map_data[entry.key],
              path_data,
              violations,
            );
            if (element_data != null) {
              decoded_data[entry.key] = element_data;
            }
          }
        }
        _data = decoded_data;
      }
    }
    final Object? raw_rejection = rawMap['rejection'];
    String? _rejection;
    if (raw_rejection != null) {
      _rejection = _boundaryAs<String>(
        raw_rejection,
        rejectionPointer,
        violations,
      );
    }
    final Object? raw_pending = rawMap['pending'];
    bool? _pending;
    if (raw_pending != null) {
      _pending = _boundaryAs<bool>(raw_pending, pendingPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<XrayIntentOutcome>(
        targetType: 'XrayIntentOutcome',
        violations: violations,
      );
    }
    return BoundaryOk<XrayIntentOutcome>(
      XrayIntentOutcome.fromTrusted(
        intent: _intent!,
        accepted: _accepted!,
        data: _data,
        rejection: _rejection,
        pending: _pending,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding XrayIntentOutcome',
      );
    }
    final map = <String, Object?>{};
    map['intent'] = this.intent;
    map['accepted'] = this.accepted;
    final _data = this.data;
    if (_data != null) {
      map['data'] = _data;
    }
    final _rejection = this.rejection;
    if (_rejection != null) {
      map['rejection'] = _rejection;
    }
    final _pending = this.pending;
    if (_pending != null) {
      map['pending'] = _pending;
    }
    return map;
  }

  static ZorphyBoundaryResult<XrayIntentOutcome> fromJson(
    Map<String, dynamic> json,
  ) {
    return XrayIntentOutcome.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [XrayIntentOutcome].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<XrayIntentOutcome, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      intentPointer => ZorphyLens<XrayIntentOutcome, Object?>(
        path: intentPointer,
        get: (root) => root.intent,
        set: (root, value) => root.copyWith(intent: value as String),
      ),
      acceptedPointer => ZorphyLens<XrayIntentOutcome, Object?>(
        path: acceptedPointer,
        get: (root) => root.accepted,
        set: (root, value) => root.copyWith(accepted: value as bool),
      ),
      dataPointer => ZorphyLens<XrayIntentOutcome, Object?>(
        path: dataPointer,
        get: (root) => root.data,
        set: (root, value) =>
            root.copyWith(data: value as Map<String, Object?>?),
      ),
      rejectionPointer => ZorphyLens<XrayIntentOutcome, Object?>(
        path: rejectionPointer,
        get: (root) => root.rejection,
        set: (root, value) => root.copyWith(rejection: value as String?),
      ),
      pendingPointer => ZorphyLens<XrayIntentOutcome, Object?>(
        path: pendingPointer,
        get: (root) => root.pending,
        set: (root, value) => root.copyWith(pending: value as bool?),
      ),
      _ => null,
    };
  }
}

abstract interface class XrayIntentOutcomeCopyWith {
  XrayIntentOutcome call({
    String? intent,
    bool? accepted,
    Object? data = _sentinel,
    Object? rejection = _sentinel,
    Object? pending = _sentinel,
  });
}

final class _XrayIntentOutcomeCopyWith implements XrayIntentOutcomeCopyWith {
  const _XrayIntentOutcomeCopyWith(this._value);

  final XrayIntentOutcome _value;

  @override
  XrayIntentOutcome call({
    Object? intent,
    Object? accepted,
    Object? data = _sentinel,
    Object? rejection = _sentinel,
    Object? pending = _sentinel,
  }) {
    _value;
    return XrayIntentOutcome.fromTrusted(
      intent: intent == null ? _value.intent : intent as String,
      accepted: accepted == null ? _value.accepted : accepted as bool,
      data: _zorphyCopyWithIdentical(data, _sentinel)
          ? _value.data
          : data as Map<String, Object?>?,
      rejection: _zorphyCopyWithIdentical(rejection, _sentinel)
          ? _value.rejection
          : rejection as String?,
      pending: _zorphyCopyWithIdentical(pending, _sentinel)
          ? _value.pending
          : pending as bool?,
    );
  }
}

class XrayIntentOutcomeMockData {
  XrayIntentOutcomeMockData._();

  static XrayIntentOutcome single({int seed = 0, int depth = 0}) {
    return XrayIntentOutcome.fromTrusted(
      intent: 'intent-${seed}',
      accepted: (seed + 55) % 2 == 0,
      data: {},
      rejection: 'rejection-${seed}',
      pending: (seed + 351) % 2 == 0,
    );
  }

  static XrayIntentOutcome? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<XrayIntentOutcome> list({int count = 10}) {
    return List<XrayIntentOutcome>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class XrayIntentOutcomeWireFixtures {
  XrayIntentOutcomeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return XrayIntentOutcomeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('intent'));
    maps.add(Map<String, Object?>.of(base)..['intent'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('accepted'));
    maps.add(Map<String, Object?>.of(base)..['accepted'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['data'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['rejection'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['pending'] = 'not-a-bool');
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

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [XrayVmLibrary] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `XrayVmLibrary.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class XrayVmLibraryLenses {
  const XrayVmLibraryLenses();

  ZorphyLens<XrayVmLibrary, String> get id =>
      const ZorphyLens<XrayVmLibrary, String>(
        path: XrayVmLibrary.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(XrayVmLibrary root) => root.id;

  static XrayVmLibrary _setId(XrayVmLibrary root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<XrayVmLibrary, String> get uri =>
      const ZorphyLens<XrayVmLibrary, String>(
        path: XrayVmLibrary.uriPointer,
        get: _getUri,
        set: _setUri,
      );

  static String _getUri(XrayVmLibrary root) => root.uri;

  static XrayVmLibrary _setUri(XrayVmLibrary root, String value) =>
      root.copyWith(uri: value);
}

/// Typed lenses over [XrayIntentOutcome] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `XrayIntentOutcome.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class XrayIntentOutcomeLenses {
  const XrayIntentOutcomeLenses();

  ZorphyLens<XrayIntentOutcome, String> get intent =>
      const ZorphyLens<XrayIntentOutcome, String>(
        path: XrayIntentOutcome.intentPointer,
        get: _getIntent,
        set: _setIntent,
      );

  static String _getIntent(XrayIntentOutcome root) => root.intent;

  static XrayIntentOutcome _setIntent(XrayIntentOutcome root, String value) =>
      root.copyWith(intent: value);

  ZorphyLens<XrayIntentOutcome, bool> get accepted =>
      const ZorphyLens<XrayIntentOutcome, bool>(
        path: XrayIntentOutcome.acceptedPointer,
        get: _getAccepted,
        set: _setAccepted,
      );

  static bool _getAccepted(XrayIntentOutcome root) => root.accepted;

  static XrayIntentOutcome _setAccepted(XrayIntentOutcome root, bool value) =>
      root.copyWith(accepted: value);

  ZorphyLens<XrayIntentOutcome, Map<String, Object?>?> get data =>
      const ZorphyLens<XrayIntentOutcome, Map<String, Object?>?>(
        path: XrayIntentOutcome.dataPointer,
        get: _getData,
        set: _setData,
      );

  static Map<String, Object?>? _getData(XrayIntentOutcome root) => root.data;

  static XrayIntentOutcome _setData(
    XrayIntentOutcome root,
    Map<String, Object?>? value,
  ) => root.copyWith(data: value);

  ZorphyLens<XrayIntentOutcome, String?> get rejection =>
      const ZorphyLens<XrayIntentOutcome, String?>(
        path: XrayIntentOutcome.rejectionPointer,
        get: _getRejection,
        set: _setRejection,
      );

  static String? _getRejection(XrayIntentOutcome root) => root.rejection;

  static XrayIntentOutcome _setRejection(
    XrayIntentOutcome root,
    String? value,
  ) => root.copyWith(rejection: value);

  ZorphyLens<XrayIntentOutcome, bool?> get pending =>
      const ZorphyLens<XrayIntentOutcome, bool?>(
        path: XrayIntentOutcome.pendingPointer,
        get: _getPending,
        set: _setPending,
      );

  static bool? _getPending(XrayIntentOutcome root) => root.pending;

  static XrayIntentOutcome _setPending(XrayIntentOutcome root, bool? value) =>
      root.copyWith(pending: value);
}

/// Typed field descriptors over [XrayVmLibrary] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `XrayVmLibraryFields.all`.
abstract final class XrayVmLibraryFields {
  static const ZorphyField<XrayVmLibrary, String> id =
      ZorphyField<XrayVmLibrary, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: XrayVmLibrary.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<XrayVmLibrary, String> uri =
      ZorphyField<XrayVmLibrary, String>(
        name: 'uri',
        jsonKey: 'uri',
        pointer: XrayVmLibrary.uriPointer,
        get: _getUri,
        set: _setUri,
      );

  static final List<ZorphyField<XrayVmLibrary, Object?>> all =
      List.unmodifiable([id.asObject, uri.asObject]);

  static String _getId(XrayVmLibrary root) => root.id;

  static XrayVmLibrary _setId(XrayVmLibrary root, String value) =>
      root.copyWith(id: value);

  static String _getUri(XrayVmLibrary root) => root.uri;

  static XrayVmLibrary _setUri(XrayVmLibrary root, String value) =>
      root.copyWith(uri: value);
}

/// Typed field descriptors over [XrayIntentOutcome] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `XrayIntentOutcomeFields.all`.
abstract final class XrayIntentOutcomeFields {
  static const ZorphyField<XrayIntentOutcome, String> intent =
      ZorphyField<XrayIntentOutcome, String>(
        name: 'intent',
        jsonKey: 'intent',
        pointer: XrayIntentOutcome.intentPointer,
        get: _getIntent,
        set: _setIntent,
      );

  static const ZorphyField<XrayIntentOutcome, bool> accepted =
      ZorphyField<XrayIntentOutcome, bool>(
        name: 'accepted',
        jsonKey: 'accepted',
        pointer: XrayIntentOutcome.acceptedPointer,
        get: _getAccepted,
        set: _setAccepted,
      );

  static const ZorphyField<XrayIntentOutcome, Map<String, Object?>?> data =
      ZorphyField<XrayIntentOutcome, Map<String, Object?>?>(
        name: 'data',
        jsonKey: 'data',
        pointer: XrayIntentOutcome.dataPointer,
        get: _getData,
        set: _setData,
      );

  static const ZorphyField<XrayIntentOutcome, String?> rejection =
      ZorphyField<XrayIntentOutcome, String?>(
        name: 'rejection',
        jsonKey: 'rejection',
        pointer: XrayIntentOutcome.rejectionPointer,
        get: _getRejection,
        set: _setRejection,
      );

  static const ZorphyField<XrayIntentOutcome, bool?> pending =
      ZorphyField<XrayIntentOutcome, bool?>(
        name: 'pending',
        jsonKey: 'pending',
        pointer: XrayIntentOutcome.pendingPointer,
        get: _getPending,
        set: _setPending,
      );

  static final List<ZorphyField<XrayIntentOutcome, Object?>> all =
      List.unmodifiable([
        intent.asObject,
        accepted.asObject,
        data.asObject,
        rejection.asObject,
        pending.asObject,
      ]);

  static String _getIntent(XrayIntentOutcome root) => root.intent;

  static XrayIntentOutcome _setIntent(XrayIntentOutcome root, String value) =>
      root.copyWith(intent: value);

  static bool _getAccepted(XrayIntentOutcome root) => root.accepted;

  static XrayIntentOutcome _setAccepted(XrayIntentOutcome root, bool value) =>
      root.copyWith(accepted: value);

  static Map<String, Object?>? _getData(XrayIntentOutcome root) => root.data;

  static XrayIntentOutcome _setData(
    XrayIntentOutcome root,
    Map<String, Object?>? value,
  ) => root.copyWith(data: value);

  static String? _getRejection(XrayIntentOutcome root) => root.rejection;

  static XrayIntentOutcome _setRejection(
    XrayIntentOutcome root,
    String? value,
  ) => root.copyWith(rejection: value);

  static bool? _getPending(XrayIntentOutcome root) => root.pending;

  static XrayIntentOutcome _setPending(XrayIntentOutcome root, bool? value) =>
      root.copyWith(pending: value);
}

/// The reflection-free value descriptor for [XrayVmLibrary] (arrrrny/zorphy#1167).
final class _XrayVmLibraryDescriptor
    implements ZorphyValueDescriptor<XrayVmLibrary> {
  const _XrayVmLibraryDescriptor._();

  static final List<ZorphyDescriptorField<XrayVmLibrary, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<XrayVmLibrary, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<XrayVmLibrary, Object?>(
      'uri',
      (entity) => entity.uri,
      (entity, value) => entity.copyWith(uri: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    XrayVmLibrary.idPointer,
    XrayVmLibrary.uriPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    XrayVmLibrary.idPointer,
    XrayVmLibrary.uriPointer,
  ];

  String get typeName {
    return 'XrayVmLibrary';
  }

  List<ZorphyDescriptorField<XrayVmLibrary, Object?>> get fields {
    return [
      ZorphyDescriptorField<XrayVmLibrary, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<XrayVmLibrary, Object?>(
        'uri',
        (entity) => entity.uri,
        (entity, value) => entity.copyWith(uri: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(XrayVmLibrary entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<XrayVmLibrary> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return XrayVmLibrary.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<XrayVmLibrary, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<XrayVmLibrary, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [XrayIntentOutcome] (arrrrny/zorphy#1167).
final class _XrayIntentOutcomeDescriptor
    implements ZorphyValueDescriptor<XrayIntentOutcome> {
  const _XrayIntentOutcomeDescriptor._();

  static final List<ZorphyDescriptorField<XrayIntentOutcome, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<XrayIntentOutcome, Object?>(
      'intent',
      (entity) => entity.intent,
      (entity, value) => entity.copyWith(intent: value as String),
    )),
    (ZorphyDescriptorField<XrayIntentOutcome, Object?>(
      'accepted',
      (entity) => entity.accepted,
      (entity, value) => entity.copyWith(accepted: value as bool),
    )),
    (ZorphyDescriptorField<XrayIntentOutcome, Object?>(
      'data',
      (entity) => entity.data,
      (entity, value) => entity.copyWith(data: value as Map<String, Object?>?),
    )),
    (ZorphyDescriptorField<XrayIntentOutcome, Object?>(
      'rejection',
      (entity) => entity.rejection,
      (entity, value) => entity.copyWith(rejection: value as String?),
    )),
    (ZorphyDescriptorField<XrayIntentOutcome, Object?>(
      'pending',
      (entity) => entity.pending,
      (entity, value) => entity.copyWith(pending: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    XrayIntentOutcome.intentPointer,
    XrayIntentOutcome.acceptedPointer,
    XrayIntentOutcome.dataPointer,
    XrayIntentOutcome.rejectionPointer,
    XrayIntentOutcome.pendingPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    XrayIntentOutcome.intentPointer,
    XrayIntentOutcome.acceptedPointer,
    XrayIntentOutcome.dataPointer,
    XrayIntentOutcome.rejectionPointer,
    XrayIntentOutcome.pendingPointer,
  ];

  String get typeName {
    return 'XrayIntentOutcome';
  }

  List<ZorphyDescriptorField<XrayIntentOutcome, Object?>> get fields {
    return [
      ZorphyDescriptorField<XrayIntentOutcome, Object?>(
        'intent',
        (entity) => entity.intent,
        (entity, value) => entity.copyWith(intent: value as String),
      ),
      ZorphyDescriptorField<XrayIntentOutcome, Object?>(
        'accepted',
        (entity) => entity.accepted,
        (entity, value) => entity.copyWith(accepted: value as bool),
      ),
      ZorphyDescriptorField<XrayIntentOutcome, Object?>(
        'data',
        (entity) => entity.data,
        (entity, value) =>
            entity.copyWith(data: value as Map<String, Object?>?),
      ),
      ZorphyDescriptorField<XrayIntentOutcome, Object?>(
        'rejection',
        (entity) => entity.rejection,
        (entity, value) => entity.copyWith(rejection: value as String?),
      ),
      ZorphyDescriptorField<XrayIntentOutcome, Object?>(
        'pending',
        (entity) => entity.pending,
        (entity, value) => entity.copyWith(pending: value as bool?),
      ),
    ];
  }

  Map<String, Object?> toWire(XrayIntentOutcome entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<XrayIntentOutcome> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return XrayIntentOutcome.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<XrayIntentOutcome, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<XrayIntentOutcome, Object?>?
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
