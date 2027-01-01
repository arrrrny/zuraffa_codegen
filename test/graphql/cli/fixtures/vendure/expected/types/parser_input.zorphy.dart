// dart format width=80
part of 'parser_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ParserInput implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ParserInput.fromTrusted({
    required this.id,
    required List<String> parents,
    required this.type,
    List<String>? selectors,
    this.multiple,
    this.isPrivate,
    this.unwrapOutput,
    this.hideFields,
    this.cleanerName,
    this.parserOptions,
    this.transformationOptions,
    this.range,
    this.filteringOptions,
    this.isRequired,
    this.cleaningOptions,
    List<String>? attachTo,
    this.mergeOutputs,
  }) : parents = List<String>.unmodifiable(parents),
       selectors = selectors == null
           ? null
           : List<String>.unmodifiable(selectors),
       attachTo = attachTo == null ? null : List<String>.unmodifiable(attachTo);

  final String id;

  final List<String> parents;

  final ParserType type;

  final List<String>? selectors;

  final bool? multiple;

  final bool? isPrivate;

  final bool? unwrapOutput;

  final bool? hideFields;

  final String? cleanerName;

  final Object? parserOptions;

  final Object? transformationOptions;

  final RangeInput? range;

  final Object? filteringOptions;

  final bool? isRequired;

  final CleaningOptionsInput? cleaningOptions;

  final List<String>? attachTo;

  final bool? mergeOutputs;

  static const ParserInputLenses lenses = ParserInputLenses();

  static const ZorphyValueDescriptor<ParserInput> descriptor =
      _ParserInputDescriptor._();

  static const String idPointer = '/id';

  static const String parentsPointer = '/parents';

  static const String typePointer = '/type';

  static const String selectorsPointer = '/selectors';

  static const String multiplePointer = '/multiple';

  static const String isPrivatePointer = '/isPrivate';

  static const String unwrapOutputPointer = '/unwrapOutput';

  static const String hideFieldsPointer = '/hideFields';

  static const String cleanerNamePointer = '/cleanerName';

  static const String parserOptionsPointer = '/parserOptions';

  static const String transformationOptionsPointer = '/transformationOptions';

  static const String rangePointer = '/range';

  static const String filteringOptionsPointer = '/filteringOptions';

  static const String isRequiredPointer = '/isRequired';

  static const String cleaningOptionsPointer = '/cleaningOptions';

  static const String attachToPointer = '/attachTo';

  static const String mergeOutputsPointer = '/mergeOutputs';

  ParserInputCopyWith get copyWith => _ParserInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ParserInput &&
        this.id == other.id &&
        ZorphyCollections.equals(this.parents, other.parents) &&
        this.type == other.type &&
        ZorphyCollections.equals(this.selectors, other.selectors) &&
        this.multiple == other.multiple &&
        this.isPrivate == other.isPrivate &&
        this.unwrapOutput == other.unwrapOutput &&
        this.hideFields == other.hideFields &&
        this.cleanerName == other.cleanerName &&
        this.parserOptions == other.parserOptions &&
        this.transformationOptions == other.transformationOptions &&
        this.range == other.range &&
        this.filteringOptions == other.filteringOptions &&
        this.isRequired == other.isRequired &&
        this.cleaningOptions == other.cleaningOptions &&
        ZorphyCollections.equals(this.attachTo, other.attachTo) &&
        this.mergeOutputs == other.mergeOutputs;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ZorphyCollections.hash(parents),
    type,
    ZorphyCollections.hash(selectors),
    multiple,
    isPrivate,
    unwrapOutput,
    hideFields,
    cleanerName,
    parserOptions,
    transformationOptions,
    range,
    filteringOptions,
    isRequired,
    cleaningOptions,
    ZorphyCollections.hash(attachTo),
    mergeOutputs,
  ]);

  @override
  String toString() =>
      'ParserInput(id: ${id}, parents: ${parents}, type: ${type}, selectors: ${selectors}, multiple: ${multiple}, isPrivate: ${isPrivate}, unwrapOutput: ${unwrapOutput}, hideFields: ${hideFields}, cleanerName: ${cleanerName}, parserOptions: ${parserOptions}, transformationOptions: ${transformationOptions}, range: ${range}, filteringOptions: ${filteringOptions}, isRequired: ${isRequired}, cleaningOptions: ${cleaningOptions}, attachTo: ${attachTo}, mergeOutputs: ${mergeOutputs})';

  static ZorphyBoundaryResult<ParserInput> fromWire(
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
      return BoundaryErr<ParserInput>(
        targetType: 'ParserInput',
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
          'id',
          'parents',
          'type',
          'selectors',
          'multiple',
          'isPrivate',
          'unwrapOutput',
          'hideFields',
          'cleanerName',
          'parserOptions',
          'transformationOptions',
          'range',
          'filteringOptions',
          'isRequired',
          'cleaningOptions',
          'attachTo',
          'mergeOutputs',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_parents = rawMap['parents'];
    List<String>? _parents;
    final list_parents = _boundaryList(raw_parents, parentsPointer, violations);
    if (list_parents != null) {
      final decoded_parents = <String>[];
      for (var i = 0; i < list_parents.length; i++) {
        final path_parents = parentsPointer + '[$i]';
        final element_parents = _boundaryAs<String>(
          list_parents[i],
          path_parents,
          violations,
        );
        if (element_parents != null) {
          decoded_parents.add(element_parents);
        }
      }
      _parents = decoded_parents;
    }
    final Object? raw_type = rawMap['type'];
    final ParserType? _type = _boundaryEnumFromWire<ParserType>(
      ParserType.values,
      raw_type,
      (v) => ParserType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    final Object? raw_selectors = rawMap['selectors'];
    List<String>? _selectors;
    if (raw_selectors != null) {
      final list_selectors = _boundaryList(
        raw_selectors,
        selectorsPointer,
        violations,
      );
      if (list_selectors != null) {
        final decoded_selectors = <String>[];
        for (var i = 0; i < list_selectors.length; i++) {
          final path_selectors = selectorsPointer + '[$i]';
          final element_selectors = _boundaryAs<String>(
            list_selectors[i],
            path_selectors,
            violations,
          );
          if (element_selectors != null) {
            decoded_selectors.add(element_selectors);
          }
        }
        _selectors = decoded_selectors;
      }
    }
    final Object? raw_multiple = rawMap['multiple'];
    bool? _multiple;
    if (raw_multiple != null) {
      _multiple = _boundaryAs<bool>(raw_multiple, multiplePointer, violations);
    }
    final Object? raw_isPrivate = rawMap['isPrivate'];
    bool? _isPrivate;
    if (raw_isPrivate != null) {
      _isPrivate = _boundaryAs<bool>(
        raw_isPrivate,
        isPrivatePointer,
        violations,
      );
    }
    final Object? raw_unwrapOutput = rawMap['unwrapOutput'];
    bool? _unwrapOutput;
    if (raw_unwrapOutput != null) {
      _unwrapOutput = _boundaryAs<bool>(
        raw_unwrapOutput,
        unwrapOutputPointer,
        violations,
      );
    }
    final Object? raw_hideFields = rawMap['hideFields'];
    bool? _hideFields;
    if (raw_hideFields != null) {
      _hideFields = _boundaryAs<bool>(
        raw_hideFields,
        hideFieldsPointer,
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
    final Object? raw_parserOptions = rawMap['parserOptions'];
    Object? _parserOptions;
    if (raw_parserOptions != null) {
      _parserOptions = _boundaryAs<Object>(
        raw_parserOptions,
        parserOptionsPointer,
        violations,
      );
    }
    final Object? raw_transformationOptions = rawMap['transformationOptions'];
    Object? _transformationOptions;
    if (raw_transformationOptions != null) {
      _transformationOptions = _boundaryAs<Object>(
        raw_transformationOptions,
        transformationOptionsPointer,
        violations,
      );
    }
    final Object? raw_range = rawMap['range'];
    RangeInput? _range;
    if (raw_range != null) {
      final map_range = _boundaryObject(raw_range, rangePointer, violations);
      if (map_range != null) {
        RangeInput.fromWire(
          map_range,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _range = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, rangePointer),
          ),
        );
      }
    }
    final Object? raw_filteringOptions = rawMap['filteringOptions'];
    Object? _filteringOptions;
    if (raw_filteringOptions != null) {
      _filteringOptions = _boundaryAs<Object>(
        raw_filteringOptions,
        filteringOptionsPointer,
        violations,
      );
    }
    final Object? raw_isRequired = rawMap['isRequired'];
    bool? _isRequired;
    if (raw_isRequired != null) {
      _isRequired = _boundaryAs<bool>(
        raw_isRequired,
        isRequiredPointer,
        violations,
      );
    }
    final Object? raw_cleaningOptions = rawMap['cleaningOptions'];
    CleaningOptionsInput? _cleaningOptions;
    if (raw_cleaningOptions != null) {
      final map_cleaningOptions = _boundaryObject(
        raw_cleaningOptions,
        cleaningOptionsPointer,
        violations,
      );
      if (map_cleaningOptions != null) {
        CleaningOptionsInput.fromWire(
          map_cleaningOptions,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _cleaningOptions = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, cleaningOptionsPointer),
          ),
        );
      }
    }
    final Object? raw_attachTo = rawMap['attachTo'];
    List<String>? _attachTo;
    if (raw_attachTo != null) {
      final list_attachTo = _boundaryList(
        raw_attachTo,
        attachToPointer,
        violations,
      );
      if (list_attachTo != null) {
        final decoded_attachTo = <String>[];
        for (var i = 0; i < list_attachTo.length; i++) {
          final path_attachTo = attachToPointer + '[$i]';
          final element_attachTo = _boundaryAs<String>(
            list_attachTo[i],
            path_attachTo,
            violations,
          );
          if (element_attachTo != null) {
            decoded_attachTo.add(element_attachTo);
          }
        }
        _attachTo = decoded_attachTo;
      }
    }
    final Object? raw_mergeOutputs = rawMap['mergeOutputs'];
    bool? _mergeOutputs;
    if (raw_mergeOutputs != null) {
      _mergeOutputs = _boundaryAs<bool>(
        raw_mergeOutputs,
        mergeOutputsPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ParserInput>(
        targetType: 'ParserInput',
        violations: violations,
      );
    }
    return BoundaryOk<ParserInput>(
      ParserInput.fromTrusted(
        id: _id!,
        parents: _parents!,
        type: _type!,
        selectors: _selectors,
        multiple: _multiple,
        isPrivate: _isPrivate,
        unwrapOutput: _unwrapOutput,
        hideFields: _hideFields,
        cleanerName: _cleanerName,
        parserOptions: _parserOptions,
        transformationOptions: _transformationOptions,
        range: _range,
        filteringOptions: _filteringOptions,
        isRequired: _isRequired,
        cleaningOptions: _cleaningOptions,
        attachTo: _attachTo,
        mergeOutputs: _mergeOutputs,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ParserInput',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['parents'] = this.parents;
    map['type'] = this.type.toWire();
    final _selectors = this.selectors;
    if (_selectors != null) {
      map['selectors'] = _selectors;
    }
    final _multiple = this.multiple;
    if (_multiple != null) {
      map['multiple'] = _multiple;
    }
    final _isPrivate = this.isPrivate;
    if (_isPrivate != null) {
      map['isPrivate'] = _isPrivate;
    }
    final _unwrapOutput = this.unwrapOutput;
    if (_unwrapOutput != null) {
      map['unwrapOutput'] = _unwrapOutput;
    }
    final _hideFields = this.hideFields;
    if (_hideFields != null) {
      map['hideFields'] = _hideFields;
    }
    final _cleanerName = this.cleanerName;
    if (_cleanerName != null) {
      map['cleanerName'] = _cleanerName;
    }
    final _parserOptions = this.parserOptions;
    if (_parserOptions != null) {
      map['parserOptions'] = _parserOptions;
    }
    final _transformationOptions = this.transformationOptions;
    if (_transformationOptions != null) {
      map['transformationOptions'] = _transformationOptions;
    }
    final _range = this.range;
    if (_range != null) {
      map['range'] = _range.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _filteringOptions = this.filteringOptions;
    if (_filteringOptions != null) {
      map['filteringOptions'] = _filteringOptions;
    }
    final _isRequired = this.isRequired;
    if (_isRequired != null) {
      map['isRequired'] = _isRequired;
    }
    final _cleaningOptions = this.cleaningOptions;
    if (_cleaningOptions != null) {
      map['cleaningOptions'] = _cleaningOptions.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _attachTo = this.attachTo;
    if (_attachTo != null) {
      map['attachTo'] = _attachTo;
    }
    final _mergeOutputs = this.mergeOutputs;
    if (_mergeOutputs != null) {
      map['mergeOutputs'] = _mergeOutputs;
    }
    return map;
  }

  static ZorphyBoundaryResult<ParserInput> fromJson(Map<String, dynamic> json) {
    return ParserInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ParserInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ParserInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<ParserInput, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      parentsPointer => ZorphyLens<ParserInput, Object?>(
        path: parentsPointer,
        get: (root) => root.parents,
        set: (root, value) => root.copyWith(parents: value as List<String>),
      ),
      typePointer => ZorphyLens<ParserInput, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as ParserType),
      ),
      selectorsPointer => ZorphyLens<ParserInput, Object?>(
        path: selectorsPointer,
        get: (root) => root.selectors,
        set: (root, value) => root.copyWith(selectors: value as List<String>?),
      ),
      multiplePointer => ZorphyLens<ParserInput, Object?>(
        path: multiplePointer,
        get: (root) => root.multiple,
        set: (root, value) => root.copyWith(multiple: value as bool?),
      ),
      isPrivatePointer => ZorphyLens<ParserInput, Object?>(
        path: isPrivatePointer,
        get: (root) => root.isPrivate,
        set: (root, value) => root.copyWith(isPrivate: value as bool?),
      ),
      unwrapOutputPointer => ZorphyLens<ParserInput, Object?>(
        path: unwrapOutputPointer,
        get: (root) => root.unwrapOutput,
        set: (root, value) => root.copyWith(unwrapOutput: value as bool?),
      ),
      hideFieldsPointer => ZorphyLens<ParserInput, Object?>(
        path: hideFieldsPointer,
        get: (root) => root.hideFields,
        set: (root, value) => root.copyWith(hideFields: value as bool?),
      ),
      cleanerNamePointer => ZorphyLens<ParserInput, Object?>(
        path: cleanerNamePointer,
        get: (root) => root.cleanerName,
        set: (root, value) => root.copyWith(cleanerName: value as String?),
      ),
      parserOptionsPointer => ZorphyLens<ParserInput, Object?>(
        path: parserOptionsPointer,
        get: (root) => root.parserOptions,
        set: (root, value) => root.copyWith(parserOptions: value),
      ),
      transformationOptionsPointer => ZorphyLens<ParserInput, Object?>(
        path: transformationOptionsPointer,
        get: (root) => root.transformationOptions,
        set: (root, value) => root.copyWith(transformationOptions: value),
      ),
      rangePointer => ZorphyLens<ParserInput, Object?>(
        path: rangePointer,
        get: (root) => root.range,
        set: (root, value) => root.copyWith(range: value as RangeInput?),
      ),
      filteringOptionsPointer => ZorphyLens<ParserInput, Object?>(
        path: filteringOptionsPointer,
        get: (root) => root.filteringOptions,
        set: (root, value) => root.copyWith(filteringOptions: value),
      ),
      isRequiredPointer => ZorphyLens<ParserInput, Object?>(
        path: isRequiredPointer,
        get: (root) => root.isRequired,
        set: (root, value) => root.copyWith(isRequired: value as bool?),
      ),
      cleaningOptionsPointer => ZorphyLens<ParserInput, Object?>(
        path: cleaningOptionsPointer,
        get: (root) => root.cleaningOptions,
        set: (root, value) =>
            root.copyWith(cleaningOptions: value as CleaningOptionsInput?),
      ),
      attachToPointer => ZorphyLens<ParserInput, Object?>(
        path: attachToPointer,
        get: (root) => root.attachTo,
        set: (root, value) => root.copyWith(attachTo: value as List<String>?),
      ),
      mergeOutputsPointer => ZorphyLens<ParserInput, Object?>(
        path: mergeOutputsPointer,
        get: (root) => root.mergeOutputs,
        set: (root, value) => root.copyWith(mergeOutputs: value as bool?),
      ),
      _ => null,
    };
  }
}

abstract interface class ParserInputCopyWith {
  ParserInput call({
    String? id,
    List<String>? parents,
    ParserType? type,
    Object? selectors = _sentinel,
    Object? multiple = _sentinel,
    Object? isPrivate = _sentinel,
    Object? unwrapOutput = _sentinel,
    Object? hideFields = _sentinel,
    Object? cleanerName = _sentinel,
    Object? parserOptions = _sentinel,
    Object? transformationOptions = _sentinel,
    Object? range = _sentinel,
    Object? filteringOptions = _sentinel,
    Object? isRequired = _sentinel,
    Object? cleaningOptions = _sentinel,
    Object? attachTo = _sentinel,
    Object? mergeOutputs = _sentinel,
  });
}

final class _ParserInputCopyWith implements ParserInputCopyWith {
  const _ParserInputCopyWith(this._value);

  final ParserInput _value;

  @override
  ParserInput call({
    Object? id,
    Object? parents,
    Object? type,
    Object? selectors = _sentinel,
    Object? multiple = _sentinel,
    Object? isPrivate = _sentinel,
    Object? unwrapOutput = _sentinel,
    Object? hideFields = _sentinel,
    Object? cleanerName = _sentinel,
    Object? parserOptions = _sentinel,
    Object? transformationOptions = _sentinel,
    Object? range = _sentinel,
    Object? filteringOptions = _sentinel,
    Object? isRequired = _sentinel,
    Object? cleaningOptions = _sentinel,
    Object? attachTo = _sentinel,
    Object? mergeOutputs = _sentinel,
  }) {
    _value;
    return ParserInput.fromTrusted(
      id: id == null ? _value.id : id as String,
      parents: parents == null ? _value.parents : parents as List<String>,
      type: type == null ? _value.type : type as ParserType,
      selectors: _zorphyCopyWithIdentical(selectors, _sentinel)
          ? _value.selectors
          : selectors as List<String>?,
      multiple: _zorphyCopyWithIdentical(multiple, _sentinel)
          ? _value.multiple
          : multiple as bool?,
      isPrivate: _zorphyCopyWithIdentical(isPrivate, _sentinel)
          ? _value.isPrivate
          : isPrivate as bool?,
      unwrapOutput: _zorphyCopyWithIdentical(unwrapOutput, _sentinel)
          ? _value.unwrapOutput
          : unwrapOutput as bool?,
      hideFields: _zorphyCopyWithIdentical(hideFields, _sentinel)
          ? _value.hideFields
          : hideFields as bool?,
      cleanerName: _zorphyCopyWithIdentical(cleanerName, _sentinel)
          ? _value.cleanerName
          : cleanerName as String?,
      parserOptions: _zorphyCopyWithIdentical(parserOptions, _sentinel)
          ? _value.parserOptions
          : parserOptions,
      transformationOptions:
          _zorphyCopyWithIdentical(transformationOptions, _sentinel)
          ? _value.transformationOptions
          : transformationOptions,
      range: _zorphyCopyWithIdentical(range, _sentinel)
          ? _value.range
          : range as RangeInput?,
      filteringOptions: _zorphyCopyWithIdentical(filteringOptions, _sentinel)
          ? _value.filteringOptions
          : filteringOptions,
      isRequired: _zorphyCopyWithIdentical(isRequired, _sentinel)
          ? _value.isRequired
          : isRequired as bool?,
      cleaningOptions: _zorphyCopyWithIdentical(cleaningOptions, _sentinel)
          ? _value.cleaningOptions
          : cleaningOptions as CleaningOptionsInput?,
      attachTo: _zorphyCopyWithIdentical(attachTo, _sentinel)
          ? _value.attachTo
          : attachTo as List<String>?,
      mergeOutputs: _zorphyCopyWithIdentical(mergeOutputs, _sentinel)
          ? _value.mergeOutputs
          : mergeOutputs as bool?,
    );
  }
}

class ParserInputMockData {
  ParserInputMockData._();

  static ParserInput single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ParserInputMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ParserInput.fromTrusted(
      id: 'id-${seed}',
      parents: ['parents-${seed}'],
      type: ParserType.values[seed % ParserType.values.length],
      selectors: ['selectors-${seed}'],
      multiple: seed.isEven,
      isPrivate: (seed + 721) % 2 == 0,
      unwrapOutput: seed.isEven,
      hideFields: (seed + 139) % 2 == 0,
      cleanerName: 'cleanername-${seed}',
      range: RangeInputMockData.maybeSingle(seed: seed, depth: depth + 1),
      isRequired: (seed + 913) % 2 == 0,
      cleaningOptions: CleaningOptionsInputMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      attachTo: ['attachto-${seed}'],
      mergeOutputs: seed.isEven,
    );
  }

  static ParserInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ParserInput> list({int count = 10}) {
    return List<ParserInput>.generate(count, (index) => single(seed: index));
  }
}

