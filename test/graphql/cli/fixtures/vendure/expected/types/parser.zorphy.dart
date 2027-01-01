// dart format width=80
part of 'parser.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Parser
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Parser.fromTrusted({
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

  final Range? range;

  final Object? filteringOptions;

  final bool? isRequired;

  final CleaningOptions? cleaningOptions;

  final List<String>? attachTo;

  final bool? mergeOutputs;

  static const ParserLenses lenses = ParserLenses();

  static const ZorphySingleKeyDescriptor<Parser> descriptor =
      _ParserDescriptor._();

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

  ParserCopyWith get copyWith => _ParserCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Parser &&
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
      'Parser(id: ${id}, parents: ${parents}, type: ${type}, selectors: ${selectors}, multiple: ${multiple}, isPrivate: ${isPrivate}, unwrapOutput: ${unwrapOutput}, hideFields: ${hideFields}, cleanerName: ${cleanerName}, parserOptions: ${parserOptions}, transformationOptions: ${transformationOptions}, range: ${range}, filteringOptions: ${filteringOptions}, isRequired: ${isRequired}, cleaningOptions: ${cleaningOptions}, attachTo: ${attachTo}, mergeOutputs: ${mergeOutputs})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Parser> fromWire(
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
      return BoundaryErr<Parser>(
        targetType: 'Parser',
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
    Range? _range;
    if (raw_range != null) {
      final map_range = _boundaryObject(raw_range, rangePointer, violations);
      if (map_range != null) {
        Range.fromWire(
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
    CleaningOptions? _cleaningOptions;
    if (raw_cleaningOptions != null) {
      final map_cleaningOptions = _boundaryObject(
        raw_cleaningOptions,
        cleaningOptionsPointer,
        violations,
      );
      if (map_cleaningOptions != null) {
        CleaningOptions.fromWire(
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
      return BoundaryErr<Parser>(targetType: 'Parser', violations: violations);
    }
    return BoundaryOk<Parser>(
      Parser.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Parser',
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

  static ZorphyBoundaryResult<Parser> fromJson(Map<String, dynamic> json) {
    return Parser.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Parser].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Parser, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<Parser, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      parentsPointer => ZorphyLens<Parser, Object?>(
        path: parentsPointer,
        get: (root) => root.parents,
        set: (root, value) => root.copyWith(parents: value as List<String>),
      ),
      typePointer => ZorphyLens<Parser, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as ParserType),
      ),
      selectorsPointer => ZorphyLens<Parser, Object?>(
        path: selectorsPointer,
        get: (root) => root.selectors,
        set: (root, value) => root.copyWith(selectors: value as List<String>?),
      ),
      multiplePointer => ZorphyLens<Parser, Object?>(
        path: multiplePointer,
        get: (root) => root.multiple,
        set: (root, value) => root.copyWith(multiple: value as bool?),
      ),
      isPrivatePointer => ZorphyLens<Parser, Object?>(
        path: isPrivatePointer,
        get: (root) => root.isPrivate,
        set: (root, value) => root.copyWith(isPrivate: value as bool?),
      ),
      unwrapOutputPointer => ZorphyLens<Parser, Object?>(
        path: unwrapOutputPointer,
        get: (root) => root.unwrapOutput,
        set: (root, value) => root.copyWith(unwrapOutput: value as bool?),
      ),
      hideFieldsPointer => ZorphyLens<Parser, Object?>(
        path: hideFieldsPointer,
        get: (root) => root.hideFields,
        set: (root, value) => root.copyWith(hideFields: value as bool?),
      ),
      cleanerNamePointer => ZorphyLens<Parser, Object?>(
        path: cleanerNamePointer,
        get: (root) => root.cleanerName,
        set: (root, value) => root.copyWith(cleanerName: value as String?),
      ),
      parserOptionsPointer => ZorphyLens<Parser, Object?>(
        path: parserOptionsPointer,
        get: (root) => root.parserOptions,
        set: (root, value) => root.copyWith(parserOptions: value),
      ),
      transformationOptionsPointer => ZorphyLens<Parser, Object?>(
        path: transformationOptionsPointer,
        get: (root) => root.transformationOptions,
        set: (root, value) => root.copyWith(transformationOptions: value),
      ),
      rangePointer => ZorphyLens<Parser, Object?>(
        path: rangePointer,
        get: (root) => root.range,
        set: (root, value) => root.copyWith(range: value as Range?),
      ),
      filteringOptionsPointer => ZorphyLens<Parser, Object?>(
        path: filteringOptionsPointer,
        get: (root) => root.filteringOptions,
        set: (root, value) => root.copyWith(filteringOptions: value),
      ),
      isRequiredPointer => ZorphyLens<Parser, Object?>(
        path: isRequiredPointer,
        get: (root) => root.isRequired,
        set: (root, value) => root.copyWith(isRequired: value as bool?),
      ),
      cleaningOptionsPointer => ZorphyLens<Parser, Object?>(
        path: cleaningOptionsPointer,
        get: (root) => root.cleaningOptions,
        set: (root, value) =>
            root.copyWith(cleaningOptions: value as CleaningOptions?),
      ),
      attachToPointer => ZorphyLens<Parser, Object?>(
        path: attachToPointer,
        get: (root) => root.attachTo,
        set: (root, value) => root.copyWith(attachTo: value as List<String>?),
      ),
      mergeOutputsPointer => ZorphyLens<Parser, Object?>(
        path: mergeOutputsPointer,
        get: (root) => root.mergeOutputs,
        set: (root, value) => root.copyWith(mergeOutputs: value as bool?),
      ),
      _ => null,
    };
  }
}

abstract interface class ParserCopyWith {
  Parser call({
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

final class _ParserCopyWith implements ParserCopyWith {
  const _ParserCopyWith(this._value);

  final Parser _value;

  @override
  Parser call({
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
    return Parser.fromTrusted(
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
          : range as Range?,
      filteringOptions: _zorphyCopyWithIdentical(filteringOptions, _sentinel)
          ? _value.filteringOptions
          : filteringOptions,
      isRequired: _zorphyCopyWithIdentical(isRequired, _sentinel)
          ? _value.isRequired
          : isRequired as bool?,
      cleaningOptions: _zorphyCopyWithIdentical(cleaningOptions, _sentinel)
          ? _value.cleaningOptions
          : cleaningOptions as CleaningOptions?,
      attachTo: _zorphyCopyWithIdentical(attachTo, _sentinel)
          ? _value.attachTo
          : attachTo as List<String>?,
      mergeOutputs: _zorphyCopyWithIdentical(mergeOutputs, _sentinel)
          ? _value.mergeOutputs
          : mergeOutputs as bool?,
    );
  }
}

final class ParserPatch implements ZorphyPatch<Parser> {
  ParserPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<List<String>> parents = const PatchValue.unchanged(),
    PatchValue<ParserType> type = const PatchValue.unchanged(),
    PatchValue<List<String>?> selectors = const PatchValue.unchanged(),
    PatchValue<bool?> multiple = const PatchValue.unchanged(),
    PatchValue<bool?> isPrivate = const PatchValue.unchanged(),
    PatchValue<bool?> unwrapOutput = const PatchValue.unchanged(),
    PatchValue<bool?> hideFields = const PatchValue.unchanged(),
    PatchValue<String?> cleanerName = const PatchValue.unchanged(),
    PatchValue<Object?> parserOptions = const PatchValue.unchanged(),
    PatchValue<Object?> transformationOptions = const PatchValue.unchanged(),
    PatchValue<Range?> range = const PatchValue.unchanged(),
    PatchValue<Object?> filteringOptions = const PatchValue.unchanged(),
    PatchValue<bool?> isRequired = const PatchValue.unchanged(),
    PatchValue<CleaningOptions?> cleaningOptions = const PatchValue.unchanged(),
    PatchValue<List<String>?> attachTo = const PatchValue.unchanged(),
    PatchValue<bool?> mergeOutputs = const PatchValue.unchanged(),
  }) : id = id,
       parents = parents,
       type = type,
       selectors = selectors,
       multiple = multiple,
       isPrivate = isPrivate,
       unwrapOutput = unwrapOutput,
       hideFields = hideFields,
       cleanerName = cleanerName,
       parserOptions = parserOptions,
       transformationOptions = transformationOptions,
       range = range,
       filteringOptions = filteringOptions,
       isRequired = isRequired,
       cleaningOptions = cleaningOptions,
       attachTo = attachTo,
       mergeOutputs = mergeOutputs;

  final PatchValue<String> id;

  final PatchValue<List<String>> parents;

  final PatchValue<ParserType> type;

  final PatchValue<List<String>?> selectors;

  final PatchValue<bool?> multiple;

  final PatchValue<bool?> isPrivate;

  final PatchValue<bool?> unwrapOutput;

  final PatchValue<bool?> hideFields;

  final PatchValue<String?> cleanerName;

  final PatchValue<Object?> parserOptions;

  final PatchValue<Object?> transformationOptions;

  final PatchValue<Range?> range;

  final PatchValue<Object?> filteringOptions;

  final PatchValue<bool?> isRequired;

  final PatchValue<CleaningOptions?> cleaningOptions;

  final PatchValue<List<String>?> attachTo;

  final PatchValue<bool?> mergeOutputs;

  ParserPatch withId(String value) {
    return ParserPatch(
      id: PatchValue.set(value),
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withParents(List<String> value) {
    return ParserPatch(
      id: this.id,
      parents: PatchValue.set(value),
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withType(ParserType value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: PatchValue.set(value),
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withSelectors(List<String>? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: PatchValue.set(value),
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withMultiple(bool? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: PatchValue.set(value),
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withIsPrivate(bool? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: PatchValue.set(value),
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withUnwrapOutput(bool? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: PatchValue.set(value),
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withHideFields(bool? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: PatchValue.set(value),
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withCleanerName(String? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: PatchValue.set(value),
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withParserOptions(Object? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: PatchValue.set(value),
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withTransformationOptions(Object? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: PatchValue.set(value),
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withRange(Range? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: PatchValue.set(value),
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withFilteringOptions(Object? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: PatchValue.set(value),
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withIsRequired(bool? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: PatchValue.set(value),
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withCleaningOptions(CleaningOptions? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: PatchValue.set(value),
      attachTo: this.attachTo,
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withAttachTo(List<String>? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: PatchValue.set(value),
      mergeOutputs: this.mergeOutputs,
    );
  }

  ParserPatch withMergeOutputs(bool? value) {
    return ParserPatch(
      id: this.id,
      parents: this.parents,
      type: this.type,
      selectors: this.selectors,
      multiple: this.multiple,
      isPrivate: this.isPrivate,
      unwrapOutput: this.unwrapOutput,
      hideFields: this.hideFields,
      cleanerName: this.cleanerName,
      parserOptions: this.parserOptions,
      transformationOptions: this.transformationOptions,
      range: this.range,
      filteringOptions: this.filteringOptions,
      isRequired: this.isRequired,
      cleaningOptions: this.cleaningOptions,
      attachTo: this.attachTo,
      mergeOutputs: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        parents.isUnchanged &&
        type.isUnchanged &&
        selectors.isUnchanged &&
        multiple.isUnchanged &&
        isPrivate.isUnchanged &&
        unwrapOutput.isUnchanged &&
        hideFields.isUnchanged &&
        cleanerName.isUnchanged &&
        parserOptions.isUnchanged &&
        transformationOptions.isUnchanged &&
        range.isUnchanged &&
        filteringOptions.isUnchanged &&
        isRequired.isUnchanged &&
        cleaningOptions.isUnchanged &&
        attachTo.isUnchanged &&
        mergeOutputs.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Parser.idPointer : '${Parser.idPointer}$pointer',
      );
    }
    for (final pointer in this.parents.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.parentsPointer
            : '${Parser.parentsPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty ? Parser.typePointer : '${Parser.typePointer}$pointer',
      );
    }
    for (final pointer in this.selectors.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.selectorsPointer
            : '${Parser.selectorsPointer}$pointer',
      );
    }
    for (final pointer in this.multiple.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.multiplePointer
            : '${Parser.multiplePointer}$pointer',
      );
    }
    for (final pointer in this.isPrivate.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.isPrivatePointer
            : '${Parser.isPrivatePointer}$pointer',
      );
    }
    for (final pointer in this.unwrapOutput.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.unwrapOutputPointer
            : '${Parser.unwrapOutputPointer}$pointer',
      );
    }
    for (final pointer in this.hideFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.hideFieldsPointer
            : '${Parser.hideFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.cleanerName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.cleanerNamePointer
            : '${Parser.cleanerNamePointer}$pointer',
      );
    }
    for (final pointer in this.parserOptions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.parserOptionsPointer
            : '${Parser.parserOptionsPointer}$pointer',
      );
    }
    for (final pointer in this.transformationOptions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.transformationOptionsPointer
            : '${Parser.transformationOptionsPointer}$pointer',
      );
    }
    for (final pointer in this.range.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.rangePointer
            : '${Parser.rangePointer}$pointer',
      );
    }
    for (final pointer in this.filteringOptions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.filteringOptionsPointer
            : '${Parser.filteringOptionsPointer}$pointer',
      );
    }
    for (final pointer in this.isRequired.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.isRequiredPointer
            : '${Parser.isRequiredPointer}$pointer',
      );
    }
    for (final pointer in this.cleaningOptions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.cleaningOptionsPointer
            : '${Parser.cleaningOptionsPointer}$pointer',
      );
    }
    for (final pointer in this.attachTo.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.attachToPointer
            : '${Parser.attachToPointer}$pointer',
      );
    }
    for (final pointer in this.mergeOutputs.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Parser.mergeOutputsPointer
            : '${Parser.mergeOutputsPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Parser apply(covariant Parser target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      parents: this.parents.isUnchanged
          ? target.parents
          : this.parents.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      selectors: this.selectors.isUnchanged
          ? target.selectors
          : this.selectors.valueOrNull,
      multiple: this.multiple.isUnchanged
          ? target.multiple
          : this.multiple.valueOrNull,
      isPrivate: this.isPrivate.isUnchanged
          ? target.isPrivate
          : this.isPrivate.valueOrNull,
      unwrapOutput: this.unwrapOutput.isUnchanged
          ? target.unwrapOutput
          : this.unwrapOutput.valueOrNull,
      hideFields: this.hideFields.isUnchanged
          ? target.hideFields
          : this.hideFields.valueOrNull,
      cleanerName: this.cleanerName.isUnchanged
          ? target.cleanerName
          : this.cleanerName.valueOrNull,
      parserOptions: this.parserOptions.isUnchanged
          ? target.parserOptions
          : this.parserOptions.valueOrNull,
      transformationOptions: this.transformationOptions.isUnchanged
          ? target.transformationOptions
          : this.transformationOptions.valueOrNull,
      range: this.range.isUnchanged ? target.range : this.range.valueOrNull,
      filteringOptions: this.filteringOptions.isUnchanged
          ? target.filteringOptions
          : this.filteringOptions.valueOrNull,
      isRequired: this.isRequired.isUnchanged
          ? target.isRequired
          : this.isRequired.valueOrNull,
      cleaningOptions: this.cleaningOptions.isUnchanged
          ? target.cleaningOptions
          : this.cleaningOptions.valueOrNull,
      attachTo: this.attachTo.isUnchanged
          ? target.attachTo
          : this.attachTo.valueOrNull,
      mergeOutputs: this.mergeOutputs.isUnchanged
          ? target.mergeOutputs
          : this.mergeOutputs.valueOrNull,
    );
  }

  @override
  ParserPatch compose(ZorphyPatch<Parser> next) {
    if (next.isEmpty) return this;
    if (next is! ParserPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ParserPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ParserPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      parents: next.parents.isUnchanged ? this.parents : next.parents,
      type: next.type.isUnchanged ? this.type : next.type,
      selectors: next.selectors.isUnchanged ? this.selectors : next.selectors,
      multiple: next.multiple.isUnchanged ? this.multiple : next.multiple,
      isPrivate: next.isPrivate.isUnchanged ? this.isPrivate : next.isPrivate,
      unwrapOutput: next.unwrapOutput.isUnchanged
          ? this.unwrapOutput
          : next.unwrapOutput,
      hideFields: next.hideFields.isUnchanged
          ? this.hideFields
          : next.hideFields,
      cleanerName: next.cleanerName.isUnchanged
          ? this.cleanerName
          : next.cleanerName,
      parserOptions: next.parserOptions.isUnchanged
          ? this.parserOptions
          : next.parserOptions,
      transformationOptions: next.transformationOptions.isUnchanged
          ? this.transformationOptions
          : next.transformationOptions,
      range: next.range.isUnchanged ? this.range : next.range,
      filteringOptions: next.filteringOptions.isUnchanged
          ? this.filteringOptions
          : next.filteringOptions,
      isRequired: next.isRequired.isUnchanged
          ? this.isRequired
          : next.isRequired,
      cleaningOptions: next.cleaningOptions.isUnchanged
          ? this.cleaningOptions
          : next.cleaningOptions,
      attachTo: next.attachTo.isUnchanged ? this.attachTo : next.attachTo,
      mergeOutputs: next.mergeOutputs.isUnchanged
          ? this.mergeOutputs
          : next.mergeOutputs,
    );
  }

  @override
  ParserPatch invert(Parser before) {
    return ParserPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      parents: this.parents.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parents),
      type: this.type.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.type),
      selectors: this.selectors.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.selectors),
      multiple: this.multiple.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.multiple),
      isPrivate: this.isPrivate.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isPrivate),
      unwrapOutput: this.unwrapOutput.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.unwrapOutput),
      hideFields: this.hideFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.hideFields),
      cleanerName: this.cleanerName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.cleanerName),
      parserOptions: this.parserOptions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parserOptions),
      transformationOptions: this.transformationOptions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.transformationOptions),
      range: this.range.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.range),
      filteringOptions: this.filteringOptions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.filteringOptions),
      isRequired: this.isRequired.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isRequired),
      cleaningOptions: this.cleaningOptions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.cleaningOptions),
      attachTo: this.attachTo.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.attachTo),
      mergeOutputs: this.mergeOutputs.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.mergeOutputs),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.parents.isSet)
      wire['parents'] = this.parents.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.type.isSet)
      wire['type'] = this.type.valueOrNull == null
          ? null
          : EnumName(this.type.valueOrNull!).name;
    if (this.selectors.isSet)
      wire['selectors'] = this.selectors.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.multiple.isSet) wire['multiple'] = this.multiple.valueOrNull;
    if (this.isPrivate.isSet) wire['isPrivate'] = this.isPrivate.valueOrNull;
    if (this.unwrapOutput.isSet)
      wire['unwrapOutput'] = this.unwrapOutput.valueOrNull;
    if (this.hideFields.isSet) wire['hideFields'] = this.hideFields.valueOrNull;
    if (this.cleanerName.isSet)
      wire['cleanerName'] = this.cleanerName.valueOrNull;
    if (this.parserOptions.isSet)
      wire['parserOptions'] = this.parserOptions.valueOrNull;
    if (this.transformationOptions.isSet)
      wire['transformationOptions'] = this.transformationOptions.valueOrNull;
    if (this.range.isSet) wire['range'] = this.range.valueOrNull?.toWire();
    if (this.filteringOptions.isSet)
      wire['filteringOptions'] = this.filteringOptions.valueOrNull;
    if (this.isRequired.isSet) wire['isRequired'] = this.isRequired.valueOrNull;
    if (this.cleaningOptions.isSet)
      wire['cleaningOptions'] = this.cleaningOptions.valueOrNull?.toWire();
    if (this.attachTo.isSet)
      wire['attachTo'] = this.attachTo.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.mergeOutputs.isSet)
      wire['mergeOutputs'] = this.mergeOutputs.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Parser',
      'patchKind': 'Parser',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ParserPatch diff(Parser previous, Parser next) {
    if (identical(previous, next)) return ParserPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_parents =
        !zorphyCollectionEquals(previous.parents, next.parents)
        ? PatchValue<List<String>>.set(next.parents)
        : const PatchValue<List<String>>.unchanged();
    final patch_type = previous.type != next.type
        ? PatchValue<ParserType>.set(next.type)
        : const PatchValue<ParserType>.unchanged();
    final patch_selectors =
        !zorphyCollectionEquals(previous.selectors, next.selectors)
        ? PatchValue<List<String>?>.set(next.selectors)
        : const PatchValue<List<String>?>.unchanged();
    final patch_multiple = previous.multiple != next.multiple
        ? PatchValue<bool?>.set(next.multiple)
        : const PatchValue<bool?>.unchanged();
    final patch_isPrivate = previous.isPrivate != next.isPrivate
        ? PatchValue<bool?>.set(next.isPrivate)
        : const PatchValue<bool?>.unchanged();
    final patch_unwrapOutput = previous.unwrapOutput != next.unwrapOutput
        ? PatchValue<bool?>.set(next.unwrapOutput)
        : const PatchValue<bool?>.unchanged();
    final patch_hideFields = previous.hideFields != next.hideFields
        ? PatchValue<bool?>.set(next.hideFields)
        : const PatchValue<bool?>.unchanged();
    final patch_cleanerName = previous.cleanerName != next.cleanerName
        ? PatchValue<String?>.set(next.cleanerName)
        : const PatchValue<String?>.unchanged();
    final patch_parserOptions = previous.parserOptions != next.parserOptions
        ? PatchValue<Object?>.set(next.parserOptions)
        : const PatchValue<Object?>.unchanged();
    final patch_transformationOptions =
        previous.transformationOptions != next.transformationOptions
        ? PatchValue<Object?>.set(next.transformationOptions)
        : const PatchValue<Object?>.unchanged();
    final patch_range = previous.range != next.range
        ? PatchValue<Range?>.set(next.range)
        : const PatchValue<Range?>.unchanged();
    final patch_filteringOptions =
        previous.filteringOptions != next.filteringOptions
        ? PatchValue<Object?>.set(next.filteringOptions)
        : const PatchValue<Object?>.unchanged();
    final patch_isRequired = previous.isRequired != next.isRequired
        ? PatchValue<bool?>.set(next.isRequired)
        : const PatchValue<bool?>.unchanged();
    final patch_cleaningOptions =
        previous.cleaningOptions != next.cleaningOptions
        ? PatchValue<CleaningOptions?>.set(next.cleaningOptions)
        : const PatchValue<CleaningOptions?>.unchanged();
    final patch_attachTo =
        !zorphyCollectionEquals(previous.attachTo, next.attachTo)
        ? PatchValue<List<String>?>.set(next.attachTo)
        : const PatchValue<List<String>?>.unchanged();
    final patch_mergeOutputs = previous.mergeOutputs != next.mergeOutputs
        ? PatchValue<bool?>.set(next.mergeOutputs)
        : const PatchValue<bool?>.unchanged();
    return ParserPatch(
      id: patch_id,
      parents: patch_parents,
      type: patch_type,
      selectors: patch_selectors,
      multiple: patch_multiple,
      isPrivate: patch_isPrivate,
      unwrapOutput: patch_unwrapOutput,
      hideFields: patch_hideFields,
      cleanerName: patch_cleanerName,
      parserOptions: patch_parserOptions,
      transformationOptions: patch_transformationOptions,
      range: patch_range,
      filteringOptions: patch_filteringOptions,
      isRequired: patch_isRequired,
      cleaningOptions: patch_cleaningOptions,
      attachTo: patch_attachTo,
      mergeOutputs: patch_mergeOutputs,
    );
  }

  static ZorphyBoundaryResult<ParserPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<List<String>>? parentsValue;
    if (ops != null && ops.containsKey('parents')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parents'],
        '$prefix/parents',
        violations,
      );
      parentsValue = (() {
        final parentsDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/parents',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return parentsDecoded == null
            ? null
            : PatchValue<List<String>>.set(parentsDecoded);
      })();
    }
    PatchValue<ParserType>? typeValue;
    if (ops != null && ops.containsKey('type')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['type'],
        '$prefix/type',
        violations,
      );
      typeValue = (() {
        final typeDecoded = ZorphyPatchWire.enumByName<ParserType>(
          ParserType.values,
          rawValue,
          '$prefix/type',
          violations,
          mode: mode,
        );
        return typeDecoded == null
            ? null
            : PatchValue<ParserType>.set(typeDecoded);
      })();
    }
    PatchValue<List<String>?>? selectorsValue;
    if (ops != null && ops.containsKey('selectors')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['selectors'],
        '$prefix/selectors',
        violations,
      );
      selectorsValue = (() {
        if (rawValue == null) return PatchValue<List<String>?>.set(null);
        final selectorsDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/selectors',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return selectorsDecoded == null
            ? null
            : PatchValue<List<String>?>.set(selectorsDecoded);
      })();
    }
    PatchValue<bool?>? multipleValue;
    if (ops != null && ops.containsKey('multiple')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['multiple'],
        '$prefix/multiple',
        violations,
      );
      multipleValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final multipleDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/multiple',
          violations,
        );
        return multipleDecoded == null
            ? null
            : PatchValue<bool?>.set(multipleDecoded);
      })();
    }
    PatchValue<bool?>? isPrivateValue;
    if (ops != null && ops.containsKey('isPrivate')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isPrivate'],
        '$prefix/isPrivate',
        violations,
      );
      isPrivateValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final isPrivateDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isPrivate',
          violations,
        );
        return isPrivateDecoded == null
            ? null
            : PatchValue<bool?>.set(isPrivateDecoded);
      })();
    }
    PatchValue<bool?>? unwrapOutputValue;
    if (ops != null && ops.containsKey('unwrapOutput')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['unwrapOutput'],
        '$prefix/unwrapOutput',
        violations,
      );
      unwrapOutputValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final unwrapOutputDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/unwrapOutput',
          violations,
        );
        return unwrapOutputDecoded == null
            ? null
            : PatchValue<bool?>.set(unwrapOutputDecoded);
      })();
    }
    PatchValue<bool?>? hideFieldsValue;
    if (ops != null && ops.containsKey('hideFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['hideFields'],
        '$prefix/hideFields',
        violations,
      );
      hideFieldsValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final hideFieldsDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/hideFields',
          violations,
        );
        return hideFieldsDecoded == null
            ? null
            : PatchValue<bool?>.set(hideFieldsDecoded);
      })();
    }
    PatchValue<String?>? cleanerNameValue;
    if (ops != null && ops.containsKey('cleanerName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['cleanerName'],
        '$prefix/cleanerName',
        violations,
      );
      cleanerNameValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final cleanerNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/cleanerName',
          violations,
        );
        return cleanerNameDecoded == null
            ? null
            : PatchValue<String?>.set(cleanerNameDecoded);
      })();
    }
    PatchValue<Object?>? parserOptionsValue;
    if (ops != null && ops.containsKey('parserOptions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parserOptions'],
        '$prefix/parserOptions',
        violations,
      );
      parserOptionsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final parserOptionsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/parserOptions',
          violations,
        );
        return parserOptionsDecoded == null
            ? null
            : PatchValue<Object?>.set(parserOptionsDecoded);
      })();
    }
    PatchValue<Object?>? transformationOptionsValue;
    if (ops != null && ops.containsKey('transformationOptions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['transformationOptions'],
        '$prefix/transformationOptions',
        violations,
      );
      transformationOptionsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final transformationOptionsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/transformationOptions',
          violations,
        );
        return transformationOptionsDecoded == null
            ? null
            : PatchValue<Object?>.set(transformationOptionsDecoded);
      })();
    }
    PatchValue<Range?>? rangeValue;
    if (ops != null && ops.containsKey('range')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['range'],
        '$prefix/range',
        violations,
      );
      rangeValue = (() {
        if (rawValue == null) return PatchValue<Range?>.set(null);
        final rangeDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/range',
            violations,
          );
          return map == null
              ? null
              : Range.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Range?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/range'),
                  );
                  return null;
                });
        })();
        return rangeDecoded == null
            ? null
            : PatchValue<Range?>.set(rangeDecoded);
      })();
    }
    PatchValue<Object?>? filteringOptionsValue;
    if (ops != null && ops.containsKey('filteringOptions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['filteringOptions'],
        '$prefix/filteringOptions',
        violations,
      );
      filteringOptionsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final filteringOptionsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/filteringOptions',
          violations,
        );
        return filteringOptionsDecoded == null
            ? null
            : PatchValue<Object?>.set(filteringOptionsDecoded);
      })();
    }
    PatchValue<bool?>? isRequiredValue;
    if (ops != null && ops.containsKey('isRequired')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isRequired'],
        '$prefix/isRequired',
        violations,
      );
      isRequiredValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final isRequiredDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isRequired',
          violations,
        );
        return isRequiredDecoded == null
            ? null
            : PatchValue<bool?>.set(isRequiredDecoded);
      })();
    }
    PatchValue<CleaningOptions?>? cleaningOptionsValue;
    if (ops != null && ops.containsKey('cleaningOptions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['cleaningOptions'],
        '$prefix/cleaningOptions',
        violations,
      );
      cleaningOptionsValue = (() {
        if (rawValue == null) return PatchValue<CleaningOptions?>.set(null);
        final cleaningOptionsDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/cleaningOptions',
            violations,
          );
          return map == null
              ? null
              : CleaningOptions.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<CleaningOptions?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/cleaningOptions',
                    ),
                  );
                  return null;
                });
        })();
        return cleaningOptionsDecoded == null
            ? null
            : PatchValue<CleaningOptions?>.set(cleaningOptionsDecoded);
      })();
    }
    PatchValue<List<String>?>? attachToValue;
    if (ops != null && ops.containsKey('attachTo')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['attachTo'],
        '$prefix/attachTo',
        violations,
      );
      attachToValue = (() {
        if (rawValue == null) return PatchValue<List<String>?>.set(null);
        final attachToDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/attachTo',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return attachToDecoded == null
            ? null
            : PatchValue<List<String>?>.set(attachToDecoded);
      })();
    }
    PatchValue<bool?>? mergeOutputsValue;
    if (ops != null && ops.containsKey('mergeOutputs')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['mergeOutputs'],
        '$prefix/mergeOutputs',
        violations,
      );
      mergeOutputsValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final mergeOutputsDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/mergeOutputs',
          violations,
        );
        return mergeOutputsDecoded == null
            ? null
            : PatchValue<bool?>.set(mergeOutputsDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ParserPatch>(
        targetType: 'ParserPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ParserPatch>(
      ParserPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        parents: parentsValue ?? const PatchValue<List<String>>.unchanged(),
        type: typeValue ?? const PatchValue<ParserType>.unchanged(),
        selectors:
            selectorsValue ?? const PatchValue<List<String>?>.unchanged(),
        multiple: multipleValue ?? const PatchValue<bool?>.unchanged(),
        isPrivate: isPrivateValue ?? const PatchValue<bool?>.unchanged(),
        unwrapOutput: unwrapOutputValue ?? const PatchValue<bool?>.unchanged(),
        hideFields: hideFieldsValue ?? const PatchValue<bool?>.unchanged(),
        cleanerName: cleanerNameValue ?? const PatchValue<String?>.unchanged(),
        parserOptions:
            parserOptionsValue ?? const PatchValue<Object?>.unchanged(),
        transformationOptions:
            transformationOptionsValue ?? const PatchValue<Object?>.unchanged(),
        range: rangeValue ?? const PatchValue<Range?>.unchanged(),
        filteringOptions:
            filteringOptionsValue ?? const PatchValue<Object?>.unchanged(),
        isRequired: isRequiredValue ?? const PatchValue<bool?>.unchanged(),
        cleaningOptions:
            cleaningOptionsValue ??
            const PatchValue<CleaningOptions?>.unchanged(),
        attachTo: attachToValue ?? const PatchValue<List<String>?>.unchanged(),
        mergeOutputs: mergeOutputsValue ?? const PatchValue<bool?>.unchanged(),
      ),
    );
  }
}

