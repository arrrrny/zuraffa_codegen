// dart format width=80
part of 'di_bootstrap_specs.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class DurableUseCaseBindingSpec
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const DurableUseCaseBindingSpec({
    required this.useCaseName,
    required this.fieldName,
    required this.importUri,
    this.constructorArgs = const <String, String>{},
  });

  DurableUseCaseBindingSpec.fromTrusted({
    required this.useCaseName,
    required this.fieldName,
    required this.importUri,
    Map<String, String> constructorArgs = const <String, String>{},
  }) : constructorArgs = Map<String, String>.unmodifiable(constructorArgs);

  final String useCaseName;

  final String fieldName;

  final String importUri;

  final Map<String, String> constructorArgs;

  static const DurableUseCaseBindingSpecLenses lenses =
      DurableUseCaseBindingSpecLenses();

  static const ZorphyValueDescriptor<DurableUseCaseBindingSpec> descriptor =
      _DurableUseCaseBindingSpecDescriptor._();

  static const String useCaseNamePointer = '/useCaseName';

  static const String fieldNamePointer = '/fieldName';

  static const String importUriPointer = '/importUri';

  static const String constructorArgsPointer = '/constructorArgs';

  DurableUseCaseBindingSpecCopyWith get copyWith =>
      _DurableUseCaseBindingSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DurableUseCaseBindingSpec &&
        this.useCaseName == other.useCaseName &&
        this.fieldName == other.fieldName &&
        this.importUri == other.importUri &&
        ZorphyCollections.equals(this.constructorArgs, other.constructorArgs);
  }

  @override
  int get hashCode => Object.hashAll([
    useCaseName,
    fieldName,
    importUri,
    ZorphyCollections.hash(constructorArgs),
  ]);

  @override
  String toString() =>
      'DurableUseCaseBindingSpec(useCaseName: ${useCaseName}, fieldName: ${fieldName}, importUri: ${importUri}, constructorArgs: ${constructorArgs})';

  static ZorphyBoundaryResult<DurableUseCaseBindingSpec> fromWire(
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
      return BoundaryErr<DurableUseCaseBindingSpec>(
        targetType: 'DurableUseCaseBindingSpec',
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
          'useCaseName',
          'fieldName',
          'importUri',
          'constructorArgs',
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
    final Object? raw_useCaseName = rawMap['useCaseName'];
    final String? _useCaseName = _boundaryAs<String>(
      raw_useCaseName,
      useCaseNamePointer,
      violations,
    );
    final Object? raw_fieldName = rawMap['fieldName'];
    final String? _fieldName = _boundaryAs<String>(
      raw_fieldName,
      fieldNamePointer,
      violations,
    );
    final Object? raw_importUri = rawMap['importUri'];
    final String? _importUri = _boundaryAs<String>(
      raw_importUri,
      importUriPointer,
      violations,
    );
    final Object? raw_constructorArgs = rawMap['constructorArgs'];
    Map<String, String>? _constructorArgs;
    if (rawMap.containsKey('constructorArgs')) {
      final map_constructorArgs = _boundaryObject(
        raw_constructorArgs,
        constructorArgsPointer,
        violations,
      );
      if (map_constructorArgs != null) {
        final decoded_constructorArgs = <String, String>{};
        for (final entry in map_constructorArgs.entries) {
          final path_constructorArgs =
              constructorArgsPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          final element_constructorArgs = _boundaryAs<String>(
            map_constructorArgs[entry.key],
            path_constructorArgs,
            violations,
          );
          if (element_constructorArgs != null) {
            decoded_constructorArgs[entry.key] = element_constructorArgs;
          }
        }
        _constructorArgs = decoded_constructorArgs;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DurableUseCaseBindingSpec>(
        targetType: 'DurableUseCaseBindingSpec',
        violations: violations,
      );
    }
    return BoundaryOk<DurableUseCaseBindingSpec>(
      DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: _useCaseName!,
        fieldName: _fieldName!,
        importUri: _importUri!,
        constructorArgs: rawMap.containsKey('constructorArgs')
            ? _constructorArgs!
            : _zorphyDefault_constructorArgs(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DurableUseCaseBindingSpec',
      );
    }
    final map = <String, Object?>{};
    map['useCaseName'] = this.useCaseName;
    map['fieldName'] = this.fieldName;
    map['importUri'] = this.importUri;
    map['constructorArgs'] = this.constructorArgs;
    return map;
  }

  static Map<String, String> _zorphyDefault_constructorArgs() {
    return const <String, String>{};
  }

  static ZorphyBoundaryResult<DurableUseCaseBindingSpec> fromJson(
    Map<String, dynamic> json,
  ) {
    return DurableUseCaseBindingSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DurableUseCaseBindingSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DurableUseCaseBindingSpec, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      useCaseNamePointer => ZorphyLens<DurableUseCaseBindingSpec, Object?>(
        path: useCaseNamePointer,
        get: (root) => root.useCaseName,
        set: (root, value) => root.copyWith(useCaseName: value as String),
      ),
      fieldNamePointer => ZorphyLens<DurableUseCaseBindingSpec, Object?>(
        path: fieldNamePointer,
        get: (root) => root.fieldName,
        set: (root, value) => root.copyWith(fieldName: value as String),
      ),
      importUriPointer => ZorphyLens<DurableUseCaseBindingSpec, Object?>(
        path: importUriPointer,
        get: (root) => root.importUri,
        set: (root, value) => root.copyWith(importUri: value as String),
      ),
      constructorArgsPointer => ZorphyLens<DurableUseCaseBindingSpec, Object?>(
        path: constructorArgsPointer,
        get: (root) => root.constructorArgs,
        set: (root, value) =>
            root.copyWith(constructorArgs: value as Map<String, String>),
      ),
      _ => null,
    };
  }
}

abstract interface class DurableUseCaseBindingSpecCopyWith {
  DurableUseCaseBindingSpec call({
    String? useCaseName,
    String? fieldName,
    String? importUri,
    Map<String, String>? constructorArgs,
  });
}

final class _DurableUseCaseBindingSpecCopyWith
    implements DurableUseCaseBindingSpecCopyWith {
  const _DurableUseCaseBindingSpecCopyWith(this._value);

  final DurableUseCaseBindingSpec _value;

  @override
  DurableUseCaseBindingSpec call({
    Object? useCaseName,
    Object? fieldName,
    Object? importUri,
    Object? constructorArgs,
  }) {
    _value;
    return DurableUseCaseBindingSpec.fromTrusted(
      useCaseName: useCaseName == null
          ? _value.useCaseName
          : useCaseName as String,
      fieldName: fieldName == null ? _value.fieldName : fieldName as String,
      importUri: importUri == null ? _value.importUri : importUri as String,
      constructorArgs: constructorArgs == null
          ? _value.constructorArgs
          : constructorArgs as Map<String, String>,
    );
  }
}

class DurableUseCaseBindingSpecMockData {
  DurableUseCaseBindingSpecMockData._();

