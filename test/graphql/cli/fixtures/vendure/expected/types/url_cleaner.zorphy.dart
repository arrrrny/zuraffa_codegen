// dart format width=80
part of 'url_cleaner.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UrlCleaner implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UrlCleaner.fromTrusted({
    List<String>? whitelistParams,
    List<String>? blacklistParams,
    this.appendParams,
    this.cleanerName,
  }) : whitelistParams = whitelistParams == null
           ? null
           : List<String>.unmodifiable(whitelistParams),
       blacklistParams = blacklistParams == null
           ? null
           : List<String>.unmodifiable(blacklistParams);

  final List<String>? whitelistParams;

  final List<String>? blacklistParams;

  final Object? appendParams;

  final String? cleanerName;

  static const UrlCleanerLenses lenses = UrlCleanerLenses();

  static const ZorphyValueDescriptor<UrlCleaner> descriptor =
      _UrlCleanerDescriptor._();

  static const String whitelistParamsPointer = '/whitelistParams';

  static const String blacklistParamsPointer = '/blacklistParams';

  static const String appendParamsPointer = '/appendParams';

  static const String cleanerNamePointer = '/cleanerName';

  UrlCleanerCopyWith get copyWith => _UrlCleanerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UrlCleaner &&
        ZorphyCollections.equals(this.whitelistParams, other.whitelistParams) &&
        ZorphyCollections.equals(this.blacklistParams, other.blacklistParams) &&
        this.appendParams == other.appendParams &&
        this.cleanerName == other.cleanerName;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(whitelistParams),
    ZorphyCollections.hash(blacklistParams),
    appendParams,
    cleanerName,
  ]);

  @override
  String toString() =>
      'UrlCleaner(whitelistParams: ${whitelistParams}, blacklistParams: ${blacklistParams}, appendParams: ${appendParams}, cleanerName: ${cleanerName})';

  static ZorphyBoundaryResult<UrlCleaner> fromWire(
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
      return BoundaryErr<UrlCleaner>(
        targetType: 'UrlCleaner',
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
          'whitelistParams',
          'blacklistParams',
          'appendParams',
          'cleanerName',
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
    final Object? raw_whitelistParams = rawMap['whitelistParams'];
    List<String>? _whitelistParams;
    if (raw_whitelistParams != null) {
      final list_whitelistParams = _boundaryList(
        raw_whitelistParams,
        whitelistParamsPointer,
        violations,
      );
      if (list_whitelistParams != null) {
        final decoded_whitelistParams = <String>[];
        for (var i = 0; i < list_whitelistParams.length; i++) {
          final path_whitelistParams = whitelistParamsPointer + '[$i]';
          final element_whitelistParams = _boundaryAs<String>(
            list_whitelistParams[i],
            path_whitelistParams,
            violations,
          );
          if (element_whitelistParams != null) {
            decoded_whitelistParams.add(element_whitelistParams);
          }
        }
        _whitelistParams = decoded_whitelistParams;
      }
    }
    final Object? raw_blacklistParams = rawMap['blacklistParams'];
    List<String>? _blacklistParams;
    if (raw_blacklistParams != null) {
      final list_blacklistParams = _boundaryList(
        raw_blacklistParams,
        blacklistParamsPointer,
        violations,
      );
      if (list_blacklistParams != null) {
        final decoded_blacklistParams = <String>[];
        for (var i = 0; i < list_blacklistParams.length; i++) {
          final path_blacklistParams = blacklistParamsPointer + '[$i]';
          final element_blacklistParams = _boundaryAs<String>(
            list_blacklistParams[i],
            path_blacklistParams,
            violations,
          );
          if (element_blacklistParams != null) {
            decoded_blacklistParams.add(element_blacklistParams);
          }
        }
        _blacklistParams = decoded_blacklistParams;
      }
    }
    final Object? raw_appendParams = rawMap['appendParams'];
    Object? _appendParams;
    if (raw_appendParams != null) {
      _appendParams = _boundaryAs<Object>(
        raw_appendParams,
        appendParamsPointer,
        violations,
      );
    }
    final Object? raw_cleanerName = rawMap['cleanerName'];
    String? _cleanerName;
    if (raw_cleanerName != null) {
      _cleanerName = _boundaryAs<String>(
        raw_cleanerName,
        cleanerNamePointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UrlCleaner>(
        targetType: 'UrlCleaner',
        violations: violations,
      );
    }
    return BoundaryOk<UrlCleaner>(
      UrlCleaner.fromTrusted(
        whitelistParams: _whitelistParams,
        blacklistParams: _blacklistParams,
        appendParams: _appendParams,
        cleanerName: _cleanerName,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UrlCleaner',
      );
    }
    final map = <String, Object?>{};
    final _whitelistParams = this.whitelistParams;
    if (_whitelistParams != null) {
      map['whitelistParams'] = _whitelistParams;
    }
    final _blacklistParams = this.blacklistParams;
    if (_blacklistParams != null) {
      map['blacklistParams'] = _blacklistParams;
    }
    final _appendParams = this.appendParams;
    if (_appendParams != null) {
      map['appendParams'] = _appendParams;
    }
    final _cleanerName = this.cleanerName;
    if (_cleanerName != null) {
      map['cleanerName'] = _cleanerName;
    }
    return map;
  }

  static ZorphyBoundaryResult<UrlCleaner> fromJson(Map<String, dynamic> json) {
    return UrlCleaner.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UrlCleaner].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UrlCleaner, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      whitelistParamsPointer => ZorphyLens<UrlCleaner, Object?>(
        path: whitelistParamsPointer,
        get: (root) => root.whitelistParams,
        set: (root, value) =>
            root.copyWith(whitelistParams: value as List<String>?),
      ),
      blacklistParamsPointer => ZorphyLens<UrlCleaner, Object?>(
        path: blacklistParamsPointer,
        get: (root) => root.blacklistParams,
        set: (root, value) =>
            root.copyWith(blacklistParams: value as List<String>?),
      ),
      appendParamsPointer => ZorphyLens<UrlCleaner, Object?>(
        path: appendParamsPointer,
        get: (root) => root.appendParams,
        set: (root, value) => root.copyWith(appendParams: value),
      ),
      cleanerNamePointer => ZorphyLens<UrlCleaner, Object?>(
        path: cleanerNamePointer,
        get: (root) => root.cleanerName,
        set: (root, value) => root.copyWith(cleanerName: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UrlCleanerCopyWith {
  UrlCleaner call({
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
    Object? cleanerName = _sentinel,
  });
}

final class _UrlCleanerCopyWith implements UrlCleanerCopyWith {
  const _UrlCleanerCopyWith(this._value);

  final UrlCleaner _value;

  @override
  UrlCleaner call({
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
    Object? cleanerName = _sentinel,
  }) {
    _value;
    return UrlCleaner.fromTrusted(
      whitelistParams: _zorphyCopyWithIdentical(whitelistParams, _sentinel)
          ? _value.whitelistParams
          : whitelistParams as List<String>?,
      blacklistParams: _zorphyCopyWithIdentical(blacklistParams, _sentinel)
          ? _value.blacklistParams
          : blacklistParams as List<String>?,
      appendParams: _zorphyCopyWithIdentical(appendParams, _sentinel)
          ? _value.appendParams
          : appendParams,
      cleanerName: _zorphyCopyWithIdentical(cleanerName, _sentinel)
          ? _value.cleanerName
          : cleanerName as String?,
    );
  }
}

class UrlCleanerMockData {
  UrlCleanerMockData._();

  static UrlCleaner single({int seed = 0, int depth = 0}) {
    return UrlCleaner.fromTrusted(
      whitelistParams: ['whitelistparams-${seed}'],
      blacklistParams: ['blacklistparams-${seed}'],
      cleanerName: 'cleanername-${seed}',
    );
  }

  static UrlCleaner? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UrlCleaner> list({int count = 10}) {
    return List<UrlCleaner>.generate(count, (index) => single(seed: index));
  }
}

class UrlCleanerWireFixtures {
  UrlCleanerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UrlCleanerMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['whitelistParams'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['blacklistParams'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['cleanerName'] = 12345);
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

/// Typed lenses over [UrlCleaner] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UrlCleaner.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UrlCleanerLenses {
  const UrlCleanerLenses();

  ZorphyLens<UrlCleaner, List<String>?> get whitelistParams =>
      const ZorphyLens<UrlCleaner, List<String>?>(
        path: UrlCleaner.whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static List<String>? _getWhitelistParams(UrlCleaner root) =>
      root.whitelistParams;

  static UrlCleaner _setWhitelistParams(UrlCleaner root, List<String>? value) =>
      root.copyWith(whitelistParams: value);

  ZorphyLens<UrlCleaner, List<String>?> get blacklistParams =>
      const ZorphyLens<UrlCleaner, List<String>?>(
        path: UrlCleaner.blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static List<String>? _getBlacklistParams(UrlCleaner root) =>
      root.blacklistParams;

  static UrlCleaner _setBlacklistParams(UrlCleaner root, List<String>? value) =>
      root.copyWith(blacklistParams: value);

  ZorphyLens<UrlCleaner, Object?> get appendParams =>
      const ZorphyLens<UrlCleaner, Object?>(
        path: UrlCleaner.appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static Object? _getAppendParams(UrlCleaner root) => root.appendParams;

  static UrlCleaner _setAppendParams(UrlCleaner root, Object? value) =>
      root.copyWith(appendParams: value);

  ZorphyLens<UrlCleaner, String?> get cleanerName =>
      const ZorphyLens<UrlCleaner, String?>(
        path: UrlCleaner.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(UrlCleaner root) => root.cleanerName;

  static UrlCleaner _setCleanerName(UrlCleaner root, String? value) =>
      root.copyWith(cleanerName: value);
}

/// Typed field descriptors over [UrlCleaner] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UrlCleanerFields.all`.
abstract final class UrlCleanerFields {
  static const ZorphyField<UrlCleaner, List<String>?> whitelistParams =
      ZorphyField<UrlCleaner, List<String>?>(
        name: 'whitelistParams',
        jsonKey: 'whitelistParams',
        pointer: UrlCleaner.whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static const ZorphyField<UrlCleaner, List<String>?> blacklistParams =
      ZorphyField<UrlCleaner, List<String>?>(
        name: 'blacklistParams',
        jsonKey: 'blacklistParams',
        pointer: UrlCleaner.blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static const ZorphyField<UrlCleaner, Object?> appendParams =
      ZorphyField<UrlCleaner, Object?>(
        name: 'appendParams',
        jsonKey: 'appendParams',
        pointer: UrlCleaner.appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static const ZorphyField<UrlCleaner, String?> cleanerName =
      ZorphyField<UrlCleaner, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: UrlCleaner.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static final List<ZorphyField<UrlCleaner, Object?>> all = List.unmodifiable([
    whitelistParams.asObject,
    blacklistParams.asObject,
    appendParams.asObject,
    cleanerName.asObject,
  ]);

  static List<String>? _getWhitelistParams(UrlCleaner root) =>
      root.whitelistParams;

  static UrlCleaner _setWhitelistParams(UrlCleaner root, List<String>? value) =>
      root.copyWith(whitelistParams: value);

  static List<String>? _getBlacklistParams(UrlCleaner root) =>
      root.blacklistParams;

  static UrlCleaner _setBlacklistParams(UrlCleaner root, List<String>? value) =>
      root.copyWith(blacklistParams: value);

  static Object? _getAppendParams(UrlCleaner root) => root.appendParams;

  static UrlCleaner _setAppendParams(UrlCleaner root, Object? value) =>
      root.copyWith(appendParams: value);

  static String? _getCleanerName(UrlCleaner root) => root.cleanerName;

  static UrlCleaner _setCleanerName(UrlCleaner root, String? value) =>
      root.copyWith(cleanerName: value);
}

/// The reflection-free value descriptor for [UrlCleaner] (arrrrny/zorphy#1167).
final class _UrlCleanerDescriptor implements ZorphyValueDescriptor<UrlCleaner> {
  const _UrlCleanerDescriptor._();

  static final List<ZorphyDescriptorField<UrlCleaner, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UrlCleaner, Object?>(
      'whitelistParams',
      (entity) => entity.whitelistParams,
      (entity, value) =>
          entity.copyWith(whitelistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<UrlCleaner, Object?>(
      'blacklistParams',
      (entity) => entity.blacklistParams,
      (entity, value) =>
          entity.copyWith(blacklistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<UrlCleaner, Object?>(
      'appendParams',
      (entity) => entity.appendParams,
      (entity, value) => entity.copyWith(appendParams: value),
    )),
    (ZorphyDescriptorField<UrlCleaner, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UrlCleaner.whitelistParamsPointer,
    UrlCleaner.blacklistParamsPointer,
    UrlCleaner.appendParamsPointer,
    UrlCleaner.cleanerNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UrlCleaner.whitelistParamsPointer,
    UrlCleaner.blacklistParamsPointer,
    UrlCleaner.appendParamsPointer,
    UrlCleaner.cleanerNamePointer,
  ];

  String get typeName {
    return 'UrlCleaner';
  }

  List<ZorphyDescriptorField<UrlCleaner, Object?>> get fields {
    return [
      ZorphyDescriptorField<UrlCleaner, Object?>(
        'whitelistParams',
        (entity) => entity.whitelistParams,
        (entity, value) =>
            entity.copyWith(whitelistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<UrlCleaner, Object?>(
        'blacklistParams',
        (entity) => entity.blacklistParams,
        (entity, value) =>
            entity.copyWith(blacklistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<UrlCleaner, Object?>(
        'appendParams',
        (entity) => entity.appendParams,
        (entity, value) => entity.copyWith(appendParams: value),
      ),
      ZorphyDescriptorField<UrlCleaner, Object?>(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UrlCleaner entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UrlCleaner> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UrlCleaner.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UrlCleaner, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UrlCleaner, Object?>? _descriptorByPointer(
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
