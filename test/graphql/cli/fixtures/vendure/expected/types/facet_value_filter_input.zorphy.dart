// dart format width=80
part of 'facet_value_filter_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetValueFilterInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  FacetValueFilterInput.fromTrusted({this.and, List<String>? or})
    : or = or == null ? null : List<String>.unmodifiable(or);

  final String? and;

  final List<String>? or;

  static const FacetValueFilterInputLenses lenses =
      FacetValueFilterInputLenses();

  static const ZorphyValueDescriptor<FacetValueFilterInput> descriptor =
      _FacetValueFilterInputDescriptor._();

  static const String andPointer = '/and';

  static const String orPointer = '/or';

  FacetValueFilterInputCopyWith get copyWith =>
      _FacetValueFilterInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValueFilterInput &&
        this.and == other.and &&
        ZorphyCollections.equals(this.or, other.or);
  }

  @override
  int get hashCode => Object.hashAll([and, ZorphyCollections.hash(or)]);

  @override
  String toString() => 'FacetValueFilterInput(and: ${and}, or: ${or})';

  static ZorphyBoundaryResult<FacetValueFilterInput> fromWire(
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
      return BoundaryErr<FacetValueFilterInput>(
        targetType: 'FacetValueFilterInput',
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
        if (!<String>{'and', 'or'}.contains(key)) {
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
    final Object? raw_and = rawMap['and'];
    String? _and;
    if (raw_and != null) {
      _and = _boundaryAs<String>(raw_and, andPointer, violations);
    }
    final Object? raw_or = rawMap['or'];
    List<String>? _or;
    if (raw_or != null) {
      final list_or = _boundaryList(raw_or, orPointer, violations);
      if (list_or != null) {
        final decoded_or = <String>[];
        for (var i = 0; i < list_or.length; i++) {
          final path_or = orPointer + '[$i]';
          final element_or = _boundaryAs<String>(
            list_or[i],
            path_or,
            violations,
          );
          if (element_or != null) {
            decoded_or.add(element_or);
          }
        }
        _or = decoded_or;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<FacetValueFilterInput>(
        targetType: 'FacetValueFilterInput',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueFilterInput>(
      FacetValueFilterInput.fromTrusted(and: _and, or: _or),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValueFilterInput',
      );
    }
    final map = <String, Object?>{};
    final _and = this.and;
    if (_and != null) {
      map['and'] = _and;
    }
    final _or = this.or;
    if (_or != null) {
      map['or'] = _or;
    }
    return map;
  }

  static ZorphyBoundaryResult<FacetValueFilterInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetValueFilterInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValueFilterInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValueFilterInput, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      andPointer => ZorphyLens<FacetValueFilterInput, Object?>(
        path: andPointer,
        get: (root) => root.and,
        set: (root, value) => root.copyWith(and: value as String?),
      ),
      orPointer => ZorphyLens<FacetValueFilterInput, Object?>(
        path: orPointer,
        get: (root) => root.or,
        set: (root, value) => root.copyWith(or: value as List<String>?),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueFilterInputCopyWith {
  FacetValueFilterInput call({Object? and = _sentinel, Object? or = _sentinel});
}

final class _FacetValueFilterInputCopyWith
    implements FacetValueFilterInputCopyWith {
  const _FacetValueFilterInputCopyWith(this._value);

  final FacetValueFilterInput _value;

  @override
  FacetValueFilterInput call({
    Object? and = _sentinel,
    Object? or = _sentinel,
  }) {
    _value;
    return FacetValueFilterInput.fromTrusted(
      and: _zorphyCopyWithIdentical(and, _sentinel)
          ? _value.and
          : and as String?,
      or: _zorphyCopyWithIdentical(or, _sentinel)
          ? _value.or
          : or as List<String>?,
    );
  }
}

class FacetValueFilterInputMockData {
  FacetValueFilterInputMockData._();

  static FacetValueFilterInput single({int seed = 0, int depth = 0}) {
    return FacetValueFilterInput.fromTrusted(
      and: 'and-${seed}',
      or: ['or-${seed}'],
    );
  }

  static FacetValueFilterInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValueFilterInput> list({int count = 10}) {
    return List<FacetValueFilterInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FacetValueFilterInputWireFixtures {
  FacetValueFilterInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueFilterInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['and'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['or'] = 'not-a-list');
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

/// Typed lenses over [FacetValueFilterInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValueFilterInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueFilterInputLenses {
  const FacetValueFilterInputLenses();

  ZorphyLens<FacetValueFilterInput, String?> get and =>
      const ZorphyLens<FacetValueFilterInput, String?>(
        path: FacetValueFilterInput.andPointer,
        get: _getAnd,
        set: _setAnd,
      );

  static String? _getAnd(FacetValueFilterInput root) => root.and;

  static FacetValueFilterInput _setAnd(
    FacetValueFilterInput root,
    String? value,
  ) => root.copyWith(and: value);

  ZorphyLens<FacetValueFilterInput, List<String>?> get or =>
      const ZorphyLens<FacetValueFilterInput, List<String>?>(
        path: FacetValueFilterInput.orPointer,
        get: _getOr,
        set: _setOr,
      );

  static List<String>? _getOr(FacetValueFilterInput root) => root.or;

  static FacetValueFilterInput _setOr(
    FacetValueFilterInput root,
    List<String>? value,
  ) => root.copyWith(or: value);
}

/// Typed field descriptors over [FacetValueFilterInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueFilterInputFields.all`.
abstract final class FacetValueFilterInputFields {
  static const ZorphyField<FacetValueFilterInput, String?> and =
      ZorphyField<FacetValueFilterInput, String?>(
        name: 'and',
        jsonKey: 'and',
        pointer: FacetValueFilterInput.andPointer,
        get: _getAnd,
        set: _setAnd,
      );

  static const ZorphyField<FacetValueFilterInput, List<String>?> or =
      ZorphyField<FacetValueFilterInput, List<String>?>(
        name: 'or',
        jsonKey: 'or',
        pointer: FacetValueFilterInput.orPointer,
        get: _getOr,
        set: _setOr,
      );

  static final List<ZorphyField<FacetValueFilterInput, Object?>> all =
      List.unmodifiable([and.asObject, or.asObject]);

  static String? _getAnd(FacetValueFilterInput root) => root.and;

  static FacetValueFilterInput _setAnd(
    FacetValueFilterInput root,
    String? value,
  ) => root.copyWith(and: value);

  static List<String>? _getOr(FacetValueFilterInput root) => root.or;

  static FacetValueFilterInput _setOr(
    FacetValueFilterInput root,
    List<String>? value,
  ) => root.copyWith(or: value);
}

/// The reflection-free value descriptor for [FacetValueFilterInput] (arrrrny/zorphy#1167).
final class _FacetValueFilterInputDescriptor
    implements ZorphyValueDescriptor<FacetValueFilterInput> {
  const _FacetValueFilterInputDescriptor._();

  static final List<ZorphyDescriptorField<FacetValueFilterInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValueFilterInput, Object?>(
      'and',
      (entity) => entity.and,
      (entity, value) => entity.copyWith(and: value as String?),
    )),
    (ZorphyDescriptorField<FacetValueFilterInput, Object?>(
      'or',
      (entity) => entity.or,
      (entity, value) => entity.copyWith(or: value as List<String>?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValueFilterInput.andPointer,
    FacetValueFilterInput.orPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValueFilterInput.andPointer,
    FacetValueFilterInput.orPointer,
  ];

  String get typeName {
    return 'FacetValueFilterInput';
  }

  List<ZorphyDescriptorField<FacetValueFilterInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValueFilterInput, Object?>(
        'and',
        (entity) => entity.and,
        (entity, value) => entity.copyWith(and: value as String?),
      ),
      ZorphyDescriptorField<FacetValueFilterInput, Object?>(
        'or',
        (entity) => entity.or,
        (entity, value) => entity.copyWith(or: value as List<String>?),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetValueFilterInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValueFilterInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValueFilterInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetValueFilterInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetValueFilterInput, Object?>?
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