  static DurableUseCaseBindingSpec single({int seed = 0, int depth = 0}) {
    return DurableUseCaseBindingSpec.fromTrusted(
      useCaseName: 'usecasename-${seed}',
      fieldName: 'fieldname-${seed}',
      importUri: 'importuri-${seed}',
      constructorArgs: {'constructorargs-${seed}': 'constructorargs-${seed}'},
    );
  }

  static DurableUseCaseBindingSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DurableUseCaseBindingSpec> list({int count = 10}) {
    return List<DurableUseCaseBindingSpec>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DurableUseCaseBindingSpecWireFixtures {
  DurableUseCaseBindingSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DurableUseCaseBindingSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('useCaseName'));
    maps.add(Map<String, Object?>.of(base)..['useCaseName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('fieldName'));
    maps.add(Map<String, Object?>.of(base)..['fieldName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('importUri'));
    maps.add(Map<String, Object?>.of(base)..['importUri'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['constructorArgs'] = 'not-a-map');
    return maps;
  }
}

final class SupervisedIntentBindingSpec
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SupervisedIntentBindingSpec({
    required this.intentName,
    required this.intentType,
    required this.outputType,
    required this.useCaseParamName,
    required this.useCaseType,
    this.importUris = const <String>[],
  });

  SupervisedIntentBindingSpec.fromTrusted({
    required this.intentName,
    required this.intentType,
    required this.outputType,
    required this.useCaseParamName,
    required this.useCaseType,
    List<String> importUris = const <String>[],
  }) : importUris = List<String>.unmodifiable(importUris);

  final String intentName;

  final String intentType;

  final String outputType;

  final String useCaseParamName;

  final String useCaseType;

  final List<String> importUris;

  static const SupervisedIntentBindingSpecLenses lenses =
      SupervisedIntentBindingSpecLenses();

  static const ZorphyValueDescriptor<SupervisedIntentBindingSpec> descriptor =
      _SupervisedIntentBindingSpecDescriptor._();

  static const String intentNamePointer = '/intentName';

  static const String intentTypePointer = '/intentType';

  static const String outputTypePointer = '/outputType';

  static const String useCaseParamNamePointer = '/useCaseParamName';

  static const String useCaseTypePointer = '/useCaseType';

  static const String importUrisPointer = '/importUris';

  SupervisedIntentBindingSpecCopyWith get copyWith =>
      _SupervisedIntentBindingSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupervisedIntentBindingSpec &&
        this.intentName == other.intentName &&
        this.intentType == other.intentType &&
        this.outputType == other.outputType &&
        this.useCaseParamName == other.useCaseParamName &&
        this.useCaseType == other.useCaseType &&
        ZorphyCollections.equals(this.importUris, other.importUris);
  }

  @override
  int get hashCode => Object.hashAll([
    intentName,
    intentType,
    outputType,
    useCaseParamName,
    useCaseType,
    ZorphyCollections.hash(importUris),
  ]);

  @override
  String toString() =>
      'SupervisedIntentBindingSpec(intentName: ${intentName}, intentType: ${intentType}, outputType: ${outputType}, useCaseParamName: ${useCaseParamName}, useCaseType: ${useCaseType}, importUris: ${importUris})';

  static ZorphyBoundaryResult<SupervisedIntentBindingSpec> fromWire(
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
      return BoundaryErr<SupervisedIntentBindingSpec>(
        targetType: 'SupervisedIntentBindingSpec',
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
          'intentName',
          'intentType',
          'outputType',
          'useCaseParamName',
          'useCaseType',
          'importUris',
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
    final Object? raw_intentName = rawMap['intentName'];
    final String? _intentName = _boundaryAs<String>(
      raw_intentName,
      intentNamePointer,
      violations,
    );
    final Object? raw_intentType = rawMap['intentType'];
    final String? _intentType = _boundaryAs<String>(
      raw_intentType,
      intentTypePointer,
      violations,
    );
    final Object? raw_outputType = rawMap['outputType'];
    final String? _outputType = _boundaryAs<String>(
      raw_outputType,
      outputTypePointer,
      violations,
    );
    final Object? raw_useCaseParamName = rawMap['useCaseParamName'];
    final String? _useCaseParamName = _boundaryAs<String>(
      raw_useCaseParamName,
      useCaseParamNamePointer,
      violations,
    );
    final Object? raw_useCaseType = rawMap['useCaseType'];
    final String? _useCaseType = _boundaryAs<String>(
      raw_useCaseType,
      useCaseTypePointer,
      violations,
    );
    final Object? raw_importUris = rawMap['importUris'];
    List<String>? _importUris;
    if (rawMap.containsKey('importUris')) {
      final list_importUris = _boundaryList(
        raw_importUris,
        importUrisPointer,
        violations,
      );
      if (list_importUris != null) {
        final decoded_importUris = <String>[];
        for (var i = 0; i < list_importUris.length; i++) {
          final path_importUris = importUrisPointer + '[$i]';
          final element_importUris = _boundaryAs<String>(
            list_importUris[i],
            path_importUris,
            violations,
          );
          if (element_importUris != null) {
            decoded_importUris.add(element_importUris);
          }
        }
        _importUris = decoded_importUris;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SupervisedIntentBindingSpec>(
        targetType: 'SupervisedIntentBindingSpec',
        violations: violations,
      );
    }
    return BoundaryOk<SupervisedIntentBindingSpec>(
      SupervisedIntentBindingSpec.fromTrusted(
        intentName: _intentName!,
        intentType: _intentType!,
        outputType: _outputType!,
        useCaseParamName: _useCaseParamName!,
        useCaseType: _useCaseType!,
        importUris: rawMap.containsKey('importUris')
            ? _importUris!
            : _zorphyDefault_importUris(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SupervisedIntentBindingSpec',
      );
    }
    final map = <String, Object?>{};
    map['intentName'] = this.intentName;
    map['intentType'] = this.intentType;
    map['outputType'] = this.outputType;
    map['useCaseParamName'] = this.useCaseParamName;
    map['useCaseType'] = this.useCaseType;
    map['importUris'] = this.importUris;
    return map;
  }

  static List<String> _zorphyDefault_importUris() {
    return const <String>[];
  }

  static ZorphyBoundaryResult<SupervisedIntentBindingSpec> fromJson(
    Map<String, dynamic> json,
  ) {
    return SupervisedIntentBindingSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SupervisedIntentBindingSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SupervisedIntentBindingSpec, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      intentNamePointer => ZorphyLens<SupervisedIntentBindingSpec, Object?>(
        path: intentNamePointer,
        get: (root) => root.intentName,
        set: (root, value) => root.copyWith(intentName: value as String),
      ),
      intentTypePointer => ZorphyLens<SupervisedIntentBindingSpec, Object?>(
        path: intentTypePointer,
        get: (root) => root.intentType,
        set: (root, value) => root.copyWith(intentType: value as String),
      ),
      outputTypePointer => ZorphyLens<SupervisedIntentBindingSpec, Object?>(
        path: outputTypePointer,
        get: (root) => root.outputType,
        set: (root, value) => root.copyWith(outputType: value as String),
      ),
      useCaseParamNamePointer =>
        ZorphyLens<SupervisedIntentBindingSpec, Object?>(
          path: useCaseParamNamePointer,
          get: (root) => root.useCaseParamName,
          set: (root, value) =>
              root.copyWith(useCaseParamName: value as String),
        ),
      useCaseTypePointer => ZorphyLens<SupervisedIntentBindingSpec, Object?>(
        path: useCaseTypePointer,
        get: (root) => root.useCaseType,
        set: (root, value) => root.copyWith(useCaseType: value as String),
      ),
      importUrisPointer => ZorphyLens<SupervisedIntentBindingSpec, Object?>(
        path: importUrisPointer,
        get: (root) => root.importUris,
        set: (root, value) => root.copyWith(importUris: value as List<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class SupervisedIntentBindingSpecCopyWith {
  SupervisedIntentBindingSpec call({
    String? intentName,
    String? intentType,
    String? outputType,
    String? useCaseParamName,
    String? useCaseType,
    List<String>? importUris,
  });
}

final class _SupervisedIntentBindingSpecCopyWith
    implements SupervisedIntentBindingSpecCopyWith {
  const _SupervisedIntentBindingSpecCopyWith(this._value);

  final SupervisedIntentBindingSpec _value;

  @override
  SupervisedIntentBindingSpec call({
    Object? intentName,
    Object? intentType,
    Object? outputType,
    Object? useCaseParamName,
    Object? useCaseType,
    Object? importUris,
  }) {
    _value;
    return SupervisedIntentBindingSpec.fromTrusted(
      intentName: intentName == null ? _value.intentName : intentName as String,
      intentType: intentType == null ? _value.intentType : intentType as String,
      outputType: outputType == null ? _value.outputType : outputType as String,
      useCaseParamName: useCaseParamName == null
          ? _value.useCaseParamName
          : useCaseParamName as String,
      useCaseType: useCaseType == null
          ? _value.useCaseType
          : useCaseType as String,
      importUris: importUris == null
          ? _value.importUris
          : importUris as List<String>,
    );
  }
}

class SupervisedIntentBindingSpecMockData {
  SupervisedIntentBindingSpecMockData._();

  static SupervisedIntentBindingSpec single({int seed = 0, int depth = 0}) {
    return SupervisedIntentBindingSpec.fromTrusted(
      intentName: 'intentname-${seed}',
      intentType: 'intenttype-${seed}',
      outputType: 'outputtype-${seed}',
      useCaseParamName: 'usecaseparamname-${seed}',
      useCaseType: 'usecasetype-${seed}',
      importUris: ['importuris-${seed}'],
    );
  }

  static SupervisedIntentBindingSpec? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SupervisedIntentBindingSpec> list({int count = 10}) {
    return List<SupervisedIntentBindingSpec>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SupervisedIntentBindingSpecWireFixtures {
  SupervisedIntentBindingSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SupervisedIntentBindingSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('intentName'));
    maps.add(Map<String, Object?>.of(base)..['intentName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('intentType'));
    maps.add(Map<String, Object?>.of(base)..['intentType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('outputType'));
    maps.add(Map<String, Object?>.of(base)..['outputType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('useCaseParamName'));
    maps.add(Map<String, Object?>.of(base)..['useCaseParamName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('useCaseType'));
    maps.add(Map<String, Object?>.of(base)..['useCaseType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['importUris'] = 'not-a-list');
    return maps;
  }
}

final class ReactionBindingSpec
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ReactionBindingSpec({
    required this.inputType,
    required this.outputType,
    required this.reactionId,
    required this.toIntent,
    required this.importUri,
    this.maxDepth,
    this.retryKey,
  });

  const ReactionBindingSpec.fromTrusted({
    required this.inputType,
    required this.outputType,
    required this.reactionId,
    required this.toIntent,
    required this.importUri,
    this.maxDepth,
    this.retryKey,
  });

  final String inputType;

  final String outputType;

  final String reactionId;

  final String toIntent;

  final String importUri;

  final int? maxDepth;

  final String? retryKey;

  static const ReactionBindingSpecLenses lenses = ReactionBindingSpecLenses();

  static const ZorphyValueDescriptor<ReactionBindingSpec> descriptor =
      _ReactionBindingSpecDescriptor._();

  static const String inputTypePointer = '/inputType';

  static const String outputTypePointer = '/outputType';

  static const String reactionIdPointer = '/reactionId';

  static const String toIntentPointer = '/toIntent';

  static const String importUriPointer = '/importUri';

  static const String maxDepthPointer = '/maxDepth';

  static const String retryKeyPointer = '/retryKey';

  ReactionBindingSpecCopyWith get copyWith =>
      _ReactionBindingSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReactionBindingSpec &&
        this.inputType == other.inputType &&
        this.outputType == other.outputType &&
        this.reactionId == other.reactionId &&
        this.toIntent == other.toIntent &&
        this.importUri == other.importUri &&
        this.maxDepth == other.maxDepth &&
        this.retryKey == other.retryKey;
  }

  @override
  int get hashCode => Object.hashAll([
    inputType,
    outputType,
    reactionId,
    toIntent,
    importUri,
    maxDepth,
    retryKey,
  ]);

  @override
  String toString() =>
      'ReactionBindingSpec(inputType: ${inputType}, outputType: ${outputType}, reactionId: ${reactionId}, toIntent: ${toIntent}, importUri: ${importUri}, maxDepth: ${maxDepth}, retryKey: ${retryKey})';

  static ZorphyBoundaryResult<ReactionBindingSpec> fromWire(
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
      return BoundaryErr<ReactionBindingSpec>(
        targetType: 'ReactionBindingSpec',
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
          'inputType',
          'outputType',
          'reactionId',
          'toIntent',
          'importUri',
          'maxDepth',
          'retryKey',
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
    final Object? raw_inputType = rawMap['inputType'];
    final String? _inputType = _boundaryAs<String>(
      raw_inputType,
      inputTypePointer,
      violations,
    );
    final Object? raw_outputType = rawMap['outputType'];
    final String? _outputType = _boundaryAs<String>(
      raw_outputType,
      outputTypePointer,
      violations,
    );
    final Object? raw_reactionId = rawMap['reactionId'];
    final String? _reactionId = _boundaryAs<String>(
      raw_reactionId,
      reactionIdPointer,
      violations,
    );
    final Object? raw_toIntent = rawMap['toIntent'];
    final String? _toIntent = _boundaryAs<String>(
      raw_toIntent,
      toIntentPointer,
      violations,
    );
    final Object? raw_importUri = rawMap['importUri'];
    final String? _importUri = _boundaryAs<String>(
      raw_importUri,
      importUriPointer,
      violations,
    );
    final Object? raw_maxDepth = rawMap['maxDepth'];
    int? _maxDepth;
    if (raw_maxDepth != null) {
      _maxDepth = _boundaryAs<int>(raw_maxDepth, maxDepthPointer, violations);
    }
    final Object? raw_retryKey = rawMap['retryKey'];
    String? _retryKey;
    if (raw_retryKey != null) {
      _retryKey = _boundaryAs<String>(
        raw_retryKey,
        retryKeyPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ReactionBindingSpec>(
        targetType: 'ReactionBindingSpec',
        violations: violations,
      );
    }
    return BoundaryOk<ReactionBindingSpec>(
      ReactionBindingSpec.fromTrusted(
        inputType: _inputType!,
        outputType: _outputType!,
        reactionId: _reactionId!,
        toIntent: _toIntent!,
        importUri: _importUri!,
        maxDepth: _maxDepth,
        retryKey: _retryKey,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ReactionBindingSpec',
      );
    }
    final map = <String, Object?>{};
    map['inputType'] = this.inputType;
    map['outputType'] = this.outputType;
    map['reactionId'] = this.reactionId;
    map['toIntent'] = this.toIntent;
    map['importUri'] = this.importUri;
    final _maxDepth = this.maxDepth;
    if (_maxDepth != null) {
      map['maxDepth'] = _maxDepth;
    }
    final _retryKey = this.retryKey;
    if (_retryKey != null) {
      map['retryKey'] = _retryKey;
    }
    return map;
  }

  static ZorphyBoundaryResult<ReactionBindingSpec> fromJson(
    Map<String, dynamic> json,
  ) {
    return ReactionBindingSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ReactionBindingSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ReactionBindingSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      inputTypePointer => ZorphyLens<ReactionBindingSpec, Object?>(
        path: inputTypePointer,
        get: (root) => root.inputType,
        set: (root, value) => root.copyWith(inputType: value as String),
      ),
      outputTypePointer => ZorphyLens<ReactionBindingSpec, Object?>(
        path: outputTypePointer,
        get: (root) => root.outputType,
        set: (root, value) => root.copyWith(outputType: value as String),
      ),
      reactionIdPointer => ZorphyLens<ReactionBindingSpec, Object?>(
        path: reactionIdPointer,
        get: (root) => root.reactionId,
        set: (root, value) => root.copyWith(reactionId: value as String),
      ),
      toIntentPointer => ZorphyLens<ReactionBindingSpec, Object?>(
        path: toIntentPointer,
        get: (root) => root.toIntent,
        set: (root, value) => root.copyWith(toIntent: value as String),
      ),
      importUriPointer => ZorphyLens<ReactionBindingSpec, Object?>(
        path: importUriPointer,
        get: (root) => root.importUri,
        set: (root, value) => root.copyWith(importUri: value as String),
      ),
      maxDepthPointer => ZorphyLens<ReactionBindingSpec, Object?>(
        path: maxDepthPointer,
        get: (root) => root.maxDepth,
        set: (root, value) => root.copyWith(maxDepth: value as int?),
      ),
      retryKeyPointer => ZorphyLens<ReactionBindingSpec, Object?>(
        path: retryKeyPointer,
        get: (root) => root.retryKey,
        set: (root, value) => root.copyWith(retryKey: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ReactionBindingSpecCopyWith {
  ReactionBindingSpec call({
    String? inputType,
    String? outputType,
    String? reactionId,
    String? toIntent,
    String? importUri,
    Object? maxDepth = _sentinel,
    Object? retryKey = _sentinel,
  });
}

final class _ReactionBindingSpecCopyWith
    implements ReactionBindingSpecCopyWith {
  const _ReactionBindingSpecCopyWith(this._value);

  final ReactionBindingSpec _value;

  @override
  ReactionBindingSpec call({
    Object? inputType,
    Object? outputType,
    Object? reactionId,
    Object? toIntent,
    Object? importUri,
    Object? maxDepth = _sentinel,
    Object? retryKey = _sentinel,
  }) {
    _value;
    return ReactionBindingSpec.fromTrusted(
      inputType: inputType == null ? _value.inputType : inputType as String,
      outputType: outputType == null ? _value.outputType : outputType as String,
      reactionId: reactionId == null ? _value.reactionId : reactionId as String,
      toIntent: toIntent == null ? _value.toIntent : toIntent as String,
      importUri: importUri == null ? _value.importUri : importUri as String,
      maxDepth: _zorphyCopyWithIdentical(maxDepth, _sentinel)
          ? _value.maxDepth
          : maxDepth as int?,
      retryKey: _zorphyCopyWithIdentical(retryKey, _sentinel)
          ? _value.retryKey
          : retryKey as String?,
    );
  }
}

class ReactionBindingSpecMockData {
  ReactionBindingSpecMockData._();

  static ReactionBindingSpec single({int seed = 0, int depth = 0}) {
    return ReactionBindingSpec.fromTrusted(
      inputType: 'inputtype-${seed}',
      outputType: 'outputtype-${seed}',
      reactionId: 'reactionid-${seed}',
      toIntent: 'tointent-${seed}',
      importUri: 'importuri-${seed}',
      maxDepth: seed % 97 + 927,
      retryKey: 'retrykey-${seed}',
    );
  }

  static ReactionBindingSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ReactionBindingSpec> list({int count = 10}) {
    return List<ReactionBindingSpec>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ReactionBindingSpecWireFixtures {
  ReactionBindingSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ReactionBindingSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('inputType'));
    maps.add(Map<String, Object?>.of(base)..['inputType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('outputType'));
    maps.add(Map<String, Object?>.of(base)..['outputType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('reactionId'));
    maps.add(Map<String, Object?>.of(base)..['reactionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('toIntent'));
    maps.add(Map<String, Object?>.of(base)..['toIntent'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('importUri'));
    maps.add(Map<String, Object?>.of(base)..['importUri'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['maxDepth'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['retryKey'] = 12345);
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

/// Typed lenses over [DurableUseCaseBindingSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DurableUseCaseBindingSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DurableUseCaseBindingSpecLenses {
  const DurableUseCaseBindingSpecLenses();

  ZorphyLens<DurableUseCaseBindingSpec, String> get useCaseName =>
      const ZorphyLens<DurableUseCaseBindingSpec, String>(
        path: DurableUseCaseBindingSpec.useCaseNamePointer,
        get: _getUseCaseName,
        set: _setUseCaseName,
      );

  static String _getUseCaseName(DurableUseCaseBindingSpec root) =>
      root.useCaseName;

  static DurableUseCaseBindingSpec _setUseCaseName(
    DurableUseCaseBindingSpec root,
    String value,
  ) => root.copyWith(useCaseName: value);

  ZorphyLens<DurableUseCaseBindingSpec, String> get fieldName =>
      const ZorphyLens<DurableUseCaseBindingSpec, String>(
        path: DurableUseCaseBindingSpec.fieldNamePointer,
        get: _getFieldName,
        set: _setFieldName,
      );

  static String _getFieldName(DurableUseCaseBindingSpec root) => root.fieldName;

  static DurableUseCaseBindingSpec _setFieldName(
    DurableUseCaseBindingSpec root,
    String value,
  ) => root.copyWith(fieldName: value);

  ZorphyLens<DurableUseCaseBindingSpec, String> get importUri =>
      const ZorphyLens<DurableUseCaseBindingSpec, String>(
        path: DurableUseCaseBindingSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static String _getImportUri(DurableUseCaseBindingSpec root) => root.importUri;

  static DurableUseCaseBindingSpec _setImportUri(
    DurableUseCaseBindingSpec root,
    String value,
  ) => root.copyWith(importUri: value);

  ZorphyLens<DurableUseCaseBindingSpec, Map<String, String>>
  get constructorArgs =>
      const ZorphyLens<DurableUseCaseBindingSpec, Map<String, String>>(
        path: DurableUseCaseBindingSpec.constructorArgsPointer,
        get: _getConstructorArgs,
        set: _setConstructorArgs,
      );

  static Map<String, String> _getConstructorArgs(
    DurableUseCaseBindingSpec root,
  ) => root.constructorArgs;

  static DurableUseCaseBindingSpec _setConstructorArgs(
    DurableUseCaseBindingSpec root,
    Map<String, String> value,
  ) => root.copyWith(constructorArgs: value);
}

/// Typed lenses over [SupervisedIntentBindingSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SupervisedIntentBindingSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SupervisedIntentBindingSpecLenses {
  const SupervisedIntentBindingSpecLenses();

  ZorphyLens<SupervisedIntentBindingSpec, String> get intentName =>
      const ZorphyLens<SupervisedIntentBindingSpec, String>(
        path: SupervisedIntentBindingSpec.intentNamePointer,
        get: _getIntentName,
        set: _setIntentName,
      );

  static String _getIntentName(SupervisedIntentBindingSpec root) =>
      root.intentName;

  static SupervisedIntentBindingSpec _setIntentName(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(intentName: value);

  ZorphyLens<SupervisedIntentBindingSpec, String> get intentType =>
      const ZorphyLens<SupervisedIntentBindingSpec, String>(
        path: SupervisedIntentBindingSpec.intentTypePointer,
        get: _getIntentType,
        set: _setIntentType,
      );

  static String _getIntentType(SupervisedIntentBindingSpec root) =>
      root.intentType;

  static SupervisedIntentBindingSpec _setIntentType(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(intentType: value);

  ZorphyLens<SupervisedIntentBindingSpec, String> get outputType =>
      const ZorphyLens<SupervisedIntentBindingSpec, String>(
        path: SupervisedIntentBindingSpec.outputTypePointer,
        get: _getOutputType,
        set: _setOutputType,
      );

  static String _getOutputType(SupervisedIntentBindingSpec root) =>
      root.outputType;

  static SupervisedIntentBindingSpec _setOutputType(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(outputType: value);

  ZorphyLens<SupervisedIntentBindingSpec, String> get useCaseParamName =>
      const ZorphyLens<SupervisedIntentBindingSpec, String>(
        path: SupervisedIntentBindingSpec.useCaseParamNamePointer,
        get: _getUseCaseParamName,
        set: _setUseCaseParamName,
      );

  static String _getUseCaseParamName(SupervisedIntentBindingSpec root) =>
      root.useCaseParamName;

  static SupervisedIntentBindingSpec _setUseCaseParamName(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(useCaseParamName: value);

  ZorphyLens<SupervisedIntentBindingSpec, String> get useCaseType =>
      const ZorphyLens<SupervisedIntentBindingSpec, String>(
        path: SupervisedIntentBindingSpec.useCaseTypePointer,
        get: _getUseCaseType,
        set: _setUseCaseType,
      );

  static String _getUseCaseType(SupervisedIntentBindingSpec root) =>
      root.useCaseType;

  static SupervisedIntentBindingSpec _setUseCaseType(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(useCaseType: value);

  ZorphyLens<SupervisedIntentBindingSpec, List<String>> get importUris =>
      const ZorphyLens<SupervisedIntentBindingSpec, List<String>>(
        path: SupervisedIntentBindingSpec.importUrisPointer,
        get: _getImportUris,
        set: _setImportUris,
      );

  static List<String> _getImportUris(SupervisedIntentBindingSpec root) =>
      root.importUris;

  static SupervisedIntentBindingSpec _setImportUris(
    SupervisedIntentBindingSpec root,
    List<String> value,
  ) => root.copyWith(importUris: value);
}

/// Typed lenses over [ReactionBindingSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ReactionBindingSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ReactionBindingSpecLenses {
  const ReactionBindingSpecLenses();

  ZorphyLens<ReactionBindingSpec, String> get inputType =>
      const ZorphyLens<ReactionBindingSpec, String>(
        path: ReactionBindingSpec.inputTypePointer,
        get: _getInputType,
        set: _setInputType,
      );

  static String _getInputType(ReactionBindingSpec root) => root.inputType;

  static ReactionBindingSpec _setInputType(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(inputType: value);

  ZorphyLens<ReactionBindingSpec, String> get outputType =>
      const ZorphyLens<ReactionBindingSpec, String>(
        path: ReactionBindingSpec.outputTypePointer,
        get: _getOutputType,
        set: _setOutputType,
      );

  static String _getOutputType(ReactionBindingSpec root) => root.outputType;

  static ReactionBindingSpec _setOutputType(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(outputType: value);

  ZorphyLens<ReactionBindingSpec, String> get reactionId =>
      const ZorphyLens<ReactionBindingSpec, String>(
        path: ReactionBindingSpec.reactionIdPointer,
        get: _getReactionId,
        set: _setReactionId,
      );

  static String _getReactionId(ReactionBindingSpec root) => root.reactionId;

  static ReactionBindingSpec _setReactionId(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(reactionId: value);

  ZorphyLens<ReactionBindingSpec, String> get toIntent =>
      const ZorphyLens<ReactionBindingSpec, String>(
        path: ReactionBindingSpec.toIntentPointer,
        get: _getToIntent,
        set: _setToIntent,
      );

  static String _getToIntent(ReactionBindingSpec root) => root.toIntent;

  static ReactionBindingSpec _setToIntent(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(toIntent: value);

  ZorphyLens<ReactionBindingSpec, String> get importUri =>
      const ZorphyLens<ReactionBindingSpec, String>(
        path: ReactionBindingSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static String _getImportUri(ReactionBindingSpec root) => root.importUri;

  static ReactionBindingSpec _setImportUri(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(importUri: value);

  ZorphyLens<ReactionBindingSpec, int?> get maxDepth =>
      const ZorphyLens<ReactionBindingSpec, int?>(
        path: ReactionBindingSpec.maxDepthPointer,
        get: _getMaxDepth,
        set: _setMaxDepth,
      );

  static int? _getMaxDepth(ReactionBindingSpec root) => root.maxDepth;

  static ReactionBindingSpec _setMaxDepth(
    ReactionBindingSpec root,
    int? value,
  ) => root.copyWith(maxDepth: value);

  ZorphyLens<ReactionBindingSpec, String?> get retryKey =>
      const ZorphyLens<ReactionBindingSpec, String?>(
        path: ReactionBindingSpec.retryKeyPointer,
        get: _getRetryKey,
        set: _setRetryKey,
      );

  static String? _getRetryKey(ReactionBindingSpec root) => root.retryKey;

  static ReactionBindingSpec _setRetryKey(
    ReactionBindingSpec root,
    String? value,
  ) => root.copyWith(retryKey: value);
}

/// Typed field descriptors over [DurableUseCaseBindingSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DurableUseCaseBindingSpecFields.all`.
abstract final class DurableUseCaseBindingSpecFields {
  static const ZorphyField<DurableUseCaseBindingSpec, String> useCaseName =
      ZorphyField<DurableUseCaseBindingSpec, String>(
        name: 'useCaseName',
        jsonKey: 'useCaseName',
        pointer: DurableUseCaseBindingSpec.useCaseNamePointer,
        get: _getUseCaseName,
        set: _setUseCaseName,
      );

  static const ZorphyField<DurableUseCaseBindingSpec, String> fieldName =
      ZorphyField<DurableUseCaseBindingSpec, String>(
        name: 'fieldName',
        jsonKey: 'fieldName',
        pointer: DurableUseCaseBindingSpec.fieldNamePointer,
        get: _getFieldName,
        set: _setFieldName,
      );

  static const ZorphyField<DurableUseCaseBindingSpec, String> importUri =
      ZorphyField<DurableUseCaseBindingSpec, String>(
        name: 'importUri',
        jsonKey: 'importUri',
        pointer: DurableUseCaseBindingSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static const ZorphyField<DurableUseCaseBindingSpec, Map<String, String>>
  constructorArgs = ZorphyField<DurableUseCaseBindingSpec, Map<String, String>>(
    name: 'constructorArgs',
    jsonKey: 'constructorArgs',
    pointer: DurableUseCaseBindingSpec.constructorArgsPointer,
    get: _getConstructorArgs,
    set: _setConstructorArgs,
  );

  static final List<ZorphyField<DurableUseCaseBindingSpec, Object?>> all =
      List.unmodifiable([
        useCaseName.asObject,
        fieldName.asObject,
        importUri.asObject,
        constructorArgs.asObject,
      ]);

  static String _getUseCaseName(DurableUseCaseBindingSpec root) =>
      root.useCaseName;

  static DurableUseCaseBindingSpec _setUseCaseName(
    DurableUseCaseBindingSpec root,
    String value,
  ) => root.copyWith(useCaseName: value);

  static String _getFieldName(DurableUseCaseBindingSpec root) => root.fieldName;

  static DurableUseCaseBindingSpec _setFieldName(
    DurableUseCaseBindingSpec root,
    String value,
  ) => root.copyWith(fieldName: value);

  static String _getImportUri(DurableUseCaseBindingSpec root) => root.importUri;

  static DurableUseCaseBindingSpec _setImportUri(
    DurableUseCaseBindingSpec root,
    String value,
  ) => root.copyWith(importUri: value);

  static Map<String, String> _getConstructorArgs(
    DurableUseCaseBindingSpec root,
  ) => root.constructorArgs;

  static DurableUseCaseBindingSpec _setConstructorArgs(
    DurableUseCaseBindingSpec root,
    Map<String, String> value,
  ) => root.copyWith(constructorArgs: value);
}

/// Typed field descriptors over [SupervisedIntentBindingSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SupervisedIntentBindingSpecFields.all`.
abstract final class SupervisedIntentBindingSpecFields {
  static const ZorphyField<SupervisedIntentBindingSpec, String> intentName =
      ZorphyField<SupervisedIntentBindingSpec, String>(
        name: 'intentName',
        jsonKey: 'intentName',
        pointer: SupervisedIntentBindingSpec.intentNamePointer,
        get: _getIntentName,
        set: _setIntentName,
      );

  static const ZorphyField<SupervisedIntentBindingSpec, String> intentType =
      ZorphyField<SupervisedIntentBindingSpec, String>(
        name: 'intentType',
        jsonKey: 'intentType',
        pointer: SupervisedIntentBindingSpec.intentTypePointer,
        get: _getIntentType,
        set: _setIntentType,
      );

  static const ZorphyField<SupervisedIntentBindingSpec, String> outputType =
      ZorphyField<SupervisedIntentBindingSpec, String>(
        name: 'outputType',
        jsonKey: 'outputType',
        pointer: SupervisedIntentBindingSpec.outputTypePointer,
        get: _getOutputType,
        set: _setOutputType,
      );

  static const ZorphyField<SupervisedIntentBindingSpec, String>
  useCaseParamName = ZorphyField<SupervisedIntentBindingSpec, String>(
    name: 'useCaseParamName',
    jsonKey: 'useCaseParamName',
    pointer: SupervisedIntentBindingSpec.useCaseParamNamePointer,
    get: _getUseCaseParamName,
    set: _setUseCaseParamName,
  );

  static const ZorphyField<SupervisedIntentBindingSpec, String> useCaseType =
      ZorphyField<SupervisedIntentBindingSpec, String>(
        name: 'useCaseType',
        jsonKey: 'useCaseType',
        pointer: SupervisedIntentBindingSpec.useCaseTypePointer,
        get: _getUseCaseType,
        set: _setUseCaseType,
      );

  static const ZorphyField<SupervisedIntentBindingSpec, List<String>>
  importUris = ZorphyField<SupervisedIntentBindingSpec, List<String>>(
    name: 'importUris',
    jsonKey: 'importUris',
    pointer: SupervisedIntentBindingSpec.importUrisPointer,
    get: _getImportUris,
    set: _setImportUris,
  );

  static final List<ZorphyField<SupervisedIntentBindingSpec, Object?>> all =
      List.unmodifiable([
        intentName.asObject,
        intentType.asObject,
        outputType.asObject,
        useCaseParamName.asObject,
        useCaseType.asObject,
        importUris.asObject,
      ]);

  static String _getIntentName(SupervisedIntentBindingSpec root) =>
      root.intentName;

  static SupervisedIntentBindingSpec _setIntentName(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(intentName: value);

  static String _getIntentType(SupervisedIntentBindingSpec root) =>
      root.intentType;

  static SupervisedIntentBindingSpec _setIntentType(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(intentType: value);

  static String _getOutputType(SupervisedIntentBindingSpec root) =>
      root.outputType;

  static SupervisedIntentBindingSpec _setOutputType(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(outputType: value);

  static String _getUseCaseParamName(SupervisedIntentBindingSpec root) =>
      root.useCaseParamName;

  static SupervisedIntentBindingSpec _setUseCaseParamName(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(useCaseParamName: value);

  static String _getUseCaseType(SupervisedIntentBindingSpec root) =>
      root.useCaseType;

  static SupervisedIntentBindingSpec _setUseCaseType(
    SupervisedIntentBindingSpec root,
    String value,
  ) => root.copyWith(useCaseType: value);

  static List<String> _getImportUris(SupervisedIntentBindingSpec root) =>
      root.importUris;

  static SupervisedIntentBindingSpec _setImportUris(
    SupervisedIntentBindingSpec root,
    List<String> value,
  ) => root.copyWith(importUris: value);
}

/// Typed field descriptors over [ReactionBindingSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ReactionBindingSpecFields.all`.
abstract final class ReactionBindingSpecFields {
  static const ZorphyField<ReactionBindingSpec, String> inputType =
      ZorphyField<ReactionBindingSpec, String>(
        name: 'inputType',
        jsonKey: 'inputType',
        pointer: ReactionBindingSpec.inputTypePointer,
        get: _getInputType,
        set: _setInputType,
      );

  static const ZorphyField<ReactionBindingSpec, String> outputType =
      ZorphyField<ReactionBindingSpec, String>(
        name: 'outputType',
        jsonKey: 'outputType',
        pointer: ReactionBindingSpec.outputTypePointer,
        get: _getOutputType,
        set: _setOutputType,
      );

  static const ZorphyField<ReactionBindingSpec, String> reactionId =
      ZorphyField<ReactionBindingSpec, String>(
        name: 'reactionId',
        jsonKey: 'reactionId',
        pointer: ReactionBindingSpec.reactionIdPointer,
        get: _getReactionId,
        set: _setReactionId,
      );

  static const ZorphyField<ReactionBindingSpec, String> toIntent =
      ZorphyField<ReactionBindingSpec, String>(
        name: 'toIntent',
        jsonKey: 'toIntent',
        pointer: ReactionBindingSpec.toIntentPointer,
        get: _getToIntent,
        set: _setToIntent,
      );

  static const ZorphyField<ReactionBindingSpec, String> importUri =
      ZorphyField<ReactionBindingSpec, String>(
        name: 'importUri',
        jsonKey: 'importUri',
        pointer: ReactionBindingSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static const ZorphyField<ReactionBindingSpec, int?> maxDepth =
      ZorphyField<ReactionBindingSpec, int?>(
        name: 'maxDepth',
        jsonKey: 'maxDepth',
        pointer: ReactionBindingSpec.maxDepthPointer,
        get: _getMaxDepth,
        set: _setMaxDepth,
      );

  static const ZorphyField<ReactionBindingSpec, String?> retryKey =
      ZorphyField<ReactionBindingSpec, String?>(
        name: 'retryKey',
        jsonKey: 'retryKey',
        pointer: ReactionBindingSpec.retryKeyPointer,
        get: _getRetryKey,
        set: _setRetryKey,
      );

  static final List<ZorphyField<ReactionBindingSpec, Object?>> all =
      List.unmodifiable([
        inputType.asObject,
        outputType.asObject,
        reactionId.asObject,
        toIntent.asObject,
        importUri.asObject,
        maxDepth.asObject,
        retryKey.asObject,
      ]);

  static String _getInputType(ReactionBindingSpec root) => root.inputType;

  static ReactionBindingSpec _setInputType(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(inputType: value);

  static String _getOutputType(ReactionBindingSpec root) => root.outputType;

  static ReactionBindingSpec _setOutputType(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(outputType: value);

  static String _getReactionId(ReactionBindingSpec root) => root.reactionId;

  static ReactionBindingSpec _setReactionId(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(reactionId: value);

  static String _getToIntent(ReactionBindingSpec root) => root.toIntent;

  static ReactionBindingSpec _setToIntent(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(toIntent: value);

  static String _getImportUri(ReactionBindingSpec root) => root.importUri;

  static ReactionBindingSpec _setImportUri(
    ReactionBindingSpec root,
    String value,
  ) => root.copyWith(importUri: value);

  static int? _getMaxDepth(ReactionBindingSpec root) => root.maxDepth;

  static ReactionBindingSpec _setMaxDepth(
    ReactionBindingSpec root,
    int? value,
  ) => root.copyWith(maxDepth: value);

  static String? _getRetryKey(ReactionBindingSpec root) => root.retryKey;

  static ReactionBindingSpec _setRetryKey(
    ReactionBindingSpec root,
    String? value,
  ) => root.copyWith(retryKey: value);
}

/// The reflection-free value descriptor for [DurableUseCaseBindingSpec] (arrrrny/zorphy#1167).
final class _DurableUseCaseBindingSpecDescriptor
    implements ZorphyValueDescriptor<DurableUseCaseBindingSpec> {
  const _DurableUseCaseBindingSpecDescriptor._();

  static final List<ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
      'useCaseName',
      (entity) => entity.useCaseName,
      (entity, value) => entity.copyWith(useCaseName: value as String),
    )),
    (ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
      'fieldName',
      (entity) => entity.fieldName,
      (entity, value) => entity.copyWith(fieldName: value as String),
    )),
    (ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
      'importUri',
      (entity) => entity.importUri,
      (entity, value) => entity.copyWith(importUri: value as String),
    )),
    (ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
      'constructorArgs',
      (entity) => entity.constructorArgs,
      (entity, value) =>
          entity.copyWith(constructorArgs: value as Map<String, String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DurableUseCaseBindingSpec.useCaseNamePointer,
    DurableUseCaseBindingSpec.fieldNamePointer,
    DurableUseCaseBindingSpec.importUriPointer,
    DurableUseCaseBindingSpec.constructorArgsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DurableUseCaseBindingSpec.useCaseNamePointer,
    DurableUseCaseBindingSpec.fieldNamePointer,
    DurableUseCaseBindingSpec.importUriPointer,
    DurableUseCaseBindingSpec.constructorArgsPointer,
  ];

  String get typeName {
    return 'DurableUseCaseBindingSpec';
  }

  List<ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
        'useCaseName',
        (entity) => entity.useCaseName,
        (entity, value) => entity.copyWith(useCaseName: value as String),
      ),
      ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
        'fieldName',
        (entity) => entity.fieldName,
        (entity, value) => entity.copyWith(fieldName: value as String),
      ),
      ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
        'importUri',
        (entity) => entity.importUri,
        (entity, value) => entity.copyWith(importUri: value as String),
      ),
      ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>(
        'constructorArgs',
        (entity) => entity.constructorArgs,
        (entity, value) =>
            entity.copyWith(constructorArgs: value as Map<String, String>),
      ),
    ];
  }

  Map<String, Object?> toWire(DurableUseCaseBindingSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DurableUseCaseBindingSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DurableUseCaseBindingSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DurableUseCaseBindingSpec, Object?>?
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

/// The reflection-free value descriptor for [SupervisedIntentBindingSpec] (arrrrny/zorphy#1167).
final class _SupervisedIntentBindingSpecDescriptor
    implements ZorphyValueDescriptor<SupervisedIntentBindingSpec> {
  const _SupervisedIntentBindingSpecDescriptor._();

  static final List<ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
      'intentName',
      (entity) => entity.intentName,
      (entity, value) => entity.copyWith(intentName: value as String),
    )),
    (ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
      'intentType',
      (entity) => entity.intentType,
      (entity, value) => entity.copyWith(intentType: value as String),
    )),
    (ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
      'outputType',
      (entity) => entity.outputType,
      (entity, value) => entity.copyWith(outputType: value as String),
    )),
    (ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
      'useCaseParamName',
      (entity) => entity.useCaseParamName,
      (entity, value) => entity.copyWith(useCaseParamName: value as String),
    )),
    (ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
      'useCaseType',
      (entity) => entity.useCaseType,
      (entity, value) => entity.copyWith(useCaseType: value as String),
    )),
    (ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
      'importUris',
      (entity) => entity.importUris,
      (entity, value) => entity.copyWith(importUris: value as List<String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SupervisedIntentBindingSpec.intentNamePointer,
    SupervisedIntentBindingSpec.intentTypePointer,
    SupervisedIntentBindingSpec.outputTypePointer,
    SupervisedIntentBindingSpec.useCaseParamNamePointer,
    SupervisedIntentBindingSpec.useCaseTypePointer,
    SupervisedIntentBindingSpec.importUrisPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SupervisedIntentBindingSpec.intentNamePointer,
    SupervisedIntentBindingSpec.intentTypePointer,
    SupervisedIntentBindingSpec.outputTypePointer,
    SupervisedIntentBindingSpec.useCaseParamNamePointer,
    SupervisedIntentBindingSpec.useCaseTypePointer,
    SupervisedIntentBindingSpec.importUrisPointer,
  ];

  String get typeName {
    return 'SupervisedIntentBindingSpec';
  }

  List<ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
        'intentName',
        (entity) => entity.intentName,
        (entity, value) => entity.copyWith(intentName: value as String),
      ),
      ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
        'intentType',
        (entity) => entity.intentType,
        (entity, value) => entity.copyWith(intentType: value as String),
      ),
      ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
        'outputType',
        (entity) => entity.outputType,
        (entity, value) => entity.copyWith(outputType: value as String),
      ),
      ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
        'useCaseParamName',
        (entity) => entity.useCaseParamName,
        (entity, value) => entity.copyWith(useCaseParamName: value as String),
      ),
      ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
        'useCaseType',
        (entity) => entity.useCaseType,
        (entity, value) => entity.copyWith(useCaseType: value as String),
      ),
      ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>(
        'importUris',
        (entity) => entity.importUris,
        (entity, value) => entity.copyWith(importUris: value as List<String>),
      ),
    ];
  }

  Map<String, Object?> toWire(SupervisedIntentBindingSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SupervisedIntentBindingSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SupervisedIntentBindingSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SupervisedIntentBindingSpec, Object?>?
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

/// The reflection-free value descriptor for [ReactionBindingSpec] (arrrrny/zorphy#1167).
final class _ReactionBindingSpecDescriptor
    implements ZorphyValueDescriptor<ReactionBindingSpec> {
  const _ReactionBindingSpecDescriptor._();

  static final List<ZorphyDescriptorField<ReactionBindingSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ReactionBindingSpec, Object?>(
      'inputType',
      (entity) => entity.inputType,
      (entity, value) => entity.copyWith(inputType: value as String),
    )),
    (ZorphyDescriptorField<ReactionBindingSpec, Object?>(
      'outputType',
      (entity) => entity.outputType,
      (entity, value) => entity.copyWith(outputType: value as String),
    )),
    (ZorphyDescriptorField<ReactionBindingSpec, Object?>(
      'reactionId',
      (entity) => entity.reactionId,
      (entity, value) => entity.copyWith(reactionId: value as String),
    )),
    (ZorphyDescriptorField<ReactionBindingSpec, Object?>(
      'toIntent',
      (entity) => entity.toIntent,
      (entity, value) => entity.copyWith(toIntent: value as String),
    )),
    (ZorphyDescriptorField<ReactionBindingSpec, Object?>(
      'importUri',
      (entity) => entity.importUri,
      (entity, value) => entity.copyWith(importUri: value as String),
    )),
    (ZorphyDescriptorField<ReactionBindingSpec, Object?>(
      'maxDepth',
      (entity) => entity.maxDepth,
      (entity, value) => entity.copyWith(maxDepth: value as int?),
    )),
    (ZorphyDescriptorField<ReactionBindingSpec, Object?>(
      'retryKey',
      (entity) => entity.retryKey,
      (entity, value) => entity.copyWith(retryKey: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ReactionBindingSpec.inputTypePointer,
    ReactionBindingSpec.outputTypePointer,
    ReactionBindingSpec.reactionIdPointer,
    ReactionBindingSpec.toIntentPointer,
    ReactionBindingSpec.importUriPointer,
    ReactionBindingSpec.maxDepthPointer,
    ReactionBindingSpec.retryKeyPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ReactionBindingSpec.inputTypePointer,
    ReactionBindingSpec.outputTypePointer,
    ReactionBindingSpec.reactionIdPointer,
    ReactionBindingSpec.toIntentPointer,
    ReactionBindingSpec.importUriPointer,
    ReactionBindingSpec.maxDepthPointer,
    ReactionBindingSpec.retryKeyPointer,
  ];

  String get typeName {
    return 'ReactionBindingSpec';
  }

  List<ZorphyDescriptorField<ReactionBindingSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<ReactionBindingSpec, Object?>(
        'inputType',
        (entity) => entity.inputType,
        (entity, value) => entity.copyWith(inputType: value as String),
      ),
      ZorphyDescriptorField<ReactionBindingSpec, Object?>(
        'outputType',
        (entity) => entity.outputType,
        (entity, value) => entity.copyWith(outputType: value as String),
      ),
      ZorphyDescriptorField<ReactionBindingSpec, Object?>(
        'reactionId',
        (entity) => entity.reactionId,
        (entity, value) => entity.copyWith(reactionId: value as String),
      ),
      ZorphyDescriptorField<ReactionBindingSpec, Object?>(
        'toIntent',
        (entity) => entity.toIntent,
        (entity, value) => entity.copyWith(toIntent: value as String),
      ),
      ZorphyDescriptorField<ReactionBindingSpec, Object?>(
        'importUri',
        (entity) => entity.importUri,
        (entity, value) => entity.copyWith(importUri: value as String),
      ),
      ZorphyDescriptorField<ReactionBindingSpec, Object?>(
        'maxDepth',
        (entity) => entity.maxDepth,
        (entity, value) => entity.copyWith(maxDepth: value as int?),
      ),
      ZorphyDescriptorField<ReactionBindingSpec, Object?>(
        'retryKey',
        (entity) => entity.retryKey,
        (entity, value) => entity.copyWith(retryKey: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(ReactionBindingSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ReactionBindingSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ReactionBindingSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ReactionBindingSpec, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ReactionBindingSpec, Object?>?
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