class ParserInputWireFixtures {
  ParserInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ParserInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('parents'));
    maps.add(Map<String, Object?>.of(base)..['parents'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['selectors'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['multiple'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['isPrivate'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['unwrapOutput'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['hideFields'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['cleanerName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['isRequired'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['attachTo'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['mergeOutputs'] = 'not-a-bool');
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

/// Typed lenses over [ParserInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ParserInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ParserInputLenses {
  const ParserInputLenses();

  ZorphyLens<ParserInput, String> get id =>
      const ZorphyLens<ParserInput, String>(
        path: ParserInput.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ParserInput root) => root.id;

  static ParserInput _setId(ParserInput root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ParserInput, List<String>> get parents =>
      const ZorphyLens<ParserInput, List<String>>(
        path: ParserInput.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static List<String> _getParents(ParserInput root) => root.parents;

  static ParserInput _setParents(ParserInput root, List<String> value) =>
      root.copyWith(parents: value);

  ZorphyLens<ParserInput, ParserType> get type =>
      const ZorphyLens<ParserInput, ParserType>(
        path: ParserInput.typePointer,
        get: _getType,
        set: _setType,
      );

  static ParserType _getType(ParserInput root) => root.type;

  static ParserInput _setType(ParserInput root, ParserType value) =>
      root.copyWith(type: value);

  ZorphyLens<ParserInput, List<String>?> get selectors =>
      const ZorphyLens<ParserInput, List<String>?>(
        path: ParserInput.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static List<String>? _getSelectors(ParserInput root) => root.selectors;

  static ParserInput _setSelectors(ParserInput root, List<String>? value) =>
      root.copyWith(selectors: value);

  ZorphyLens<ParserInput, bool?> get multiple =>
      const ZorphyLens<ParserInput, bool?>(
        path: ParserInput.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(ParserInput root) => root.multiple;

  static ParserInput _setMultiple(ParserInput root, bool? value) =>
      root.copyWith(multiple: value);

  ZorphyLens<ParserInput, bool?> get isPrivate =>
      const ZorphyLens<ParserInput, bool?>(
        path: ParserInput.isPrivatePointer,
        get: _getIsPrivate,
        set: _setIsPrivate,
      );

  static bool? _getIsPrivate(ParserInput root) => root.isPrivate;

  static ParserInput _setIsPrivate(ParserInput root, bool? value) =>
      root.copyWith(isPrivate: value);

  ZorphyLens<ParserInput, bool?> get unwrapOutput =>
      const ZorphyLens<ParserInput, bool?>(
        path: ParserInput.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static bool? _getUnwrapOutput(ParserInput root) => root.unwrapOutput;

  static ParserInput _setUnwrapOutput(ParserInput root, bool? value) =>
      root.copyWith(unwrapOutput: value);

  ZorphyLens<ParserInput, bool?> get hideFields =>
      const ZorphyLens<ParserInput, bool?>(
        path: ParserInput.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static bool? _getHideFields(ParserInput root) => root.hideFields;

  static ParserInput _setHideFields(ParserInput root, bool? value) =>
      root.copyWith(hideFields: value);

  ZorphyLens<ParserInput, String?> get cleanerName =>
      const ZorphyLens<ParserInput, String?>(
        path: ParserInput.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(ParserInput root) => root.cleanerName;

  static ParserInput _setCleanerName(ParserInput root, String? value) =>
      root.copyWith(cleanerName: value);

  ZorphyLens<ParserInput, Object?> get parserOptions =>
      const ZorphyLens<ParserInput, Object?>(
        path: ParserInput.parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static Object? _getParserOptions(ParserInput root) => root.parserOptions;

  static ParserInput _setParserOptions(ParserInput root, Object? value) =>
      root.copyWith(parserOptions: value);

  ZorphyLens<ParserInput, Object?> get transformationOptions =>
      const ZorphyLens<ParserInput, Object?>(
        path: ParserInput.transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static Object? _getTransformationOptions(ParserInput root) =>
      root.transformationOptions;

  static ParserInput _setTransformationOptions(
    ParserInput root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  ZorphyLens<ParserInput, RangeInput?> get range =>
      const ZorphyLens<ParserInput, RangeInput?>(
        path: ParserInput.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static RangeInput? _getRange(ParserInput root) => root.range;

  static ParserInput _setRange(ParserInput root, RangeInput? value) =>
      root.copyWith(range: value);

  ZorphyLens<ParserInput, Object?> get filteringOptions =>
      const ZorphyLens<ParserInput, Object?>(
        path: ParserInput.filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static Object? _getFilteringOptions(ParserInput root) =>
      root.filteringOptions;

  static ParserInput _setFilteringOptions(ParserInput root, Object? value) =>
      root.copyWith(filteringOptions: value);

  ZorphyLens<ParserInput, bool?> get isRequired =>
      const ZorphyLens<ParserInput, bool?>(
        path: ParserInput.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static bool? _getIsRequired(ParserInput root) => root.isRequired;

  static ParserInput _setIsRequired(ParserInput root, bool? value) =>
      root.copyWith(isRequired: value);

  ZorphyLens<ParserInput, CleaningOptionsInput?> get cleaningOptions =>
      const ZorphyLens<ParserInput, CleaningOptionsInput?>(
        path: ParserInput.cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static CleaningOptionsInput? _getCleaningOptions(ParserInput root) =>
      root.cleaningOptions;

  static ParserInput _setCleaningOptions(
    ParserInput root,
    CleaningOptionsInput? value,
  ) => root.copyWith(cleaningOptions: value);

  ZorphyLens<ParserInput, List<String>?> get attachTo =>
      const ZorphyLens<ParserInput, List<String>?>(
        path: ParserInput.attachToPointer,
        get: _getAttachTo,
        set: _setAttachTo,
      );

  static List<String>? _getAttachTo(ParserInput root) => root.attachTo;

  static ParserInput _setAttachTo(ParserInput root, List<String>? value) =>
      root.copyWith(attachTo: value);

  ZorphyLens<ParserInput, bool?> get mergeOutputs =>
      const ZorphyLens<ParserInput, bool?>(
        path: ParserInput.mergeOutputsPointer,
        get: _getMergeOutputs,
        set: _setMergeOutputs,
      );

  static bool? _getMergeOutputs(ParserInput root) => root.mergeOutputs;

  static ParserInput _setMergeOutputs(ParserInput root, bool? value) =>
      root.copyWith(mergeOutputs: value);
}

/// Typed field descriptors over [ParserInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ParserInputFields.all`.
abstract final class ParserInputFields {
  static const ZorphyField<ParserInput, String> id =
      ZorphyField<ParserInput, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ParserInput.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ParserInput, List<String>> parents =
      ZorphyField<ParserInput, List<String>>(
        name: 'parents',
        jsonKey: 'parents',
        pointer: ParserInput.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static const ZorphyField<ParserInput, ParserType> type =
      ZorphyField<ParserInput, ParserType>(
        name: 'type',
        jsonKey: 'type',
        pointer: ParserInput.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<ParserInput, List<String>?> selectors =
      ZorphyField<ParserInput, List<String>?>(
        name: 'selectors',
        jsonKey: 'selectors',
        pointer: ParserInput.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static const ZorphyField<ParserInput, bool?> multiple =
      ZorphyField<ParserInput, bool?>(
        name: 'multiple',
        jsonKey: 'multiple',
        pointer: ParserInput.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static const ZorphyField<ParserInput, bool?> isPrivate =
      ZorphyField<ParserInput, bool?>(
        name: 'isPrivate',
        jsonKey: 'isPrivate',
        pointer: ParserInput.isPrivatePointer,
        get: _getIsPrivate,
        set: _setIsPrivate,
      );

  static const ZorphyField<ParserInput, bool?> unwrapOutput =
      ZorphyField<ParserInput, bool?>(
        name: 'unwrapOutput',
        jsonKey: 'unwrapOutput',
        pointer: ParserInput.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static const ZorphyField<ParserInput, bool?> hideFields =
      ZorphyField<ParserInput, bool?>(
        name: 'hideFields',
        jsonKey: 'hideFields',
        pointer: ParserInput.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static const ZorphyField<ParserInput, String?> cleanerName =
      ZorphyField<ParserInput, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: ParserInput.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static const ZorphyField<ParserInput, Object?> parserOptions =
      ZorphyField<ParserInput, Object?>(
        name: 'parserOptions',
        jsonKey: 'parserOptions',
        pointer: ParserInput.parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static const ZorphyField<ParserInput, Object?> transformationOptions =
      ZorphyField<ParserInput, Object?>(
        name: 'transformationOptions',
        jsonKey: 'transformationOptions',
        pointer: ParserInput.transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static const ZorphyField<ParserInput, RangeInput?> range =
      ZorphyField<ParserInput, RangeInput?>(
        name: 'range',
        jsonKey: 'range',
        pointer: ParserInput.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static const ZorphyField<ParserInput, Object?> filteringOptions =
      ZorphyField<ParserInput, Object?>(
        name: 'filteringOptions',
        jsonKey: 'filteringOptions',
        pointer: ParserInput.filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static const ZorphyField<ParserInput, bool?> isRequired =
      ZorphyField<ParserInput, bool?>(
        name: 'isRequired',
        jsonKey: 'isRequired',
        pointer: ParserInput.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static const ZorphyField<ParserInput, CleaningOptionsInput?> cleaningOptions =
      ZorphyField<ParserInput, CleaningOptionsInput?>(
        name: 'cleaningOptions',
        jsonKey: 'cleaningOptions',
        pointer: ParserInput.cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static const ZorphyField<ParserInput, List<String>?> attachTo =
      ZorphyField<ParserInput, List<String>?>(
        name: 'attachTo',
        jsonKey: 'attachTo',
        pointer: ParserInput.attachToPointer,
        get: _getAttachTo,
        set: _setAttachTo,
      );

  static const ZorphyField<ParserInput, bool?> mergeOutputs =
      ZorphyField<ParserInput, bool?>(
        name: 'mergeOutputs',
        jsonKey: 'mergeOutputs',
        pointer: ParserInput.mergeOutputsPointer,
        get: _getMergeOutputs,
        set: _setMergeOutputs,
      );

  static final List<ZorphyField<ParserInput, Object?>> all = List.unmodifiable([
    id.asObject,
    parents.asObject,
    type.asObject,
    selectors.asObject,
    multiple.asObject,
    isPrivate.asObject,
    unwrapOutput.asObject,
    hideFields.asObject,
    cleanerName.asObject,
    parserOptions.asObject,
    transformationOptions.asObject,
    range.asObject,
    filteringOptions.asObject,
    isRequired.asObject,
    cleaningOptions.asObject,
    attachTo.asObject,
    mergeOutputs.asObject,
  ]);

  static String _getId(ParserInput root) => root.id;

  static ParserInput _setId(ParserInput root, String value) =>
      root.copyWith(id: value);

  static List<String> _getParents(ParserInput root) => root.parents;

  static ParserInput _setParents(ParserInput root, List<String> value) =>
      root.copyWith(parents: value);

  static ParserType _getType(ParserInput root) => root.type;

  static ParserInput _setType(ParserInput root, ParserType value) =>
      root.copyWith(type: value);

  static List<String>? _getSelectors(ParserInput root) => root.selectors;

  static ParserInput _setSelectors(ParserInput root, List<String>? value) =>
      root.copyWith(selectors: value);

  static bool? _getMultiple(ParserInput root) => root.multiple;

  static ParserInput _setMultiple(ParserInput root, bool? value) =>
      root.copyWith(multiple: value);

  static bool? _getIsPrivate(ParserInput root) => root.isPrivate;

  static ParserInput _setIsPrivate(ParserInput root, bool? value) =>
      root.copyWith(isPrivate: value);

  static bool? _getUnwrapOutput(ParserInput root) => root.unwrapOutput;

  static ParserInput _setUnwrapOutput(ParserInput root, bool? value) =>
      root.copyWith(unwrapOutput: value);

  static bool? _getHideFields(ParserInput root) => root.hideFields;

  static ParserInput _setHideFields(ParserInput root, bool? value) =>
      root.copyWith(hideFields: value);

  static String? _getCleanerName(ParserInput root) => root.cleanerName;

  static ParserInput _setCleanerName(ParserInput root, String? value) =>
      root.copyWith(cleanerName: value);

  static Object? _getParserOptions(ParserInput root) => root.parserOptions;

  static ParserInput _setParserOptions(ParserInput root, Object? value) =>
      root.copyWith(parserOptions: value);

  static Object? _getTransformationOptions(ParserInput root) =>
      root.transformationOptions;

  static ParserInput _setTransformationOptions(
    ParserInput root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  static RangeInput? _getRange(ParserInput root) => root.range;

  static ParserInput _setRange(ParserInput root, RangeInput? value) =>
      root.copyWith(range: value);

  static Object? _getFilteringOptions(ParserInput root) =>
      root.filteringOptions;

  static ParserInput _setFilteringOptions(ParserInput root, Object? value) =>
      root.copyWith(filteringOptions: value);

  static bool? _getIsRequired(ParserInput root) => root.isRequired;

  static ParserInput _setIsRequired(ParserInput root, bool? value) =>
      root.copyWith(isRequired: value);

  static CleaningOptionsInput? _getCleaningOptions(ParserInput root) =>
      root.cleaningOptions;

  static ParserInput _setCleaningOptions(
    ParserInput root,
    CleaningOptionsInput? value,
  ) => root.copyWith(cleaningOptions: value);

  static List<String>? _getAttachTo(ParserInput root) => root.attachTo;

  static ParserInput _setAttachTo(ParserInput root, List<String>? value) =>
      root.copyWith(attachTo: value);

  static bool? _getMergeOutputs(ParserInput root) => root.mergeOutputs;

  static ParserInput _setMergeOutputs(ParserInput root, bool? value) =>
      root.copyWith(mergeOutputs: value);
}

/// The reflection-free value descriptor for [ParserInput] (arrrrny/zorphy#1167).
final class _ParserInputDescriptor
    implements ZorphyValueDescriptor<ParserInput> {
  const _ParserInputDescriptor._();

  static final List<ZorphyDescriptorField<ParserInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ParserInput, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'parents',
      (entity) => entity.parents,
      (entity, value) => entity.copyWith(parents: value as List<String>),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as ParserType),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'selectors',
      (entity) => entity.selectors,
      (entity, value) => entity.copyWith(selectors: value as List<String>?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'isPrivate',
      (entity) => entity.isPrivate,
      (entity, value) => entity.copyWith(isPrivate: value as bool?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'unwrapOutput',
      (entity) => entity.unwrapOutput,
      (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'hideFields',
      (entity) => entity.hideFields,
      (entity, value) => entity.copyWith(hideFields: value as bool?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'parserOptions',
      (entity) => entity.parserOptions,
      (entity, value) => entity.copyWith(parserOptions: value),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'transformationOptions',
      (entity) => entity.transformationOptions,
      (entity, value) => entity.copyWith(transformationOptions: value),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'range',
      (entity) => entity.range,
      (entity, value) => entity.copyWith(range: value as RangeInput?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'filteringOptions',
      (entity) => entity.filteringOptions,
      (entity, value) => entity.copyWith(filteringOptions: value),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'isRequired',
      (entity) => entity.isRequired,
      (entity, value) => entity.copyWith(isRequired: value as bool?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'cleaningOptions',
      (entity) => entity.cleaningOptions,
      (entity, value) =>
          entity.copyWith(cleaningOptions: value as CleaningOptionsInput?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'attachTo',
      (entity) => entity.attachTo,
      (entity, value) => entity.copyWith(attachTo: value as List<String>?),
    )),
    (ZorphyDescriptorField<ParserInput, Object?>(
      'mergeOutputs',
      (entity) => entity.mergeOutputs,
      (entity, value) => entity.copyWith(mergeOutputs: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ParserInput.idPointer,
    ParserInput.parentsPointer,
    ParserInput.typePointer,
    ParserInput.selectorsPointer,
    ParserInput.multiplePointer,
    ParserInput.isPrivatePointer,
    ParserInput.unwrapOutputPointer,
    ParserInput.hideFieldsPointer,
    ParserInput.cleanerNamePointer,
    ParserInput.parserOptionsPointer,
    ParserInput.transformationOptionsPointer,
    ParserInput.rangePointer,
    ParserInput.filteringOptionsPointer,
    ParserInput.isRequiredPointer,
    ParserInput.cleaningOptionsPointer,
    ParserInput.attachToPointer,
    ParserInput.mergeOutputsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ParserInput.idPointer,
    ParserInput.parentsPointer,
    ParserInput.typePointer,
    ParserInput.selectorsPointer,
    ParserInput.multiplePointer,
    ParserInput.isPrivatePointer,
    ParserInput.unwrapOutputPointer,
    ParserInput.hideFieldsPointer,
    ParserInput.cleanerNamePointer,
    ParserInput.parserOptionsPointer,
    ParserInput.transformationOptionsPointer,
    ParserInput.rangePointer,
    ParserInput.filteringOptionsPointer,
    ParserInput.isRequiredPointer,
    ParserInput.cleaningOptionsPointer,
    ParserInput.attachToPointer,
    ParserInput.mergeOutputsPointer,
  ];

  String get typeName {
    return 'ParserInput';
  }

  List<ZorphyDescriptorField<ParserInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<ParserInput, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'parents',
        (entity) => entity.parents,
        (entity, value) => entity.copyWith(parents: value as List<String>),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as ParserType),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'selectors',
        (entity) => entity.selectors,
        (entity, value) => entity.copyWith(selectors: value as List<String>?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'isPrivate',
        (entity) => entity.isPrivate,
        (entity, value) => entity.copyWith(isPrivate: value as bool?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'unwrapOutput',
        (entity) => entity.unwrapOutput,
        (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'hideFields',
        (entity) => entity.hideFields,
        (entity, value) => entity.copyWith(hideFields: value as bool?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'parserOptions',
        (entity) => entity.parserOptions,
        (entity, value) => entity.copyWith(parserOptions: value),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'transformationOptions',
        (entity) => entity.transformationOptions,
        (entity, value) => entity.copyWith(transformationOptions: value),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'range',
        (entity) => entity.range,
        (entity, value) => entity.copyWith(range: value as RangeInput?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'filteringOptions',
        (entity) => entity.filteringOptions,
        (entity, value) => entity.copyWith(filteringOptions: value),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'isRequired',
        (entity) => entity.isRequired,
        (entity, value) => entity.copyWith(isRequired: value as bool?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'cleaningOptions',
        (entity) => entity.cleaningOptions,
        (entity, value) =>
            entity.copyWith(cleaningOptions: value as CleaningOptionsInput?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'attachTo',
        (entity) => entity.attachTo,
        (entity, value) => entity.copyWith(attachTo: value as List<String>?),
      ),
      ZorphyDescriptorField<ParserInput, Object?>(
        'mergeOutputs',
        (entity) => entity.mergeOutputs,
        (entity, value) => entity.copyWith(mergeOutputs: value as bool?),
      ),
    ];
  }

  Map<String, Object?> toWire(ParserInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ParserInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ParserInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ParserInput, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ParserInput, Object?>? _descriptorByPointer(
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
