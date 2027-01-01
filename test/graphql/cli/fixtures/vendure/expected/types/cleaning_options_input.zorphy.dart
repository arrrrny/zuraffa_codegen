// dart format width=80
part of 'cleaning_options_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CleaningOptionsInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  CleaningOptionsInput.fromTrusted({
    this.type,
    this.divideBy,
    this.multiplyBy,
    this.rejectZero,
    this.rejectPrefix,
    this.rejectContains,
    this.mapKeyValue,
    List<String>? extractFields,
    this.mapKeyField,
    this.mapValueField,
    this.matchUrlParam,
    this.multiple,
    this.nth,
    this.cleanerName,
  }) : extractFields = extractFields == null
           ? null
           : List<String>.unmodifiable(extractFields);

  final CleanerType? type;

  final double? divideBy;

  final double? multiplyBy;

  final bool? rejectZero;

  final String? rejectPrefix;

  final String? rejectContains;

  final bool? mapKeyValue;

  final List<String>? extractFields;

  final String? mapKeyField;

  final String? mapValueField;

  final String? matchUrlParam;

  final bool? multiple;

  final int? nth;

  final String? cleanerName;

  static const CleaningOptionsInputLenses lenses = CleaningOptionsInputLenses();

  static const ZorphyValueDescriptor<CleaningOptionsInput> descriptor =
      _CleaningOptionsInputDescriptor._();

  static const String typePointer = '/type';

  static const String divideByPointer = '/divideBy';

  static const String multiplyByPointer = '/multiplyBy';

  static const String rejectZeroPointer = '/rejectZero';

  static const String rejectPrefixPointer = '/rejectPrefix';

  static const String rejectContainsPointer = '/rejectContains';

  static const String mapKeyValuePointer = '/mapKeyValue';

  static const String extractFieldsPointer = '/extractFields';

  static const String mapKeyFieldPointer = '/mapKeyField';

  static const String mapValueFieldPointer = '/mapValueField';

  static const String matchUrlParamPointer = '/matchUrlParam';

  static const String multiplePointer = '/multiple';

  static const String nthPointer = '/nth';

  static const String cleanerNamePointer = '/cleanerName';

  CleaningOptionsInputCopyWith get copyWith =>
      _CleaningOptionsInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CleaningOptionsInput &&
        this.type == other.type &&
        this.divideBy == other.divideBy &&
        this.multiplyBy == other.multiplyBy &&
        this.rejectZero == other.rejectZero &&
        this.rejectPrefix == other.rejectPrefix &&
        this.rejectContains == other.rejectContains &&
        this.mapKeyValue == other.mapKeyValue &&
        ZorphyCollections.equals(this.extractFields, other.extractFields) &&
        this.mapKeyField == other.mapKeyField &&
        this.mapValueField == other.mapValueField &&
        this.matchUrlParam == other.matchUrlParam &&
        this.multiple == other.multiple &&
        this.nth == other.nth &&
        this.cleanerName == other.cleanerName;
  }

  @override
  int get hashCode => Object.hashAll([
    type,
    divideBy,
    multiplyBy,
    rejectZero,
    rejectPrefix,
    rejectContains,
    mapKeyValue,
    ZorphyCollections.hash(extractFields),
    mapKeyField,
    mapValueField,
    matchUrlParam,
    multiple,
    nth,
    cleanerName,
  ]);

  @override
  String toString() =>
      'CleaningOptionsInput(type: ${type}, divideBy: ${divideBy}, multiplyBy: ${multiplyBy}, rejectZero: ${rejectZero}, rejectPrefix: ${rejectPrefix}, rejectContains: ${rejectContains}, mapKeyValue: ${mapKeyValue}, extractFields: ${extractFields}, mapKeyField: ${mapKeyField}, mapValueField: ${mapValueField}, matchUrlParam: ${matchUrlParam}, multiple: ${multiple}, nth: ${nth}, cleanerName: ${cleanerName})';

  static ZorphyBoundaryResult<CleaningOptionsInput> fromWire(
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
      return BoundaryErr<CleaningOptionsInput>(
        targetType: 'CleaningOptionsInput',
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
          'type',
          'divideBy',
          'multiplyBy',
          'rejectZero',
          'rejectPrefix',
          'rejectContains',
          'mapKeyValue',
          'extractFields',
          'mapKeyField',
          'mapValueField',
          'matchUrlParam',
          'multiple',
          'nth',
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
    final Object? raw_type = rawMap['type'];
    CleanerType? _type;
    if (raw_type != null) {
      _type = _boundaryEnumFromWire<CleanerType>(
        CleanerType.values,
        raw_type,
        (v) => CleanerType.fromWire(v),
        typePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_divideBy = rawMap['divideBy'];
    double? _divideBy;
    if (raw_divideBy != null) {
      _divideBy = _boundaryDouble(raw_divideBy, divideByPointer, violations);
    }
    final Object? raw_multiplyBy = rawMap['multiplyBy'];
    double? _multiplyBy;
    if (raw_multiplyBy != null) {
      _multiplyBy = _boundaryDouble(
        raw_multiplyBy,
        multiplyByPointer,
        violations,
      );
    }
    final Object? raw_rejectZero = rawMap['rejectZero'];
    bool? _rejectZero;
    if (raw_rejectZero != null) {
      _rejectZero = _boundaryAs<bool>(
        raw_rejectZero,
        rejectZeroPointer,
        violations,
      );
    }
    final Object? raw_rejectPrefix = rawMap['rejectPrefix'];
    String? _rejectPrefix;
    if (raw_rejectPrefix != null) {
      _rejectPrefix = _boundaryAs<String>(
        raw_rejectPrefix,
        rejectPrefixPointer,
        violations,
      );
    }
    final Object? raw_rejectContains = rawMap['rejectContains'];
    String? _rejectContains;
    if (raw_rejectContains != null) {
      _rejectContains = _boundaryAs<String>(
        raw_rejectContains,
        rejectContainsPointer,
        violations,
      );
    }
    final Object? raw_mapKeyValue = rawMap['mapKeyValue'];
    bool? _mapKeyValue;
    if (raw_mapKeyValue != null) {
      _mapKeyValue = _boundaryAs<bool>(
        raw_mapKeyValue,
        mapKeyValuePointer,
        violations,
      );
    }
    final Object? raw_extractFields = rawMap['extractFields'];
    List<String>? _extractFields;
    if (raw_extractFields != null) {
      final list_extractFields = _boundaryList(
        raw_extractFields,
        extractFieldsPointer,
        violations,
      );
      if (list_extractFields != null) {
        final decoded_extractFields = <String>[];
        for (var i = 0; i < list_extractFields.length; i++) {
          final path_extractFields = extractFieldsPointer + '[$i]';
          final element_extractFields = _boundaryAs<String>(
            list_extractFields[i],
            path_extractFields,
            violations,
          );
          if (element_extractFields != null) {
            decoded_extractFields.add(element_extractFields);
          }
        }
        _extractFields = decoded_extractFields;
      }
    }
    final Object? raw_mapKeyField = rawMap['mapKeyField'];
    String? _mapKeyField;
    if (raw_mapKeyField != null) {
      _mapKeyField = _boundaryAs<String>(
        raw_mapKeyField,
        mapKeyFieldPointer,
        violations,
      );
    }
    final Object? raw_mapValueField = rawMap['mapValueField'];
    String? _mapValueField;
    if (raw_mapValueField != null) {
      _mapValueField = _boundaryAs<String>(
        raw_mapValueField,
        mapValueFieldPointer,
        violations,
      );
    }
    final Object? raw_matchUrlParam = rawMap['matchUrlParam'];
    String? _matchUrlParam;
    if (raw_matchUrlParam != null) {
      _matchUrlParam = _boundaryAs<String>(
        raw_matchUrlParam,
        matchUrlParamPointer,
        violations,
      );
    }
    final Object? raw_multiple = rawMap['multiple'];
    bool? _multiple;
    if (raw_multiple != null) {
      _multiple = _boundaryAs<bool>(raw_multiple, multiplePointer, violations);
    }
    final Object? raw_nth = rawMap['nth'];
    int? _nth;
    if (raw_nth != null) {
      _nth = _boundaryAs<int>(raw_nth, nthPointer, violations);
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
      return BoundaryErr<CleaningOptionsInput>(
        targetType: 'CleaningOptionsInput',
        violations: violations,
      );
    }
    return BoundaryOk<CleaningOptionsInput>(
      CleaningOptionsInput.fromTrusted(
        type: _type,
        divideBy: _divideBy,
        multiplyBy: _multiplyBy,
        rejectZero: _rejectZero,
        rejectPrefix: _rejectPrefix,
        rejectContains: _rejectContains,
        mapKeyValue: _mapKeyValue,
        extractFields: _extractFields,
        mapKeyField: _mapKeyField,
        mapValueField: _mapValueField,
        matchUrlParam: _matchUrlParam,
        multiple: _multiple,
        nth: _nth,
        cleanerName: _cleanerName,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CleaningOptionsInput',
      );
    }
    final map = <String, Object?>{};
    final _type = this.type;
    if (_type != null) {
      map['type'] = _type.toWire();
    }
    final _divideBy = this.divideBy;
    if (_divideBy != null) {
      map['divideBy'] = _divideBy;
    }
    final _multiplyBy = this.multiplyBy;
    if (_multiplyBy != null) {
      map['multiplyBy'] = _multiplyBy;
    }
    final _rejectZero = this.rejectZero;
    if (_rejectZero != null) {
      map['rejectZero'] = _rejectZero;
    }
    final _rejectPrefix = this.rejectPrefix;
    if (_rejectPrefix != null) {
      map['rejectPrefix'] = _rejectPrefix;
    }
    final _rejectContains = this.rejectContains;
    if (_rejectContains != null) {
      map['rejectContains'] = _rejectContains;
    }
    final _mapKeyValue = this.mapKeyValue;
    if (_mapKeyValue != null) {
      map['mapKeyValue'] = _mapKeyValue;
    }
    final _extractFields = this.extractFields;
    if (_extractFields != null) {
      map['extractFields'] = _extractFields;
    }
    final _mapKeyField = this.mapKeyField;
    if (_mapKeyField != null) {
      map['mapKeyField'] = _mapKeyField;
    }
    final _mapValueField = this.mapValueField;
    if (_mapValueField != null) {
      map['mapValueField'] = _mapValueField;
    }
    final _matchUrlParam = this.matchUrlParam;
    if (_matchUrlParam != null) {
      map['matchUrlParam'] = _matchUrlParam;
    }
    final _multiple = this.multiple;
    if (_multiple != null) {
      map['multiple'] = _multiple;
    }
    final _nth = this.nth;
    if (_nth != null) {
      map['nth'] = _nth;
    }
    final _cleanerName = this.cleanerName;
    if (_cleanerName != null) {
      map['cleanerName'] = _cleanerName;
    }
    return map;
  }

  static ZorphyBoundaryResult<CleaningOptionsInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return CleaningOptionsInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CleaningOptionsInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CleaningOptionsInput, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      typePointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as CleanerType?),
      ),
      divideByPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: divideByPointer,
        get: (root) => root.divideBy,
        set: (root, value) => root.copyWith(divideBy: value as double?),
      ),
      multiplyByPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: multiplyByPointer,
        get: (root) => root.multiplyBy,
        set: (root, value) => root.copyWith(multiplyBy: value as double?),
      ),
      rejectZeroPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: rejectZeroPointer,
        get: (root) => root.rejectZero,
        set: (root, value) => root.copyWith(rejectZero: value as bool?),
      ),
      rejectPrefixPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: rejectPrefixPointer,
        get: (root) => root.rejectPrefix,
        set: (root, value) => root.copyWith(rejectPrefix: value as String?),
      ),
      rejectContainsPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: rejectContainsPointer,
        get: (root) => root.rejectContains,
        set: (root, value) => root.copyWith(rejectContains: value as String?),
      ),
      mapKeyValuePointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: mapKeyValuePointer,
        get: (root) => root.mapKeyValue,
        set: (root, value) => root.copyWith(mapKeyValue: value as bool?),
      ),
      extractFieldsPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: extractFieldsPointer,
        get: (root) => root.extractFields,
        set: (root, value) =>
            root.copyWith(extractFields: value as List<String>?),
      ),
      mapKeyFieldPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: mapKeyFieldPointer,
        get: (root) => root.mapKeyField,
        set: (root, value) => root.copyWith(mapKeyField: value as String?),
      ),
      mapValueFieldPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: mapValueFieldPointer,
        get: (root) => root.mapValueField,
        set: (root, value) => root.copyWith(mapValueField: value as String?),
      ),
      matchUrlParamPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: matchUrlParamPointer,
        get: (root) => root.matchUrlParam,
        set: (root, value) => root.copyWith(matchUrlParam: value as String?),
      ),
      multiplePointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: multiplePointer,
        get: (root) => root.multiple,
        set: (root, value) => root.copyWith(multiple: value as bool?),
      ),
      nthPointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: nthPointer,
        get: (root) => root.nth,
        set: (root, value) => root.copyWith(nth: value as int?),
      ),
      cleanerNamePointer => ZorphyLens<CleaningOptionsInput, Object?>(
        path: cleanerNamePointer,
        get: (root) => root.cleanerName,
        set: (root, value) => root.copyWith(cleanerName: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CleaningOptionsInputCopyWith {
  CleaningOptionsInput call({
    Object? type = _sentinel,
    Object? divideBy = _sentinel,
    Object? multiplyBy = _sentinel,
    Object? rejectZero = _sentinel,
    Object? rejectPrefix = _sentinel,
    Object? rejectContains = _sentinel,
    Object? mapKeyValue = _sentinel,
    Object? extractFields = _sentinel,
    Object? mapKeyField = _sentinel,
    Object? mapValueField = _sentinel,
    Object? matchUrlParam = _sentinel,
    Object? multiple = _sentinel,
    Object? nth = _sentinel,
    Object? cleanerName = _sentinel,
  });
}

final class _CleaningOptionsInputCopyWith
    implements CleaningOptionsInputCopyWith {
  const _CleaningOptionsInputCopyWith(this._value);

  final CleaningOptionsInput _value;

  @override
  CleaningOptionsInput call({
    Object? type = _sentinel,
    Object? divideBy = _sentinel,
    Object? multiplyBy = _sentinel,
    Object? rejectZero = _sentinel,
    Object? rejectPrefix = _sentinel,
    Object? rejectContains = _sentinel,
    Object? mapKeyValue = _sentinel,
    Object? extractFields = _sentinel,
    Object? mapKeyField = _sentinel,
    Object? mapValueField = _sentinel,
    Object? matchUrlParam = _sentinel,
    Object? multiple = _sentinel,
    Object? nth = _sentinel,
    Object? cleanerName = _sentinel,
  }) {
    _value;
    return CleaningOptionsInput.fromTrusted(
      type: _zorphyCopyWithIdentical(type, _sentinel)
          ? _value.type
          : type as CleanerType?,
      divideBy: _zorphyCopyWithIdentical(divideBy, _sentinel)
          ? _value.divideBy
          : divideBy as double?,
      multiplyBy: _zorphyCopyWithIdentical(multiplyBy, _sentinel)
          ? _value.multiplyBy
          : multiplyBy as double?,
      rejectZero: _zorphyCopyWithIdentical(rejectZero, _sentinel)
          ? _value.rejectZero
          : rejectZero as bool?,
      rejectPrefix: _zorphyCopyWithIdentical(rejectPrefix, _sentinel)
          ? _value.rejectPrefix
          : rejectPrefix as String?,
      rejectContains: _zorphyCopyWithIdentical(rejectContains, _sentinel)
          ? _value.rejectContains
          : rejectContains as String?,
      mapKeyValue: _zorphyCopyWithIdentical(mapKeyValue, _sentinel)
          ? _value.mapKeyValue
          : mapKeyValue as bool?,
      extractFields: _zorphyCopyWithIdentical(extractFields, _sentinel)
          ? _value.extractFields
          : extractFields as List<String>?,
      mapKeyField: _zorphyCopyWithIdentical(mapKeyField, _sentinel)
          ? _value.mapKeyField
          : mapKeyField as String?,
      mapValueField: _zorphyCopyWithIdentical(mapValueField, _sentinel)
          ? _value.mapValueField
          : mapValueField as String?,
      matchUrlParam: _zorphyCopyWithIdentical(matchUrlParam, _sentinel)
          ? _value.matchUrlParam
          : matchUrlParam as String?,
      multiple: _zorphyCopyWithIdentical(multiple, _sentinel)
          ? _value.multiple
          : multiple as bool?,
      nth: _zorphyCopyWithIdentical(nth, _sentinel) ? _value.nth : nth as int?,
      cleanerName: _zorphyCopyWithIdentical(cleanerName, _sentinel)
          ? _value.cleanerName
          : cleanerName as String?,
    );
  }
}

class CleaningOptionsInputMockData {
  CleaningOptionsInputMockData._();

  static CleaningOptionsInput single({int seed = 0, int depth = 0}) {
    return CleaningOptionsInput.fromTrusted(
      type: CleanerType.values[seed % CleanerType.values.length],
      divideBy: (seed % 97 + 456).toDouble() + 0.5,
      multiplyBy: (seed % 97 + 803).toDouble() + 0.5,
      rejectZero: (seed + 863) % 2 == 0,
      rejectPrefix: 'rejectprefix-${seed}',
      rejectContains: 'rejectcontains-${seed}',
      mapKeyValue: seed.isEven,
      extractFields: ['extractfields-${seed}'],
      mapKeyField: 'mapkeyfield-${seed}',
      mapValueField: 'mapvaluefield-${seed}',
      matchUrlParam: 'matchurlparam-${seed}',
      multiple: seed.isEven,
      nth: seed % 97 + 410,
      cleanerName: 'cleanername-${seed}',
    );
  }

  static CleaningOptionsInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CleaningOptionsInput> list({int count = 10}) {
    return List<CleaningOptionsInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CleaningOptionsInputWireFixtures {
  CleaningOptionsInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CleaningOptionsInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['divideBy'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['multiplyBy'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['rejectZero'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['rejectPrefix'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['rejectContains'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['mapKeyValue'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['extractFields'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['mapKeyField'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['mapValueField'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['matchUrlParam'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['multiple'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['nth'] = 'not-an-int');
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

T? _boundaryEnumFromWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T? Function(String) parse,
  String path,
  List<FieldViolation> violations, {
  T? unknownValue = null,
  ZorphyWireMode mode = ZorphyWireMode.tolerant,
}) {
  if (raw is String) {
    try {
      final parsed = parse(raw);
      if (parsed != null) {
        return parsed;
      }
    } on Object {
      return ZorphyPatchWire.enumByName<T>(
        values,
        raw,
        path,
        violations,
        unknownValue: unknownValue,
        mode: mode,
      );
    }
  }
  return ZorphyPatchWire.enumByName<T>(
    values,
    raw,
    path,
    violations,
    unknownValue: unknownValue,
    mode: mode,
  );
}

/// Typed lenses over [CleaningOptionsInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CleaningOptionsInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CleaningOptionsInputLenses {
  const CleaningOptionsInputLenses();

  ZorphyLens<CleaningOptionsInput, CleanerType?> get type =>
      const ZorphyLens<CleaningOptionsInput, CleanerType?>(
        path: CleaningOptionsInput.typePointer,
        get: _getType,
        set: _setType,
      );

  static CleanerType? _getType(CleaningOptionsInput root) => root.type;

  static CleaningOptionsInput _setType(
    CleaningOptionsInput root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  ZorphyLens<CleaningOptionsInput, double?> get divideBy =>
      const ZorphyLens<CleaningOptionsInput, double?>(
        path: CleaningOptionsInput.divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static double? _getDivideBy(CleaningOptionsInput root) => root.divideBy;

  static CleaningOptionsInput _setDivideBy(
    CleaningOptionsInput root,
    double? value,
  ) => root.copyWith(divideBy: value);

  ZorphyLens<CleaningOptionsInput, double?> get multiplyBy =>
      const ZorphyLens<CleaningOptionsInput, double?>(
        path: CleaningOptionsInput.multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static double? _getMultiplyBy(CleaningOptionsInput root) => root.multiplyBy;

  static CleaningOptionsInput _setMultiplyBy(
    CleaningOptionsInput root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  ZorphyLens<CleaningOptionsInput, bool?> get rejectZero =>
      const ZorphyLens<CleaningOptionsInput, bool?>(
        path: CleaningOptionsInput.rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static bool? _getRejectZero(CleaningOptionsInput root) => root.rejectZero;

  static CleaningOptionsInput _setRejectZero(
    CleaningOptionsInput root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  ZorphyLens<CleaningOptionsInput, String?> get rejectPrefix =>
      const ZorphyLens<CleaningOptionsInput, String?>(
        path: CleaningOptionsInput.rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static String? _getRejectPrefix(CleaningOptionsInput root) =>
      root.rejectPrefix;

  static CleaningOptionsInput _setRejectPrefix(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  ZorphyLens<CleaningOptionsInput, String?> get rejectContains =>
      const ZorphyLens<CleaningOptionsInput, String?>(
        path: CleaningOptionsInput.rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static String? _getRejectContains(CleaningOptionsInput root) =>
      root.rejectContains;

  static CleaningOptionsInput _setRejectContains(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  ZorphyLens<CleaningOptionsInput, bool?> get mapKeyValue =>
      const ZorphyLens<CleaningOptionsInput, bool?>(
        path: CleaningOptionsInput.mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static bool? _getMapKeyValue(CleaningOptionsInput root) => root.mapKeyValue;

  static CleaningOptionsInput _setMapKeyValue(
    CleaningOptionsInput root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  ZorphyLens<CleaningOptionsInput, List<String>?> get extractFields =>
      const ZorphyLens<CleaningOptionsInput, List<String>?>(
        path: CleaningOptionsInput.extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static List<String>? _getExtractFields(CleaningOptionsInput root) =>
      root.extractFields;

  static CleaningOptionsInput _setExtractFields(
    CleaningOptionsInput root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  ZorphyLens<CleaningOptionsInput, String?> get mapKeyField =>
      const ZorphyLens<CleaningOptionsInput, String?>(
        path: CleaningOptionsInput.mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static String? _getMapKeyField(CleaningOptionsInput root) => root.mapKeyField;

  static CleaningOptionsInput _setMapKeyField(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  ZorphyLens<CleaningOptionsInput, String?> get mapValueField =>
      const ZorphyLens<CleaningOptionsInput, String?>(
        path: CleaningOptionsInput.mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static String? _getMapValueField(CleaningOptionsInput root) =>
      root.mapValueField;

  static CleaningOptionsInput _setMapValueField(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  ZorphyLens<CleaningOptionsInput, String?> get matchUrlParam =>
      const ZorphyLens<CleaningOptionsInput, String?>(
        path: CleaningOptionsInput.matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static String? _getMatchUrlParam(CleaningOptionsInput root) =>
      root.matchUrlParam;

  static CleaningOptionsInput _setMatchUrlParam(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  ZorphyLens<CleaningOptionsInput, bool?> get multiple =>
      const ZorphyLens<CleaningOptionsInput, bool?>(
        path: CleaningOptionsInput.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(CleaningOptionsInput root) => root.multiple;

  static CleaningOptionsInput _setMultiple(
    CleaningOptionsInput root,
    bool? value,
  ) => root.copyWith(multiple: value);

  ZorphyLens<CleaningOptionsInput, int?> get nth =>
      const ZorphyLens<CleaningOptionsInput, int?>(
        path: CleaningOptionsInput.nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static int? _getNth(CleaningOptionsInput root) => root.nth;

  static CleaningOptionsInput _setNth(CleaningOptionsInput root, int? value) =>
      root.copyWith(nth: value);

  ZorphyLens<CleaningOptionsInput, String?> get cleanerName =>
      const ZorphyLens<CleaningOptionsInput, String?>(
        path: CleaningOptionsInput.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(CleaningOptionsInput root) => root.cleanerName;

  static CleaningOptionsInput _setCleanerName(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// Typed field descriptors over [CleaningOptionsInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CleaningOptionsInputFields.all`.
abstract final class CleaningOptionsInputFields {
  static const ZorphyField<CleaningOptionsInput, CleanerType?> type =
      ZorphyField<CleaningOptionsInput, CleanerType?>(
        name: 'type',
        jsonKey: 'type',
        pointer: CleaningOptionsInput.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<CleaningOptionsInput, double?> divideBy =
      ZorphyField<CleaningOptionsInput, double?>(
        name: 'divideBy',
        jsonKey: 'divideBy',
        pointer: CleaningOptionsInput.divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static const ZorphyField<CleaningOptionsInput, double?> multiplyBy =
      ZorphyField<CleaningOptionsInput, double?>(
        name: 'multiplyBy',
        jsonKey: 'multiplyBy',
        pointer: CleaningOptionsInput.multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static const ZorphyField<CleaningOptionsInput, bool?> rejectZero =
      ZorphyField<CleaningOptionsInput, bool?>(
        name: 'rejectZero',
        jsonKey: 'rejectZero',
        pointer: CleaningOptionsInput.rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static const ZorphyField<CleaningOptionsInput, String?> rejectPrefix =
      ZorphyField<CleaningOptionsInput, String?>(
        name: 'rejectPrefix',
        jsonKey: 'rejectPrefix',
        pointer: CleaningOptionsInput.rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static const ZorphyField<CleaningOptionsInput, String?> rejectContains =
      ZorphyField<CleaningOptionsInput, String?>(
        name: 'rejectContains',
        jsonKey: 'rejectContains',
        pointer: CleaningOptionsInput.rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static const ZorphyField<CleaningOptionsInput, bool?> mapKeyValue =
      ZorphyField<CleaningOptionsInput, bool?>(
        name: 'mapKeyValue',
        jsonKey: 'mapKeyValue',
        pointer: CleaningOptionsInput.mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static const ZorphyField<CleaningOptionsInput, List<String>?> extractFields =
      ZorphyField<CleaningOptionsInput, List<String>?>(
        name: 'extractFields',
        jsonKey: 'extractFields',
        pointer: CleaningOptionsInput.extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static const ZorphyField<CleaningOptionsInput, String?> mapKeyField =
      ZorphyField<CleaningOptionsInput, String?>(
        name: 'mapKeyField',
        jsonKey: 'mapKeyField',
        pointer: CleaningOptionsInput.mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static const ZorphyField<CleaningOptionsInput, String?> mapValueField =
      ZorphyField<CleaningOptionsInput, String?>(
        name: 'mapValueField',
        jsonKey: 'mapValueField',
        pointer: CleaningOptionsInput.mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static const ZorphyField<CleaningOptionsInput, String?> matchUrlParam =
      ZorphyField<CleaningOptionsInput, String?>(
        name: 'matchUrlParam',
        jsonKey: 'matchUrlParam',
        pointer: CleaningOptionsInput.matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static const ZorphyField<CleaningOptionsInput, bool?> multiple =
      ZorphyField<CleaningOptionsInput, bool?>(
        name: 'multiple',
        jsonKey: 'multiple',
        pointer: CleaningOptionsInput.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static const ZorphyField<CleaningOptionsInput, int?> nth =
      ZorphyField<CleaningOptionsInput, int?>(
        name: 'nth',
        jsonKey: 'nth',
        pointer: CleaningOptionsInput.nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static const ZorphyField<CleaningOptionsInput, String?> cleanerName =
      ZorphyField<CleaningOptionsInput, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: CleaningOptionsInput.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static final List<ZorphyField<CleaningOptionsInput, Object?>> all =
      List.unmodifiable([
        type.asObject,
        divideBy.asObject,
        multiplyBy.asObject,
        rejectZero.asObject,
        rejectPrefix.asObject,
        rejectContains.asObject,
        mapKeyValue.asObject,
        extractFields.asObject,
        mapKeyField.asObject,
        mapValueField.asObject,
        matchUrlParam.asObject,
        multiple.asObject,
        nth.asObject,
        cleanerName.asObject,
      ]);

  static CleanerType? _getType(CleaningOptionsInput root) => root.type;

  static CleaningOptionsInput _setType(
    CleaningOptionsInput root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  static double? _getDivideBy(CleaningOptionsInput root) => root.divideBy;

  static CleaningOptionsInput _setDivideBy(
    CleaningOptionsInput root,
    double? value,
  ) => root.copyWith(divideBy: value);

  static double? _getMultiplyBy(CleaningOptionsInput root) => root.multiplyBy;

  static CleaningOptionsInput _setMultiplyBy(
    CleaningOptionsInput root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  static bool? _getRejectZero(CleaningOptionsInput root) => root.rejectZero;

  static CleaningOptionsInput _setRejectZero(
    CleaningOptionsInput root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  static String? _getRejectPrefix(CleaningOptionsInput root) =>
      root.rejectPrefix;

  static CleaningOptionsInput _setRejectPrefix(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  static String? _getRejectContains(CleaningOptionsInput root) =>
      root.rejectContains;

  static CleaningOptionsInput _setRejectContains(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  static bool? _getMapKeyValue(CleaningOptionsInput root) => root.mapKeyValue;

  static CleaningOptionsInput _setMapKeyValue(
    CleaningOptionsInput root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  static List<String>? _getExtractFields(CleaningOptionsInput root) =>
      root.extractFields;

  static CleaningOptionsInput _setExtractFields(
    CleaningOptionsInput root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  static String? _getMapKeyField(CleaningOptionsInput root) => root.mapKeyField;

  static CleaningOptionsInput _setMapKeyField(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  static String? _getMapValueField(CleaningOptionsInput root) =>
      root.mapValueField;

  static CleaningOptionsInput _setMapValueField(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  static String? _getMatchUrlParam(CleaningOptionsInput root) =>
      root.matchUrlParam;

  static CleaningOptionsInput _setMatchUrlParam(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  static bool? _getMultiple(CleaningOptionsInput root) => root.multiple;

  static CleaningOptionsInput _setMultiple(
    CleaningOptionsInput root,
    bool? value,
  ) => root.copyWith(multiple: value);

  static int? _getNth(CleaningOptionsInput root) => root.nth;

  static CleaningOptionsInput _setNth(CleaningOptionsInput root, int? value) =>
      root.copyWith(nth: value);

  static String? _getCleanerName(CleaningOptionsInput root) => root.cleanerName;

  static CleaningOptionsInput _setCleanerName(
    CleaningOptionsInput root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// The reflection-free value descriptor for [CleaningOptionsInput] (arrrrny/zorphy#1167).
final class _CleaningOptionsInputDescriptor
    implements ZorphyValueDescriptor<CleaningOptionsInput> {
  const _CleaningOptionsInputDescriptor._();

  static final List<ZorphyDescriptorField<CleaningOptionsInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as CleanerType?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'divideBy',
      (entity) => entity.divideBy,
      (entity, value) => entity.copyWith(divideBy: value as double?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'multiplyBy',
      (entity) => entity.multiplyBy,
      (entity, value) => entity.copyWith(multiplyBy: value as double?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'rejectZero',
      (entity) => entity.rejectZero,
      (entity, value) => entity.copyWith(rejectZero: value as bool?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'rejectPrefix',
      (entity) => entity.rejectPrefix,
      (entity, value) => entity.copyWith(rejectPrefix: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'rejectContains',
      (entity) => entity.rejectContains,
      (entity, value) => entity.copyWith(rejectContains: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'mapKeyValue',
      (entity) => entity.mapKeyValue,
      (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'extractFields',
      (entity) => entity.extractFields,
      (entity, value) => entity.copyWith(extractFields: value as List<String>?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'mapKeyField',
      (entity) => entity.mapKeyField,
      (entity, value) => entity.copyWith(mapKeyField: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'mapValueField',
      (entity) => entity.mapValueField,
      (entity, value) => entity.copyWith(mapValueField: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'matchUrlParam',
      (entity) => entity.matchUrlParam,
      (entity, value) => entity.copyWith(matchUrlParam: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'nth',
      (entity) => entity.nth,
      (entity, value) => entity.copyWith(nth: value as int?),
    )),
    (ZorphyDescriptorField<CleaningOptionsInput, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CleaningOptionsInput.typePointer,
    CleaningOptionsInput.divideByPointer,
    CleaningOptionsInput.multiplyByPointer,
    CleaningOptionsInput.rejectZeroPointer,
    CleaningOptionsInput.rejectPrefixPointer,
    CleaningOptionsInput.rejectContainsPointer,
    CleaningOptionsInput.mapKeyValuePointer,
    CleaningOptionsInput.extractFieldsPointer,
    CleaningOptionsInput.mapKeyFieldPointer,
    CleaningOptionsInput.mapValueFieldPointer,
    CleaningOptionsInput.matchUrlParamPointer,
    CleaningOptionsInput.multiplePointer,
    CleaningOptionsInput.nthPointer,
    CleaningOptionsInput.cleanerNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CleaningOptionsInput.typePointer,
    CleaningOptionsInput.divideByPointer,
    CleaningOptionsInput.multiplyByPointer,
    CleaningOptionsInput.rejectZeroPointer,
    CleaningOptionsInput.rejectPrefixPointer,
    CleaningOptionsInput.rejectContainsPointer,
    CleaningOptionsInput.mapKeyValuePointer,
    CleaningOptionsInput.extractFieldsPointer,
    CleaningOptionsInput.mapKeyFieldPointer,
    CleaningOptionsInput.mapValueFieldPointer,
    CleaningOptionsInput.matchUrlParamPointer,
    CleaningOptionsInput.multiplePointer,
    CleaningOptionsInput.nthPointer,
    CleaningOptionsInput.cleanerNamePointer,
  ];

  String get typeName {
    return 'CleaningOptionsInput';
  }

  List<ZorphyDescriptorField<CleaningOptionsInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as CleanerType?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'divideBy',
        (entity) => entity.divideBy,
        (entity, value) => entity.copyWith(divideBy: value as double?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'multiplyBy',
        (entity) => entity.multiplyBy,
        (entity, value) => entity.copyWith(multiplyBy: value as double?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'rejectZero',
        (entity) => entity.rejectZero,
        (entity, value) => entity.copyWith(rejectZero: value as bool?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'rejectPrefix',
        (entity) => entity.rejectPrefix,
        (entity, value) => entity.copyWith(rejectPrefix: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'rejectContains',
        (entity) => entity.rejectContains,
        (entity, value) => entity.copyWith(rejectContains: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'mapKeyValue',
        (entity) => entity.mapKeyValue,
        (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'extractFields',
        (entity) => entity.extractFields,
        (entity, value) =>
            entity.copyWith(extractFields: value as List<String>?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'mapKeyField',
        (entity) => entity.mapKeyField,
        (entity, value) => entity.copyWith(mapKeyField: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'mapValueField',
        (entity) => entity.mapValueField,
        (entity, value) => entity.copyWith(mapValueField: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'matchUrlParam',
        (entity) => entity.matchUrlParam,
        (entity, value) => entity.copyWith(matchUrlParam: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'nth',
        (entity) => entity.nth,
        (entity, value) => entity.copyWith(nth: value as int?),
      ),
      ZorphyDescriptorField<CleaningOptionsInput, Object?>(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(CleaningOptionsInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CleaningOptionsInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CleaningOptionsInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CleaningOptionsInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CleaningOptionsInput, Object?>?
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
