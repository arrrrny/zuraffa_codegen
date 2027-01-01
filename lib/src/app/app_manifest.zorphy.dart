// dart format width=80
part of 'app_manifest.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class AppTaskSpec implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const AppTaskSpec({
    required this.name,
    required this.useCase,
    required this.importUri,
    this.fieldName,
    this.constructorArgs = const <String, String>{},
  });

  AppTaskSpec.fromTrusted({
    required this.name,
    required this.useCase,
    required this.importUri,
    this.fieldName,
    Map<String, String> constructorArgs = const <String, String>{},
  }) : constructorArgs = Map<String, String>.unmodifiable(constructorArgs);

  final String name;

  final String useCase;

  final String importUri;

  final String? fieldName;

  final Map<String, String> constructorArgs;

  static const AppTaskSpecLenses lenses = AppTaskSpecLenses();

  static const ZorphyValueDescriptor<AppTaskSpec> descriptor =
      _AppTaskSpecDescriptor._();

  static const String namePointer = '/name';

  static const String useCasePointer = '/useCase';

  static const String importUriPointer = '/importUri';

  static const String fieldNamePointer = '/fieldName';

  static const String constructorArgsPointer = '/constructorArgs';

  AppTaskSpecCopyWith get copyWith => _AppTaskSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppTaskSpec &&
        this.name == other.name &&
        this.useCase == other.useCase &&
        this.importUri == other.importUri &&
        this.fieldName == other.fieldName &&
        ZorphyCollections.equals(this.constructorArgs, other.constructorArgs);
  }

  @override
  int get hashCode => Object.hashAll([
    name,
    useCase,
    importUri,
    fieldName,
    ZorphyCollections.hash(constructorArgs),
  ]);

  @override
  String toString() =>
      'AppTaskSpec(name: ${name}, useCase: ${useCase}, importUri: ${importUri}, fieldName: ${fieldName}, constructorArgs: ${constructorArgs})';

  static ZorphyBoundaryResult<AppTaskSpec> fromWire(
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
      return BoundaryErr<AppTaskSpec>(
        targetType: 'AppTaskSpec',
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
          'name',
          'useCase',
          'importUri',
          'fieldName',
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_useCase = rawMap['useCase'];
    final String? _useCase = _boundaryAs<String>(
      raw_useCase,
      useCasePointer,
      violations,
    );
    final Object? raw_importUri = rawMap['importUri'];
    final String? _importUri = _boundaryAs<String>(
      raw_importUri,
      importUriPointer,
      violations,
    );
    final Object? raw_fieldName = rawMap['fieldName'];
    String? _fieldName;
    if (raw_fieldName != null) {
      _fieldName = _boundaryAs<String>(
        raw_fieldName,
        fieldNamePointer,
        violations,
      );
    }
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
      return BoundaryErr<AppTaskSpec>(
        targetType: 'AppTaskSpec',
        violations: violations,
      );
    }
    return BoundaryOk<AppTaskSpec>(
      AppTaskSpec.fromTrusted(
        name: _name!,
        useCase: _useCase!,
        importUri: _importUri!,
        fieldName: _fieldName,
        constructorArgs: rawMap.containsKey('constructorArgs')
            ? _constructorArgs!
            : _zorphyDefault_constructorArgs(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AppTaskSpec',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['useCase'] = this.useCase;
    map['importUri'] = this.importUri;
    final _fieldName = this.fieldName;
    if (_fieldName != null) {
      map['fieldName'] = _fieldName;
    }
    map['constructorArgs'] = this.constructorArgs;
    return map;
  }

  static Map<String, String> _zorphyDefault_constructorArgs() {
    return const <String, String>{};
  }

  static ZorphyBoundaryResult<AppTaskSpec> fromJson(Map<String, dynamic> json) {
    return AppTaskSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AppTaskSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AppTaskSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<AppTaskSpec, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      useCasePointer => ZorphyLens<AppTaskSpec, Object?>(
        path: useCasePointer,
        get: (root) => root.useCase,
        set: (root, value) => root.copyWith(useCase: value as String),
      ),
      importUriPointer => ZorphyLens<AppTaskSpec, Object?>(
        path: importUriPointer,
        get: (root) => root.importUri,
        set: (root, value) => root.copyWith(importUri: value as String),
      ),
      fieldNamePointer => ZorphyLens<AppTaskSpec, Object?>(
        path: fieldNamePointer,
        get: (root) => root.fieldName,
        set: (root, value) => root.copyWith(fieldName: value as String?),
      ),
      constructorArgsPointer => ZorphyLens<AppTaskSpec, Object?>(
        path: constructorArgsPointer,
        get: (root) => root.constructorArgs,
        set: (root, value) =>
            root.copyWith(constructorArgs: value as Map<String, String>),
      ),
      _ => null,
    };
  }
}

abstract interface class AppTaskSpecCopyWith {
  AppTaskSpec call({
    String? name,
    String? useCase,
    String? importUri,
    Object? fieldName = _sentinel,
    Map<String, String>? constructorArgs,
  });
}

final class _AppTaskSpecCopyWith implements AppTaskSpecCopyWith {
  const _AppTaskSpecCopyWith(this._value);

  final AppTaskSpec _value;

  @override
  AppTaskSpec call({
    Object? name,
    Object? useCase,
    Object? importUri,
    Object? fieldName = _sentinel,
    Object? constructorArgs,
  }) {
    _value;
    return AppTaskSpec.fromTrusted(
      name: name == null ? _value.name : name as String,
      useCase: useCase == null ? _value.useCase : useCase as String,
      importUri: importUri == null ? _value.importUri : importUri as String,
      fieldName: _zorphyCopyWithIdentical(fieldName, _sentinel)
          ? _value.fieldName
          : fieldName as String?,
      constructorArgs: constructorArgs == null
          ? _value.constructorArgs
          : constructorArgs as Map<String, String>,
    );
  }
}

class AppTaskSpecMockData {
  AppTaskSpecMockData._();

  static AppTaskSpec single({int seed = 0, int depth = 0}) {
    return AppTaskSpec.fromTrusted(
      name: 'name-${seed}',
      useCase: 'usecase-${seed}',
      importUri: 'importuri-${seed}',
      fieldName: 'fieldname-${seed}',
      constructorArgs: {'constructorargs-${seed}': 'constructorargs-${seed}'},
    );
  }

  static AppTaskSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AppTaskSpec> list({int count = 10}) {
    return List<AppTaskSpec>.generate(count, (index) => single(seed: index));
  }
}

class AppTaskSpecWireFixtures {
  AppTaskSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AppTaskSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('useCase'));
    maps.add(Map<String, Object?>.of(base)..['useCase'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('importUri'));
    maps.add(Map<String, Object?>.of(base)..['importUri'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['fieldName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['constructorArgs'] = 'not-a-map');
    return maps;
  }
}

final class AppReactionSpec
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const AppReactionSpec({
    required this.on,
    required this.output,
    required this.reactionId,
    required this.intent,
    required this.importUri,
    this.arguments = const <String, String>{},
    this.maxDepth,
    this.retryKey = const <String>[],
  });

  AppReactionSpec.fromTrusted({
    required this.on,
    required this.output,
    required this.reactionId,
    required this.intent,
    required this.importUri,
    Map<String, String> arguments = const <String, String>{},
    this.maxDepth,
    List<String> retryKey = const <String>[],
  }) : arguments = Map<String, String>.unmodifiable(arguments),
       retryKey = List<String>.unmodifiable(retryKey);

  final String on;

  final String output;

  final String reactionId;

  final String intent;

  final String importUri;

  final Map<String, String> arguments;

  final int? maxDepth;

  final List<String> retryKey;

  static const AppReactionSpecLenses lenses = AppReactionSpecLenses();

  static const ZorphyValueDescriptor<AppReactionSpec> descriptor =
      _AppReactionSpecDescriptor._();

  static const String onPointer = '/on';

  static const String outputPointer = '/output';

  static const String reactionIdPointer = '/reactionId';

  static const String intentPointer = '/intent';

  static const String importUriPointer = '/importUri';

  static const String argumentsPointer = '/arguments';

  static const String maxDepthPointer = '/maxDepth';

  static const String retryKeyPointer = '/retryKey';

  AppReactionSpecCopyWith get copyWith => _AppReactionSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppReactionSpec &&
        this.on == other.on &&
        this.output == other.output &&
        this.reactionId == other.reactionId &&
        this.intent == other.intent &&
        this.importUri == other.importUri &&
        ZorphyCollections.equals(this.arguments, other.arguments) &&
        this.maxDepth == other.maxDepth &&
        ZorphyCollections.equals(this.retryKey, other.retryKey);
  }

  @override
  int get hashCode => Object.hashAll([
    on,
    output,
    reactionId,
    intent,
    importUri,
    ZorphyCollections.hash(arguments),
    maxDepth,
    ZorphyCollections.hash(retryKey),
  ]);

  @override
  String toString() =>
      'AppReactionSpec(on: ${on}, output: ${output}, reactionId: ${reactionId}, intent: ${intent}, importUri: ${importUri}, arguments: ${arguments}, maxDepth: ${maxDepth}, retryKey: ${retryKey})';

  static ZorphyBoundaryResult<AppReactionSpec> fromWire(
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
      return BoundaryErr<AppReactionSpec>(
        targetType: 'AppReactionSpec',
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
          'on',
          'output',
          'reactionId',
          'intent',
          'importUri',
          'arguments',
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
    final Object? raw_on = rawMap['on'];
    final String? _on = _boundaryAs<String>(raw_on, onPointer, violations);
    final Object? raw_output = rawMap['output'];
    final String? _output = _boundaryAs<String>(
      raw_output,
      outputPointer,
      violations,
    );
    final Object? raw_reactionId = rawMap['reactionId'];
    final String? _reactionId = _boundaryAs<String>(
      raw_reactionId,
      reactionIdPointer,
      violations,
    );
    final Object? raw_intent = rawMap['intent'];
    final String? _intent = _boundaryAs<String>(
      raw_intent,
      intentPointer,
      violations,
    );
    final Object? raw_importUri = rawMap['importUri'];
    final String? _importUri = _boundaryAs<String>(
      raw_importUri,
      importUriPointer,
      violations,
    );
    final Object? raw_arguments = rawMap['arguments'];
    Map<String, String>? _arguments;
    if (rawMap.containsKey('arguments')) {
      final map_arguments = _boundaryObject(
        raw_arguments,
        argumentsPointer,
        violations,
      );
      if (map_arguments != null) {
        final decoded_arguments = <String, String>{};
        for (final entry in map_arguments.entries) {
          final path_arguments =
              argumentsPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          final element_arguments = _boundaryAs<String>(
            map_arguments[entry.key],
            path_arguments,
            violations,
          );
          if (element_arguments != null) {
            decoded_arguments[entry.key] = element_arguments;
          }
        }
        _arguments = decoded_arguments;
      }
    }
    final Object? raw_maxDepth = rawMap['maxDepth'];
    int? _maxDepth;
    if (raw_maxDepth != null) {
      _maxDepth = _boundaryAs<int>(raw_maxDepth, maxDepthPointer, violations);
    }
    final Object? raw_retryKey = rawMap['retryKey'];
    List<String>? _retryKey;
    if (rawMap.containsKey('retryKey')) {
      final list_retryKey = _boundaryList(
        raw_retryKey,
        retryKeyPointer,
        violations,
      );
      if (list_retryKey != null) {
        final decoded_retryKey = <String>[];
        for (var i = 0; i < list_retryKey.length; i++) {
          final path_retryKey = retryKeyPointer + '[$i]';
          final element_retryKey = _boundaryAs<String>(
            list_retryKey[i],
            path_retryKey,
            violations,
          );
          if (element_retryKey != null) {
            decoded_retryKey.add(element_retryKey);
          }
        }
        _retryKey = decoded_retryKey;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AppReactionSpec>(
        targetType: 'AppReactionSpec',
        violations: violations,
      );
    }
    return BoundaryOk<AppReactionSpec>(
      AppReactionSpec.fromTrusted(
        on: _on!,
        output: _output!,
        reactionId: _reactionId!,
        intent: _intent!,
        importUri: _importUri!,
        arguments: rawMap.containsKey('arguments')
            ? _arguments!
            : _zorphyDefault_arguments(),
        maxDepth: _maxDepth,
        retryKey: rawMap.containsKey('retryKey')
            ? _retryKey!
            : _zorphyDefault_retryKey(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AppReactionSpec',
      );
    }
    final map = <String, Object?>{};
    map['on'] = this.on;
    map['output'] = this.output;
    map['reactionId'] = this.reactionId;
    map['intent'] = this.intent;
    map['importUri'] = this.importUri;
    map['arguments'] = this.arguments;
    final _maxDepth = this.maxDepth;
    if (_maxDepth != null) {
      map['maxDepth'] = _maxDepth;
    }
    map['retryKey'] = this.retryKey;
    return map;
  }

  static Map<String, String> _zorphyDefault_arguments() {
    return const <String, String>{};
  }

  static List<String> _zorphyDefault_retryKey() {
    return const <String>[];
  }

  static ZorphyBoundaryResult<AppReactionSpec> fromJson(
    Map<String, dynamic> json,
  ) {
    return AppReactionSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AppReactionSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AppReactionSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      onPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: onPointer,
        get: (root) => root.on,
        set: (root, value) => root.copyWith(on: value as String),
      ),
      outputPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: outputPointer,
        get: (root) => root.output,
        set: (root, value) => root.copyWith(output: value as String),
      ),
      reactionIdPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: reactionIdPointer,
        get: (root) => root.reactionId,
        set: (root, value) => root.copyWith(reactionId: value as String),
      ),
      intentPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: intentPointer,
        get: (root) => root.intent,
        set: (root, value) => root.copyWith(intent: value as String),
      ),
      importUriPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: importUriPointer,
        get: (root) => root.importUri,
        set: (root, value) => root.copyWith(importUri: value as String),
      ),
      argumentsPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: argumentsPointer,
        get: (root) => root.arguments,
        set: (root, value) =>
            root.copyWith(arguments: value as Map<String, String>),
      ),
      maxDepthPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: maxDepthPointer,
        get: (root) => root.maxDepth,
        set: (root, value) => root.copyWith(maxDepth: value as int?),
      ),
      retryKeyPointer => ZorphyLens<AppReactionSpec, Object?>(
        path: retryKeyPointer,
        get: (root) => root.retryKey,
        set: (root, value) => root.copyWith(retryKey: value as List<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class AppReactionSpecCopyWith {
  AppReactionSpec call({
    String? on,
    String? output,
    String? reactionId,
    String? intent,
    String? importUri,
    Map<String, String>? arguments,
    Object? maxDepth = _sentinel,
    List<String>? retryKey,
  });
}

final class _AppReactionSpecCopyWith implements AppReactionSpecCopyWith {
  const _AppReactionSpecCopyWith(this._value);

  final AppReactionSpec _value;

  @override
  AppReactionSpec call({
    Object? on,
    Object? output,
    Object? reactionId,
    Object? intent,
    Object? importUri,
    Object? arguments,
    Object? maxDepth = _sentinel,
    Object? retryKey,
  }) {
    _value;
    return AppReactionSpec.fromTrusted(
      on: on == null ? _value.on : on as String,
      output: output == null ? _value.output : output as String,
      reactionId: reactionId == null ? _value.reactionId : reactionId as String,
      intent: intent == null ? _value.intent : intent as String,
      importUri: importUri == null ? _value.importUri : importUri as String,
      arguments: arguments == null
          ? _value.arguments
          : arguments as Map<String, String>,
      maxDepth: _zorphyCopyWithIdentical(maxDepth, _sentinel)
          ? _value.maxDepth
          : maxDepth as int?,
      retryKey: retryKey == null ? _value.retryKey : retryKey as List<String>,
    );
  }
}

class AppReactionSpecMockData {
  AppReactionSpecMockData._();

  static AppReactionSpec single({int seed = 0, int depth = 0}) {
    return AppReactionSpec.fromTrusted(
      on: 'on-${seed}',
      output: 'output-${seed}',
      reactionId: 'reactionid-${seed}',
      intent: 'intent-${seed}',
      importUri: 'importuri-${seed}',
      arguments: {'arguments-${seed}': 'arguments-${seed}'},
      maxDepth: seed % 97 + 927,
      retryKey: ['retrykey-${seed}'],
    );
  }

  static AppReactionSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AppReactionSpec> list({int count = 10}) {
    return List<AppReactionSpec>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AppReactionSpecWireFixtures {
  AppReactionSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AppReactionSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('on'));
    maps.add(Map<String, Object?>.of(base)..['on'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('output'));
    maps.add(Map<String, Object?>.of(base)..['output'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('reactionId'));
    maps.add(Map<String, Object?>.of(base)..['reactionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('intent'));
    maps.add(Map<String, Object?>.of(base)..['intent'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('importUri'));
    maps.add(Map<String, Object?>.of(base)..['importUri'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['arguments'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['maxDepth'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['retryKey'] = 'not-a-list');
    return maps;
  }
}

final class AppRouteSpec
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const AppRouteSpec({required this.name, required this.path});

  const AppRouteSpec.fromTrusted({required this.name, required this.path});

  final String name;

  final String path;

  static const AppRouteSpecLenses lenses = AppRouteSpecLenses();

  static const ZorphyValueDescriptor<AppRouteSpec> descriptor =
      _AppRouteSpecDescriptor._();

  static const String namePointer = '/name';

  static const String pathPointer = '/path';

  AppRouteSpecCopyWith get copyWith => _AppRouteSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppRouteSpec &&
        this.name == other.name &&
        this.path == other.path;
  }

  @override
  int get hashCode => Object.hashAll([name, path]);

  @override
  String toString() => 'AppRouteSpec(name: ${name}, path: ${path})';

  static ZorphyBoundaryResult<AppRouteSpec> fromWire(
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
      return BoundaryErr<AppRouteSpec>(
        targetType: 'AppRouteSpec',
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
        if (!<String>{'name', 'path'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<AppRouteSpec>(
        targetType: 'AppRouteSpec',
        violations: violations,
      );
    }
    return BoundaryOk<AppRouteSpec>(
      AppRouteSpec.fromTrusted(name: _name!, path: _path!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AppRouteSpec',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['path'] = this.path;
    return map;
  }

  static ZorphyBoundaryResult<AppRouteSpec> fromJson(
    Map<String, dynamic> json,
  ) {
    return AppRouteSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AppRouteSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AppRouteSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<AppRouteSpec, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      pathPointer => ZorphyLens<AppRouteSpec, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class AppRouteSpecCopyWith {
  AppRouteSpec call({String? name, String? path});
}

final class _AppRouteSpecCopyWith implements AppRouteSpecCopyWith {
  const _AppRouteSpecCopyWith(this._value);

  final AppRouteSpec _value;

  @override
  AppRouteSpec call({Object? name, Object? path}) {
    _value;
    return AppRouteSpec.fromTrusted(
      name: name == null ? _value.name : name as String,
      path: path == null ? _value.path : path as String,
    );
  }
}

class AppRouteSpecMockData {
  AppRouteSpecMockData._();

  static AppRouteSpec single({int seed = 0, int depth = 0}) {
    return AppRouteSpec.fromTrusted(name: 'name-${seed}', path: 'path-${seed}');
  }

  static AppRouteSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AppRouteSpec> list({int count = 10}) {
    return List<AppRouteSpec>.generate(count, (index) => single(seed: index));
  }
}

class AppRouteSpecWireFixtures {
  AppRouteSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AppRouteSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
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

/// Typed lenses over [AppTaskSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AppTaskSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AppTaskSpecLenses {
  const AppTaskSpecLenses();

  ZorphyLens<AppTaskSpec, String> get name =>
      const ZorphyLens<AppTaskSpec, String>(
        path: AppTaskSpec.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(AppTaskSpec root) => root.name;

  static AppTaskSpec _setName(AppTaskSpec root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<AppTaskSpec, String> get useCase =>
      const ZorphyLens<AppTaskSpec, String>(
        path: AppTaskSpec.useCasePointer,
        get: _getUseCase,
        set: _setUseCase,
      );

  static String _getUseCase(AppTaskSpec root) => root.useCase;

  static AppTaskSpec _setUseCase(AppTaskSpec root, String value) =>
      root.copyWith(useCase: value);

  ZorphyLens<AppTaskSpec, String> get importUri =>
      const ZorphyLens<AppTaskSpec, String>(
        path: AppTaskSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static String _getImportUri(AppTaskSpec root) => root.importUri;

  static AppTaskSpec _setImportUri(AppTaskSpec root, String value) =>
      root.copyWith(importUri: value);

  ZorphyLens<AppTaskSpec, String?> get fieldName =>
      const ZorphyLens<AppTaskSpec, String?>(
        path: AppTaskSpec.fieldNamePointer,
        get: _getFieldName,
        set: _setFieldName,
      );

  static String? _getFieldName(AppTaskSpec root) => root.fieldName;

  static AppTaskSpec _setFieldName(AppTaskSpec root, String? value) =>
      root.copyWith(fieldName: value);

  ZorphyLens<AppTaskSpec, Map<String, String>> get constructorArgs =>
      const ZorphyLens<AppTaskSpec, Map<String, String>>(
        path: AppTaskSpec.constructorArgsPointer,
        get: _getConstructorArgs,
        set: _setConstructorArgs,
      );

  static Map<String, String> _getConstructorArgs(AppTaskSpec root) =>
      root.constructorArgs;

  static AppTaskSpec _setConstructorArgs(
    AppTaskSpec root,
    Map<String, String> value,
  ) => root.copyWith(constructorArgs: value);
}

/// Typed lenses over [AppReactionSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AppReactionSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AppReactionSpecLenses {
  const AppReactionSpecLenses();

  ZorphyLens<AppReactionSpec, String> get on =>
      const ZorphyLens<AppReactionSpec, String>(
        path: AppReactionSpec.onPointer,
        get: _getOn,
        set: _setOn,
      );

  static String _getOn(AppReactionSpec root) => root.on;

  static AppReactionSpec _setOn(AppReactionSpec root, String value) =>
      root.copyWith(on: value);

  ZorphyLens<AppReactionSpec, String> get output =>
      const ZorphyLens<AppReactionSpec, String>(
        path: AppReactionSpec.outputPointer,
        get: _getOutput,
        set: _setOutput,
      );

  static String _getOutput(AppReactionSpec root) => root.output;

  static AppReactionSpec _setOutput(AppReactionSpec root, String value) =>
      root.copyWith(output: value);

  ZorphyLens<AppReactionSpec, String> get reactionId =>
      const ZorphyLens<AppReactionSpec, String>(
        path: AppReactionSpec.reactionIdPointer,
        get: _getReactionId,
        set: _setReactionId,
      );

  static String _getReactionId(AppReactionSpec root) => root.reactionId;

  static AppReactionSpec _setReactionId(AppReactionSpec root, String value) =>
      root.copyWith(reactionId: value);

  ZorphyLens<AppReactionSpec, String> get intent =>
      const ZorphyLens<AppReactionSpec, String>(
        path: AppReactionSpec.intentPointer,
        get: _getIntent,
        set: _setIntent,
      );

  static String _getIntent(AppReactionSpec root) => root.intent;

  static AppReactionSpec _setIntent(AppReactionSpec root, String value) =>
      root.copyWith(intent: value);

  ZorphyLens<AppReactionSpec, String> get importUri =>
      const ZorphyLens<AppReactionSpec, String>(
        path: AppReactionSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static String _getImportUri(AppReactionSpec root) => root.importUri;

  static AppReactionSpec _setImportUri(AppReactionSpec root, String value) =>
      root.copyWith(importUri: value);

  ZorphyLens<AppReactionSpec, Map<String, String>> get arguments =>
      const ZorphyLens<AppReactionSpec, Map<String, String>>(
        path: AppReactionSpec.argumentsPointer,
        get: _getArguments,
        set: _setArguments,
      );

  static Map<String, String> _getArguments(AppReactionSpec root) =>
      root.arguments;

  static AppReactionSpec _setArguments(
    AppReactionSpec root,
    Map<String, String> value,
  ) => root.copyWith(arguments: value);

  ZorphyLens<AppReactionSpec, int?> get maxDepth =>
      const ZorphyLens<AppReactionSpec, int?>(
        path: AppReactionSpec.maxDepthPointer,
        get: _getMaxDepth,
        set: _setMaxDepth,
      );

  static int? _getMaxDepth(AppReactionSpec root) => root.maxDepth;

  static AppReactionSpec _setMaxDepth(AppReactionSpec root, int? value) =>
      root.copyWith(maxDepth: value);

  ZorphyLens<AppReactionSpec, List<String>> get retryKey =>
      const ZorphyLens<AppReactionSpec, List<String>>(
        path: AppReactionSpec.retryKeyPointer,
        get: _getRetryKey,
        set: _setRetryKey,
      );

  static List<String> _getRetryKey(AppReactionSpec root) => root.retryKey;

  static AppReactionSpec _setRetryKey(
    AppReactionSpec root,
    List<String> value,
  ) => root.copyWith(retryKey: value);
}

/// Typed lenses over [AppRouteSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AppRouteSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AppRouteSpecLenses {
  const AppRouteSpecLenses();

  ZorphyLens<AppRouteSpec, String> get name =>
      const ZorphyLens<AppRouteSpec, String>(
        path: AppRouteSpec.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(AppRouteSpec root) => root.name;

  static AppRouteSpec _setName(AppRouteSpec root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<AppRouteSpec, String> get path =>
      const ZorphyLens<AppRouteSpec, String>(
        path: AppRouteSpec.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(AppRouteSpec root) => root.path;

  static AppRouteSpec _setPath(AppRouteSpec root, String value) =>
      root.copyWith(path: value);
}

/// Typed field descriptors over [AppTaskSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AppTaskSpecFields.all`.
abstract final class AppTaskSpecFields {
  static const ZorphyField<AppTaskSpec, String> name =
      ZorphyField<AppTaskSpec, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: AppTaskSpec.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<AppTaskSpec, String> useCase =
      ZorphyField<AppTaskSpec, String>(
        name: 'useCase',
        jsonKey: 'useCase',
        pointer: AppTaskSpec.useCasePointer,
        get: _getUseCase,
        set: _setUseCase,
      );

  static const ZorphyField<AppTaskSpec, String> importUri =
      ZorphyField<AppTaskSpec, String>(
        name: 'importUri',
        jsonKey: 'importUri',
        pointer: AppTaskSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static const ZorphyField<AppTaskSpec, String?> fieldName =
      ZorphyField<AppTaskSpec, String?>(
        name: 'fieldName',
        jsonKey: 'fieldName',
        pointer: AppTaskSpec.fieldNamePointer,
        get: _getFieldName,
        set: _setFieldName,
      );

  static const ZorphyField<AppTaskSpec, Map<String, String>> constructorArgs =
      ZorphyField<AppTaskSpec, Map<String, String>>(
        name: 'constructorArgs',
        jsonKey: 'constructorArgs',
        pointer: AppTaskSpec.constructorArgsPointer,
        get: _getConstructorArgs,
        set: _setConstructorArgs,
      );

  static final List<ZorphyField<AppTaskSpec, Object?>> all = List.unmodifiable([
    name.asObject,
    useCase.asObject,
    importUri.asObject,
    fieldName.asObject,
    constructorArgs.asObject,
  ]);

  static String _getName(AppTaskSpec root) => root.name;

  static AppTaskSpec _setName(AppTaskSpec root, String value) =>
      root.copyWith(name: value);

  static String _getUseCase(AppTaskSpec root) => root.useCase;

  static AppTaskSpec _setUseCase(AppTaskSpec root, String value) =>
      root.copyWith(useCase: value);

  static String _getImportUri(AppTaskSpec root) => root.importUri;

  static AppTaskSpec _setImportUri(AppTaskSpec root, String value) =>
      root.copyWith(importUri: value);

  static String? _getFieldName(AppTaskSpec root) => root.fieldName;

  static AppTaskSpec _setFieldName(AppTaskSpec root, String? value) =>
      root.copyWith(fieldName: value);

  static Map<String, String> _getConstructorArgs(AppTaskSpec root) =>
      root.constructorArgs;

  static AppTaskSpec _setConstructorArgs(
    AppTaskSpec root,
    Map<String, String> value,
  ) => root.copyWith(constructorArgs: value);
}

/// Typed field descriptors over [AppReactionSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AppReactionSpecFields.all`.
abstract final class AppReactionSpecFields {
  static const ZorphyField<AppReactionSpec, String> on =
      ZorphyField<AppReactionSpec, String>(
        name: 'on',
        jsonKey: 'on',
        pointer: AppReactionSpec.onPointer,
        get: _getOn,
        set: _setOn,
      );

  static const ZorphyField<AppReactionSpec, String> output =
      ZorphyField<AppReactionSpec, String>(
        name: 'output',
        jsonKey: 'output',
        pointer: AppReactionSpec.outputPointer,
        get: _getOutput,
        set: _setOutput,
      );

  static const ZorphyField<AppReactionSpec, String> reactionId =
      ZorphyField<AppReactionSpec, String>(
        name: 'reactionId',
        jsonKey: 'reactionId',
        pointer: AppReactionSpec.reactionIdPointer,
        get: _getReactionId,
        set: _setReactionId,
      );

  static const ZorphyField<AppReactionSpec, String> intent =
      ZorphyField<AppReactionSpec, String>(
        name: 'intent',
        jsonKey: 'intent',
        pointer: AppReactionSpec.intentPointer,
        get: _getIntent,
        set: _setIntent,
      );

  static const ZorphyField<AppReactionSpec, String> importUri =
      ZorphyField<AppReactionSpec, String>(
        name: 'importUri',
        jsonKey: 'importUri',
        pointer: AppReactionSpec.importUriPointer,
        get: _getImportUri,
        set: _setImportUri,
      );

  static const ZorphyField<AppReactionSpec, Map<String, String>> arguments =
      ZorphyField<AppReactionSpec, Map<String, String>>(
        name: 'arguments',
        jsonKey: 'arguments',
        pointer: AppReactionSpec.argumentsPointer,
        get: _getArguments,
        set: _setArguments,
      );

  static const ZorphyField<AppReactionSpec, int?> maxDepth =
      ZorphyField<AppReactionSpec, int?>(
        name: 'maxDepth',
        jsonKey: 'maxDepth',
        pointer: AppReactionSpec.maxDepthPointer,
        get: _getMaxDepth,
        set: _setMaxDepth,
      );

  static const ZorphyField<AppReactionSpec, List<String>> retryKey =
      ZorphyField<AppReactionSpec, List<String>>(
        name: 'retryKey',
        jsonKey: 'retryKey',
        pointer: AppReactionSpec.retryKeyPointer,
        get: _getRetryKey,
        set: _setRetryKey,
      );

  static final List<ZorphyField<AppReactionSpec, Object?>> all =
      List.unmodifiable([
        on.asObject,
        output.asObject,
        reactionId.asObject,
        intent.asObject,
        importUri.asObject,
        arguments.asObject,
        maxDepth.asObject,
        retryKey.asObject,
      ]);

  static String _getOn(AppReactionSpec root) => root.on;

  static AppReactionSpec _setOn(AppReactionSpec root, String value) =>
      root.copyWith(on: value);

  static String _getOutput(AppReactionSpec root) => root.output;

  static AppReactionSpec _setOutput(AppReactionSpec root, String value) =>
      root.copyWith(output: value);

  static String _getReactionId(AppReactionSpec root) => root.reactionId;

  static AppReactionSpec _setReactionId(AppReactionSpec root, String value) =>
      root.copyWith(reactionId: value);

  static String _getIntent(AppReactionSpec root) => root.intent;

  static AppReactionSpec _setIntent(AppReactionSpec root, String value) =>
      root.copyWith(intent: value);

  static String _getImportUri(AppReactionSpec root) => root.importUri;

  static AppReactionSpec _setImportUri(AppReactionSpec root, String value) =>
      root.copyWith(importUri: value);

  static Map<String, String> _getArguments(AppReactionSpec root) =>
      root.arguments;

  static AppReactionSpec _setArguments(
    AppReactionSpec root,
    Map<String, String> value,
  ) => root.copyWith(arguments: value);

  static int? _getMaxDepth(AppReactionSpec root) => root.maxDepth;

  static AppReactionSpec _setMaxDepth(AppReactionSpec root, int? value) =>
      root.copyWith(maxDepth: value);

  static List<String> _getRetryKey(AppReactionSpec root) => root.retryKey;

  static AppReactionSpec _setRetryKey(
    AppReactionSpec root,
    List<String> value,
  ) => root.copyWith(retryKey: value);
}

/// Typed field descriptors over [AppRouteSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AppRouteSpecFields.all`.
abstract final class AppRouteSpecFields {
  static const ZorphyField<AppRouteSpec, String> name =
      ZorphyField<AppRouteSpec, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: AppRouteSpec.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<AppRouteSpec, String> path =
      ZorphyField<AppRouteSpec, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: AppRouteSpec.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static final List<ZorphyField<AppRouteSpec, Object?>> all = List.unmodifiable(
    [name.asObject, path.asObject],
  );

  static String _getName(AppRouteSpec root) => root.name;

  static AppRouteSpec _setName(AppRouteSpec root, String value) =>
      root.copyWith(name: value);

  static String _getPath(AppRouteSpec root) => root.path;

  static AppRouteSpec _setPath(AppRouteSpec root, String value) =>
      root.copyWith(path: value);
}

/// The reflection-free value descriptor for [AppTaskSpec] (arrrrny/zorphy#1167).
final class _AppTaskSpecDescriptor
    implements ZorphyValueDescriptor<AppTaskSpec> {
  const _AppTaskSpecDescriptor._();

  static final List<ZorphyDescriptorField<AppTaskSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AppTaskSpec, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<AppTaskSpec, Object?>(
      'useCase',
      (entity) => entity.useCase,
      (entity, value) => entity.copyWith(useCase: value as String),
    )),
    (ZorphyDescriptorField<AppTaskSpec, Object?>(
      'importUri',
      (entity) => entity.importUri,
      (entity, value) => entity.copyWith(importUri: value as String),
    )),
    (ZorphyDescriptorField<AppTaskSpec, Object?>(
      'fieldName',
      (entity) => entity.fieldName,
      (entity, value) => entity.copyWith(fieldName: value as String?),
    )),
    (ZorphyDescriptorField<AppTaskSpec, Object?>(
      'constructorArgs',
      (entity) => entity.constructorArgs,
      (entity, value) =>
          entity.copyWith(constructorArgs: value as Map<String, String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AppTaskSpec.namePointer,
    AppTaskSpec.useCasePointer,
    AppTaskSpec.importUriPointer,
    AppTaskSpec.fieldNamePointer,
    AppTaskSpec.constructorArgsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AppTaskSpec.namePointer,
    AppTaskSpec.useCasePointer,
    AppTaskSpec.importUriPointer,
    AppTaskSpec.fieldNamePointer,
    AppTaskSpec.constructorArgsPointer,
  ];

  String get typeName {
    return 'AppTaskSpec';
  }

  List<ZorphyDescriptorField<AppTaskSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<AppTaskSpec, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<AppTaskSpec, Object?>(
        'useCase',
        (entity) => entity.useCase,
        (entity, value) => entity.copyWith(useCase: value as String),
      ),
      ZorphyDescriptorField<AppTaskSpec, Object?>(
        'importUri',
        (entity) => entity.importUri,
        (entity, value) => entity.copyWith(importUri: value as String),
      ),
      ZorphyDescriptorField<AppTaskSpec, Object?>(
        'fieldName',
        (entity) => entity.fieldName,
        (entity, value) => entity.copyWith(fieldName: value as String?),
      ),
      ZorphyDescriptorField<AppTaskSpec, Object?>(
        'constructorArgs',
        (entity) => entity.constructorArgs,
        (entity, value) =>
            entity.copyWith(constructorArgs: value as Map<String, String>),
      ),
    ];
  }

  Map<String, Object?> toWire(AppTaskSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AppTaskSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AppTaskSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AppTaskSpec, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AppTaskSpec, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [AppReactionSpec] (arrrrny/zorphy#1167).
final class _AppReactionSpecDescriptor
    implements ZorphyValueDescriptor<AppReactionSpec> {
  const _AppReactionSpecDescriptor._();

  static final List<ZorphyDescriptorField<AppReactionSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'on',
      (entity) => entity.on,
      (entity, value) => entity.copyWith(on: value as String),
    )),
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'output',
      (entity) => entity.output,
      (entity, value) => entity.copyWith(output: value as String),
    )),
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'reactionId',
      (entity) => entity.reactionId,
      (entity, value) => entity.copyWith(reactionId: value as String),
    )),
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'intent',
      (entity) => entity.intent,
      (entity, value) => entity.copyWith(intent: value as String),
    )),
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'importUri',
      (entity) => entity.importUri,
      (entity, value) => entity.copyWith(importUri: value as String),
    )),
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'arguments',
      (entity) => entity.arguments,
      (entity, value) =>
          entity.copyWith(arguments: value as Map<String, String>),
    )),
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'maxDepth',
      (entity) => entity.maxDepth,
      (entity, value) => entity.copyWith(maxDepth: value as int?),
    )),
    (ZorphyDescriptorField<AppReactionSpec, Object?>(
      'retryKey',
      (entity) => entity.retryKey,
      (entity, value) => entity.copyWith(retryKey: value as List<String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AppReactionSpec.onPointer,
    AppReactionSpec.outputPointer,
    AppReactionSpec.reactionIdPointer,
    AppReactionSpec.intentPointer,
    AppReactionSpec.importUriPointer,
    AppReactionSpec.argumentsPointer,
    AppReactionSpec.maxDepthPointer,
    AppReactionSpec.retryKeyPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AppReactionSpec.onPointer,
    AppReactionSpec.outputPointer,
    AppReactionSpec.reactionIdPointer,
    AppReactionSpec.intentPointer,
    AppReactionSpec.importUriPointer,
    AppReactionSpec.argumentsPointer,
    AppReactionSpec.maxDepthPointer,
    AppReactionSpec.retryKeyPointer,
  ];

  String get typeName {
    return 'AppReactionSpec';
  }

  List<ZorphyDescriptorField<AppReactionSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'on',
        (entity) => entity.on,
        (entity, value) => entity.copyWith(on: value as String),
      ),
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'output',
        (entity) => entity.output,
        (entity, value) => entity.copyWith(output: value as String),
      ),
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'reactionId',
        (entity) => entity.reactionId,
        (entity, value) => entity.copyWith(reactionId: value as String),
      ),
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'intent',
        (entity) => entity.intent,
        (entity, value) => entity.copyWith(intent: value as String),
      ),
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'importUri',
        (entity) => entity.importUri,
        (entity, value) => entity.copyWith(importUri: value as String),
      ),
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'arguments',
        (entity) => entity.arguments,
        (entity, value) =>
            entity.copyWith(arguments: value as Map<String, String>),
      ),
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'maxDepth',
        (entity) => entity.maxDepth,
        (entity, value) => entity.copyWith(maxDepth: value as int?),
      ),
      ZorphyDescriptorField<AppReactionSpec, Object?>(
        'retryKey',
        (entity) => entity.retryKey,
        (entity, value) => entity.copyWith(retryKey: value as List<String>),
      ),
    ];
  }

  Map<String, Object?> toWire(AppReactionSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AppReactionSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AppReactionSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AppReactionSpec, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AppReactionSpec, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [AppRouteSpec] (arrrrny/zorphy#1167).
final class _AppRouteSpecDescriptor
    implements ZorphyValueDescriptor<AppRouteSpec> {
  const _AppRouteSpecDescriptor._();

  static final List<ZorphyDescriptorField<AppRouteSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AppRouteSpec, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<AppRouteSpec, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AppRouteSpec.namePointer,
    AppRouteSpec.pathPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AppRouteSpec.namePointer,
    AppRouteSpec.pathPointer,
  ];

  String get typeName {
    return 'AppRouteSpec';
  }

  List<ZorphyDescriptorField<AppRouteSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<AppRouteSpec, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<AppRouteSpec, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(AppRouteSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AppRouteSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AppRouteSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AppRouteSpec, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AppRouteSpec, Object?>? _descriptorByPointer(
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