class ParserMockData {
  ParserMockData._();

  static Parser single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ParserMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Parser.fromTrusted(
      id: 'id-${seed}',
      parents: ['parents-${seed}'],
      type: ParserType.values[seed % ParserType.values.length],
      selectors: ['selectors-${seed}'],
      multiple: seed.isEven,
      isPrivate: (seed + 721) % 2 == 0,
      unwrapOutput: seed.isEven,
      hideFields: (seed + 139) % 2 == 0,
      cleanerName: 'cleanername-${seed}',
      range: RangeMockData.maybeSingle(seed: seed, depth: depth + 1),
      isRequired: (seed + 913) % 2 == 0,
      cleaningOptions: CleaningOptionsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      attachTo: ['attachto-${seed}'],
      mergeOutputs: seed.isEven,
    );
  }

  static Parser? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Parser> list({int count = 10}) {
    return List<Parser>.generate(count, (index) => single(seed: index));
  }

  static ParserPatch samplePatch() {
    var patch = ParserPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withParents(['parents-${0}']);
    patch = patch.withType(ParserType.values[0 % ParserType.values.length]);
    patch = patch.withSelectors(['selectors-${0}']);
    patch = patch.withMultiple(0.isEven);
    patch = patch.withIsPrivate((0 + 721) % 2 == 0);
    patch = patch.withUnwrapOutput(0.isEven);
    patch = patch.withHideFields((0 + 139) % 2 == 0);
    patch = patch.withCleanerName('cleanername-${0}');
    patch = patch.withIsRequired((0 + 913) % 2 == 0);
    patch = patch.withAttachTo(['attachto-${0}']);
    patch = patch.withMergeOutputs(0.isEven);
    return patch;
  }
}

