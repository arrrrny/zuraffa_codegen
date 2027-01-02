// dart format width=80
part of 'manifest_reader.dart';

// ignore_for_file: type=lint
final class CapabilityDescriptor
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const CapabilityDescriptor({required this.name});

  const CapabilityDescriptor.fromTrusted({required this.name});

  final String name;

  static const CapabilityDescriptorLenses lenses = CapabilityDescriptorLenses();

  static const ZorphyValueDescriptor<CapabilityDescriptor> descriptor =
      _CapabilityDescriptorDescriptor._();

  static const String namePointer = '/name';

  CapabilityDescriptorCopyWith get copyWith =>
      _CapabilityDescriptorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CapabilityDescriptor && this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([name]);

  @override
  String toString() => 'CapabilityDescriptor(name: ${name})';

  static ZorphyBoundaryResult<CapabilityDescriptor> fromWire(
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
      return BoundaryErr<CapabilityDescriptor>(
        targetType: 'CapabilityDescriptor',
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
        if (!<String>{'name'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<CapabilityDescriptor>(
        targetType: 'CapabilityDescriptor',
        violations: violations,
      );
    }
    return BoundaryOk<CapabilityDescriptor>(
      CapabilityDescriptor.fromTrusted(name: _name!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CapabilityDescriptor',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<CapabilityDescriptor> fromJson(
    Map<String, dynamic> json,
  ) {
    return CapabilityDescriptor.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CapabilityDescriptor].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CapabilityDescriptor, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      namePointer => ZorphyLens<CapabilityDescriptor, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CapabilityDescriptorCopyWith {
  CapabilityDescriptor call({String? name});
}

final class _CapabilityDescriptorCopyWith
    implements CapabilityDescriptorCopyWith {
  const _CapabilityDescriptorCopyWith(this._value);

  final CapabilityDescriptor _value;

  @override
  CapabilityDescriptor call({Object? name}) {
    _value;
    return CapabilityDescriptor.fromTrusted(
      name: name == null ? _value.name : name as String,
    );
  }
}

class CapabilityDescriptorMockData {
  CapabilityDescriptorMockData._();

  static CapabilityDescriptor single({int seed = 0, int depth = 0}) {
    return CapabilityDescriptor.fromTrusted(name: 'name-${seed}');
  }

  static CapabilityDescriptor? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CapabilityDescriptor> list({int count = 10}) {
    return List<CapabilityDescriptor>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CapabilityDescriptorWireFixtures {
  CapabilityDescriptorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CapabilityDescriptorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    return maps;
  }
}

final class WidgetBridgeDescriptor
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const WidgetBridgeDescriptor({required this.widgetClass});

  const WidgetBridgeDescriptor.fromTrusted({required this.widgetClass});

  final String widgetClass;

  static const WidgetBridgeDescriptorLenses lenses =
      WidgetBridgeDescriptorLenses();

  static const ZorphyValueDescriptor<WidgetBridgeDescriptor> descriptor =
      _WidgetBridgeDescriptorDescriptor._();

  static const String widgetClassPointer = '/widgetClass';

  WidgetBridgeDescriptorCopyWith get copyWith =>
      _WidgetBridgeDescriptorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WidgetBridgeDescriptor &&
        this.widgetClass == other.widgetClass;
  }

  @override
  int get hashCode => Object.hashAll([widgetClass]);

  @override
  String toString() => 'WidgetBridgeDescriptor(widgetClass: ${widgetClass})';

  static ZorphyBoundaryResult<WidgetBridgeDescriptor> fromWire(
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
      return BoundaryErr<WidgetBridgeDescriptor>(
        targetType: 'WidgetBridgeDescriptor',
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
        if (!<String>{'widgetClass'}.contains(key)) {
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
    final Object? raw_widgetClass = rawMap['widgetClass'];
    final String? _widgetClass = _boundaryAs<String>(
      raw_widgetClass,
      widgetClassPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<WidgetBridgeDescriptor>(
        targetType: 'WidgetBridgeDescriptor',
        violations: violations,
      );
    }
    return BoundaryOk<WidgetBridgeDescriptor>(
      WidgetBridgeDescriptor.fromTrusted(widgetClass: _widgetClass!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding WidgetBridgeDescriptor',
      );
    }
    final map = <String, Object?>{};
    map['widgetClass'] = this.widgetClass;
    return map;
  }

  static ZorphyBoundaryResult<WidgetBridgeDescriptor> fromJson(
    Map<String, dynamic> json,
  ) {
    return WidgetBridgeDescriptor.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [WidgetBridgeDescriptor].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<WidgetBridgeDescriptor, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      widgetClassPointer => ZorphyLens<WidgetBridgeDescriptor, Object?>(
        path: widgetClassPointer,
        get: (root) => root.widgetClass,
        set: (root, value) => root.copyWith(widgetClass: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class WidgetBridgeDescriptorCopyWith {
  WidgetBridgeDescriptor call({String? widgetClass});
}

final class _WidgetBridgeDescriptorCopyWith
    implements WidgetBridgeDescriptorCopyWith {
  const _WidgetBridgeDescriptorCopyWith(this._value);

  final WidgetBridgeDescriptor _value;

  @override
  WidgetBridgeDescriptor call({Object? widgetClass}) {
    _value;
    return WidgetBridgeDescriptor.fromTrusted(
      widgetClass: widgetClass == null
          ? _value.widgetClass
          : widgetClass as String,
    );
  }
}

class WidgetBridgeDescriptorMockData {
  WidgetBridgeDescriptorMockData._();

  static WidgetBridgeDescriptor single({int seed = 0, int depth = 0}) {
    return WidgetBridgeDescriptor.fromTrusted(
      widgetClass: 'widgetclass-${seed}',
    );
  }

  static WidgetBridgeDescriptor? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<WidgetBridgeDescriptor> list({int count = 10}) {
    return List<WidgetBridgeDescriptor>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class WidgetBridgeDescriptorWireFixtures {
  WidgetBridgeDescriptorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return WidgetBridgeDescriptorMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('widgetClass'));
    maps.add(Map<String, Object?>.of(base)..['widgetClass'] = 12345);
    return maps;
  }
}

final class Manifest implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const Manifest({
    required this.coreVersion,
    required this.publicSurface,
    required this.capabilities,
    required this.bridges,
    this.runtimeDependencies = ManifestReader.kRuntimeDependencies,
    this.zorphyAnnotationConstraint =
        ManifestReader.defaultZorphyAnnotationConstraint,
  });

  Manifest.fromTrusted({
    required this.coreVersion,
    required List<String> publicSurface,
    required List<CapabilityDescriptor> capabilities,
    required List<WidgetBridgeDescriptor> bridges,
    this.zorphyAnnotationConstraint =
        ManifestReader.defaultZorphyAnnotationConstraint,
    Map<String, String> runtimeDependencies =
        ManifestReader.kRuntimeDependencies,
  }) : publicSurface = List<String>.unmodifiable(publicSurface),
       capabilities = List<CapabilityDescriptor>.unmodifiable(capabilities),
       bridges = List<WidgetBridgeDescriptor>.unmodifiable(bridges),
       runtimeDependencies = Map<String, String>.unmodifiable(
         runtimeDependencies,
       );

  final String coreVersion;

  final List<String> publicSurface;

  final List<CapabilityDescriptor> capabilities;

  final List<WidgetBridgeDescriptor> bridges;

  final String zorphyAnnotationConstraint;

  final Map<String, String> runtimeDependencies;

  static const ManifestLenses lenses = ManifestLenses();

  static const ZorphyValueDescriptor<Manifest> descriptor =
      _ManifestDescriptor._();

  static const String coreVersionPointer = '/coreVersion';

  static const String publicSurfacePointer = '/publicSurface';

  static const String capabilitiesPointer = '/capabilities';

  static const String bridgesPointer = '/bridges';

  static const String zorphyAnnotationConstraintPointer =
      '/zorphyAnnotationConstraint';

  static const String runtimeDependenciesPointer = '/runtimeDependencies';

  ManifestCopyWith get copyWith => _ManifestCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Manifest &&
        this.coreVersion == other.coreVersion &&
        ZorphyCollections.equals(this.publicSurface, other.publicSurface) &&
        ZorphyCollections.equals(this.capabilities, other.capabilities) &&
        ZorphyCollections.equals(this.bridges, other.bridges) &&
        this.zorphyAnnotationConstraint == other.zorphyAnnotationConstraint &&
        ZorphyCollections.equals(
          this.runtimeDependencies,
          other.runtimeDependencies,
        );
  }

  @override
  int get hashCode => Object.hashAll([
    coreVersion,
    ZorphyCollections.hash(publicSurface),
    ZorphyCollections.hash(capabilities),
    ZorphyCollections.hash(bridges),
    zorphyAnnotationConstraint,
    ZorphyCollections.hash(runtimeDependencies),
  ]);

  @override
  String toString() =>
      'Manifest(coreVersion: ${coreVersion}, publicSurface: ${publicSurface}, capabilities: ${capabilities}, bridges: ${bridges}, zorphyAnnotationConstraint: ${zorphyAnnotationConstraint}, runtimeDependencies: ${runtimeDependencies})';

  static ZorphyBoundaryResult<Manifest> fromWire(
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
      return BoundaryErr<Manifest>(
        targetType: 'Manifest',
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
          'coreVersion',
          'publicSurface',
          'capabilities',
          'bridges',
          'zorphyAnnotationConstraint',
          'runtimeDependencies',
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
    final Object? raw_coreVersion = rawMap['coreVersion'];
    final String? _coreVersion = _boundaryAs<String>(
      raw_coreVersion,
      coreVersionPointer,
      violations,
    );
    final Object? raw_publicSurface = rawMap['publicSurface'];
    List<String>? _publicSurface;
    final list_publicSurface = _boundaryList(
      raw_publicSurface,
      publicSurfacePointer,
      violations,
    );
    if (list_publicSurface != null) {
      final decoded_publicSurface = <String>[];
      for (var i = 0; i < list_publicSurface.length; i++) {
        final path_publicSurface = publicSurfacePointer + '[$i]';
        final element_publicSurface = _boundaryAs<String>(
          list_publicSurface[i],
          path_publicSurface,
          violations,
        );
        if (element_publicSurface != null) {
          decoded_publicSurface.add(element_publicSurface);
        }
      }
      _publicSurface = decoded_publicSurface;
    }
    final Object? raw_capabilities = rawMap['capabilities'];
    List<CapabilityDescriptor>? _capabilities;
    final list_capabilities = _boundaryList(
      raw_capabilities,
      capabilitiesPointer,
      violations,
    );
    if (list_capabilities != null) {
      final decoded_capabilities = <CapabilityDescriptor>[];
      for (var i = 0; i < list_capabilities.length; i++) {
        final path_capabilities = capabilitiesPointer + '[$i]';
        final element_capabilities = _boundaryObject(
          list_capabilities[i],
          path_capabilities,
          violations,
        );
        if (element_capabilities != null) {
          CapabilityDescriptor.fromWire(
            element_capabilities,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_capabilities.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_capabilities),
            ),
          );
        }
      }
      _capabilities = decoded_capabilities;
    }
    final Object? raw_bridges = rawMap['bridges'];
    List<WidgetBridgeDescriptor>? _bridges;
    final list_bridges = _boundaryList(raw_bridges, bridgesPointer, violations);
    if (list_bridges != null) {
      final decoded_bridges = <WidgetBridgeDescriptor>[];
      for (var i = 0; i < list_bridges.length; i++) {
        final path_bridges = bridgesPointer + '[$i]';
        final element_bridges = _boundaryObject(
          list_bridges[i],
          path_bridges,
          violations,
        );
        if (element_bridges != null) {
          WidgetBridgeDescriptor.fromWire(
            element_bridges,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_bridges.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_bridges),
            ),
          );
        }
      }
      _bridges = decoded_bridges;
    }
    final Object? raw_zorphyAnnotationConstraint =
        rawMap['zorphyAnnotationConstraint'];
    String? _zorphyAnnotationConstraint;
    if (rawMap.containsKey('zorphyAnnotationConstraint')) {
      _zorphyAnnotationConstraint = _boundaryAs<String>(
        raw_zorphyAnnotationConstraint,
        zorphyAnnotationConstraintPointer,
        violations,
      );
    }
    final Object? raw_runtimeDependencies = rawMap['runtimeDependencies'];
    Map<String, String>? _runtimeDependencies;
    if (rawMap.containsKey('runtimeDependencies')) {
      final map_runtimeDependencies = _boundaryObject(
        raw_runtimeDependencies,
        runtimeDependenciesPointer,
        violations,
      );
      if (map_runtimeDependencies != null) {
        final decoded_runtimeDependencies = <String, String>{};
        for (final entry in map_runtimeDependencies.entries) {
          final path_runtimeDependencies =
              runtimeDependenciesPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          final element_runtimeDependencies = _boundaryAs<String>(
            map_runtimeDependencies[entry.key],
            path_runtimeDependencies,
            violations,
          );
          if (element_runtimeDependencies != null) {
            decoded_runtimeDependencies[entry.key] =
                element_runtimeDependencies;
          }
        }
        _runtimeDependencies = decoded_runtimeDependencies;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Manifest>(
        targetType: 'Manifest',
        violations: violations,
      );
    }
    return BoundaryOk<Manifest>(
      Manifest.fromTrusted(
        coreVersion: _coreVersion!,
        publicSurface: _publicSurface!,
        capabilities: _capabilities!,
        bridges: _bridges!,
        zorphyAnnotationConstraint:
            rawMap.containsKey('zorphyAnnotationConstraint')
            ? _zorphyAnnotationConstraint!
            : _zorphyDefault_zorphyAnnotationConstraint(),
        runtimeDependencies: rawMap.containsKey('runtimeDependencies')
            ? _runtimeDependencies!
            : _zorphyDefault_runtimeDependencies(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Manifest',
      );
    }
    final map = <String, Object?>{};
    map['coreVersion'] = this.coreVersion;
    map['publicSurface'] = this.publicSurface;
    map['capabilities'] = this.capabilities
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['bridges'] = this.bridges
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['zorphyAnnotationConstraint'] = this.zorphyAnnotationConstraint;
    map['runtimeDependencies'] = this.runtimeDependencies;
    return map;
  }

  static String _zorphyDefault_zorphyAnnotationConstraint() {
    return ManifestReader.defaultZorphyAnnotationConstraint;
  }

  static Map<String, String> _zorphyDefault_runtimeDependencies() {
    return ManifestReader.kRuntimeDependencies;
  }

  static ZorphyBoundaryResult<Manifest> fromJson(Map<String, dynamic> json) {
    return Manifest.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Manifest].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Manifest, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      coreVersionPointer => ZorphyLens<Manifest, Object?>(
        path: coreVersionPointer,
        get: (root) => root.coreVersion,
        set: (root, value) => root.copyWith(coreVersion: value as String),
      ),
      publicSurfacePointer => ZorphyLens<Manifest, Object?>(
        path: publicSurfacePointer,
        get: (root) => root.publicSurface,
        set: (root, value) =>
            root.copyWith(publicSurface: value as List<String>),
      ),
      capabilitiesPointer => ZorphyLens<Manifest, Object?>(
        path: capabilitiesPointer,
        get: (root) => root.capabilities,
        set: (root, value) =>
            root.copyWith(capabilities: value as List<CapabilityDescriptor>),
      ),
      bridgesPointer => ZorphyLens<Manifest, Object?>(
        path: bridgesPointer,
        get: (root) => root.bridges,
        set: (root, value) =>
            root.copyWith(bridges: value as List<WidgetBridgeDescriptor>),
      ),
      zorphyAnnotationConstraintPointer => ZorphyLens<Manifest, Object?>(
        path: zorphyAnnotationConstraintPointer,
        get: (root) => root.zorphyAnnotationConstraint,
        set: (root, value) =>
            root.copyWith(zorphyAnnotationConstraint: value as String),
      ),
      runtimeDependenciesPointer => ZorphyLens<Manifest, Object?>(
        path: runtimeDependenciesPointer,
        get: (root) => root.runtimeDependencies,
        set: (root, value) =>
            root.copyWith(runtimeDependencies: value as Map<String, String>),
      ),
      _ => null,
    };
  }
}

abstract interface class ManifestCopyWith {
  Manifest call({
    String? coreVersion,
    List<String>? publicSurface,
    List<CapabilityDescriptor>? capabilities,
    List<WidgetBridgeDescriptor>? bridges,
    String? zorphyAnnotationConstraint,
    Map<String, String>? runtimeDependencies,
  });
}

final class _ManifestCopyWith implements ManifestCopyWith {
  const _ManifestCopyWith(this._value);

  final Manifest _value;

  @override
  Manifest call({
    Object? coreVersion,
    Object? publicSurface,
    Object? capabilities,
    Object? bridges,
    Object? zorphyAnnotationConstraint,
    Object? runtimeDependencies,
  }) {
    _value;
    return Manifest.fromTrusted(
      coreVersion: coreVersion == null
          ? _value.coreVersion
          : coreVersion as String,
      publicSurface: publicSurface == null
          ? _value.publicSurface
          : publicSurface as List<String>,
      capabilities: capabilities == null
          ? _value.capabilities
          : capabilities as List<CapabilityDescriptor>,
      bridges: bridges == null
          ? _value.bridges
          : bridges as List<WidgetBridgeDescriptor>,
      zorphyAnnotationConstraint: zorphyAnnotationConstraint == null
          ? _value.zorphyAnnotationConstraint
          : zorphyAnnotationConstraint as String,
      runtimeDependencies: runtimeDependencies == null
          ? _value.runtimeDependencies
          : runtimeDependencies as Map<String, String>,
    );
  }
}

class ManifestMockData {
  ManifestMockData._();

  static Manifest single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ManifestMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Manifest.fromTrusted(
      coreVersion: 'coreversion-${seed}',
      publicSurface: ['publicsurface-${seed}'],
      capabilities: [
        ?CapabilityDescriptorMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      bridges: [
        ?WidgetBridgeDescriptorMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      zorphyAnnotationConstraint: 'zorphyannotationconstraint-${seed}',
      runtimeDependencies: {
        'runtimedependencies-${seed}': 'runtimedependencies-${seed}',
      },
    );
  }

  static Manifest? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Manifest> list({int count = 10}) {
    return List<Manifest>.generate(count, (index) => single(seed: index));
  }
}

class ManifestWireFixtures {
  ManifestWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ManifestMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('coreVersion'));
    maps.add(Map<String, Object?>.of(base)..['coreVersion'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('publicSurface'));
    maps.add(Map<String, Object?>.of(base)..['publicSurface'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('capabilities'));
    maps.add(Map<String, Object?>.of(base)..['capabilities'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('bridges'));
    maps.add(Map<String, Object?>.of(base)..['bridges'] = 'not-a-list');
    maps.add(
      Map<String, Object?>.of(base)..['zorphyAnnotationConstraint'] = 12345,
    );
    maps.add(
      Map<String, Object?>.of(base)..['runtimeDependencies'] = 'not-a-map',
    );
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

/// Typed lenses over [CapabilityDescriptor] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CapabilityDescriptor.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CapabilityDescriptorLenses {
  const CapabilityDescriptorLenses();

  ZorphyLens<CapabilityDescriptor, String> get name =>
      const ZorphyLens<CapabilityDescriptor, String>(
        path: CapabilityDescriptor.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(CapabilityDescriptor root) => root.name;

  static CapabilityDescriptor _setName(
    CapabilityDescriptor root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [WidgetBridgeDescriptor] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `WidgetBridgeDescriptor.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class WidgetBridgeDescriptorLenses {
  const WidgetBridgeDescriptorLenses();

  ZorphyLens<WidgetBridgeDescriptor, String> get widgetClass =>
      const ZorphyLens<WidgetBridgeDescriptor, String>(
        path: WidgetBridgeDescriptor.widgetClassPointer,
        get: _getWidgetClass,
        set: _setWidgetClass,
      );

  static String _getWidgetClass(WidgetBridgeDescriptor root) =>
      root.widgetClass;

  static WidgetBridgeDescriptor _setWidgetClass(
    WidgetBridgeDescriptor root,
    String value,
  ) => root.copyWith(widgetClass: value);
}

/// Typed lenses over [Manifest] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Manifest.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ManifestLenses {
  const ManifestLenses();

  ZorphyLens<Manifest, String> get coreVersion =>
      const ZorphyLens<Manifest, String>(
        path: Manifest.coreVersionPointer,
        get: _getCoreVersion,
        set: _setCoreVersion,
      );

  static String _getCoreVersion(Manifest root) => root.coreVersion;

  static Manifest _setCoreVersion(Manifest root, String value) =>
      root.copyWith(coreVersion: value);

  ZorphyLens<Manifest, List<String>> get publicSurface =>
      const ZorphyLens<Manifest, List<String>>(
        path: Manifest.publicSurfacePointer,
        get: _getPublicSurface,
        set: _setPublicSurface,
      );

  static List<String> _getPublicSurface(Manifest root) => root.publicSurface;

  static Manifest _setPublicSurface(Manifest root, List<String> value) =>
      root.copyWith(publicSurface: value);

  ZorphyLens<Manifest, List<CapabilityDescriptor>> get capabilities =>
      const ZorphyLens<Manifest, List<CapabilityDescriptor>>(
        path: Manifest.capabilitiesPointer,
        get: _getCapabilities,
        set: _setCapabilities,
      );

  static List<CapabilityDescriptor> _getCapabilities(Manifest root) =>
      root.capabilities;

  static Manifest _setCapabilities(
    Manifest root,
    List<CapabilityDescriptor> value,
  ) => root.copyWith(capabilities: value);

  ZorphyLens<Manifest, List<WidgetBridgeDescriptor>> get bridges =>
      const ZorphyLens<Manifest, List<WidgetBridgeDescriptor>>(
        path: Manifest.bridgesPointer,
        get: _getBridges,
        set: _setBridges,
      );

  static List<WidgetBridgeDescriptor> _getBridges(Manifest root) =>
      root.bridges;

  static Manifest _setBridges(
    Manifest root,
    List<WidgetBridgeDescriptor> value,
  ) => root.copyWith(bridges: value);

  ZorphyLens<Manifest, String> get zorphyAnnotationConstraint =>
      const ZorphyLens<Manifest, String>(
        path: Manifest.zorphyAnnotationConstraintPointer,
        get: _getZorphyAnnotationConstraint,
        set: _setZorphyAnnotationConstraint,
      );

  static String _getZorphyAnnotationConstraint(Manifest root) =>
      root.zorphyAnnotationConstraint;

  static Manifest _setZorphyAnnotationConstraint(Manifest root, String value) =>
      root.copyWith(zorphyAnnotationConstraint: value);

  ZorphyLens<Manifest, Map<String, String>> get runtimeDependencies =>
      const ZorphyLens<Manifest, Map<String, String>>(
        path: Manifest.runtimeDependenciesPointer,
        get: _getRuntimeDependencies,
        set: _setRuntimeDependencies,
      );

  static Map<String, String> _getRuntimeDependencies(Manifest root) =>
      root.runtimeDependencies;

  static Manifest _setRuntimeDependencies(
    Manifest root,
    Map<String, String> value,
  ) => root.copyWith(runtimeDependencies: value);
}

/// Typed field descriptors over [CapabilityDescriptor] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CapabilityDescriptorFields.all`.
abstract final class CapabilityDescriptorFields {
  static const ZorphyField<CapabilityDescriptor, String> name =
      ZorphyField<CapabilityDescriptor, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: CapabilityDescriptor.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<CapabilityDescriptor, Object?>> all =
      List.unmodifiable([name.asObject]);

  static String _getName(CapabilityDescriptor root) => root.name;

  static CapabilityDescriptor _setName(
    CapabilityDescriptor root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [WidgetBridgeDescriptor] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `WidgetBridgeDescriptorFields.all`.
abstract final class WidgetBridgeDescriptorFields {
  static const ZorphyField<WidgetBridgeDescriptor, String> widgetClass =
      ZorphyField<WidgetBridgeDescriptor, String>(
        name: 'widgetClass',
        jsonKey: 'widgetClass',
        pointer: WidgetBridgeDescriptor.widgetClassPointer,
        get: _getWidgetClass,
        set: _setWidgetClass,
      );

  static final List<ZorphyField<WidgetBridgeDescriptor, Object?>> all =
      List.unmodifiable([widgetClass.asObject]);

  static String _getWidgetClass(WidgetBridgeDescriptor root) =>
      root.widgetClass;

  static WidgetBridgeDescriptor _setWidgetClass(
    WidgetBridgeDescriptor root,
    String value,
  ) => root.copyWith(widgetClass: value);
}

/// Typed field descriptors over [Manifest] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ManifestFields.all`.
abstract final class ManifestFields {
  static const ZorphyField<Manifest, String> coreVersion =
      ZorphyField<Manifest, String>(
        name: 'coreVersion',
        jsonKey: 'coreVersion',
        pointer: Manifest.coreVersionPointer,
        get: _getCoreVersion,
        set: _setCoreVersion,
      );

  static const ZorphyField<Manifest, List<String>> publicSurface =
      ZorphyField<Manifest, List<String>>(
        name: 'publicSurface',
        jsonKey: 'publicSurface',
        pointer: Manifest.publicSurfacePointer,
        get: _getPublicSurface,
        set: _setPublicSurface,
      );

  static const ZorphyField<Manifest, List<CapabilityDescriptor>> capabilities =
      ZorphyField<Manifest, List<CapabilityDescriptor>>(
        name: 'capabilities',
        jsonKey: 'capabilities',
        pointer: Manifest.capabilitiesPointer,
        get: _getCapabilities,
        set: _setCapabilities,
      );

  static const ZorphyField<Manifest, List<WidgetBridgeDescriptor>> bridges =
      ZorphyField<Manifest, List<WidgetBridgeDescriptor>>(
        name: 'bridges',
        jsonKey: 'bridges',
        pointer: Manifest.bridgesPointer,
        get: _getBridges,
        set: _setBridges,
      );

  static const ZorphyField<Manifest, String> zorphyAnnotationConstraint =
      ZorphyField<Manifest, String>(
        name: 'zorphyAnnotationConstraint',
        jsonKey: 'zorphyAnnotationConstraint',
        pointer: Manifest.zorphyAnnotationConstraintPointer,
        get: _getZorphyAnnotationConstraint,
        set: _setZorphyAnnotationConstraint,
      );

  static const ZorphyField<Manifest, Map<String, String>> runtimeDependencies =
      ZorphyField<Manifest, Map<String, String>>(
        name: 'runtimeDependencies',
        jsonKey: 'runtimeDependencies',
        pointer: Manifest.runtimeDependenciesPointer,
        get: _getRuntimeDependencies,
        set: _setRuntimeDependencies,
      );

  static final List<ZorphyField<Manifest, Object?>> all = List.unmodifiable([
    coreVersion.asObject,
    publicSurface.asObject,
    capabilities.asObject,
    bridges.asObject,
    zorphyAnnotationConstraint.asObject,
    runtimeDependencies.asObject,
  ]);

  static String _getCoreVersion(Manifest root) => root.coreVersion;

  static Manifest _setCoreVersion(Manifest root, String value) =>
      root.copyWith(coreVersion: value);

  static List<String> _getPublicSurface(Manifest root) => root.publicSurface;

  static Manifest _setPublicSurface(Manifest root, List<String> value) =>
      root.copyWith(publicSurface: value);

  static List<CapabilityDescriptor> _getCapabilities(Manifest root) =>
      root.capabilities;

  static Manifest _setCapabilities(
    Manifest root,
    List<CapabilityDescriptor> value,
  ) => root.copyWith(capabilities: value);

  static List<WidgetBridgeDescriptor> _getBridges(Manifest root) =>
      root.bridges;

  static Manifest _setBridges(
    Manifest root,
    List<WidgetBridgeDescriptor> value,
  ) => root.copyWith(bridges: value);

  static String _getZorphyAnnotationConstraint(Manifest root) =>
      root.zorphyAnnotationConstraint;

  static Manifest _setZorphyAnnotationConstraint(Manifest root, String value) =>
      root.copyWith(zorphyAnnotationConstraint: value);

  static Map<String, String> _getRuntimeDependencies(Manifest root) =>
      root.runtimeDependencies;

  static Manifest _setRuntimeDependencies(
    Manifest root,
    Map<String, String> value,
  ) => root.copyWith(runtimeDependencies: value);
}

/// The reflection-free value descriptor for [CapabilityDescriptor] (arrrrny/zorphy#1167).
final class _CapabilityDescriptorDescriptor
    implements ZorphyValueDescriptor<CapabilityDescriptor> {
  const _CapabilityDescriptorDescriptor._();

  static final List<ZorphyDescriptorField<CapabilityDescriptor, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CapabilityDescriptor, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CapabilityDescriptor.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CapabilityDescriptor.namePointer,
  ];

  String get typeName {
    return 'CapabilityDescriptor';
  }

  List<ZorphyDescriptorField<CapabilityDescriptor, Object?>> get fields {
    return [
      ZorphyDescriptorField<CapabilityDescriptor, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(CapabilityDescriptor entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CapabilityDescriptor> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CapabilityDescriptor.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CapabilityDescriptor, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CapabilityDescriptor, Object?>?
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

/// The reflection-free value descriptor for [WidgetBridgeDescriptor] (arrrrny/zorphy#1167).
final class _WidgetBridgeDescriptorDescriptor
    implements ZorphyValueDescriptor<WidgetBridgeDescriptor> {
  const _WidgetBridgeDescriptorDescriptor._();

  static final List<ZorphyDescriptorField<WidgetBridgeDescriptor, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<WidgetBridgeDescriptor, Object?>(
      'widgetClass',
      (entity) => entity.widgetClass,
      (entity, value) => entity.copyWith(widgetClass: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    WidgetBridgeDescriptor.widgetClassPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    WidgetBridgeDescriptor.widgetClassPointer,
  ];

  String get typeName {
    return 'WidgetBridgeDescriptor';
  }

  List<ZorphyDescriptorField<WidgetBridgeDescriptor, Object?>> get fields {
    return [
      ZorphyDescriptorField<WidgetBridgeDescriptor, Object?>(
        'widgetClass',
        (entity) => entity.widgetClass,
        (entity, value) => entity.copyWith(widgetClass: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(WidgetBridgeDescriptor entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<WidgetBridgeDescriptor> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return WidgetBridgeDescriptor.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<WidgetBridgeDescriptor, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<WidgetBridgeDescriptor, Object?>?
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

/// The reflection-free value descriptor for [Manifest] (arrrrny/zorphy#1167).
final class _ManifestDescriptor implements ZorphyValueDescriptor<Manifest> {
  const _ManifestDescriptor._();

  static final List<ZorphyDescriptorField<Manifest, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Manifest, Object?>(
      'coreVersion',
      (entity) => entity.coreVersion,
      (entity, value) => entity.copyWith(coreVersion: value as String),
    )),
    (ZorphyDescriptorField<Manifest, Object?>(
      'publicSurface',
      (entity) => entity.publicSurface,
      (entity, value) => entity.copyWith(publicSurface: value as List<String>),
    )),
    (ZorphyDescriptorField<Manifest, Object?>(
      'capabilities',
      (entity) => entity.capabilities,
      (entity, value) =>
          entity.copyWith(capabilities: value as List<CapabilityDescriptor>),
    )),
    (ZorphyDescriptorField<Manifest, Object?>(
      'bridges',
      (entity) => entity.bridges,
      (entity, value) =>
          entity.copyWith(bridges: value as List<WidgetBridgeDescriptor>),
    )),
    (ZorphyDescriptorField<Manifest, Object?>(
      'zorphyAnnotationConstraint',
      (entity) => entity.zorphyAnnotationConstraint,
      (entity, value) =>
          entity.copyWith(zorphyAnnotationConstraint: value as String),
    )),
    (ZorphyDescriptorField<Manifest, Object?>(
      'runtimeDependencies',
      (entity) => entity.runtimeDependencies,
      (entity, value) =>
          entity.copyWith(runtimeDependencies: value as Map<String, String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Manifest.coreVersionPointer,
    Manifest.publicSurfacePointer,
    Manifest.capabilitiesPointer,
    Manifest.bridgesPointer,
    Manifest.zorphyAnnotationConstraintPointer,
    Manifest.runtimeDependenciesPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Manifest.coreVersionPointer,
    Manifest.publicSurfacePointer,
    Manifest.capabilitiesPointer,
    Manifest.bridgesPointer,
    Manifest.zorphyAnnotationConstraintPointer,
    Manifest.runtimeDependenciesPointer,
  ];

  String get typeName {
    return 'Manifest';
  }

  List<ZorphyDescriptorField<Manifest, Object?>> get fields {
    return [
      ZorphyDescriptorField<Manifest, Object?>(
        'coreVersion',
        (entity) => entity.coreVersion,
        (entity, value) => entity.copyWith(coreVersion: value as String),
      ),
      ZorphyDescriptorField<Manifest, Object?>(
        'publicSurface',
        (entity) => entity.publicSurface,
        (entity, value) =>
            entity.copyWith(publicSurface: value as List<String>),
      ),
      ZorphyDescriptorField<Manifest, Object?>(
        'capabilities',
        (entity) => entity.capabilities,
        (entity, value) =>
            entity.copyWith(capabilities: value as List<CapabilityDescriptor>),
      ),
      ZorphyDescriptorField<Manifest, Object?>(
        'bridges',
        (entity) => entity.bridges,
        (entity, value) =>
            entity.copyWith(bridges: value as List<WidgetBridgeDescriptor>),
      ),
      ZorphyDescriptorField<Manifest, Object?>(
        'zorphyAnnotationConstraint',
        (entity) => entity.zorphyAnnotationConstraint,
        (entity, value) =>
            entity.copyWith(zorphyAnnotationConstraint: value as String),
      ),
      ZorphyDescriptorField<Manifest, Object?>(
        'runtimeDependencies',
        (entity) => entity.runtimeDependencies,
        (entity, value) =>
            entity.copyWith(runtimeDependencies: value as Map<String, String>),
      ),
    ];
  }

  Map<String, Object?> toWire(Manifest entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Manifest> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Manifest.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<Manifest, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<Manifest, Object?>? _descriptorByPointer(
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
