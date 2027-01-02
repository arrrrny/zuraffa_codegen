// dart format width=80
part of 'package_config_reader.dart';

// ignore_for_file: type=lint
final class ZfaPackageEntry
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaPackageEntry({required this.name, required this.root});

  const ZfaPackageEntry.fromTrusted({required this.name, required this.root});

  final String name;

  final String root;

  static const ZfaPackageEntryLenses lenses = ZfaPackageEntryLenses();

  static const ZorphyValueDescriptor<ZfaPackageEntry> descriptor =
      _ZfaPackageEntryDescriptor._();

  static const String namePointer = '/name';

  static const String rootPointer = '/root';

  ZfaPackageEntryCopyWith get copyWith => _ZfaPackageEntryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaPackageEntry &&
        this.name == other.name &&
        this.root == other.root;
  }

  @override
  int get hashCode => Object.hashAll([name, root]);

  @override
  String toString() => 'ZfaPackageEntry(name: ${name}, root: ${root})';

  static ZorphyBoundaryResult<ZfaPackageEntry> fromWire(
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
      return BoundaryErr<ZfaPackageEntry>(
        targetType: 'ZfaPackageEntry',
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
        if (!<String>{'name', 'root'}.contains(key)) {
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
    final Object? raw_root = rawMap['root'];
    final String? _root = _boundaryAs<String>(
      raw_root,
      rootPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaPackageEntry>(
        targetType: 'ZfaPackageEntry',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaPackageEntry>(
      ZfaPackageEntry.fromTrusted(name: _name!, root: _root!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaPackageEntry',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['root'] = this.root;
    return map;
  }

  static ZorphyBoundaryResult<ZfaPackageEntry> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaPackageEntry.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaPackageEntry].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaPackageEntry, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<ZfaPackageEntry, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      rootPointer => ZorphyLens<ZfaPackageEntry, Object?>(
        path: rootPointer,
        get: (root) => root.root,
        set: (root, value) => root.copyWith(root: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaPackageEntryCopyWith {
  ZfaPackageEntry call({String? name, String? root});
}

final class _ZfaPackageEntryCopyWith implements ZfaPackageEntryCopyWith {
  const _ZfaPackageEntryCopyWith(this._value);

  final ZfaPackageEntry _value;

  @override
  ZfaPackageEntry call({Object? name, Object? root}) {
    _value;
    return ZfaPackageEntry.fromTrusted(
      name: name == null ? _value.name : name as String,
      root: root == null ? _value.root : root as String,
    );
  }
}

class ZfaPackageEntryMockData {
  ZfaPackageEntryMockData._();

  static ZfaPackageEntry single({int seed = 0, int depth = 0}) {
    return ZfaPackageEntry.fromTrusted(
      name: 'name-${seed}',
      root: 'root-${seed}',
    );
  }

  static ZfaPackageEntry? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaPackageEntry> list({int count = 10}) {
    return List<ZfaPackageEntry>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ZfaPackageEntryWireFixtures {
  ZfaPackageEntryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaPackageEntryMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('root'));
    maps.add(Map<String, Object?>.of(base)..['root'] = 12345);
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

/// Typed lenses over [ZfaPackageEntry] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaPackageEntry.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaPackageEntryLenses {
  const ZfaPackageEntryLenses();

  ZorphyLens<ZfaPackageEntry, String> get name =>
      const ZorphyLens<ZfaPackageEntry, String>(
        path: ZfaPackageEntry.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ZfaPackageEntry root) => root.name;

  static ZfaPackageEntry _setName(ZfaPackageEntry root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ZfaPackageEntry, String> get root =>
      const ZorphyLens<ZfaPackageEntry, String>(
        path: ZfaPackageEntry.rootPointer,
        get: _getRoot,
        set: _setRoot,
      );

  static String _getRoot(ZfaPackageEntry root) => root.root;

  static ZfaPackageEntry _setRoot(ZfaPackageEntry root, String value) =>
      root.copyWith(root: value);
}

/// Typed field descriptors over [ZfaPackageEntry] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaPackageEntryFields.all`.
abstract final class ZfaPackageEntryFields {
  static const ZorphyField<ZfaPackageEntry, String> name =
      ZorphyField<ZfaPackageEntry, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ZfaPackageEntry.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ZfaPackageEntry, String> root =
      ZorphyField<ZfaPackageEntry, String>(
        name: 'root',
        jsonKey: 'root',
        pointer: ZfaPackageEntry.rootPointer,
        get: _getRoot,
        set: _setRoot,
      );

  static final List<ZorphyField<ZfaPackageEntry, Object?>> all =
      List.unmodifiable([name.asObject, root.asObject]);

  static String _getName(ZfaPackageEntry root) => root.name;

  static ZfaPackageEntry _setName(ZfaPackageEntry root, String value) =>
      root.copyWith(name: value);

  static String _getRoot(ZfaPackageEntry root) => root.root;

  static ZfaPackageEntry _setRoot(ZfaPackageEntry root, String value) =>
      root.copyWith(root: value);
}

/// The reflection-free value descriptor for [ZfaPackageEntry] (arrrrny/zorphy#1167).
final class _ZfaPackageEntryDescriptor
    implements ZorphyValueDescriptor<ZfaPackageEntry> {
  const _ZfaPackageEntryDescriptor._();

  static final List<ZorphyDescriptorField<ZfaPackageEntry, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaPackageEntry, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ZfaPackageEntry, Object?>(
      'root',
      (entity) => entity.root,
      (entity, value) => entity.copyWith(root: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaPackageEntry.namePointer,
    ZfaPackageEntry.rootPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaPackageEntry.namePointer,
    ZfaPackageEntry.rootPointer,
  ];

  String get typeName {
    return 'ZfaPackageEntry';
  }

  List<ZorphyDescriptorField<ZfaPackageEntry, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaPackageEntry, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ZfaPackageEntry, Object?>(
        'root',
        (entity) => entity.root,
        (entity, value) => entity.copyWith(root: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaPackageEntry entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaPackageEntry> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaPackageEntry.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaPackageEntry, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaPackageEntry, Object?>? _descriptorByPointer(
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
