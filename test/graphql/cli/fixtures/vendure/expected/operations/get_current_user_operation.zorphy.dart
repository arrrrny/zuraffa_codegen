// dart format width=80
part of 'get_current_user_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetCurrentUserData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCurrentUserData.fromTrusted({this.me});

  final GetCurrentUserDataMe? me;

  static const GetCurrentUserDataLenses lenses = GetCurrentUserDataLenses();

  static const ZorphyValueDescriptor<GetCurrentUserData> descriptor =
      _GetCurrentUserDataDescriptor._();

  static const String mePointer = '/me';

  GetCurrentUserDataCopyWith get copyWith => _GetCurrentUserDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCurrentUserData && this.me == other.me;
  }

  @override
  int get hashCode => Object.hashAll([me]);

  @override
  String toString() => 'GetCurrentUserData(me: ${me})';

  static ZorphyBoundaryResult<GetCurrentUserData> fromWire(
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
      return BoundaryErr<GetCurrentUserData>(
        targetType: 'GetCurrentUserData',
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
        if (!<String>{'me'}.contains(key)) {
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
    final Object? raw_me = rawMap['me'];
    GetCurrentUserDataMe? _me;
    if (raw_me != null) {
      final map_me = _boundaryObject(raw_me, mePointer, violations);
      if (map_me != null) {
        GetCurrentUserDataMe.fromWire(
          map_me,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _me = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, mePointer)),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetCurrentUserData>(
        targetType: 'GetCurrentUserData',
        violations: violations,
      );
    }
    return BoundaryOk<GetCurrentUserData>(
      GetCurrentUserData.fromTrusted(me: _me),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCurrentUserData',
      );
    }
    final map = <String, Object?>{};
    final _me = this.me;
    if (_me != null) {
      map['me'] = _me.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<GetCurrentUserData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCurrentUserData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCurrentUserData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCurrentUserData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/me/')) {
        final nested = GetCurrentUserDataMe.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetCurrentUserData, Object?>(
          path: mePointer + nested.path,
          get: (root) {
            final me = root.me;
            return me == null ? null : nested.get(me);
          },
          set: (root, value) {
            final me = root.me;
            if (me == null) return root;
            if (value == null) return root;
            return root.copyWith(me: nested.set(me, value));
          },
        );
      }
    }
    return switch (pointer) {
      mePointer => ZorphyLens<GetCurrentUserData, Object?>(
        path: mePointer,
        get: (root) => root.me,
        set: (root, value) => root.copyWith(me: value as GetCurrentUserDataMe?),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCurrentUserDataCopyWith {
  GetCurrentUserData call({Object? me = _sentinel});
}

final class _GetCurrentUserDataCopyWith implements GetCurrentUserDataCopyWith {
  const _GetCurrentUserDataCopyWith(this._value);

  final GetCurrentUserData _value;

  @override
  GetCurrentUserData call({Object? me = _sentinel}) {
    _value;
    return GetCurrentUserData.fromTrusted(
      me: _zorphyCopyWithIdentical(me, _sentinel)
          ? _value.me
          : me as GetCurrentUserDataMe?,
    );
  }
}

class GetCurrentUserDataMockData {
  GetCurrentUserDataMockData._();

  static GetCurrentUserData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCurrentUserDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCurrentUserData.fromTrusted(
      me: GetCurrentUserDataMeMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetCurrentUserData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCurrentUserData> list({int count = 10}) {
    return List<GetCurrentUserData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCurrentUserDataWireFixtures {
  GetCurrentUserDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCurrentUserDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
    return maps;
  }
}

final class GetCurrentUserDataMe
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetCurrentUserDataMe.fromTrusted({
    required this.id,
    required this.identifier,
    required List<GetCurrentUserDataMeChannels> channels,
  }) : channels = List<GetCurrentUserDataMeChannels>.unmodifiable(channels);

  final String id;

  final String identifier;

  final List<GetCurrentUserDataMeChannels> channels;

  static const GetCurrentUserDataMeLenses lenses = GetCurrentUserDataMeLenses();

  static const ZorphyValueDescriptor<GetCurrentUserDataMe> descriptor =
      _GetCurrentUserDataMeDescriptor._();

  static const String idPointer = '/id';

  static const String identifierPointer = '/identifier';

  static const String channelsPointer = '/channels';

  GetCurrentUserDataMeCopyWith get copyWith =>
      _GetCurrentUserDataMeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCurrentUserDataMe &&
        this.id == other.id &&
        this.identifier == other.identifier &&
        ZorphyCollections.equals(this.channels, other.channels);
  }

  @override
  int get hashCode =>
      Object.hashAll([id, identifier, ZorphyCollections.hash(channels)]);

  @override
  String toString() =>
      'GetCurrentUserDataMe(id: ${id}, identifier: ${identifier}, channels: ${channels})';

  static ZorphyBoundaryResult<GetCurrentUserDataMe> fromWire(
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
      return BoundaryErr<GetCurrentUserDataMe>(
        targetType: 'GetCurrentUserDataMe',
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
        if (!<String>{'id', 'identifier', 'channels'}.contains(key)) {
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
    final Object? raw_identifier = rawMap['identifier'];
    final String? _identifier = _boundaryAs<String>(
      raw_identifier,
      identifierPointer,
      violations,
    );
    final Object? raw_channels = rawMap['channels'];
    List<GetCurrentUserDataMeChannels>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels = <GetCurrentUserDataMeChannels>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          GetCurrentUserDataMeChannels.fromWire(
            element_channels,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_channels.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_channels),
            ),
          );
        }
      }
      _channels = decoded_channels;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetCurrentUserDataMe>(
        targetType: 'GetCurrentUserDataMe',
        violations: violations,
      );
    }
    return BoundaryOk<GetCurrentUserDataMe>(
      GetCurrentUserDataMe.fromTrusted(
        id: _id!,
        identifier: _identifier!,
        channels: _channels!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCurrentUserDataMe',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['identifier'] = this.identifier;
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetCurrentUserDataMe> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCurrentUserDataMe.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCurrentUserDataMe].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCurrentUserDataMe, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetCurrentUserDataMe, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      identifierPointer => ZorphyLens<GetCurrentUserDataMe, Object?>(
        path: identifierPointer,
        get: (root) => root.identifier,
        set: (root, value) => root.copyWith(identifier: value as String),
      ),
      channelsPointer => ZorphyLens<GetCurrentUserDataMe, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(
          channels: value as List<GetCurrentUserDataMeChannels>,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCurrentUserDataMeCopyWith {
  GetCurrentUserDataMe call({
    String? id,
    String? identifier,
    List<GetCurrentUserDataMeChannels>? channels,
  });
}

final class _GetCurrentUserDataMeCopyWith
    implements GetCurrentUserDataMeCopyWith {
  const _GetCurrentUserDataMeCopyWith(this._value);

  final GetCurrentUserDataMe _value;

  @override
  GetCurrentUserDataMe call({
    Object? id,
    Object? identifier,
    Object? channels,
  }) {
    _value;
    return GetCurrentUserDataMe.fromTrusted(
      id: id == null ? _value.id : id as String,
      identifier: identifier == null ? _value.identifier : identifier as String,
      channels: channels == null
          ? _value.channels
          : channels as List<GetCurrentUserDataMeChannels>,
    );
  }
}

class GetCurrentUserDataMeMockData {
  GetCurrentUserDataMeMockData._();

  static GetCurrentUserDataMe single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCurrentUserDataMeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCurrentUserDataMe.fromTrusted(
      id: 'id-${seed}',
      identifier: 'identifier-${seed}',
      channels: [
        ?GetCurrentUserDataMeChannelsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetCurrentUserDataMe? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCurrentUserDataMe> list({int count = 10}) {
    return List<GetCurrentUserDataMe>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCurrentUserDataMeWireFixtures {
  GetCurrentUserDataMeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCurrentUserDataMeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('identifier'));
    maps.add(Map<String, Object?>.of(base)..['identifier'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
    return maps;
  }
}

final class GetCurrentUserDataMeChannels
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCurrentUserDataMeChannels.fromTrusted({
    required this.id,
    required this.token,
    required this.code,
  });

  final String id;

  final String token;

  final String code;

  static const GetCurrentUserDataMeChannelsLenses lenses =
      GetCurrentUserDataMeChannelsLenses();

  static const ZorphyValueDescriptor<GetCurrentUserDataMeChannels> descriptor =
      _GetCurrentUserDataMeChannelsDescriptor._();

  static const String idPointer = '/id';

  static const String tokenPointer = '/token';

  static const String codePointer = '/code';

  GetCurrentUserDataMeChannelsCopyWith get copyWith =>
      _GetCurrentUserDataMeChannelsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCurrentUserDataMeChannels &&
        this.id == other.id &&
        this.token == other.token &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([id, token, code]);

  @override
  String toString() =>
      'GetCurrentUserDataMeChannels(id: ${id}, token: ${token}, code: ${code})';

  static ZorphyBoundaryResult<GetCurrentUserDataMeChannels> fromWire(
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
      return BoundaryErr<GetCurrentUserDataMeChannels>(
        targetType: 'GetCurrentUserDataMeChannels',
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
        if (!<String>{'id', 'token', 'code'}.contains(key)) {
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
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetCurrentUserDataMeChannels>(
        targetType: 'GetCurrentUserDataMeChannels',
        violations: violations,
      );
    }
    return BoundaryOk<GetCurrentUserDataMeChannels>(
      GetCurrentUserDataMeChannels.fromTrusted(
        id: _id!,
        token: _token!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCurrentUserDataMeChannels',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['token'] = this.token;
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<GetCurrentUserDataMeChannels> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCurrentUserDataMeChannels.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCurrentUserDataMeChannels].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCurrentUserDataMeChannels, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetCurrentUserDataMeChannels, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      tokenPointer => ZorphyLens<GetCurrentUserDataMeChannels, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      codePointer => ZorphyLens<GetCurrentUserDataMeChannels, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCurrentUserDataMeChannelsCopyWith {
  GetCurrentUserDataMeChannels call({String? id, String? token, String? code});
}

final class _GetCurrentUserDataMeChannelsCopyWith
    implements GetCurrentUserDataMeChannelsCopyWith {
  const _GetCurrentUserDataMeChannelsCopyWith(this._value);

  final GetCurrentUserDataMeChannels _value;

  @override
  GetCurrentUserDataMeChannels call({Object? id, Object? token, Object? code}) {
    _value;
    return GetCurrentUserDataMeChannels.fromTrusted(
      id: id == null ? _value.id : id as String,
      token: token == null ? _value.token : token as String,
      code: code == null ? _value.code : code as String,
    );
  }
}

class GetCurrentUserDataMeChannelsMockData {
  GetCurrentUserDataMeChannelsMockData._();

  static GetCurrentUserDataMeChannels single({int seed = 0, int depth = 0}) {
    return GetCurrentUserDataMeChannels.fromTrusted(
      id: 'id-${seed}',
      token: 'token-${seed}',
      code: 'code-${seed}',
    );
  }

  static GetCurrentUserDataMeChannels? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCurrentUserDataMeChannels> list({int count = 10}) {
    return List<GetCurrentUserDataMeChannels>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCurrentUserDataMeChannelsWireFixtures {
  GetCurrentUserDataMeChannelsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCurrentUserDataMeChannelsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('token'));
    maps.add(Map<String, Object?>.of(base)..['token'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [GetCurrentUserData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCurrentUserData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCurrentUserDataLenses {
  const GetCurrentUserDataLenses();

  ZorphyLens<GetCurrentUserData, GetCurrentUserDataMe?> get me =>
      const ZorphyLens<GetCurrentUserData, GetCurrentUserDataMe?>(
        path: GetCurrentUserData.mePointer,
        get: _getMe,
        set: _setMe,
      );

  static GetCurrentUserDataMe? _getMe(GetCurrentUserData root) => root.me;

  static GetCurrentUserData _setMe(
    GetCurrentUserData root,
    GetCurrentUserDataMe? value,
  ) => root.copyWith(me: value);
}

/// Typed lenses over [GetCurrentUserDataMe] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCurrentUserDataMe.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCurrentUserDataMeLenses {
  const GetCurrentUserDataMeLenses();

  ZorphyLens<GetCurrentUserDataMe, String> get id =>
      const ZorphyLens<GetCurrentUserDataMe, String>(
        path: GetCurrentUserDataMe.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCurrentUserDataMe root) => root.id;

  static GetCurrentUserDataMe _setId(GetCurrentUserDataMe root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<GetCurrentUserDataMe, String> get identifier =>
      const ZorphyLens<GetCurrentUserDataMe, String>(
        path: GetCurrentUserDataMe.identifierPointer,
        get: _getIdentifier,
        set: _setIdentifier,
      );

  static String _getIdentifier(GetCurrentUserDataMe root) => root.identifier;

  static GetCurrentUserDataMe _setIdentifier(
    GetCurrentUserDataMe root,
    String value,
  ) => root.copyWith(identifier: value);

  ZorphyLens<GetCurrentUserDataMe, List<GetCurrentUserDataMeChannels>>
  get channels =>
      const ZorphyLens<
        GetCurrentUserDataMe,
        List<GetCurrentUserDataMeChannels>
      >(
        path: GetCurrentUserDataMe.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<GetCurrentUserDataMeChannels> _getChannels(
    GetCurrentUserDataMe root,
  ) => root.channels;

  static GetCurrentUserDataMe _setChannels(
    GetCurrentUserDataMe root,
    List<GetCurrentUserDataMeChannels> value,
  ) => root.copyWith(channels: value);
}

/// Typed lenses over [GetCurrentUserDataMeChannels] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCurrentUserDataMeChannels.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCurrentUserDataMeChannelsLenses {
  const GetCurrentUserDataMeChannelsLenses();

  ZorphyLens<GetCurrentUserDataMeChannels, String> get id =>
      const ZorphyLens<GetCurrentUserDataMeChannels, String>(
        path: GetCurrentUserDataMeChannels.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCurrentUserDataMeChannels root) => root.id;

  static GetCurrentUserDataMeChannels _setId(
    GetCurrentUserDataMeChannels root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCurrentUserDataMeChannels, String> get token =>
      const ZorphyLens<GetCurrentUserDataMeChannels, String>(
        path: GetCurrentUserDataMeChannels.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(GetCurrentUserDataMeChannels root) => root.token;

  static GetCurrentUserDataMeChannels _setToken(
    GetCurrentUserDataMeChannels root,
    String value,
  ) => root.copyWith(token: value);

  ZorphyLens<GetCurrentUserDataMeChannels, String> get code =>
      const ZorphyLens<GetCurrentUserDataMeChannels, String>(
        path: GetCurrentUserDataMeChannels.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetCurrentUserDataMeChannels root) => root.code;

  static GetCurrentUserDataMeChannels _setCode(
    GetCurrentUserDataMeChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [GetCurrentUserData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCurrentUserDataFields.all`.
abstract final class GetCurrentUserDataFields {
  static const ZorphyField<GetCurrentUserData, GetCurrentUserDataMe?> me =
      ZorphyField<GetCurrentUserData, GetCurrentUserDataMe?>(
        name: 'me',
        jsonKey: 'me',
        pointer: GetCurrentUserData.mePointer,
        get: _getMe,
        set: _setMe,
      );

  static final List<ZorphyField<GetCurrentUserData, Object?>> all =
      List.unmodifiable([me.asObject]);

  static GetCurrentUserDataMe? _getMe(GetCurrentUserData root) => root.me;

  static GetCurrentUserData _setMe(
    GetCurrentUserData root,
    GetCurrentUserDataMe? value,
  ) => root.copyWith(me: value);
}

/// Typed field descriptors over [GetCurrentUserDataMe] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCurrentUserDataMeFields.all`.
abstract final class GetCurrentUserDataMeFields {
  static const ZorphyField<GetCurrentUserDataMe, String> id =
      ZorphyField<GetCurrentUserDataMe, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetCurrentUserDataMe.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetCurrentUserDataMe, String> identifier =
      ZorphyField<GetCurrentUserDataMe, String>(
        name: 'identifier',
        jsonKey: 'identifier',
        pointer: GetCurrentUserDataMe.identifierPointer,
        get: _getIdentifier,
        set: _setIdentifier,
      );

  static const ZorphyField<
    GetCurrentUserDataMe,
    List<GetCurrentUserDataMeChannels>
  >
  channels =
      ZorphyField<GetCurrentUserDataMe, List<GetCurrentUserDataMeChannels>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: GetCurrentUserDataMe.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static final List<ZorphyField<GetCurrentUserDataMe, Object?>> all =
      List.unmodifiable([id.asObject, identifier.asObject, channels.asObject]);

  static String _getId(GetCurrentUserDataMe root) => root.id;

  static GetCurrentUserDataMe _setId(GetCurrentUserDataMe root, String value) =>
      root.copyWith(id: value);

  static String _getIdentifier(GetCurrentUserDataMe root) => root.identifier;

  static GetCurrentUserDataMe _setIdentifier(
    GetCurrentUserDataMe root,
    String value,
  ) => root.copyWith(identifier: value);

  static List<GetCurrentUserDataMeChannels> _getChannels(
    GetCurrentUserDataMe root,
  ) => root.channels;

  static GetCurrentUserDataMe _setChannels(
    GetCurrentUserDataMe root,
    List<GetCurrentUserDataMeChannels> value,
  ) => root.copyWith(channels: value);
}

/// Typed field descriptors over [GetCurrentUserDataMeChannels] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCurrentUserDataMeChannelsFields.all`.
abstract final class GetCurrentUserDataMeChannelsFields {
  static const ZorphyField<GetCurrentUserDataMeChannels, String> id =
      ZorphyField<GetCurrentUserDataMeChannels, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetCurrentUserDataMeChannels.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetCurrentUserDataMeChannels, String> token =
      ZorphyField<GetCurrentUserDataMeChannels, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: GetCurrentUserDataMeChannels.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static const ZorphyField<GetCurrentUserDataMeChannels, String> code =
      ZorphyField<GetCurrentUserDataMeChannels, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetCurrentUserDataMeChannels.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static final List<ZorphyField<GetCurrentUserDataMeChannels, Object?>> all =
      List.unmodifiable([id.asObject, token.asObject, code.asObject]);

  static String _getId(GetCurrentUserDataMeChannels root) => root.id;

  static GetCurrentUserDataMeChannels _setId(
    GetCurrentUserDataMeChannels root,
    String value,
  ) => root.copyWith(id: value);

  static String _getToken(GetCurrentUserDataMeChannels root) => root.token;

  static GetCurrentUserDataMeChannels _setToken(
    GetCurrentUserDataMeChannels root,
    String value,
  ) => root.copyWith(token: value);

  static String _getCode(GetCurrentUserDataMeChannels root) => root.code;

  static GetCurrentUserDataMeChannels _setCode(
    GetCurrentUserDataMeChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// The reflection-free value descriptor for [GetCurrentUserData] (arrrrny/zorphy#1167).
final class _GetCurrentUserDataDescriptor
    implements ZorphyValueDescriptor<GetCurrentUserData> {
  const _GetCurrentUserDataDescriptor._();

  static final List<ZorphyDescriptorField<GetCurrentUserData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCurrentUserData, Object?>(
      'id',
      (entity) => entity.me != null ? entity.me!.id : null,
      (entity, value) => entity.me != null
          ? entity.copyWith(me: entity.me!.copyWith(id: value as String))
          : entity,
    )),
    (ZorphyDescriptorField<GetCurrentUserData, Object?>(
      'identifier',
      (entity) => entity.me != null ? entity.me!.identifier : null,
      (entity, value) => entity.me != null
          ? entity.copyWith(
              me: entity.me!.copyWith(identifier: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetCurrentUserData, Object?>(
      'channels',
      (entity) => entity.me != null ? entity.me!.channels : null,
      (entity, value) => entity.me != null
          ? entity.copyWith(
              me: entity.me!.copyWith(
                channels: value as List<GetCurrentUserDataMeChannels>,
              ),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/me/id',
    '/me/identifier',
    '/me/channels',
  ];

  static final List<String> _descriptorWirePointers = [
    '/me/id',
    '/me/identifier',
    '/me/channels',
  ];

  String get typeName {
    return 'GetCurrentUserData';
  }

  List<ZorphyDescriptorField<GetCurrentUserData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetCurrentUserData, Object?>(
        'me',
        (entity) => entity.me,
        (entity, value) => entity.copyWith(me: value as GetCurrentUserDataMe?),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCurrentUserData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCurrentUserData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCurrentUserData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCurrentUserData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCurrentUserData, Object?>?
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

/// The reflection-free value descriptor for [GetCurrentUserDataMe] (arrrrny/zorphy#1167).
final class _GetCurrentUserDataMeDescriptor
    implements ZorphyValueDescriptor<GetCurrentUserDataMe> {
  const _GetCurrentUserDataMeDescriptor._();

  static final List<ZorphyDescriptorField<GetCurrentUserDataMe, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCurrentUserDataMe, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetCurrentUserDataMe, Object?>(
      'identifier',
      (entity) => entity.identifier,
      (entity, value) => entity.copyWith(identifier: value as String),
    )),
    (ZorphyDescriptorField<GetCurrentUserDataMe, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(
        channels: value as List<GetCurrentUserDataMeChannels>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCurrentUserDataMe.idPointer,
    GetCurrentUserDataMe.identifierPointer,
    GetCurrentUserDataMe.channelsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCurrentUserDataMe.idPointer,
    GetCurrentUserDataMe.identifierPointer,
    GetCurrentUserDataMe.channelsPointer,
  ];

  String get typeName {
    return 'GetCurrentUserDataMe';
  }

  List<ZorphyDescriptorField<GetCurrentUserDataMe, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetCurrentUserDataMe, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetCurrentUserDataMe, Object?>(
        'identifier',
        (entity) => entity.identifier,
        (entity, value) => entity.copyWith(identifier: value as String),
      ),
      ZorphyDescriptorField<GetCurrentUserDataMe, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(
          channels: value as List<GetCurrentUserDataMeChannels>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCurrentUserDataMe entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCurrentUserDataMe> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCurrentUserDataMe.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCurrentUserDataMe, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCurrentUserDataMe, Object?>?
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

/// The reflection-free value descriptor for [GetCurrentUserDataMeChannels] (arrrrny/zorphy#1167).
final class _GetCurrentUserDataMeChannelsDescriptor
    implements ZorphyValueDescriptor<GetCurrentUserDataMeChannels> {
  const _GetCurrentUserDataMeChannelsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>(
      'token',
      (entity) => entity.token,
      (entity, value) => entity.copyWith(token: value as String),
    )),
    (ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCurrentUserDataMeChannels.idPointer,
    GetCurrentUserDataMeChannels.tokenPointer,
    GetCurrentUserDataMeChannels.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCurrentUserDataMeChannels.idPointer,
    GetCurrentUserDataMeChannels.tokenPointer,
    GetCurrentUserDataMeChannels.codePointer,
  ];

  String get typeName {
    return 'GetCurrentUserDataMeChannels';
  }

  List<ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
      ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCurrentUserDataMeChannels entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCurrentUserDataMeChannels> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCurrentUserDataMeChannels.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCurrentUserDataMeChannels, Object?>?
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
