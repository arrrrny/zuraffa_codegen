// dart format width=80
part of 'current_user.dart';

// ignore_for_file: type=lint
final class CurrentUser
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  CurrentUser.fromTrusted({
    required List<CurrentUserChannel> channels,
    required this.id,
    required this.identifier,
  }) : channels = List<CurrentUserChannel>.unmodifiable(channels);

  final List<CurrentUserChannel> channels;

  final String id;

  final String identifier;

  static const CurrentUserLenses lenses = CurrentUserLenses();

  static const ZorphySingleKeyDescriptor<CurrentUser> descriptor =
      _CurrentUserDescriptor._();

  static const String channelsPointer = '/channels';

  static const String idPointer = '/id';

  static const String identifierPointer = '/identifier';

  CurrentUserCopyWith get copyWith => _CurrentUserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CurrentUser &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        this.id == other.id &&
        this.identifier == other.identifier;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(channels), id, identifier]);

  @override
  String toString() =>
      'CurrentUser(channels: ${channels}, id: ${id}, identifier: ${identifier})';

  String get principalKey => id;

  static ZorphyBoundaryResult<CurrentUser> fromWire(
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
      return BoundaryErr<CurrentUser>(
        targetType: 'CurrentUser',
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
        if (!<String>{'channels', 'id', 'identifier'}.contains(key)) {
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
    final Object? raw_channels = rawMap['channels'];
    List<CurrentUserChannel>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels = <CurrentUserChannel>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          CurrentUserChannel.fromWire(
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_identifier = rawMap['identifier'];
    final String? _identifier = _boundaryAs<String>(
      raw_identifier,
      identifierPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<CurrentUser>(
        targetType: 'CurrentUser',
        violations: violations,
      );
    }
    return BoundaryOk<CurrentUser>(
      CurrentUser.fromTrusted(
        channels: _channels!,
        id: _id!,
        identifier: _identifier!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CurrentUser',
      );
    }
    final map = <String, Object?>{};
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['id'] = this.id;
    map['identifier'] = this.identifier;
    return map;
  }

  static ZorphyBoundaryResult<CurrentUser> fromJson(Map<String, dynamic> json) {
    return CurrentUser.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CurrentUser].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CurrentUser, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      channelsPointer => ZorphyLens<CurrentUser, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) =>
            root.copyWith(channels: value as List<CurrentUserChannel>),
      ),
      idPointer => ZorphyLens<CurrentUser, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      identifierPointer => ZorphyLens<CurrentUser, Object?>(
        path: identifierPointer,
        get: (root) => root.identifier,
        set: (root, value) => root.copyWith(identifier: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CurrentUserCopyWith {
  CurrentUser call({
    List<CurrentUserChannel>? channels,
    String? id,
    String? identifier,
  });
}

final class _CurrentUserCopyWith implements CurrentUserCopyWith {
  const _CurrentUserCopyWith(this._value);

  final CurrentUser _value;

  @override
  CurrentUser call({Object? channels, Object? id, Object? identifier}) {
    _value;
    return CurrentUser.fromTrusted(
      channels: channels == null
          ? _value.channels
          : channels as List<CurrentUserChannel>,
      id: id == null ? _value.id : id as String,
      identifier: identifier == null ? _value.identifier : identifier as String,
    );
  }
}

final class CurrentUserPatch implements ZorphyPatch<CurrentUser> {
  CurrentUserPatch({
    PatchValue<List<CurrentUserChannel>> channels =
        const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> identifier = const PatchValue.unchanged(),
  }) : channels = channels,
       id = id,
       identifier = identifier;

  final PatchValue<List<CurrentUserChannel>> channels;

  final PatchValue<String> id;

  final PatchValue<String> identifier;

  CurrentUserPatch withChannels(List<CurrentUserChannel> value) {
    return CurrentUserPatch(
      channels: PatchValue.set(value),
      id: this.id,
      identifier: this.identifier,
    );
  }

  CurrentUserPatch withId(String value) {
    return CurrentUserPatch(
      channels: this.channels,
      id: PatchValue.set(value),
      identifier: this.identifier,
    );
  }

  CurrentUserPatch withIdentifier(String value) {
    return CurrentUserPatch(
      channels: this.channels,
      id: this.id,
      identifier: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return channels.isUnchanged && id.isUnchanged && identifier.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CurrentUser.channelsPointer
            : '${CurrentUser.channelsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CurrentUser.idPointer
            : '${CurrentUser.idPointer}$pointer',
      );
    }
    for (final pointer in this.identifier.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? CurrentUser.identifierPointer
            : '${CurrentUser.identifierPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  CurrentUser apply(covariant CurrentUser target) {
    if (isEmpty) return target;
    return target.copyWith(
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.isDelta
          ? this.channels.deltaOrNull!.apply(target.channels)
          : this.channels.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      identifier: this.identifier.isUnchanged
          ? target.identifier
          : this.identifier.valueOrNull,
    );
  }

  @override
  CurrentUserPatch compose(ZorphyPatch<CurrentUser> next) {
    if (next.isEmpty) return this;
    if (next is! CurrentUserPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CurrentUserPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CurrentUserPatch(
      channels: next.channels.isUnchanged
          ? this.channels
          : next.channels.isSet
          ? next.channels
          : this.channels.isUnchanged
          ? next.channels
          : this.channels.isDelta
          ? PatchValue.delta(
              this.channels.deltaOrNull!.compose(next.channels.deltaOrNull!),
            )
          : PatchValue.set(
              next.channels.deltaOrNull!.apply(this.channels.valueOrNull!),
            ),
      id: next.id.isUnchanged ? this.id : next.id,
      identifier: next.identifier.isUnchanged
          ? this.identifier
          : next.identifier,
    );
  }

  @override
  CurrentUserPatch invert(CurrentUser before) {
    return CurrentUserPatch(
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : this.channels.isDelta
          ? PatchValue.delta(this.channels.deltaOrNull!.invert(before.channels))
          : PatchValue.set(before.channels),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      identifier: this.identifier.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.identifier),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.channels.isDelta)
      wire['channels'] =
          (this.channels.deltaOrNull! as ListPatchDelta<CurrentUserChannel>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.identifier.isSet) wire['identifier'] = this.identifier.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'CurrentUser',
      'patchKind': 'CurrentUser',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CurrentUserPatch diff(CurrentUser previous, CurrentUser next) {
    if (identical(previous, next)) return CurrentUserPatch();
    final patch_channels =
        !zorphyCollectionEquals(previous.channels, next.channels)
        ? PatchValue<List<CurrentUserChannel>>.delta(
            ListPatchDelta.diffKeyed(
              previous.channels,
              next.channels,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<CurrentUserChannel>>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_identifier = previous.identifier != next.identifier
        ? PatchValue<String>.set(next.identifier)
        : const PatchValue<String>.unchanged();
    return CurrentUserPatch(
      channels: patch_channels,
      id: patch_id,
      identifier: patch_identifier,
    );
  }

  static ZorphyBoundaryResult<CurrentUserPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<List<CurrentUserChannel>>? channelsValue;
    if (ops != null && ops.containsKey('channels')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channels'],
        '$prefix/channels',
        violations,
      );
      channelsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<CurrentUserChannel>(
            rawValue,
            '$prefix/channels',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : CurrentUserChannel.fromWire(map).fold<CurrentUserChannel?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<CurrentUserChannel>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<CurrentUserChannel>(
            rawValue,
            '$prefix/channels',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : CurrentUserChannel.fromWire(map).fold<CurrentUserChannel?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<CurrentUserChannel>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/channels',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<String>? identifierValue;
    if (ops != null && ops.containsKey('identifier')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['identifier'],
        '$prefix/identifier',
        violations,
      );
      identifierValue = (() {
        final identifierDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/identifier',
          violations,
        );
        return identifierDecoded == null
            ? null
            : PatchValue<String>.set(identifierDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CurrentUserPatch>(
        targetType: 'CurrentUserPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CurrentUserPatch>(
      CurrentUserPatch(
        channels:
            channelsValue ??
            const PatchValue<List<CurrentUserChannel>>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        identifier: identifierValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class CurrentUserMockData {
  CurrentUserMockData._();

  static CurrentUser single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CurrentUserMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CurrentUser.fromTrusted(
      channels: [
        ?CurrentUserChannelMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      id: 'id-${seed}',
      identifier: 'identifier-${seed}',
    );
  }

  static CurrentUser? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CurrentUser> list({int count = 10}) {
    return List<CurrentUser>.generate(count, (index) => single(seed: index));
  }

  static CurrentUserPatch samplePatch() {
    var patch = CurrentUserPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withIdentifier('identifier-${0}');
    return patch;
  }
}

class CurrentUserWireFixtures {
  CurrentUserWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CurrentUserMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('identifier'));
    maps.add(Map<String, Object?>.of(base)..['identifier'] = 12345);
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

/// Typed lenses over [CurrentUser] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CurrentUser.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CurrentUserLenses {
  const CurrentUserLenses();

  ZorphyLens<CurrentUser, List<CurrentUserChannel>> get channels =>
      const ZorphyLens<CurrentUser, List<CurrentUserChannel>>(
        path: CurrentUser.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<CurrentUserChannel> _getChannels(CurrentUser root) =>
      root.channels;

  static CurrentUser _setChannels(
    CurrentUser root,
    List<CurrentUserChannel> value,
  ) => root.copyWith(channels: value);

  ZorphyLens<CurrentUser, String> get id =>
      const ZorphyLens<CurrentUser, String>(
        path: CurrentUser.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(CurrentUser root) => root.id;

  static CurrentUser _setId(CurrentUser root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<CurrentUser, String> get identifier =>
      const ZorphyLens<CurrentUser, String>(
        path: CurrentUser.identifierPointer,
        get: _getIdentifier,
        set: _setIdentifier,
      );

  static String _getIdentifier(CurrentUser root) => root.identifier;

  static CurrentUser _setIdentifier(CurrentUser root, String value) =>
      root.copyWith(identifier: value);
}

/// Typed field descriptors over [CurrentUser] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CurrentUserFields.all`.
abstract final class CurrentUserFields {
  static const ZorphyField<CurrentUser, List<CurrentUserChannel>> channels =
      ZorphyField<CurrentUser, List<CurrentUserChannel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: CurrentUser.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<CurrentUser, String> id =
      ZorphyField<CurrentUser, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: CurrentUser.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CurrentUser, String> identifier =
      ZorphyField<CurrentUser, String>(
        name: 'identifier',
        jsonKey: 'identifier',
        pointer: CurrentUser.identifierPointer,
        get: _getIdentifier,
        set: _setIdentifier,
      );

  static final List<ZorphyField<CurrentUser, Object?>> all = List.unmodifiable([
    channels.asObject,
    id.asObject,
    identifier.asObject,
  ]);

  static List<CurrentUserChannel> _getChannels(CurrentUser root) =>
      root.channels;

  static CurrentUser _setChannels(
    CurrentUser root,
    List<CurrentUserChannel> value,
  ) => root.copyWith(channels: value);

  static String _getId(CurrentUser root) => root.id;

  static CurrentUser _setId(CurrentUser root, String value) =>
      root.copyWith(id: value);

  static String _getIdentifier(CurrentUser root) => root.identifier;

  static CurrentUser _setIdentifier(CurrentUser root, String value) =>
      root.copyWith(identifier: value);
}

/// The reflection-free descriptor for [CurrentUser] (issue #251).
final class _CurrentUserDescriptor
    implements
        ZorphySingleKeyDescriptor<CurrentUser>,
        ZorphyPatchWireDecodable<CurrentUser>,
        ZorphyKeyMapDigestible<CurrentUser>,
        ZorphySingleKeyDigestible<CurrentUser> {
  const _CurrentUserDescriptor._();

  String get typeName {
    return 'CurrentUser';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<CurrentUser, Object?>> get principalKeyFields {
    return [
      Field<CurrentUser, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<CurrentUser, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(CurrentUser entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(CurrentUser entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'CurrentUser',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(CurrentUser entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(CurrentUser entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: CurrentUser.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'CurrentUser',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<CurrentUser, Object?>> get fields {
    return [
      Field<CurrentUser, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) =>
            entity.copyWith(channels: value as List<CurrentUserChannel>),
      ),
      Field<CurrentUser, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<CurrentUser, Object?>(
        'identifier',
        (entity) => entity.identifier,
        (entity, value) => entity.copyWith(identifier: value as String),
      ),
    ];
  }

  List<ZorphyIndex<CurrentUser>> get indexes {
    return const <ZorphyIndex<CurrentUser>>[];
  }

  ZorphyPatch<CurrentUser> diff(CurrentUser previous, CurrentUser next) {
    return CurrentUserPatch.diff(previous, next);
  }

  CurrentUser applyPatch(CurrentUser entity, ZorphyPatch<CurrentUser> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(CurrentUser entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CurrentUser> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CurrentUser.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<CurrentUser>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CurrentUserPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<CurrentUser>>>(
          (value) => BoundaryOk<ZorphyPatch<CurrentUser>>(value),
          (error) => BoundaryErr<ZorphyPatch<CurrentUser>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(CurrentUser entity) {
    return entity.id;
  }

  Field<CurrentUser, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<CurrentUser> a,
    ZorphyPatch<CurrentUser> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<CurrentUser> composePatches(
    ZorphyPatch<CurrentUser> base,
    ZorphyPatch<CurrentUser> next,
  ) {
    return base.compose(next);
  }
}
