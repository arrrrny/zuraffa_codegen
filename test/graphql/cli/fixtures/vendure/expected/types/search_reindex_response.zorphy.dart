// dart format width=80
part of 'search_reindex_response.dart';

// ignore_for_file: type=lint
final class SearchReindexResponse
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchReindexResponse.fromTrusted({required this.success});

  final bool success;

  static const SearchReindexResponseLenses lenses =
      SearchReindexResponseLenses();

  static const ZorphyValueDescriptor<SearchReindexResponse> descriptor =
      _SearchReindexResponseDescriptor._();

  static const String successPointer = '/success';

  SearchReindexResponseCopyWith get copyWith =>
      _SearchReindexResponseCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchReindexResponse && this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() => 'SearchReindexResponse(success: ${success})';

  static ZorphyBoundaryResult<SearchReindexResponse> fromWire(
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
      return BoundaryErr<SearchReindexResponse>(
        targetType: 'SearchReindexResponse',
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
        if (!<String>{'success'}.contains(key)) {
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
    final Object? raw_success = rawMap['success'];
    final bool? _success = _boundaryAs<bool>(
      raw_success,
      successPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchReindexResponse>(
        targetType: 'SearchReindexResponse',
        violations: violations,
      );
    }
    return BoundaryOk<SearchReindexResponse>(
      SearchReindexResponse.fromTrusted(success: _success!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchReindexResponse',
      );
    }
    final map = <String, Object?>{};
    map['success'] = this.success;
    return map;
  }

  static ZorphyBoundaryResult<SearchReindexResponse> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchReindexResponse.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchReindexResponse].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchReindexResponse, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      successPointer => ZorphyLens<SearchReindexResponse, Object?>(
        path: successPointer,
        get: (root) => root.success,
        set: (root, value) => root.copyWith(success: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchReindexResponseCopyWith {
  SearchReindexResponse call({bool? success});
}

final class _SearchReindexResponseCopyWith
    implements SearchReindexResponseCopyWith {
  const _SearchReindexResponseCopyWith(this._value);

  final SearchReindexResponse _value;

  @override
  SearchReindexResponse call({Object? success}) {
    _value;
    return SearchReindexResponse.fromTrusted(
      success: success == null ? _value.success : success as bool,
    );
  }
}

class SearchReindexResponseMockData {
  SearchReindexResponseMockData._();

  static SearchReindexResponse single({int seed = 0, int depth = 0}) {
    return SearchReindexResponse.fromTrusted(success: (seed + 611) % 2 == 0);
  }

  static SearchReindexResponse? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchReindexResponse> list({int count = 10}) {
    return List<SearchReindexResponse>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchReindexResponseWireFixtures {
  SearchReindexResponseWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchReindexResponseMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('success'));
    maps.add(Map<String, Object?>.of(base)..['success'] = 'not-a-bool');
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

/// Typed lenses over [SearchReindexResponse] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchReindexResponse.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchReindexResponseLenses {
  const SearchReindexResponseLenses();

  ZorphyLens<SearchReindexResponse, bool> get success =>
      const ZorphyLens<SearchReindexResponse, bool>(
        path: SearchReindexResponse.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static bool _getSuccess(SearchReindexResponse root) => root.success;

  static SearchReindexResponse _setSuccess(
    SearchReindexResponse root,
    bool value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [SearchReindexResponse] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchReindexResponseFields.all`.
abstract final class SearchReindexResponseFields {
  static const ZorphyField<SearchReindexResponse, bool> success =
      ZorphyField<SearchReindexResponse, bool>(
        name: 'success',
        jsonKey: 'success',
        pointer: SearchReindexResponse.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static final List<ZorphyField<SearchReindexResponse, Object?>> all =
      List.unmodifiable([success.asObject]);

  static bool _getSuccess(SearchReindexResponse root) => root.success;

  static SearchReindexResponse _setSuccess(
    SearchReindexResponse root,
    bool value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [SearchReindexResponse] (arrrrny/zorphy#1167).
final class _SearchReindexResponseDescriptor
    implements ZorphyValueDescriptor<SearchReindexResponse> {
  const _SearchReindexResponseDescriptor._();

  static final List<ZorphyDescriptorField<SearchReindexResponse, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchReindexResponse, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchReindexResponse.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchReindexResponse.successPointer,
  ];

  String get typeName {
    return 'SearchReindexResponse';
  }

  List<ZorphyDescriptorField<SearchReindexResponse, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchReindexResponse, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchReindexResponse entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchReindexResponse> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchReindexResponse.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchReindexResponse, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchReindexResponse, Object?>?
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