class ParserWireFixtures {
  ParserWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ParserMockData.single(seed: seed).toWire();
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

/// Typed lenses over [Parser] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Parser.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ParserLenses {
  const ParserLenses();

  ZorphyLens<Parser, String> get id => const ZorphyLens<Parser, String>(
    path: Parser.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Parser root) => root.id;

  static Parser _setId(Parser root, String value) => root.copyWith(id: value);

  ZorphyLens<Parser, List<String>> get parents =>
      const ZorphyLens<Parser, List<String>>(
        path: Parser.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static List<String> _getParents(Parser root) => root.parents;

  static Parser _setParents(Parser root, List<String> value) =>
      root.copyWith(parents: value);

  ZorphyLens<Parser, ParserType> get type =>
      const ZorphyLens<Parser, ParserType>(
        path: Parser.typePointer,
        get: _getType,
        set: _setType,
      );

  static ParserType _getType(Parser root) => root.type;

  static Parser _setType(Parser root, ParserType value) =>
      root.copyWith(type: value);

  ZorphyLens<Parser, List<String>?> get selectors =>
      const ZorphyLens<Parser, List<String>?>(
        path: Parser.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static List<String>? _getSelectors(Parser root) => root.selectors;

  static Parser _setSelectors(Parser root, List<String>? value) =>
      root.copyWith(selectors: value);

  ZorphyLens<Parser, bool?> get multiple => const ZorphyLens<Parser, bool?>(
    path: Parser.multiplePointer,
    get: _getMultiple,
    set: _setMultiple,
  );

  static bool? _getMultiple(Parser root) => root.multiple;

  static Parser _setMultiple(Parser root, bool? value) =>
      root.copyWith(multiple: value);

  ZorphyLens<Parser, bool?> get isPrivate => const ZorphyLens<Parser, bool?>(
    path: Parser.isPrivatePointer,
    get: _getIsPrivate,
    set: _setIsPrivate,
  );

  static bool? _getIsPrivate(Parser root) => root.isPrivate;

  static Parser _setIsPrivate(Parser root, bool? value) =>
      root.copyWith(isPrivate: value);

  ZorphyLens<Parser, bool?> get unwrapOutput => const ZorphyLens<Parser, bool?>(
    path: Parser.unwrapOutputPointer,
    get: _getUnwrapOutput,
    set: _setUnwrapOutput,
  );

  static bool? _getUnwrapOutput(Parser root) => root.unwrapOutput;

  static Parser _setUnwrapOutput(Parser root, bool? value) =>
      root.copyWith(unwrapOutput: value);

  ZorphyLens<Parser, bool?> get hideFields => const ZorphyLens<Parser, bool?>(
    path: Parser.hideFieldsPointer,
    get: _getHideFields,
    set: _setHideFields,
  );

  static bool? _getHideFields(Parser root) => root.hideFields;

  static Parser _setHideFields(Parser root, bool? value) =>
      root.copyWith(hideFields: value);

  ZorphyLens<Parser, String?> get cleanerName =>
      const ZorphyLens<Parser, String?>(
        path: Parser.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(Parser root) => root.cleanerName;

  static Parser _setCleanerName(Parser root, String? value) =>
      root.copyWith(cleanerName: value);

  ZorphyLens<Parser, Object?> get parserOptions =>
      const ZorphyLens<Parser, Object?>(
        path: Parser.parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static Object? _getParserOptions(Parser root) => root.parserOptions;

  static Parser _setParserOptions(Parser root, Object? value) =>
      root.copyWith(parserOptions: value);

  ZorphyLens<Parser, Object?> get transformationOptions =>
      const ZorphyLens<Parser, Object?>(
        path: Parser.transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static Object? _getTransformationOptions(Parser root) =>
      root.transformationOptions;

  static Parser _setTransformationOptions(Parser root, Object? value) =>
      root.copyWith(transformationOptions: value);

  ZorphyLens<Parser, Range?> get range => const ZorphyLens<Parser, Range?>(
    path: Parser.rangePointer,
    get: _getRange,
    set: _setRange,
  );

  static Range? _getRange(Parser root) => root.range;

  static Parser _setRange(Parser root, Range? value) =>
      root.copyWith(range: value);

  ZorphyLens<Parser, Object?> get filteringOptions =>
      const ZorphyLens<Parser, Object?>(
        path: Parser.filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static Object? _getFilteringOptions(Parser root) => root.filteringOptions;

  static Parser _setFilteringOptions(Parser root, Object? value) =>
      root.copyWith(filteringOptions: value);

  ZorphyLens<Parser, bool?> get isRequired => const ZorphyLens<Parser, bool?>(
    path: Parser.isRequiredPointer,
    get: _getIsRequired,
    set: _setIsRequired,
  );

  static bool? _getIsRequired(Parser root) => root.isRequired;

  static Parser _setIsRequired(Parser root, bool? value) =>
      root.copyWith(isRequired: value);

  ZorphyLens<Parser, CleaningOptions?> get cleaningOptions =>
      const ZorphyLens<Parser, CleaningOptions?>(
        path: Parser.cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static CleaningOptions? _getCleaningOptions(Parser root) =>
      root.cleaningOptions;

  static Parser _setCleaningOptions(Parser root, CleaningOptions? value) =>
      root.copyWith(cleaningOptions: value);

  ZorphyLens<Parser, List<String>?> get attachTo =>
      const ZorphyLens<Parser, List<String>?>(
        path: Parser.attachToPointer,
        get: _getAttachTo,
        set: _setAttachTo,
      );

  static List<String>? _getAttachTo(Parser root) => root.attachTo;

  static Parser _setAttachTo(Parser root, List<String>? value) =>
      root.copyWith(attachTo: value);

  ZorphyLens<Parser, bool?> get mergeOutputs => const ZorphyLens<Parser, bool?>(
    path: Parser.mergeOutputsPointer,
    get: _getMergeOutputs,
    set: _setMergeOutputs,
  );

  static bool? _getMergeOutputs(Parser root) => root.mergeOutputs;

  static Parser _setMergeOutputs(Parser root, bool? value) =>
      root.copyWith(mergeOutputs: value);
}

/// Typed field descriptors over [Parser] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ParserFields.all`.
abstract final class ParserFields {
  static const ZorphyField<Parser, String> id = ZorphyField<Parser, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Parser.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Parser, List<String>> parents =
      ZorphyField<Parser, List<String>>(
        name: 'parents',
        jsonKey: 'parents',
        pointer: Parser.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static const ZorphyField<Parser, ParserType> type =
      ZorphyField<Parser, ParserType>(
        name: 'type',
        jsonKey: 'type',
        pointer: Parser.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<Parser, List<String>?> selectors =
      ZorphyField<Parser, List<String>?>(
        name: 'selectors',
        jsonKey: 'selectors',
        pointer: Parser.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static const ZorphyField<Parser, bool?> multiple = ZorphyField<Parser, bool?>(
    name: 'multiple',
    jsonKey: 'multiple',
    pointer: Parser.multiplePointer,
    get: _getMultiple,
    set: _setMultiple,
  );

  static const ZorphyField<Parser, bool?> isPrivate =
      ZorphyField<Parser, bool?>(
        name: 'isPrivate',
        jsonKey: 'isPrivate',
        pointer: Parser.isPrivatePointer,
        get: _getIsPrivate,
        set: _setIsPrivate,
      );

  static const ZorphyField<Parser, bool?> unwrapOutput =
      ZorphyField<Parser, bool?>(
        name: 'unwrapOutput',
        jsonKey: 'unwrapOutput',
        pointer: Parser.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static const ZorphyField<Parser, bool?> hideFields =
      ZorphyField<Parser, bool?>(
        name: 'hideFields',
        jsonKey: 'hideFields',
        pointer: Parser.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static const ZorphyField<Parser, String?> cleanerName =
      ZorphyField<Parser, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: Parser.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static const ZorphyField<Parser, Object?> parserOptions =
      ZorphyField<Parser, Object?>(
        name: 'parserOptions',
        jsonKey: 'parserOptions',
        pointer: Parser.parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static const ZorphyField<Parser, Object?> transformationOptions =
      ZorphyField<Parser, Object?>(
        name: 'transformationOptions',
        jsonKey: 'transformationOptions',
        pointer: Parser.transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static const ZorphyField<Parser, Range?> range = ZorphyField<Parser, Range?>(
    name: 'range',
    jsonKey: 'range',
    pointer: Parser.rangePointer,
    get: _getRange,
    set: _setRange,
  );

  static const ZorphyField<Parser, Object?> filteringOptions =
      ZorphyField<Parser, Object?>(
        name: 'filteringOptions',
        jsonKey: 'filteringOptions',
        pointer: Parser.filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static const ZorphyField<Parser, bool?> isRequired =
      ZorphyField<Parser, bool?>(
        name: 'isRequired',
        jsonKey: 'isRequired',
        pointer: Parser.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static const ZorphyField<Parser, CleaningOptions?> cleaningOptions =
      ZorphyField<Parser, CleaningOptions?>(
        name: 'cleaningOptions',
        jsonKey: 'cleaningOptions',
        pointer: Parser.cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static const ZorphyField<Parser, List<String>?> attachTo =
      ZorphyField<Parser, List<String>?>(
        name: 'attachTo',
        jsonKey: 'attachTo',
        pointer: Parser.attachToPointer,
        get: _getAttachTo,
        set: _setAttachTo,
      );

  static const ZorphyField<Parser, bool?> mergeOutputs =
      ZorphyField<Parser, bool?>(
        name: 'mergeOutputs',
        jsonKey: 'mergeOutputs',
        pointer: Parser.mergeOutputsPointer,
        get: _getMergeOutputs,
        set: _setMergeOutputs,
      );

  static final List<ZorphyField<Parser, Object?>> all = List.unmodifiable([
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

  static String _getId(Parser root) => root.id;

  static Parser _setId(Parser root, String value) => root.copyWith(id: value);

  static List<String> _getParents(Parser root) => root.parents;

  static Parser _setParents(Parser root, List<String> value) =>
      root.copyWith(parents: value);

  static ParserType _getType(Parser root) => root.type;

  static Parser _setType(Parser root, ParserType value) =>
      root.copyWith(type: value);

  static List<String>? _getSelectors(Parser root) => root.selectors;

  static Parser _setSelectors(Parser root, List<String>? value) =>
      root.copyWith(selectors: value);

  static bool? _getMultiple(Parser root) => root.multiple;

  static Parser _setMultiple(Parser root, bool? value) =>
      root.copyWith(multiple: value);

  static bool? _getIsPrivate(Parser root) => root.isPrivate;

  static Parser _setIsPrivate(Parser root, bool? value) =>
      root.copyWith(isPrivate: value);

  static bool? _getUnwrapOutput(Parser root) => root.unwrapOutput;

  static Parser _setUnwrapOutput(Parser root, bool? value) =>
      root.copyWith(unwrapOutput: value);

  static bool? _getHideFields(Parser root) => root.hideFields;

  static Parser _setHideFields(Parser root, bool? value) =>
      root.copyWith(hideFields: value);

  static String? _getCleanerName(Parser root) => root.cleanerName;

  static Parser _setCleanerName(Parser root, String? value) =>
      root.copyWith(cleanerName: value);

  static Object? _getParserOptions(Parser root) => root.parserOptions;

  static Parser _setParserOptions(Parser root, Object? value) =>
      root.copyWith(parserOptions: value);

  static Object? _getTransformationOptions(Parser root) =>
      root.transformationOptions;

  static Parser _setTransformationOptions(Parser root, Object? value) =>
      root.copyWith(transformationOptions: value);

  static Range? _getRange(Parser root) => root.range;

  static Parser _setRange(Parser root, Range? value) =>
      root.copyWith(range: value);

  static Object? _getFilteringOptions(Parser root) => root.filteringOptions;

  static Parser _setFilteringOptions(Parser root, Object? value) =>
      root.copyWith(filteringOptions: value);

  static bool? _getIsRequired(Parser root) => root.isRequired;

  static Parser _setIsRequired(Parser root, bool? value) =>
      root.copyWith(isRequired: value);

  static CleaningOptions? _getCleaningOptions(Parser root) =>
      root.cleaningOptions;

  static Parser _setCleaningOptions(Parser root, CleaningOptions? value) =>
      root.copyWith(cleaningOptions: value);

  static List<String>? _getAttachTo(Parser root) => root.attachTo;

  static Parser _setAttachTo(Parser root, List<String>? value) =>
      root.copyWith(attachTo: value);

  static bool? _getMergeOutputs(Parser root) => root.mergeOutputs;

  static Parser _setMergeOutputs(Parser root, bool? value) =>
      root.copyWith(mergeOutputs: value);
}

/// The reflection-free descriptor for [Parser] (issue #251).
final class _ParserDescriptor
    implements
        ZorphySingleKeyDescriptor<Parser>,
        ZorphyPatchWireDecodable<Parser>,
        ZorphyKeyMapDigestible<Parser>,
        ZorphySingleKeyDigestible<Parser> {
  const _ParserDescriptor._();

  static final List<ZorphyDescriptorField<Parser, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Parser, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'parents',
      (entity) => entity.parents,
      (entity, value) => entity.copyWith(parents: value as List<String>),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as ParserType),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'selectors',
      (entity) => entity.selectors,
      (entity, value) => entity.copyWith(selectors: value as List<String>?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'isPrivate',
      (entity) => entity.isPrivate,
      (entity, value) => entity.copyWith(isPrivate: value as bool?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'unwrapOutput',
      (entity) => entity.unwrapOutput,
      (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'hideFields',
      (entity) => entity.hideFields,
      (entity, value) => entity.copyWith(hideFields: value as bool?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'parserOptions',
      (entity) => entity.parserOptions,
      (entity, value) => entity.copyWith(parserOptions: value),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'transformationOptions',
      (entity) => entity.transformationOptions,
      (entity, value) => entity.copyWith(transformationOptions: value),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'range',
      (entity) => entity.range,
      (entity, value) => entity.copyWith(range: value as Range?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'filteringOptions',
      (entity) => entity.filteringOptions,
      (entity, value) => entity.copyWith(filteringOptions: value),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'isRequired',
      (entity) => entity.isRequired,
      (entity, value) => entity.copyWith(isRequired: value as bool?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'cleaningOptions',
      (entity) => entity.cleaningOptions,
      (entity, value) =>
          entity.copyWith(cleaningOptions: value as CleaningOptions?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'attachTo',
      (entity) => entity.attachTo,
      (entity, value) => entity.copyWith(attachTo: value as List<String>?),
    )),
    (ZorphyDescriptorField<Parser, Object?>(
      'mergeOutputs',
      (entity) => entity.mergeOutputs,
      (entity, value) => entity.copyWith(mergeOutputs: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Parser.idPointer,
    Parser.parentsPointer,
    Parser.typePointer,
    Parser.selectorsPointer,
    Parser.multiplePointer,
    Parser.isPrivatePointer,
    Parser.unwrapOutputPointer,
    Parser.hideFieldsPointer,
    Parser.cleanerNamePointer,
    Parser.parserOptionsPointer,
    Parser.transformationOptionsPointer,
    Parser.rangePointer,
    Parser.filteringOptionsPointer,
    Parser.isRequiredPointer,
    Parser.cleaningOptionsPointer,
    Parser.attachToPointer,
    Parser.mergeOutputsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Parser.idPointer,
    Parser.parentsPointer,
    Parser.typePointer,
    Parser.selectorsPointer,
    Parser.multiplePointer,
    Parser.isPrivatePointer,
    Parser.unwrapOutputPointer,
    Parser.hideFieldsPointer,
    Parser.cleanerNamePointer,
    Parser.parserOptionsPointer,
    Parser.transformationOptionsPointer,
    Parser.rangePointer,
    Parser.filteringOptionsPointer,
    Parser.isRequiredPointer,
    Parser.cleaningOptionsPointer,
    Parser.attachToPointer,
    Parser.mergeOutputsPointer,
  ];

  String get typeName {
    return 'Parser';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Parser, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Parser, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Parser, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Parser entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Parser entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Parser',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Parser entity) {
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

  Object? keyComponent(Parser entity, String field) {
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
          path: Parser.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Parser',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Parser, Object?>> get fields {
    return [
      ZorphyDescriptorField<Parser, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'parents',
        (entity) => entity.parents,
        (entity, value) => entity.copyWith(parents: value as List<String>),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as ParserType),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'selectors',
        (entity) => entity.selectors,
        (entity, value) => entity.copyWith(selectors: value as List<String>?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'isPrivate',
        (entity) => entity.isPrivate,
        (entity, value) => entity.copyWith(isPrivate: value as bool?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'unwrapOutput',
        (entity) => entity.unwrapOutput,
        (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'hideFields',
        (entity) => entity.hideFields,
        (entity, value) => entity.copyWith(hideFields: value as bool?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'parserOptions',
        (entity) => entity.parserOptions,
        (entity, value) => entity.copyWith(parserOptions: value),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'transformationOptions',
        (entity) => entity.transformationOptions,
        (entity, value) => entity.copyWith(transformationOptions: value),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'range',
        (entity) => entity.range,
        (entity, value) => entity.copyWith(range: value as Range?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'filteringOptions',
        (entity) => entity.filteringOptions,
        (entity, value) => entity.copyWith(filteringOptions: value),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'isRequired',
        (entity) => entity.isRequired,
        (entity, value) => entity.copyWith(isRequired: value as bool?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'cleaningOptions',
        (entity) => entity.cleaningOptions,
        (entity, value) =>
            entity.copyWith(cleaningOptions: value as CleaningOptions?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'attachTo',
        (entity) => entity.attachTo,
        (entity, value) => entity.copyWith(attachTo: value as List<String>?),
      ),
      ZorphyDescriptorField<Parser, Object?>(
        'mergeOutputs',
        (entity) => entity.mergeOutputs,
        (entity, value) => entity.copyWith(mergeOutputs: value as bool?),
      ),
    ];
  }

  List<ZorphyIndex<Parser>> get indexes {
    return const <ZorphyIndex<Parser>>[];
  }

  ZorphyPatch<Parser> diff(Parser previous, Parser next) {
    return ParserPatch.diff(previous, next);
  }

  Parser applyPatch(Parser entity, ZorphyPatch<Parser> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Parser entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Parser> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Parser.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Parser>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ParserPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Parser>>>(
          (value) => BoundaryOk<ZorphyPatch<Parser>>(value),
          (error) => BoundaryErr<ZorphyPatch<Parser>>(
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

  Object principalKeyOf(Parser entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Parser, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Parser> a, ZorphyPatch<Parser> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Parser> composePatches(
    ZorphyPatch<Parser> base,
    ZorphyPatch<Parser> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Parser, Object?>? _descriptorByPointer(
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
