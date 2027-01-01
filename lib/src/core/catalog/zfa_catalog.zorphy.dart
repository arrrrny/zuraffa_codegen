// dart format width=80
part of 'zfa_catalog.dart';

// ignore_for_file: type=lint
final class ZfaFieldSymbol
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaFieldSymbol({required this.name, required this.valueType});

  const ZfaFieldSymbol.fromTrusted({
    required this.name,
    required this.valueType,
  });

  final String name;

  final String valueType;

  static const ZfaFieldSymbolLenses lenses = ZfaFieldSymbolLenses();

  static const ZorphyValueDescriptor<ZfaFieldSymbol> descriptor =
      _ZfaFieldSymbolDescriptor._();

  static const String namePointer = '/name';

  static const String valueTypePointer = '/valueType';

  ZfaFieldSymbolCopyWith get copyWith => _ZfaFieldSymbolCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaFieldSymbol &&
        this.name == other.name &&
        this.valueType == other.valueType;
  }

  @override
  int get hashCode => Object.hashAll([name, valueType]);

  @override
  String toString() => 'ZfaFieldSymbol(name: ${name}, valueType: ${valueType})';

  static ZorphyBoundaryResult<ZfaFieldSymbol> fromWire(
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
      return BoundaryErr<ZfaFieldSymbol>(
        targetType: 'ZfaFieldSymbol',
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
        if (!<String>{'name', 'valueType'}.contains(key)) {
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
    final Object? raw_valueType = rawMap['valueType'];
    final String? _valueType = _boundaryAs<String>(
      raw_valueType,
      valueTypePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaFieldSymbol>(
        targetType: 'ZfaFieldSymbol',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaFieldSymbol>(
      ZfaFieldSymbol.fromTrusted(name: _name!, valueType: _valueType!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaFieldSymbol',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['valueType'] = this.valueType;
    return map;
  }

  static ZorphyBoundaryResult<ZfaFieldSymbol> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaFieldSymbol.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaFieldSymbol].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaFieldSymbol, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<ZfaFieldSymbol, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      valueTypePointer => ZorphyLens<ZfaFieldSymbol, Object?>(
        path: valueTypePointer,
        get: (root) => root.valueType,
        set: (root, value) => root.copyWith(valueType: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaFieldSymbolCopyWith {
  ZfaFieldSymbol call({String? name, String? valueType});
}

final class _ZfaFieldSymbolCopyWith implements ZfaFieldSymbolCopyWith {
  const _ZfaFieldSymbolCopyWith(this._value);

  final ZfaFieldSymbol _value;

  @override
  ZfaFieldSymbol call({Object? name, Object? valueType}) {
    _value;
    return ZfaFieldSymbol.fromTrusted(
      name: name == null ? _value.name : name as String,
      valueType: valueType == null ? _value.valueType : valueType as String,
    );
  }
}

class ZfaFieldSymbolMockData {
  ZfaFieldSymbolMockData._();

  static ZfaFieldSymbol single({int seed = 0, int depth = 0}) {
    return ZfaFieldSymbol.fromTrusted(
      name: 'name-${seed}',
      valueType: 'valuetype-${seed}',
    );
  }

  static ZfaFieldSymbol? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaFieldSymbol> list({int count = 10}) {
    return List<ZfaFieldSymbol>.generate(count, (index) => single(seed: index));
  }
}

class ZfaFieldSymbolWireFixtures {
  ZfaFieldSymbolWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaFieldSymbolMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('valueType'));
    maps.add(Map<String, Object?>.of(base)..['valueType'] = 12345);
    return maps;
  }
}

final class ZfaEntitySymbol
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaEntitySymbol({
    required this.name,
    required this.principalKey,
    required this.fields,
  });

  ZfaEntitySymbol.fromTrusted({
    required this.name,
    required this.principalKey,
    required List<ZfaFieldSymbol> fields,
  }) : fields = List<ZfaFieldSymbol>.unmodifiable(fields);

  final String name;

  final String principalKey;

  final List<ZfaFieldSymbol> fields;

  static const ZfaEntitySymbolLenses lenses = ZfaEntitySymbolLenses();

  static const ZorphyValueDescriptor<ZfaEntitySymbol> descriptor =
      _ZfaEntitySymbolDescriptor._();

  static const String namePointer = '/name';

  static const String principalKeyPointer = '/principalKey';

  static const String fieldsPointer = '/fields';

  ZfaEntitySymbolCopyWith get copyWith => _ZfaEntitySymbolCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaEntitySymbol &&
        this.name == other.name &&
        this.principalKey == other.principalKey &&
        ZorphyCollections.equals(this.fields, other.fields);
  }

  @override
  int get hashCode =>
      Object.hashAll([name, principalKey, ZorphyCollections.hash(fields)]);

  @override
  String toString() =>
      'ZfaEntitySymbol(name: ${name}, principalKey: ${principalKey}, fields: ${fields})';

  static ZorphyBoundaryResult<ZfaEntitySymbol> fromWire(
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
      return BoundaryErr<ZfaEntitySymbol>(
        targetType: 'ZfaEntitySymbol',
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
        if (!<String>{'name', 'principalKey', 'fields'}.contains(key)) {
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
    final Object? raw_principalKey = rawMap['principalKey'];
    final String? _principalKey = _boundaryAs<String>(
      raw_principalKey,
      principalKeyPointer,
      violations,
    );
    final Object? raw_fields = rawMap['fields'];
    List<ZfaFieldSymbol>? _fields;
    final list_fields = _boundaryList(raw_fields, fieldsPointer, violations);
    if (list_fields != null) {
      final decoded_fields = <ZfaFieldSymbol>[];
      for (var i = 0; i < list_fields.length; i++) {
        final path_fields = fieldsPointer + '[$i]';
        final element_fields = _boundaryObject(
          list_fields[i],
          path_fields,
          violations,
        );
        if (element_fields != null) {
          ZfaFieldSymbol.fromWire(
            element_fields,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_fields.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_fields),
            ),
          );
        }
      }
      _fields = decoded_fields;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaEntitySymbol>(
        targetType: 'ZfaEntitySymbol',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaEntitySymbol>(
      ZfaEntitySymbol.fromTrusted(
        name: _name!,
        principalKey: _principalKey!,
        fields: _fields!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaEntitySymbol',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['principalKey'] = this.principalKey;
    map['fields'] = this.fields
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<ZfaEntitySymbol> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaEntitySymbol.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaEntitySymbol].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaEntitySymbol, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<ZfaEntitySymbol, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      principalKeyPointer => ZorphyLens<ZfaEntitySymbol, Object?>(
        path: principalKeyPointer,
        get: (root) => root.principalKey,
        set: (root, value) => root.copyWith(principalKey: value as String),
      ),
      fieldsPointer => ZorphyLens<ZfaEntitySymbol, Object?>(
        path: fieldsPointer,
        get: (root) => root.fields,
        set: (root, value) =>
            root.copyWith(fields: value as List<ZfaFieldSymbol>),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaEntitySymbolCopyWith {
  ZfaEntitySymbol call({
    String? name,
    String? principalKey,
    List<ZfaFieldSymbol>? fields,
  });
}

final class _ZfaEntitySymbolCopyWith implements ZfaEntitySymbolCopyWith {
  const _ZfaEntitySymbolCopyWith(this._value);

  final ZfaEntitySymbol _value;

  @override
  ZfaEntitySymbol call({Object? name, Object? principalKey, Object? fields}) {
    _value;
    return ZfaEntitySymbol.fromTrusted(
      name: name == null ? _value.name : name as String,
      principalKey: principalKey == null
          ? _value.principalKey
          : principalKey as String,
      fields: fields == null ? _value.fields : fields as List<ZfaFieldSymbol>,
    );
  }
}

class ZfaEntitySymbolMockData {
  ZfaEntitySymbolMockData._();

  static ZfaEntitySymbol single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaEntitySymbolMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaEntitySymbol.fromTrusted(
      name: 'name-${seed}',
      principalKey: 'principalkey-${seed}',
      fields: [
        ?ZfaFieldSymbolMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static ZfaEntitySymbol? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaEntitySymbol> list({int count = 10}) {
    return List<ZfaEntitySymbol>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ZfaEntitySymbolWireFixtures {
  ZfaEntitySymbolWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaEntitySymbolMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('principalKey'));
    maps.add(Map<String, Object?>.of(base)..['principalKey'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('fields'));
    maps.add(Map<String, Object?>.of(base)..['fields'] = 'not-a-list');
    return maps;
  }
}

final class ZfaServiceSymbol
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaServiceSymbol({required this.capability});

  const ZfaServiceSymbol.fromTrusted({required this.capability});

  final String capability;

  static const ZfaServiceSymbolLenses lenses = ZfaServiceSymbolLenses();

  static const ZorphyValueDescriptor<ZfaServiceSymbol> descriptor =
      _ZfaServiceSymbolDescriptor._();

  static const String capabilityPointer = '/capability';

  ZfaServiceSymbolCopyWith get copyWith => _ZfaServiceSymbolCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaServiceSymbol && this.capability == other.capability;
  }

  @override
  int get hashCode => Object.hashAll([capability]);

  @override
  String toString() => 'ZfaServiceSymbol(capability: ${capability})';

  static ZorphyBoundaryResult<ZfaServiceSymbol> fromWire(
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
      return BoundaryErr<ZfaServiceSymbol>(
        targetType: 'ZfaServiceSymbol',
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
        if (!<String>{'capability'}.contains(key)) {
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
    final Object? raw_capability = rawMap['capability'];
    final String? _capability = _boundaryAs<String>(
      raw_capability,
      capabilityPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaServiceSymbol>(
        targetType: 'ZfaServiceSymbol',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaServiceSymbol>(
      ZfaServiceSymbol.fromTrusted(capability: _capability!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaServiceSymbol',
      );
    }
    final map = <String, Object?>{};
    map['capability'] = this.capability;
    return map;
  }

  static ZorphyBoundaryResult<ZfaServiceSymbol> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaServiceSymbol.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaServiceSymbol].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaServiceSymbol, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      capabilityPointer => ZorphyLens<ZfaServiceSymbol, Object?>(
        path: capabilityPointer,
        get: (root) => root.capability,
        set: (root, value) => root.copyWith(capability: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaServiceSymbolCopyWith {
  ZfaServiceSymbol call({String? capability});
}

final class _ZfaServiceSymbolCopyWith implements ZfaServiceSymbolCopyWith {
  const _ZfaServiceSymbolCopyWith(this._value);

  final ZfaServiceSymbol _value;

  @override
  ZfaServiceSymbol call({Object? capability}) {
    _value;
    return ZfaServiceSymbol.fromTrusted(
      capability: capability == null ? _value.capability : capability as String,
    );
  }
}

class ZfaServiceSymbolMockData {
  ZfaServiceSymbolMockData._();

  static ZfaServiceSymbol single({int seed = 0, int depth = 0}) {
    return ZfaServiceSymbol.fromTrusted(capability: 'capability-${seed}');
  }

  static ZfaServiceSymbol? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaServiceSymbol> list({int count = 10}) {
    return List<ZfaServiceSymbol>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ZfaServiceSymbolWireFixtures {
  ZfaServiceSymbolWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaServiceSymbolMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('capability'));
    maps.add(Map<String, Object?>.of(base)..['capability'] = 12345);
    return maps;
  }
}

final class ZfaProviderSymbol
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaProviderSymbol({required this.driver, required this.capability});

  const ZfaProviderSymbol.fromTrusted({
    required this.driver,
    required this.capability,
  });

  final String driver;

  final String capability;

  static const ZfaProviderSymbolLenses lenses = ZfaProviderSymbolLenses();

  static const ZorphyValueDescriptor<ZfaProviderSymbol> descriptor =
      _ZfaProviderSymbolDescriptor._();

  static const String driverPointer = '/driver';

  static const String capabilityPointer = '/capability';

  ZfaProviderSymbolCopyWith get copyWith => _ZfaProviderSymbolCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaProviderSymbol &&
        this.driver == other.driver &&
        this.capability == other.capability;
  }

  @override
  int get hashCode => Object.hashAll([driver, capability]);

  @override
  String toString() =>
      'ZfaProviderSymbol(driver: ${driver}, capability: ${capability})';

  static ZorphyBoundaryResult<ZfaProviderSymbol> fromWire(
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
      return BoundaryErr<ZfaProviderSymbol>(
        targetType: 'ZfaProviderSymbol',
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
        if (!<String>{'driver', 'capability'}.contains(key)) {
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
    final Object? raw_driver = rawMap['driver'];
    final String? _driver = _boundaryAs<String>(
      raw_driver,
      driverPointer,
      violations,
    );
    final Object? raw_capability = rawMap['capability'];
    final String? _capability = _boundaryAs<String>(
      raw_capability,
      capabilityPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaProviderSymbol>(
        targetType: 'ZfaProviderSymbol',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaProviderSymbol>(
      ZfaProviderSymbol.fromTrusted(driver: _driver!, capability: _capability!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaProviderSymbol',
      );
    }
    final map = <String, Object?>{};
    map['driver'] = this.driver;
    map['capability'] = this.capability;
    return map;
  }

  static ZorphyBoundaryResult<ZfaProviderSymbol> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaProviderSymbol.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaProviderSymbol].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaProviderSymbol, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      driverPointer => ZorphyLens<ZfaProviderSymbol, Object?>(
        path: driverPointer,
        get: (root) => root.driver,
        set: (root, value) => root.copyWith(driver: value as String),
      ),
      capabilityPointer => ZorphyLens<ZfaProviderSymbol, Object?>(
        path: capabilityPointer,
        get: (root) => root.capability,
        set: (root, value) => root.copyWith(capability: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaProviderSymbolCopyWith {
  ZfaProviderSymbol call({String? driver, String? capability});
}

final class _ZfaProviderSymbolCopyWith implements ZfaProviderSymbolCopyWith {
  const _ZfaProviderSymbolCopyWith(this._value);

  final ZfaProviderSymbol _value;

  @override
  ZfaProviderSymbol call({Object? driver, Object? capability}) {
    _value;
    return ZfaProviderSymbol.fromTrusted(
      driver: driver == null ? _value.driver : driver as String,
      capability: capability == null ? _value.capability : capability as String,
    );
  }
}

class ZfaProviderSymbolMockData {
  ZfaProviderSymbolMockData._();

  static ZfaProviderSymbol single({int seed = 0, int depth = 0}) {
    return ZfaProviderSymbol.fromTrusted(
      driver: 'driver-${seed}',
      capability: 'capability-${seed}',
    );
  }

  static ZfaProviderSymbol? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaProviderSymbol> list({int count = 10}) {
    return List<ZfaProviderSymbol>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ZfaProviderSymbolWireFixtures {
  ZfaProviderSymbolWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaProviderSymbolMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('driver'));
    maps.add(Map<String, Object?>.of(base)..['driver'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('capability'));
    maps.add(Map<String, Object?>.of(base)..['capability'] = 12345);
    return maps;
  }
}

final class ZfaRouteSymbol
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaRouteSymbol({required this.className, required this.path});

  const ZfaRouteSymbol.fromTrusted({
    required this.className,
    required this.path,
  });

  final String className;

  final String path;

  static const ZfaRouteSymbolLenses lenses = ZfaRouteSymbolLenses();

  static const ZorphyValueDescriptor<ZfaRouteSymbol> descriptor =
      _ZfaRouteSymbolDescriptor._();

  static const String classNamePointer = '/className';

  static const String pathPointer = '/path';

  ZfaRouteSymbolCopyWith get copyWith => _ZfaRouteSymbolCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaRouteSymbol &&
        this.className == other.className &&
        this.path == other.path;
  }

  @override
  int get hashCode => Object.hashAll([className, path]);

  @override
  String toString() => 'ZfaRouteSymbol(className: ${className}, path: ${path})';

  static ZorphyBoundaryResult<ZfaRouteSymbol> fromWire(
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
      return BoundaryErr<ZfaRouteSymbol>(
        targetType: 'ZfaRouteSymbol',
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
        if (!<String>{'className', 'path'}.contains(key)) {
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
    final Object? raw_className = rawMap['className'];
    final String? _className = _boundaryAs<String>(
      raw_className,
      classNamePointer,
      violations,
    );
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaRouteSymbol>(
        targetType: 'ZfaRouteSymbol',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaRouteSymbol>(
      ZfaRouteSymbol.fromTrusted(className: _className!, path: _path!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaRouteSymbol',
      );
    }
    final map = <String, Object?>{};
    map['className'] = this.className;
    map['path'] = this.path;
    return map;
  }

  static ZorphyBoundaryResult<ZfaRouteSymbol> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaRouteSymbol.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaRouteSymbol].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaRouteSymbol, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      classNamePointer => ZorphyLens<ZfaRouteSymbol, Object?>(
        path: classNamePointer,
        get: (root) => root.className,
        set: (root, value) => root.copyWith(className: value as String),
      ),
      pathPointer => ZorphyLens<ZfaRouteSymbol, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaRouteSymbolCopyWith {
  ZfaRouteSymbol call({String? className, String? path});
}

final class _ZfaRouteSymbolCopyWith implements ZfaRouteSymbolCopyWith {
  const _ZfaRouteSymbolCopyWith(this._value);

  final ZfaRouteSymbol _value;

  @override
  ZfaRouteSymbol call({Object? className, Object? path}) {
    _value;
    return ZfaRouteSymbol.fromTrusted(
      className: className == null ? _value.className : className as String,
      path: path == null ? _value.path : path as String,
    );
  }
}

class ZfaRouteSymbolMockData {
  ZfaRouteSymbolMockData._();

  static ZfaRouteSymbol single({int seed = 0, int depth = 0}) {
    return ZfaRouteSymbol.fromTrusted(
      className: 'classname-${seed}',
      path: 'path-${seed}',
    );
  }

  static ZfaRouteSymbol? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaRouteSymbol> list({int count = 10}) {
    return List<ZfaRouteSymbol>.generate(count, (index) => single(seed: index));
  }
}

class ZfaRouteSymbolWireFixtures {
  ZfaRouteSymbolWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaRouteSymbolMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('className'));
    maps.add(Map<String, Object?>.of(base)..['className'] = 12345);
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

/// Typed lenses over [ZfaFieldSymbol] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaFieldSymbol.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaFieldSymbolLenses {
  const ZfaFieldSymbolLenses();

  ZorphyLens<ZfaFieldSymbol, String> get name =>
      const ZorphyLens<ZfaFieldSymbol, String>(
        path: ZfaFieldSymbol.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ZfaFieldSymbol root) => root.name;

  static ZfaFieldSymbol _setName(ZfaFieldSymbol root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ZfaFieldSymbol, String> get valueType =>
      const ZorphyLens<ZfaFieldSymbol, String>(
        path: ZfaFieldSymbol.valueTypePointer,
        get: _getValueType,
        set: _setValueType,
      );

  static String _getValueType(ZfaFieldSymbol root) => root.valueType;

  static ZfaFieldSymbol _setValueType(ZfaFieldSymbol root, String value) =>
      root.copyWith(valueType: value);
}

/// Typed lenses over [ZfaEntitySymbol] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaEntitySymbol.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaEntitySymbolLenses {
  const ZfaEntitySymbolLenses();

  ZorphyLens<ZfaEntitySymbol, String> get name =>
      const ZorphyLens<ZfaEntitySymbol, String>(
        path: ZfaEntitySymbol.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ZfaEntitySymbol root) => root.name;

  static ZfaEntitySymbol _setName(ZfaEntitySymbol root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ZfaEntitySymbol, String> get principalKey =>
      const ZorphyLens<ZfaEntitySymbol, String>(
        path: ZfaEntitySymbol.principalKeyPointer,
        get: _getPrincipalKey,
        set: _setPrincipalKey,
      );

  static String _getPrincipalKey(ZfaEntitySymbol root) => root.principalKey;

  static ZfaEntitySymbol _setPrincipalKey(ZfaEntitySymbol root, String value) =>
      root.copyWith(principalKey: value);

  ZorphyLens<ZfaEntitySymbol, List<ZfaFieldSymbol>> get fields =>
      const ZorphyLens<ZfaEntitySymbol, List<ZfaFieldSymbol>>(
        path: ZfaEntitySymbol.fieldsPointer,
        get: _getFields,
        set: _setFields,
      );

  static List<ZfaFieldSymbol> _getFields(ZfaEntitySymbol root) => root.fields;

  static ZfaEntitySymbol _setFields(
    ZfaEntitySymbol root,
    List<ZfaFieldSymbol> value,
  ) => root.copyWith(fields: value);
}

/// Typed lenses over [ZfaServiceSymbol] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaServiceSymbol.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaServiceSymbolLenses {
  const ZfaServiceSymbolLenses();

  ZorphyLens<ZfaServiceSymbol, String> get capability =>
      const ZorphyLens<ZfaServiceSymbol, String>(
        path: ZfaServiceSymbol.capabilityPointer,
        get: _getCapability,
        set: _setCapability,
      );

  static String _getCapability(ZfaServiceSymbol root) => root.capability;

  static ZfaServiceSymbol _setCapability(ZfaServiceSymbol root, String value) =>
      root.copyWith(capability: value);
}

/// Typed lenses over [ZfaProviderSymbol] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaProviderSymbol.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaProviderSymbolLenses {
  const ZfaProviderSymbolLenses();

  ZorphyLens<ZfaProviderSymbol, String> get driver =>
      const ZorphyLens<ZfaProviderSymbol, String>(
        path: ZfaProviderSymbol.driverPointer,
        get: _getDriver,
        set: _setDriver,
      );

  static String _getDriver(ZfaProviderSymbol root) => root.driver;

  static ZfaProviderSymbol _setDriver(ZfaProviderSymbol root, String value) =>
      root.copyWith(driver: value);

  ZorphyLens<ZfaProviderSymbol, String> get capability =>
      const ZorphyLens<ZfaProviderSymbol, String>(
        path: ZfaProviderSymbol.capabilityPointer,
        get: _getCapability,
        set: _setCapability,
      );

  static String _getCapability(ZfaProviderSymbol root) => root.capability;

  static ZfaProviderSymbol _setCapability(
    ZfaProviderSymbol root,
    String value,
  ) => root.copyWith(capability: value);
}

/// Typed lenses over [ZfaRouteSymbol] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaRouteSymbol.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaRouteSymbolLenses {
  const ZfaRouteSymbolLenses();

  ZorphyLens<ZfaRouteSymbol, String> get className =>
      const ZorphyLens<ZfaRouteSymbol, String>(
        path: ZfaRouteSymbol.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static String _getClassName(ZfaRouteSymbol root) => root.className;

  static ZfaRouteSymbol _setClassName(ZfaRouteSymbol root, String value) =>
      root.copyWith(className: value);

  ZorphyLens<ZfaRouteSymbol, String> get path =>
      const ZorphyLens<ZfaRouteSymbol, String>(
        path: ZfaRouteSymbol.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(ZfaRouteSymbol root) => root.path;

  static ZfaRouteSymbol _setPath(ZfaRouteSymbol root, String value) =>
      root.copyWith(path: value);
}

/// Typed field descriptors over [ZfaFieldSymbol] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaFieldSymbolFields.all`.
abstract final class ZfaFieldSymbolFields {
  static const ZorphyField<ZfaFieldSymbol, String> name =
      ZorphyField<ZfaFieldSymbol, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ZfaFieldSymbol.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ZfaFieldSymbol, String> valueType =
      ZorphyField<ZfaFieldSymbol, String>(
        name: 'valueType',
        jsonKey: 'valueType',
        pointer: ZfaFieldSymbol.valueTypePointer,
        get: _getValueType,
        set: _setValueType,
      );

  static final List<ZorphyField<ZfaFieldSymbol, Object?>> all =
      List.unmodifiable([name.asObject, valueType.asObject]);

  static String _getName(ZfaFieldSymbol root) => root.name;

  static ZfaFieldSymbol _setName(ZfaFieldSymbol root, String value) =>
      root.copyWith(name: value);

  static String _getValueType(ZfaFieldSymbol root) => root.valueType;

  static ZfaFieldSymbol _setValueType(ZfaFieldSymbol root, String value) =>
      root.copyWith(valueType: value);
}

/// Typed field descriptors over [ZfaEntitySymbol] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaEntitySymbolFields.all`.
abstract final class ZfaEntitySymbolFields {
  static const ZorphyField<ZfaEntitySymbol, String> name =
      ZorphyField<ZfaEntitySymbol, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ZfaEntitySymbol.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ZfaEntitySymbol, String> principalKey =
      ZorphyField<ZfaEntitySymbol, String>(
        name: 'principalKey',
        jsonKey: 'principalKey',
        pointer: ZfaEntitySymbol.principalKeyPointer,
        get: _getPrincipalKey,
        set: _setPrincipalKey,
      );

  static const ZorphyField<ZfaEntitySymbol, List<ZfaFieldSymbol>> fields =
      ZorphyField<ZfaEntitySymbol, List<ZfaFieldSymbol>>(
        name: 'fields',
        jsonKey: 'fields',
        pointer: ZfaEntitySymbol.fieldsPointer,
        get: _getFields,
        set: _setFields,
      );

  static final List<ZorphyField<ZfaEntitySymbol, Object?>> all =
      List.unmodifiable([
        name.asObject,
        principalKey.asObject,
        fields.asObject,
      ]);

  static String _getName(ZfaEntitySymbol root) => root.name;

  static ZfaEntitySymbol _setName(ZfaEntitySymbol root, String value) =>
      root.copyWith(name: value);

  static String _getPrincipalKey(ZfaEntitySymbol root) => root.principalKey;

  static ZfaEntitySymbol _setPrincipalKey(ZfaEntitySymbol root, String value) =>
      root.copyWith(principalKey: value);

  static List<ZfaFieldSymbol> _getFields(ZfaEntitySymbol root) => root.fields;

  static ZfaEntitySymbol _setFields(
    ZfaEntitySymbol root,
    List<ZfaFieldSymbol> value,
  ) => root.copyWith(fields: value);
}

/// Typed field descriptors over [ZfaServiceSymbol] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaServiceSymbolFields.all`.
abstract final class ZfaServiceSymbolFields {
  static const ZorphyField<ZfaServiceSymbol, String> capability =
      ZorphyField<ZfaServiceSymbol, String>(
        name: 'capability',
        jsonKey: 'capability',
        pointer: ZfaServiceSymbol.capabilityPointer,
        get: _getCapability,
        set: _setCapability,
      );

  static final List<ZorphyField<ZfaServiceSymbol, Object?>> all =
      List.unmodifiable([capability.asObject]);

  static String _getCapability(ZfaServiceSymbol root) => root.capability;

  static ZfaServiceSymbol _setCapability(ZfaServiceSymbol root, String value) =>
      root.copyWith(capability: value);
}

/// Typed field descriptors over [ZfaProviderSymbol] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaProviderSymbolFields.all`.
abstract final class ZfaProviderSymbolFields {
  static const ZorphyField<ZfaProviderSymbol, String> driver =
      ZorphyField<ZfaProviderSymbol, String>(
        name: 'driver',
        jsonKey: 'driver',
        pointer: ZfaProviderSymbol.driverPointer,
        get: _getDriver,
        set: _setDriver,
      );

  static const ZorphyField<ZfaProviderSymbol, String> capability =
      ZorphyField<ZfaProviderSymbol, String>(
        name: 'capability',
        jsonKey: 'capability',
        pointer: ZfaProviderSymbol.capabilityPointer,
        get: _getCapability,
        set: _setCapability,
      );

  static final List<ZorphyField<ZfaProviderSymbol, Object?>> all =
      List.unmodifiable([driver.asObject, capability.asObject]);

  static String _getDriver(ZfaProviderSymbol root) => root.driver;

  static ZfaProviderSymbol _setDriver(ZfaProviderSymbol root, String value) =>
      root.copyWith(driver: value);

  static String _getCapability(ZfaProviderSymbol root) => root.capability;

  static ZfaProviderSymbol _setCapability(
    ZfaProviderSymbol root,
    String value,
  ) => root.copyWith(capability: value);
}

/// Typed field descriptors over [ZfaRouteSymbol] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaRouteSymbolFields.all`.
abstract final class ZfaRouteSymbolFields {
  static const ZorphyField<ZfaRouteSymbol, String> className =
      ZorphyField<ZfaRouteSymbol, String>(
        name: 'className',
        jsonKey: 'className',
        pointer: ZfaRouteSymbol.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static const ZorphyField<ZfaRouteSymbol, String> path =
      ZorphyField<ZfaRouteSymbol, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: ZfaRouteSymbol.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static final List<ZorphyField<ZfaRouteSymbol, Object?>> all =
      List.unmodifiable([className.asObject, path.asObject]);

  static String _getClassName(ZfaRouteSymbol root) => root.className;

  static ZfaRouteSymbol _setClassName(ZfaRouteSymbol root, String value) =>
      root.copyWith(className: value);

  static String _getPath(ZfaRouteSymbol root) => root.path;

  static ZfaRouteSymbol _setPath(ZfaRouteSymbol root, String value) =>
      root.copyWith(path: value);
}

/// The reflection-free value descriptor for [ZfaFieldSymbol] (arrrrny/zorphy#1167).
final class _ZfaFieldSymbolDescriptor
    implements ZorphyValueDescriptor<ZfaFieldSymbol> {
  const _ZfaFieldSymbolDescriptor._();

  static final List<ZorphyDescriptorField<ZfaFieldSymbol, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaFieldSymbol, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ZfaFieldSymbol, Object?>(
      'valueType',
      (entity) => entity.valueType,
      (entity, value) => entity.copyWith(valueType: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaFieldSymbol.namePointer,
    ZfaFieldSymbol.valueTypePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaFieldSymbol.namePointer,
    ZfaFieldSymbol.valueTypePointer,
  ];

  String get typeName {
    return 'ZfaFieldSymbol';
  }

  List<ZorphyDescriptorField<ZfaFieldSymbol, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaFieldSymbol, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ZfaFieldSymbol, Object?>(
        'valueType',
        (entity) => entity.valueType,
        (entity, value) => entity.copyWith(valueType: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaFieldSymbol entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaFieldSymbol> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaFieldSymbol.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaFieldSymbol, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaFieldSymbol, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [ZfaEntitySymbol] (arrrrny/zorphy#1167).
final class _ZfaEntitySymbolDescriptor
    implements ZorphyValueDescriptor<ZfaEntitySymbol> {
  const _ZfaEntitySymbolDescriptor._();

  static final List<ZorphyDescriptorField<ZfaEntitySymbol, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaEntitySymbol, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ZfaEntitySymbol, Object?>(
      'principalKey',
      (entity) => entity.principalKey,
      (entity, value) => entity.copyWith(principalKey: value as String),
    )),
    (ZorphyDescriptorField<ZfaEntitySymbol, Object?>(
      'fields',
      (entity) => entity.fields,
      (entity, value) => entity.copyWith(fields: value as List<ZfaFieldSymbol>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaEntitySymbol.namePointer,
    ZfaEntitySymbol.principalKeyPointer,
    ZfaEntitySymbol.fieldsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaEntitySymbol.namePointer,
    ZfaEntitySymbol.principalKeyPointer,
    ZfaEntitySymbol.fieldsPointer,
  ];

  String get typeName {
    return 'ZfaEntitySymbol';
  }

  List<ZorphyDescriptorField<ZfaEntitySymbol, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaEntitySymbol, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ZfaEntitySymbol, Object?>(
        'principalKey',
        (entity) => entity.principalKey,
        (entity, value) => entity.copyWith(principalKey: value as String),
      ),
      ZorphyDescriptorField<ZfaEntitySymbol, Object?>(
        'fields',
        (entity) => entity.fields,
        (entity, value) =>
            entity.copyWith(fields: value as List<ZfaFieldSymbol>),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaEntitySymbol entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaEntitySymbol> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaEntitySymbol.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaEntitySymbol, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaEntitySymbol, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [ZfaServiceSymbol] (arrrrny/zorphy#1167).
final class _ZfaServiceSymbolDescriptor
    implements ZorphyValueDescriptor<ZfaServiceSymbol> {
  const _ZfaServiceSymbolDescriptor._();

  static final List<ZorphyDescriptorField<ZfaServiceSymbol, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaServiceSymbol, Object?>(
      'capability',
      (entity) => entity.capability,
      (entity, value) => entity.copyWith(capability: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaServiceSymbol.capabilityPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaServiceSymbol.capabilityPointer,
  ];

  String get typeName {
    return 'ZfaServiceSymbol';
  }

  List<ZorphyDescriptorField<ZfaServiceSymbol, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaServiceSymbol, Object?>(
        'capability',
        (entity) => entity.capability,
        (entity, value) => entity.copyWith(capability: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaServiceSymbol entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaServiceSymbol> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaServiceSymbol.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaServiceSymbol, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaServiceSymbol, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [ZfaProviderSymbol] (arrrrny/zorphy#1167).
final class _ZfaProviderSymbolDescriptor
    implements ZorphyValueDescriptor<ZfaProviderSymbol> {
  const _ZfaProviderSymbolDescriptor._();

  static final List<ZorphyDescriptorField<ZfaProviderSymbol, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaProviderSymbol, Object?>(
      'driver',
      (entity) => entity.driver,
      (entity, value) => entity.copyWith(driver: value as String),
    )),
    (ZorphyDescriptorField<ZfaProviderSymbol, Object?>(
      'capability',
      (entity) => entity.capability,
      (entity, value) => entity.copyWith(capability: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaProviderSymbol.driverPointer,
    ZfaProviderSymbol.capabilityPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaProviderSymbol.driverPointer,
    ZfaProviderSymbol.capabilityPointer,
  ];

  String get typeName {
    return 'ZfaProviderSymbol';
  }

  List<ZorphyDescriptorField<ZfaProviderSymbol, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaProviderSymbol, Object?>(
        'driver',
        (entity) => entity.driver,
        (entity, value) => entity.copyWith(driver: value as String),
      ),
      ZorphyDescriptorField<ZfaProviderSymbol, Object?>(
        'capability',
        (entity) => entity.capability,
        (entity, value) => entity.copyWith(capability: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaProviderSymbol entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaProviderSymbol> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaProviderSymbol.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaProviderSymbol, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaProviderSymbol, Object?>?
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

/// The reflection-free value descriptor for [ZfaRouteSymbol] (arrrrny/zorphy#1167).
final class _ZfaRouteSymbolDescriptor
    implements ZorphyValueDescriptor<ZfaRouteSymbol> {
  const _ZfaRouteSymbolDescriptor._();

  static final List<ZorphyDescriptorField<ZfaRouteSymbol, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaRouteSymbol, Object?>(
      'className',
      (entity) => entity.className,
      (entity, value) => entity.copyWith(className: value as String),
    )),
    (ZorphyDescriptorField<ZfaRouteSymbol, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaRouteSymbol.classNamePointer,
    ZfaRouteSymbol.pathPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaRouteSymbol.classNamePointer,
    ZfaRouteSymbol.pathPointer,
  ];

  String get typeName {
    return 'ZfaRouteSymbol';
  }

  List<ZorphyDescriptorField<ZfaRouteSymbol, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaRouteSymbol, Object?>(
        'className',
        (entity) => entity.className,
        (entity, value) => entity.copyWith(className: value as String),
      ),
      ZorphyDescriptorField<ZfaRouteSymbol, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaRouteSymbol entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaRouteSymbol> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaRouteSymbol.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaRouteSymbol, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaRouteSymbol, Object?>? _descriptorByPointer(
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
