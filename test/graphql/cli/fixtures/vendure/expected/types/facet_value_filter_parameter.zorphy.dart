// dart format width=80
part of 'facet_value_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetValueFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  FacetValueFilterParameter.fromTrusted({
    List<FacetValueFilterParameter?>? and,
    List<FacetValueFilterParameter?>? or,
    this.code,
    this.createdAt,
    this.facetId,
    this.id,
    this.languageCode,
    this.name,
    this.updatedAt,
  }) : and = and == null
           ? null
           : List<FacetValueFilterParameter?>.unmodifiable(and),
       or = or == null
           ? null
           : List<FacetValueFilterParameter?>.unmodifiable(or);

  final List<FacetValueFilterParameter?>? and;

  final List<FacetValueFilterParameter?>? or;

  final StringOperators? code;

  final DateOperators? createdAt;

  final IDOperators? facetId;

  final IDOperators? id;

  final StringOperators? languageCode;

  final StringOperators? name;

  final DateOperators? updatedAt;

  static const FacetValueFilterParameterLenses lenses =
      FacetValueFilterParameterLenses();

  static const ZorphyValueDescriptor<FacetValueFilterParameter> descriptor =
      _FacetValueFilterParameterDescriptor._();

  static const String andPointer = '/and';

  static const String orPointer = '/or';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String facetIdPointer = '/facetId';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  FacetValueFilterParameterCopyWith get copyWith =>
      _FacetValueFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValueFilterParameter &&
        ZorphyCollections.equals(this.and, other.and) &&
        ZorphyCollections.equals(this.or, other.or) &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.facetId == other.facetId &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(and),
    ZorphyCollections.hash(or),
    code,
    createdAt,
    facetId,
    id,
    languageCode,
    name,
    updatedAt,
  ]);

  @override
  String toString() =>
      'FacetValueFilterParameter(and: ${and}, or: ${or}, code: ${code}, createdAt: ${createdAt}, facetId: ${facetId}, id: ${id}, languageCode: ${languageCode}, name: ${name}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<FacetValueFilterParameter> fromWire(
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
      return BoundaryErr<FacetValueFilterParameter>(
        targetType: 'FacetValueFilterParameter',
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
          'and',
          'or',
          'code',
          'createdAt',
          'facetId',
          'id',
          'languageCode',
          'name',
          'updatedAt',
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
    final Object? raw_and = rawMap['and'];
    List<FacetValueFilterParameter?>? _and;
    if (raw_and != null) {
      final list_and = _boundaryList(raw_and, andPointer, violations);
      if (list_and != null) {
        final decoded_and = <FacetValueFilterParameter?>[];
        for (var i = 0; i < list_and.length; i++) {
          final path_and = andPointer + '[$i]';
          if (list_and[i] == null) {
            decoded_and.add(null);
          } else {
            final element_and = _boundaryObject(
              list_and[i],
              path_and,
              violations,
            );
            if (element_and != null) {
              FacetValueFilterParameter.fromWire(
                element_and,
                mode: mode,
                depth: depth + 1,
                maxDepth: maxDepth,
              ).fold(
                (value) => decoded_and.add(value),
                (error) => violations.addAll(
                  _boundaryPrefix(error.violations, path_and),
                ),
              );
            }
          }
        }
        _and = decoded_and;
      }
    }
    final Object? raw_or = rawMap['or'];
    List<FacetValueFilterParameter?>? _or;
    if (raw_or != null) {
      final list_or = _boundaryList(raw_or, orPointer, violations);
      if (list_or != null) {
        final decoded_or = <FacetValueFilterParameter?>[];
        for (var i = 0; i < list_or.length; i++) {
          final path_or = orPointer + '[$i]';
          if (list_or[i] == null) {
            decoded_or.add(null);
          } else {
            final element_or = _boundaryObject(list_or[i], path_or, violations);
            if (element_or != null) {
              FacetValueFilterParameter.fromWire(
                element_or,
                mode: mode,
                depth: depth + 1,
                maxDepth: maxDepth,
              ).fold(
                (value) => decoded_or.add(value),
                (error) => violations.addAll(
                  _boundaryPrefix(error.violations, path_or),
                ),
              );
            }
          }
        }
        _or = decoded_or;
      }
    }
    final Object? raw_code = rawMap['code'];
    StringOperators? _code;
    if (raw_code != null) {
      final map_code = _boundaryObject(raw_code, codePointer, violations);
      if (map_code != null) {
        StringOperators.fromWire(
          map_code,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _code = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, codePointer)),
        );
      }
    }
    final Object? raw_createdAt = rawMap['createdAt'];
    DateOperators? _createdAt;
    if (raw_createdAt != null) {
      final map_createdAt = _boundaryObject(
        raw_createdAt,
        createdAtPointer,
        violations,
      );
      if (map_createdAt != null) {
        DateOperators.fromWire(
          map_createdAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _createdAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, createdAtPointer),
          ),
        );
      }
    }
    final Object? raw_facetId = rawMap['facetId'];
    IDOperators? _facetId;
    if (raw_facetId != null) {
      final map_facetId = _boundaryObject(
        raw_facetId,
        facetIdPointer,
        violations,
      );
      if (map_facetId != null) {
        IDOperators.fromWire(
          map_facetId,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _facetId = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, facetIdPointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    IDOperators? _id;
    if (raw_id != null) {
      final map_id = _boundaryObject(raw_id, idPointer, violations);
      if (map_id != null) {
        IDOperators.fromWire(
          map_id,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _id = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, idPointer)),
        );
      }
    }
    final Object? raw_languageCode = rawMap['languageCode'];
    StringOperators? _languageCode;
    if (raw_languageCode != null) {
      final map_languageCode = _boundaryObject(
        raw_languageCode,
        languageCodePointer,
        violations,
      );
      if (map_languageCode != null) {
        StringOperators.fromWire(
          map_languageCode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _languageCode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, languageCodePointer),
          ),
        );
      }
    }
    final Object? raw_name = rawMap['name'];
    StringOperators? _name;
    if (raw_name != null) {
      final map_name = _boundaryObject(raw_name, namePointer, violations);
      if (map_name != null) {
        StringOperators.fromWire(
          map_name,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _name = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, namePointer)),
        );
      }
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    DateOperators? _updatedAt;
    if (raw_updatedAt != null) {
      final map_updatedAt = _boundaryObject(
        raw_updatedAt,
        updatedAtPointer,
        violations,
      );
      if (map_updatedAt != null) {
        DateOperators.fromWire(
          map_updatedAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _updatedAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, updatedAtPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<FacetValueFilterParameter>(
        targetType: 'FacetValueFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueFilterParameter>(
      FacetValueFilterParameter.fromTrusted(
        and: _and,
        or: _or,
        code: _code,
        createdAt: _createdAt,
        facetId: _facetId,
        id: _id,
        languageCode: _languageCode,
        name: _name,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValueFilterParameter',
      );
    }
    final map = <String, Object?>{};
    final _and = this.and;
    if (_and != null) {
      map['and'] = _and
          .map(
            (e) => e == null
                ? null
                : e.toWire(depth: depth + 1, maxDepth: maxDepth),
          )
          .toList();
    }
    final _or = this.or;
    if (_or != null) {
      map['or'] = _or
          .map(
            (e) => e == null
                ? null
                : e.toWire(depth: depth + 1, maxDepth: maxDepth),
          )
          .toList();
    }
    final _code = this.code;
    if (_code != null) {
      map['code'] = _code.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _facetId = this.facetId;
    if (_facetId != null) {
      map['facetId'] = _facetId.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _languageCode = this.languageCode;
    if (_languageCode != null) {
      map['languageCode'] = _languageCode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<FacetValueFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetValueFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValueFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValueFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      andPointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: andPointer,
        get: (root) => root.and,
        set: (root, value) =>
            root.copyWith(and: value as List<FacetValueFilterParameter?>?),
      ),
      orPointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: orPointer,
        get: (root) => root.or,
        set: (root, value) =>
            root.copyWith(or: value as List<FacetValueFilterParameter?>?),
      ),
      codePointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as StringOperators?),
      ),
      createdAtPointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      facetIdPointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: facetIdPointer,
        get: (root) => root.facetId,
        set: (root, value) => root.copyWith(facetId: value as IDOperators?),
      ),
      idPointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IDOperators?),
      ),
      languageCodePointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as StringOperators?),
      ),
      namePointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<FacetValueFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueFilterParameterCopyWith {
  FacetValueFilterParameter call({
    Object? and = _sentinel,
    Object? or = _sentinel,
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? facetId = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _FacetValueFilterParameterCopyWith
    implements FacetValueFilterParameterCopyWith {
  const _FacetValueFilterParameterCopyWith(this._value);

  final FacetValueFilterParameter _value;

  @override
  FacetValueFilterParameter call({
    Object? and = _sentinel,
    Object? or = _sentinel,
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? facetId = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return FacetValueFilterParameter.fromTrusted(
      and: _zorphyCopyWithIdentical(and, _sentinel)
          ? _value.and
          : and as List<FacetValueFilterParameter?>?,
      or: _zorphyCopyWithIdentical(or, _sentinel)
          ? _value.or
          : or as List<FacetValueFilterParameter?>?,
      code: _zorphyCopyWithIdentical(code, _sentinel)
          ? _value.code
          : code as StringOperators?,
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      facetId: _zorphyCopyWithIdentical(facetId, _sentinel)
          ? _value.facetId
          : facetId as IDOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IDOperators?,
      languageCode: _zorphyCopyWithIdentical(languageCode, _sentinel)
          ? _value.languageCode
          : languageCode as StringOperators?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class FacetValueFilterParameterMockData {
  FacetValueFilterParameterMockData._();

  static FacetValueFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetValueFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FacetValueFilterParameter.fromTrusted(
      and: [
        ?FacetValueFilterParameterMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      or: [
        ?FacetValueFilterParameterMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      code: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      facetId: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      id: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      languageCode: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      name: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static FacetValueFilterParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValueFilterParameter> list({int count = 10}) {
    return List<FacetValueFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FacetValueFilterParameterWireFixtures {
  FacetValueFilterParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueFilterParameterMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['and'] = 'not-a-list');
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

/// Typed lenses over [FacetValueFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValueFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueFilterParameterLenses {
  const FacetValueFilterParameterLenses();

  ZorphyLens<FacetValueFilterParameter, List<FacetValueFilterParameter?>?>
  get and =>
      const ZorphyLens<
        FacetValueFilterParameter,
        List<FacetValueFilterParameter?>?
      >(path: FacetValueFilterParameter.andPointer, get: _getAnd, set: _setAnd);

  static List<FacetValueFilterParameter?>? _getAnd(
    FacetValueFilterParameter root,
  ) => root.and;

  static FacetValueFilterParameter _setAnd(
    FacetValueFilterParameter root,
    List<FacetValueFilterParameter?>? value,
  ) => root.copyWith(and: value);

  ZorphyLens<FacetValueFilterParameter, List<FacetValueFilterParameter?>?>
  get or =>
      const ZorphyLens<
        FacetValueFilterParameter,
        List<FacetValueFilterParameter?>?
      >(path: FacetValueFilterParameter.orPointer, get: _getOr, set: _setOr);

  static List<FacetValueFilterParameter?>? _getOr(
    FacetValueFilterParameter root,
  ) => root.or;

  static FacetValueFilterParameter _setOr(
    FacetValueFilterParameter root,
    List<FacetValueFilterParameter?>? value,
  ) => root.copyWith(or: value);

  ZorphyLens<FacetValueFilterParameter, StringOperators?> get code =>
      const ZorphyLens<FacetValueFilterParameter, StringOperators?>(
        path: FacetValueFilterParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static StringOperators? _getCode(FacetValueFilterParameter root) => root.code;

  static FacetValueFilterParameter _setCode(
    FacetValueFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(code: value);

  ZorphyLens<FacetValueFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<FacetValueFilterParameter, DateOperators?>(
        path: FacetValueFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(FacetValueFilterParameter root) =>
      root.createdAt;

  static FacetValueFilterParameter _setCreatedAt(
    FacetValueFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<FacetValueFilterParameter, IDOperators?> get facetId =>
      const ZorphyLens<FacetValueFilterParameter, IDOperators?>(
        path: FacetValueFilterParameter.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static IDOperators? _getFacetId(FacetValueFilterParameter root) =>
      root.facetId;

  static FacetValueFilterParameter _setFacetId(
    FacetValueFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(facetId: value);

  ZorphyLens<FacetValueFilterParameter, IDOperators?> get id =>
      const ZorphyLens<FacetValueFilterParameter, IDOperators?>(
        path: FacetValueFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IDOperators? _getId(FacetValueFilterParameter root) => root.id;

  static FacetValueFilterParameter _setId(
    FacetValueFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<FacetValueFilterParameter, StringOperators?> get languageCode =>
      const ZorphyLens<FacetValueFilterParameter, StringOperators?>(
        path: FacetValueFilterParameter.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static StringOperators? _getLanguageCode(FacetValueFilterParameter root) =>
      root.languageCode;

  static FacetValueFilterParameter _setLanguageCode(
    FacetValueFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<FacetValueFilterParameter, StringOperators?> get name =>
      const ZorphyLens<FacetValueFilterParameter, StringOperators?>(
        path: FacetValueFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static StringOperators? _getName(FacetValueFilterParameter root) => root.name;

  static FacetValueFilterParameter _setName(
    FacetValueFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  ZorphyLens<FacetValueFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<FacetValueFilterParameter, DateOperators?>(
        path: FacetValueFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(FacetValueFilterParameter root) =>
      root.updatedAt;

  static FacetValueFilterParameter _setUpdatedAt(
    FacetValueFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [FacetValueFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueFilterParameterFields.all`.
abstract final class FacetValueFilterParameterFields {
  static const ZorphyField<
    FacetValueFilterParameter,
    List<FacetValueFilterParameter?>?
  >
  and =
      ZorphyField<FacetValueFilterParameter, List<FacetValueFilterParameter?>?>(
        name: 'and',
        jsonKey: 'and',
        pointer: FacetValueFilterParameter.andPointer,
        get: _getAnd,
        set: _setAnd,
      );

  static const ZorphyField<
    FacetValueFilterParameter,
    List<FacetValueFilterParameter?>?
  >
  or =
      ZorphyField<FacetValueFilterParameter, List<FacetValueFilterParameter?>?>(
        name: 'or',
        jsonKey: 'or',
        pointer: FacetValueFilterParameter.orPointer,
        get: _getOr,
        set: _setOr,
      );

  static const ZorphyField<FacetValueFilterParameter, StringOperators?> code =
      ZorphyField<FacetValueFilterParameter, StringOperators?>(
        name: 'code',
        jsonKey: 'code',
        pointer: FacetValueFilterParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<FacetValueFilterParameter, DateOperators?>
  createdAt = ZorphyField<FacetValueFilterParameter, DateOperators?>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: FacetValueFilterParameter.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<FacetValueFilterParameter, IDOperators?> facetId =
      ZorphyField<FacetValueFilterParameter, IDOperators?>(
        name: 'facetId',
        jsonKey: 'facetId',
        pointer: FacetValueFilterParameter.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static const ZorphyField<FacetValueFilterParameter, IDOperators?> id =
      ZorphyField<FacetValueFilterParameter, IDOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: FacetValueFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<FacetValueFilterParameter, StringOperators?>
  languageCode = ZorphyField<FacetValueFilterParameter, StringOperators?>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: FacetValueFilterParameter.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<FacetValueFilterParameter, StringOperators?> name =
      ZorphyField<FacetValueFilterParameter, StringOperators?>(
        name: 'name',
        jsonKey: 'name',
        pointer: FacetValueFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<FacetValueFilterParameter, DateOperators?>
  updatedAt = ZorphyField<FacetValueFilterParameter, DateOperators?>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: FacetValueFilterParameter.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<FacetValueFilterParameter, Object?>> all =
      List.unmodifiable([
        and.asObject,
        or.asObject,
        code.asObject,
        createdAt.asObject,
        facetId.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static List<FacetValueFilterParameter?>? _getAnd(
    FacetValueFilterParameter root,
  ) => root.and;

  static FacetValueFilterParameter _setAnd(
    FacetValueFilterParameter root,
    List<FacetValueFilterParameter?>? value,
  ) => root.copyWith(and: value);

  static List<FacetValueFilterParameter?>? _getOr(
    FacetValueFilterParameter root,
  ) => root.or;

  static FacetValueFilterParameter _setOr(
    FacetValueFilterParameter root,
    List<FacetValueFilterParameter?>? value,
  ) => root.copyWith(or: value);

  static StringOperators? _getCode(FacetValueFilterParameter root) => root.code;

  static FacetValueFilterParameter _setCode(
    FacetValueFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(code: value);

  static DateOperators? _getCreatedAt(FacetValueFilterParameter root) =>
      root.createdAt;

  static FacetValueFilterParameter _setCreatedAt(
    FacetValueFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static IDOperators? _getFacetId(FacetValueFilterParameter root) =>
      root.facetId;

  static FacetValueFilterParameter _setFacetId(
    FacetValueFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(facetId: value);

  static IDOperators? _getId(FacetValueFilterParameter root) => root.id;

  static FacetValueFilterParameter _setId(
    FacetValueFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getLanguageCode(FacetValueFilterParameter root) =>
      root.languageCode;

  static FacetValueFilterParameter _setLanguageCode(
    FacetValueFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  static StringOperators? _getName(FacetValueFilterParameter root) => root.name;

  static FacetValueFilterParameter _setName(
    FacetValueFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  static DateOperators? _getUpdatedAt(FacetValueFilterParameter root) =>
      root.updatedAt;

  static FacetValueFilterParameter _setUpdatedAt(
    FacetValueFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [FacetValueFilterParameter] (arrrrny/zorphy#1167).
final class _FacetValueFilterParameterDescriptor
    implements ZorphyValueDescriptor<FacetValueFilterParameter> {
  const _FacetValueFilterParameterDescriptor._();

  static final List<ZorphyDescriptorField<FacetValueFilterParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'and',
      (entity) => entity.and,
      (entity, value) =>
          entity.copyWith(and: value as List<FacetValueFilterParameter?>?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'or',
      (entity) => entity.or,
      (entity, value) =>
          entity.copyWith(or: value as List<FacetValueFilterParameter?>?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as StringOperators?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as IDOperators?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as IDOperators?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) =>
          entity.copyWith(languageCode: value as StringOperators?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as StringOperators?),
    )),
    (ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValueFilterParameter.andPointer,
    FacetValueFilterParameter.orPointer,
    FacetValueFilterParameter.codePointer,
    FacetValueFilterParameter.createdAtPointer,
    FacetValueFilterParameter.facetIdPointer,
    FacetValueFilterParameter.idPointer,
    FacetValueFilterParameter.languageCodePointer,
    FacetValueFilterParameter.namePointer,
    FacetValueFilterParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValueFilterParameter.andPointer,
    FacetValueFilterParameter.orPointer,
    FacetValueFilterParameter.codePointer,
    FacetValueFilterParameter.createdAtPointer,
    FacetValueFilterParameter.facetIdPointer,
    FacetValueFilterParameter.idPointer,
    FacetValueFilterParameter.languageCodePointer,
    FacetValueFilterParameter.namePointer,
    FacetValueFilterParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'FacetValueFilterParameter';
  }

  List<ZorphyDescriptorField<FacetValueFilterParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'and',
        (entity) => entity.and,
        (entity, value) =>
            entity.copyWith(and: value as List<FacetValueFilterParameter?>?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'or',
        (entity) => entity.or,
        (entity, value) =>
            entity.copyWith(or: value as List<FacetValueFilterParameter?>?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as StringOperators?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as IDOperators?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as IDOperators?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) =>
            entity.copyWith(languageCode: value as StringOperators?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as StringOperators?),
      ),
      ZorphyDescriptorField<FacetValueFilterParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetValueFilterParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValueFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValueFilterParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetValueFilterParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetValueFilterParameter, Object?>?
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
