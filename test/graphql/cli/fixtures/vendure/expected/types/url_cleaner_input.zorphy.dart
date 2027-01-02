// dart format width=80
part of 'url_cleaner_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UrlCleanerInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UrlCleanerInput.fromTrusted({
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

  static const UrlCleanerInputLenses lenses = UrlCleanerInputLenses();

  static const ZorphyValueDescriptor<UrlCleanerInput> descriptor =
      _UrlCleanerInputDescriptor._();

  static const String whitelistParamsPointer = '/whitelistParams';

  static const String blacklistParamsPointer = '/blacklistParams';

  static const String appendParamsPointer = '/appendParams';

  static const String cleanerNamePointer = '/cleanerName';

  UrlCleanerInputCopyWith get copyWith => _UrlCleanerInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UrlCleanerInput &&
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
      'UrlCleanerInput(whitelistParams: ${whitelistParams}, blacklistParams: ${blacklistParams}, appendParams: ${appendParams}, cleanerName: ${cleanerName})';

  static ZorphyBoundaryResult<UrlCleanerInput> fromWire(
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
      return BoundaryErr<UrlCleanerInput>(
        targetType: 'UrlCleanerInput',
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
      return BoundaryErr<UrlCleanerInput>(
        targetType: 'UrlCleanerInput',
        violations: violations,
      );
    }
    return BoundaryOk<UrlCleanerInput>(
      UrlCleanerInput.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UrlCleanerInput',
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

  static ZorphyBoundaryResult<UrlCleanerInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return UrlCleanerInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UrlCleanerInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UrlCleanerInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      whitelistParamsPointer => ZorphyLens<UrlCleanerInput, Object?>(
        path: whitelistParamsPointer,
        get: (root) => root.whitelistParams,
        set: (root, value) =>
            root.copyWith(whitelistParams: value as List<String>?),
      ),
      blacklistParamsPointer => ZorphyLens<UrlCleanerInput, Object?>(
        path: blacklistParamsPointer,
        get: (root) => root.blacklistParams,
        set: (root, value) =>
            root.copyWith(blacklistParams: value as List<String>?),
      ),
      appendParamsPointer => ZorphyLens<UrlCleanerInput, Object?>(
        path: appendParamsPointer,
        get: (root) => root.appendParams,
        set: (root, value) => root.copyWith(appendParams: value),
      ),
      cleanerNamePointer => ZorphyLens<UrlCleanerInput, Object?>(
        path: cleanerNamePointer,
        get: (root) => root.cleanerName,
        set: (root, value) => root.copyWith(cleanerName: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UrlCleanerInputCopyWith {
  UrlCleanerInput call({
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
    Object? cleanerName = _sentinel,
  });
}

final class _UrlCleanerInputCopyWith implements UrlCleanerInputCopyWith {
  const _UrlCleanerInputCopyWith(this._value);

  final UrlCleanerInput _value;

  @override
  UrlCleanerInput call({
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
    Object? cleanerName = _sentinel,
  }) {
    _value;
    return UrlCleanerInput.fromTrusted(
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

class UrlCleanerInputMockData {
  UrlCleanerInputMockData._();

  static UrlCleanerInput single({int seed = 0, int depth = 0}) {
    return UrlCleanerInput.fromTrusted(
      whitelistParams: ['whitelistparams-${seed}'],
      blacklistParams: ['blacklistparams-${seed}'],
      cleanerName: 'cleanername-${seed}',
    );
  }

  static UrlCleanerInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UrlCleanerInput> list({int count = 10}) {
    return List<UrlCleanerInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UrlCleanerInputWireFixtures {
  UrlCleanerInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UrlCleanerInputMockData.single(seed: seed).toWire();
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

/// Typed lenses over [UrlCleanerInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UrlCleanerInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UrlCleanerInputLenses {
  const UrlCleanerInputLenses();

  ZorphyLens<UrlCleanerInput, List<String>?> get whitelistParams =>
      const ZorphyLens<UrlCleanerInput, List<String>?>(
        path: UrlCleanerInput.whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static List<String>? _getWhitelistParams(UrlCleanerInput root) =>
      root.whitelistParams;

  static UrlCleanerInput _setWhitelistParams(
    UrlCleanerInput root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  ZorphyLens<UrlCleanerInput, List<String>?> get blacklistParams =>
      const ZorphyLens<UrlCleanerInput, List<String>?>(
        path: UrlCleanerInput.blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static List<String>? _getBlacklistParams(UrlCleanerInput root) =>
      root.blacklistParams;

  static UrlCleanerInput _setBlacklistParams(
    UrlCleanerInput root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  ZorphyLens<UrlCleanerInput, Object?> get appendParams =>
      const ZorphyLens<UrlCleanerInput, Object?>(
        path: UrlCleanerInput.appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static Object? _getAppendParams(UrlCleanerInput root) => root.appendParams;

  static UrlCleanerInput _setAppendParams(
    UrlCleanerInput root,
    Object? value,
  ) => root.copyWith(appendParams: value);

  ZorphyLens<UrlCleanerInput, String?> get cleanerName =>
      const ZorphyLens<UrlCleanerInput, String?>(
        path: UrlCleanerInput.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(UrlCleanerInput root) => root.cleanerName;

  static UrlCleanerInput _setCleanerName(UrlCleanerInput root, String? value) =>
      root.copyWith(cleanerName: value);
}

/// Typed field descriptors over [UrlCleanerInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UrlCleanerInputFields.all`.
abstract final class UrlCleanerInputFields {
  static const ZorphyField<UrlCleanerInput, List<String>?> whitelistParams =
      ZorphyField<UrlCleanerInput, List<String>?>(
        name: 'whitelistParams',
        jsonKey: 'whitelistParams',
        pointer: UrlCleanerInput.whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static const ZorphyField<UrlCleanerInput, List<String>?> blacklistParams =
      ZorphyField<UrlCleanerInput, List<String>?>(
        name: 'blacklistParams',
        jsonKey: 'blacklistParams',
        pointer: UrlCleanerInput.blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static const ZorphyField<UrlCleanerInput, Object?> appendParams =
      ZorphyField<UrlCleanerInput, Object?>(
        name: 'appendParams',
        jsonKey: 'appendParams',
        pointer: UrlCleanerInput.appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static const ZorphyField<UrlCleanerInput, String?> cleanerName =
      ZorphyField<UrlCleanerInput, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: UrlCleanerInput.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static final List<ZorphyField<UrlCleanerInput, Object?>> all =
      List.unmodifiable([
        whitelistParams.asObject,
        blacklistParams.asObject,
        appendParams.asObject,
        cleanerName.asObject,
      ]);

  static List<String>? _getWhitelistParams(UrlCleanerInput root) =>
      root.whitelistParams;

  static UrlCleanerInput _setWhitelistParams(
    UrlCleanerInput root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  static List<String>? _getBlacklistParams(UrlCleanerInput root) =>
      root.blacklistParams;

  static UrlCleanerInput _setBlacklistParams(
    UrlCleanerInput root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  static Object? _getAppendParams(UrlCleanerInput root) => root.appendParams;

  static UrlCleanerInput _setAppendParams(
    UrlCleanerInput root,
    Object? value,
  ) => root.copyWith(appendParams: value);

  static String? _getCleanerName(UrlCleanerInput root) => root.cleanerName;

  static UrlCleanerInput _setCleanerName(UrlCleanerInput root, String? value) =>
      root.copyWith(cleanerName: value);
}

/// The reflection-free value descriptor for [UrlCleanerInput] (arrrrny/zorphy#1167).
final class _UrlCleanerInputDescriptor
    implements ZorphyValueDescriptor<UrlCleanerInput> {
  const _UrlCleanerInputDescriptor._();

  static final List<ZorphyDescriptorField<UrlCleanerInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UrlCleanerInput, Object?>(
      'whitelistParams',
      (entity) => entity.whitelistParams,
      (entity, value) =>
          entity.copyWith(whitelistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<UrlCleanerInput, Object?>(
      'blacklistParams',
      (entity) => entity.blacklistParams,
      (entity, value) =>
          entity.copyWith(blacklistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<UrlCleanerInput, Object?>(
      'appendParams',
      (entity) => entity.appendParams,
      (entity, value) => entity.copyWith(appendParams: value),
    )),
    (ZorphyDescriptorField<UrlCleanerInput, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UrlCleanerInput.whitelistParamsPointer,
    UrlCleanerInput.blacklistParamsPointer,
    UrlCleanerInput.appendParamsPointer,
    UrlCleanerInput.cleanerNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UrlCleanerInput.whitelistParamsPointer,
    UrlCleanerInput.blacklistParamsPointer,
    UrlCleanerInput.appendParamsPointer,
    UrlCleanerInput.cleanerNamePointer,
  ];

  String get typeName {
    return 'UrlCleanerInput';
  }

  List<ZorphyDescriptorField<UrlCleanerInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<UrlCleanerInput, Object?>(
        'whitelistParams',
        (entity) => entity.whitelistParams,
        (entity, value) =>
            entity.copyWith(whitelistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<UrlCleanerInput, Object?>(
        'blacklistParams',
        (entity) => entity.blacklistParams,
        (entity, value) =>
            entity.copyWith(blacklistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<UrlCleanerInput, Object?>(
        'appendParams',
        (entity) => entity.appendParams,
        (entity, value) => entity.copyWith(appendParams: value),
      ),
      ZorphyDescriptorField<UrlCleanerInput, Object?>(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UrlCleanerInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UrlCleanerInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UrlCleanerInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UrlCleanerInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UrlCleanerInput, Object?>? _descriptorByPointer(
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
