// dart format width=80
part of 'cleaning_options.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CleaningOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  CleaningOptions.fromTrusted({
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

  static const CleaningOptionsLenses lenses = CleaningOptionsLenses();

  static const ZorphyValueDescriptor<CleaningOptions> descriptor =
      _CleaningOptionsDescriptor._();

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

  CleaningOptionsCopyWith get copyWith => _CleaningOptionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CleaningOptions &&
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
      'CleaningOptions(type: ${type}, divideBy: ${divideBy}, multiplyBy: ${multiplyBy}, rejectZero: ${rejectZero}, rejectPrefix: ${rejectPrefix}, rejectContains: ${rejectContains}, mapKeyValue: ${mapKeyValue}, extractFields: ${extractFields}, mapKeyField: ${mapKeyField}, mapValueField: ${mapValueField}, matchUrlParam: ${matchUrlParam}, multiple: ${multiple}, nth: ${nth}, cleanerName: ${cleanerName})';

  static ZorphyBoundaryResult<CleaningOptions> fromWire(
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
      return BoundaryErr<CleaningOptions>(
        targetType: 'CleaningOptions',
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
      return BoundaryErr<CleaningOptions>(
        targetType: 'CleaningOptions',
        violations: violations,
      );
    }
    return BoundaryOk<CleaningOptions>(
      CleaningOptions.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CleaningOptions',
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

  static ZorphyBoundaryResult<CleaningOptions> fromJson(
    Map<String, dynamic> json,
  ) {
    return CleaningOptions.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CleaningOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CleaningOptions, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      typePointer => ZorphyLens<CleaningOptions, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as CleanerType?),
      ),
      divideByPointer => ZorphyLens<CleaningOptions, Object?>(
        path: divideByPointer,
        get: (root) => root.divideBy,
        set: (root, value) => root.copyWith(divideBy: value as double?),
      ),
      multiplyByPointer => ZorphyLens<CleaningOptions, Object?>(
        path: multiplyByPointer,
        get: (root) => root.multiplyBy,
        set: (root, value) => root.copyWith(multiplyBy: value as double?),
      ),
      rejectZeroPointer => ZorphyLens<CleaningOptions, Object?>(
        path: rejectZeroPointer,
        get: (root) => root.rejectZero,
        set: (root, value) => root.copyWith(rejectZero: value as bool?),
      ),
      rejectPrefixPointer => ZorphyLens<CleaningOptions, Object?>(
        path: rejectPrefixPointer,
        get: (root) => root.rejectPrefix,
        set: (root, value) => root.copyWith(rejectPrefix: value as String?),
      ),
      rejectContainsPointer => ZorphyLens<CleaningOptions, Object?>(
        path: rejectContainsPointer,
        get: (root) => root.rejectContains,
        set: (root, value) => root.copyWith(rejectContains: value as String?),
      ),
      mapKeyValuePointer => ZorphyLens<CleaningOptions, Object?>(
        path: mapKeyValuePointer,
        get: (root) => root.mapKeyValue,
        set: (root, value) => root.copyWith(mapKeyValue: value as bool?),
      ),
      extractFieldsPointer => ZorphyLens<CleaningOptions, Object?>(
        path: extractFieldsPointer,
        get: (root) => root.extractFields,
        set: (root, value) =>
            root.copyWith(extractFields: value as List<String>?),
      ),
      mapKeyFieldPointer => ZorphyLens<CleaningOptions, Object?>(
        path: mapKeyFieldPointer,
        get: (root) => root.mapKeyField,
        set: (root, value) => root.copyWith(mapKeyField: value as String?),
      ),
      mapValueFieldPointer => ZorphyLens<CleaningOptions, Object?>(
        path: mapValueFieldPointer,
        get: (root) => root.mapValueField,
        set: (root, value) => root.copyWith(mapValueField: value as String?),
      ),
      matchUrlParamPointer => ZorphyLens<CleaningOptions, Object?>(
        path: matchUrlParamPointer,
        get: (root) => root.matchUrlParam,
        set: (root, value) => root.copyWith(matchUrlParam: value as String?),
      ),
      multiplePointer => ZorphyLens<CleaningOptions, Object?>(
        path: multiplePointer,
        get: (root) => root.multiple,
        set: (root, value) => root.copyWith(multiple: value as bool?),
      ),
      nthPointer => ZorphyLens<CleaningOptions, Object?>(
        path: nthPointer,
        get: (root) => root.nth,
        set: (root, value) => root.copyWith(nth: value as int?),
      ),
      cleanerNamePointer => ZorphyLens<CleaningOptions, Object?>(
        path: cleanerNamePointer,
        get: (root) => root.cleanerName,
        set: (root, value) => root.copyWith(cleanerName: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CleaningOptionsCopyWith {
  CleaningOptions call({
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

final class _CleaningOptionsCopyWith implements CleaningOptionsCopyWith {
  const _CleaningOptionsCopyWith(this._value);

  final CleaningOptions _value;

  @override
  CleaningOptions call({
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
    return CleaningOptions.fromTrusted(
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

class CleaningOptionsMockData {
  CleaningOptionsMockData._();

  static CleaningOptions single({int seed = 0, int depth = 0}) {
    return CleaningOptions.fromTrusted(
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

  static CleaningOptions? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CleaningOptions> list({int count = 10}) {
    return List<CleaningOptions>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CleaningOptionsWireFixtures {
  CleaningOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CleaningOptionsMockData.single(seed: seed).toWire();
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

/// Typed lenses over [CleaningOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CleaningOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CleaningOptionsLenses {
  const CleaningOptionsLenses();

  ZorphyLens<CleaningOptions, CleanerType?> get type =>
      const ZorphyLens<CleaningOptions, CleanerType?>(
        path: CleaningOptions.typePointer,
        get: _getType,
        set: _setType,
      );

  static CleanerType? _getType(CleaningOptions root) => root.type;

  static CleaningOptions _setType(CleaningOptions root, CleanerType? value) =>
      root.copyWith(type: value);

  ZorphyLens<CleaningOptions, double?> get divideBy =>
      const ZorphyLens<CleaningOptions, double?>(
        path: CleaningOptions.divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static double? _getDivideBy(CleaningOptions root) => root.divideBy;

  static CleaningOptions _setDivideBy(CleaningOptions root, double? value) =>
      root.copyWith(divideBy: value);

  ZorphyLens<CleaningOptions, double?> get multiplyBy =>
      const ZorphyLens<CleaningOptions, double?>(
        path: CleaningOptions.multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static double? _getMultiplyBy(CleaningOptions root) => root.multiplyBy;

  static CleaningOptions _setMultiplyBy(CleaningOptions root, double? value) =>
      root.copyWith(multiplyBy: value);

  ZorphyLens<CleaningOptions, bool?> get rejectZero =>
      const ZorphyLens<CleaningOptions, bool?>(
        path: CleaningOptions.rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static bool? _getRejectZero(CleaningOptions root) => root.rejectZero;

  static CleaningOptions _setRejectZero(CleaningOptions root, bool? value) =>
      root.copyWith(rejectZero: value);

  ZorphyLens<CleaningOptions, String?> get rejectPrefix =>
      const ZorphyLens<CleaningOptions, String?>(
        path: CleaningOptions.rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static String? _getRejectPrefix(CleaningOptions root) => root.rejectPrefix;

  static CleaningOptions _setRejectPrefix(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  ZorphyLens<CleaningOptions, String?> get rejectContains =>
      const ZorphyLens<CleaningOptions, String?>(
        path: CleaningOptions.rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static String? _getRejectContains(CleaningOptions root) =>
      root.rejectContains;

  static CleaningOptions _setRejectContains(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  ZorphyLens<CleaningOptions, bool?> get mapKeyValue =>
      const ZorphyLens<CleaningOptions, bool?>(
        path: CleaningOptions.mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static bool? _getMapKeyValue(CleaningOptions root) => root.mapKeyValue;

  static CleaningOptions _setMapKeyValue(CleaningOptions root, bool? value) =>
      root.copyWith(mapKeyValue: value);

  ZorphyLens<CleaningOptions, List<String>?> get extractFields =>
      const ZorphyLens<CleaningOptions, List<String>?>(
        path: CleaningOptions.extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static List<String>? _getExtractFields(CleaningOptions root) =>
      root.extractFields;

  static CleaningOptions _setExtractFields(
    CleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  ZorphyLens<CleaningOptions, String?> get mapKeyField =>
      const ZorphyLens<CleaningOptions, String?>(
        path: CleaningOptions.mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static String? _getMapKeyField(CleaningOptions root) => root.mapKeyField;

  static CleaningOptions _setMapKeyField(CleaningOptions root, String? value) =>
      root.copyWith(mapKeyField: value);

  ZorphyLens<CleaningOptions, String?> get mapValueField =>
      const ZorphyLens<CleaningOptions, String?>(
        path: CleaningOptions.mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static String? _getMapValueField(CleaningOptions root) => root.mapValueField;

  static CleaningOptions _setMapValueField(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  ZorphyLens<CleaningOptions, String?> get matchUrlParam =>
      const ZorphyLens<CleaningOptions, String?>(
        path: CleaningOptions.matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static String? _getMatchUrlParam(CleaningOptions root) => root.matchUrlParam;

  static CleaningOptions _setMatchUrlParam(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  ZorphyLens<CleaningOptions, bool?> get multiple =>
      const ZorphyLens<CleaningOptions, bool?>(
        path: CleaningOptions.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(CleaningOptions root) => root.multiple;

  static CleaningOptions _setMultiple(CleaningOptions root, bool? value) =>
      root.copyWith(multiple: value);

  ZorphyLens<CleaningOptions, int?> get nth =>
      const ZorphyLens<CleaningOptions, int?>(
        path: CleaningOptions.nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static int? _getNth(CleaningOptions root) => root.nth;

  static CleaningOptions _setNth(CleaningOptions root, int? value) =>
      root.copyWith(nth: value);

  ZorphyLens<CleaningOptions, String?> get cleanerName =>
      const ZorphyLens<CleaningOptions, String?>(
        path: CleaningOptions.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(CleaningOptions root) => root.cleanerName;

  static CleaningOptions _setCleanerName(CleaningOptions root, String? value) =>
      root.copyWith(cleanerName: value);
}

/// Typed field descriptors over [CleaningOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CleaningOptionsFields.all`.
abstract final class CleaningOptionsFields {
  static const ZorphyField<CleaningOptions, CleanerType?> type =
      ZorphyField<CleaningOptions, CleanerType?>(
        name: 'type',
        jsonKey: 'type',
        pointer: CleaningOptions.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<CleaningOptions, double?> divideBy =
      ZorphyField<CleaningOptions, double?>(
        name: 'divideBy',
        jsonKey: 'divideBy',
        pointer: CleaningOptions.divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static const ZorphyField<CleaningOptions, double?> multiplyBy =
      ZorphyField<CleaningOptions, double?>(
        name: 'multiplyBy',
        jsonKey: 'multiplyBy',
        pointer: CleaningOptions.multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static const ZorphyField<CleaningOptions, bool?> rejectZero =
      ZorphyField<CleaningOptions, bool?>(
        name: 'rejectZero',
        jsonKey: 'rejectZero',
        pointer: CleaningOptions.rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static const ZorphyField<CleaningOptions, String?> rejectPrefix =
      ZorphyField<CleaningOptions, String?>(
        name: 'rejectPrefix',
        jsonKey: 'rejectPrefix',
        pointer: CleaningOptions.rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static const ZorphyField<CleaningOptions, String?> rejectContains =
      ZorphyField<CleaningOptions, String?>(
        name: 'rejectContains',
        jsonKey: 'rejectContains',
        pointer: CleaningOptions.rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static const ZorphyField<CleaningOptions, bool?> mapKeyValue =
      ZorphyField<CleaningOptions, bool?>(
        name: 'mapKeyValue',
        jsonKey: 'mapKeyValue',
        pointer: CleaningOptions.mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static const ZorphyField<CleaningOptions, List<String>?> extractFields =
      ZorphyField<CleaningOptions, List<String>?>(
        name: 'extractFields',
        jsonKey: 'extractFields',
        pointer: CleaningOptions.extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static const ZorphyField<CleaningOptions, String?> mapKeyField =
      ZorphyField<CleaningOptions, String?>(
        name: 'mapKeyField',
        jsonKey: 'mapKeyField',
        pointer: CleaningOptions.mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static const ZorphyField<CleaningOptions, String?> mapValueField =
      ZorphyField<CleaningOptions, String?>(
        name: 'mapValueField',
        jsonKey: 'mapValueField',
        pointer: CleaningOptions.mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static const ZorphyField<CleaningOptions, String?> matchUrlParam =
      ZorphyField<CleaningOptions, String?>(
        name: 'matchUrlParam',
        jsonKey: 'matchUrlParam',
        pointer: CleaningOptions.matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static const ZorphyField<CleaningOptions, bool?> multiple =
      ZorphyField<CleaningOptions, bool?>(
        name: 'multiple',
        jsonKey: 'multiple',
        pointer: CleaningOptions.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static const ZorphyField<CleaningOptions, int?> nth =
      ZorphyField<CleaningOptions, int?>(
        name: 'nth',
        jsonKey: 'nth',
        pointer: CleaningOptions.nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static const ZorphyField<CleaningOptions, String?> cleanerName =
      ZorphyField<CleaningOptions, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: CleaningOptions.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static final List<ZorphyField<CleaningOptions, Object?>> all =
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

  static CleanerType? _getType(CleaningOptions root) => root.type;

  static CleaningOptions _setType(CleaningOptions root, CleanerType? value) =>
      root.copyWith(type: value);

  static double? _getDivideBy(CleaningOptions root) => root.divideBy;

  static CleaningOptions _setDivideBy(CleaningOptions root, double? value) =>
      root.copyWith(divideBy: value);

  static double? _getMultiplyBy(CleaningOptions root) => root.multiplyBy;

  static CleaningOptions _setMultiplyBy(CleaningOptions root, double? value) =>
      root.copyWith(multiplyBy: value);

  static bool? _getRejectZero(CleaningOptions root) => root.rejectZero;

  static CleaningOptions _setRejectZero(CleaningOptions root, bool? value) =>
      root.copyWith(rejectZero: value);

  static String? _getRejectPrefix(CleaningOptions root) => root.rejectPrefix;

  static CleaningOptions _setRejectPrefix(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  static String? _getRejectContains(CleaningOptions root) =>
      root.rejectContains;

  static CleaningOptions _setRejectContains(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  static bool? _getMapKeyValue(CleaningOptions root) => root.mapKeyValue;

  static CleaningOptions _setMapKeyValue(CleaningOptions root, bool? value) =>
      root.copyWith(mapKeyValue: value);

  static List<String>? _getExtractFields(CleaningOptions root) =>
      root.extractFields;

  static CleaningOptions _setExtractFields(
    CleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  static String? _getMapKeyField(CleaningOptions root) => root.mapKeyField;

  static CleaningOptions _setMapKeyField(CleaningOptions root, String? value) =>
      root.copyWith(mapKeyField: value);

  static String? _getMapValueField(CleaningOptions root) => root.mapValueField;

  static CleaningOptions _setMapValueField(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  static String? _getMatchUrlParam(CleaningOptions root) => root.matchUrlParam;

  static CleaningOptions _setMatchUrlParam(
    CleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  static bool? _getMultiple(CleaningOptions root) => root.multiple;

  static CleaningOptions _setMultiple(CleaningOptions root, bool? value) =>
      root.copyWith(multiple: value);

  static int? _getNth(CleaningOptions root) => root.nth;

  static CleaningOptions _setNth(CleaningOptions root, int? value) =>
      root.copyWith(nth: value);

  static String? _getCleanerName(CleaningOptions root) => root.cleanerName;

  static CleaningOptions _setCleanerName(CleaningOptions root, String? value) =>
      root.copyWith(cleanerName: value);
}

/// The reflection-free value descriptor for [CleaningOptions] (arrrrny/zorphy#1167).
final class _CleaningOptionsDescriptor
    implements ZorphyValueDescriptor<CleaningOptions> {
  const _CleaningOptionsDescriptor._();

  static final List<ZorphyDescriptorField<CleaningOptions, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as CleanerType?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'divideBy',
      (entity) => entity.divideBy,
      (entity, value) => entity.copyWith(divideBy: value as double?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'multiplyBy',
      (entity) => entity.multiplyBy,
      (entity, value) => entity.copyWith(multiplyBy: value as double?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'rejectZero',
      (entity) => entity.rejectZero,
      (entity, value) => entity.copyWith(rejectZero: value as bool?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'rejectPrefix',
      (entity) => entity.rejectPrefix,
      (entity, value) => entity.copyWith(rejectPrefix: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'rejectContains',
      (entity) => entity.rejectContains,
      (entity, value) => entity.copyWith(rejectContains: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'mapKeyValue',
      (entity) => entity.mapKeyValue,
      (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'extractFields',
      (entity) => entity.extractFields,
      (entity, value) => entity.copyWith(extractFields: value as List<String>?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'mapKeyField',
      (entity) => entity.mapKeyField,
      (entity, value) => entity.copyWith(mapKeyField: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'mapValueField',
      (entity) => entity.mapValueField,
      (entity, value) => entity.copyWith(mapValueField: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'matchUrlParam',
      (entity) => entity.matchUrlParam,
      (entity, value) => entity.copyWith(matchUrlParam: value as String?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'nth',
      (entity) => entity.nth,
      (entity, value) => entity.copyWith(nth: value as int?),
    )),
    (ZorphyDescriptorField<CleaningOptions, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CleaningOptions.typePointer,
    CleaningOptions.divideByPointer,
    CleaningOptions.multiplyByPointer,
    CleaningOptions.rejectZeroPointer,
    CleaningOptions.rejectPrefixPointer,
    CleaningOptions.rejectContainsPointer,
    CleaningOptions.mapKeyValuePointer,
    CleaningOptions.extractFieldsPointer,
    CleaningOptions.mapKeyFieldPointer,
    CleaningOptions.mapValueFieldPointer,
    CleaningOptions.matchUrlParamPointer,
    CleaningOptions.multiplePointer,
    CleaningOptions.nthPointer,
    CleaningOptions.cleanerNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CleaningOptions.typePointer,
    CleaningOptions.divideByPointer,
    CleaningOptions.multiplyByPointer,
    CleaningOptions.rejectZeroPointer,
    CleaningOptions.rejectPrefixPointer,
    CleaningOptions.rejectContainsPointer,
    CleaningOptions.mapKeyValuePointer,
    CleaningOptions.extractFieldsPointer,
    CleaningOptions.mapKeyFieldPointer,
    CleaningOptions.mapValueFieldPointer,
    CleaningOptions.matchUrlParamPointer,
    CleaningOptions.multiplePointer,
    CleaningOptions.nthPointer,
    CleaningOptions.cleanerNamePointer,
  ];

  String get typeName {
    return 'CleaningOptions';
  }

  List<ZorphyDescriptorField<CleaningOptions, Object?>> get fields {
    return [
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as CleanerType?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'divideBy',
        (entity) => entity.divideBy,
        (entity, value) => entity.copyWith(divideBy: value as double?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'multiplyBy',
        (entity) => entity.multiplyBy,
        (entity, value) => entity.copyWith(multiplyBy: value as double?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'rejectZero',
        (entity) => entity.rejectZero,
        (entity, value) => entity.copyWith(rejectZero: value as bool?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'rejectPrefix',
        (entity) => entity.rejectPrefix,
        (entity, value) => entity.copyWith(rejectPrefix: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'rejectContains',
        (entity) => entity.rejectContains,
        (entity, value) => entity.copyWith(rejectContains: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'mapKeyValue',
        (entity) => entity.mapKeyValue,
        (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'extractFields',
        (entity) => entity.extractFields,
        (entity, value) =>
            entity.copyWith(extractFields: value as List<String>?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'mapKeyField',
        (entity) => entity.mapKeyField,
        (entity, value) => entity.copyWith(mapKeyField: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'mapValueField',
        (entity) => entity.mapValueField,
        (entity, value) => entity.copyWith(mapValueField: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'matchUrlParam',
        (entity) => entity.matchUrlParam,
        (entity, value) => entity.copyWith(matchUrlParam: value as String?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'nth',
        (entity) => entity.nth,
        (entity, value) => entity.copyWith(nth: value as int?),
      ),
      ZorphyDescriptorField<CleaningOptions, Object?>(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(CleaningOptions entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CleaningOptions> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CleaningOptions.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CleaningOptions, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CleaningOptions, Object?>? _descriptorByPointer(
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
