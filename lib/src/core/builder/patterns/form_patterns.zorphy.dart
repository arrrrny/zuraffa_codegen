// dart format width=80
part of 'form_patterns.dart';

// ignore_for_file: type=lint
final class FormSpec implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const FormSpec({
    required this.entity,
    this.debounce = const Duration(milliseconds: 300),
  });

  const FormSpec.fromTrusted({
    required this.entity,
    this.debounce = const Duration(milliseconds: 300),
  });

  final String entity;

  final Duration debounce;

  static const FormSpecLenses lenses = FormSpecLenses();

  static const ZorphyValueDescriptor<FormSpec> descriptor =
      _FormSpecDescriptor._();

  static const String entityPointer = '/entity';

  static const String debouncePointer = '/debounce';

  FormSpecCopyWith get copyWith => _FormSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FormSpec &&
        this.entity == other.entity &&
        this.debounce == other.debounce;
  }

  @override
  int get hashCode => Object.hashAll([entity, debounce]);

  @override
  String toString() => 'FormSpec(entity: ${entity}, debounce: ${debounce})';

  static ZorphyBoundaryResult<FormSpec> fromWire(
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
      return BoundaryErr<FormSpec>(
        targetType: 'FormSpec',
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
        if (!<String>{'entity', 'debounce'}.contains(key)) {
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
    final Object? raw_entity = rawMap['entity'];
    final String? _entity = _boundaryAs<String>(
      raw_entity,
      entityPointer,
      violations,
    );
    final Object? raw_debounce = rawMap['debounce'];
    Duration? _debounce;
    if (rawMap.containsKey('debounce')) {
      _debounce = ZorphyPatchWire.asDuration(
        raw_debounce,
        debouncePointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<FormSpec>(
        targetType: 'FormSpec',
        violations: violations,
      );
    }
    return BoundaryOk<FormSpec>(
      FormSpec.fromTrusted(
        entity: _entity!,
        debounce: rawMap.containsKey('debounce')
            ? _debounce!
            : _zorphyDefault_debounce(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FormSpec',
      );
    }
    final map = <String, Object?>{};
    map['entity'] = this.entity;
    map['debounce'] = this.debounce.inMicroseconds;
    return map;
  }

  static Duration _zorphyDefault_debounce() {
    return const Duration(milliseconds: 300);
  }

  static ZorphyBoundaryResult<FormSpec> fromJson(Map<String, dynamic> json) {
    return FormSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FormSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FormSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      entityPointer => ZorphyLens<FormSpec, Object?>(
        path: entityPointer,
        get: (root) => root.entity,
        set: (root, value) => root.copyWith(entity: value as String),
      ),
      debouncePointer => ZorphyLens<FormSpec, Object?>(
        path: debouncePointer,
        get: (root) => root.debounce,
        set: (root, value) => root.copyWith(debounce: value as Duration),
      ),
      _ => null,
    };
  }
}

abstract interface class FormSpecCopyWith {
  FormSpec call({String? entity, Duration? debounce});
}

final class _FormSpecCopyWith implements FormSpecCopyWith {
  const _FormSpecCopyWith(this._value);

  final FormSpec _value;

  @override
  FormSpec call({Object? entity, Object? debounce}) {
    _value;
    return FormSpec.fromTrusted(
      entity: entity == null ? _value.entity : entity as String,
      debounce: debounce == null ? _value.debounce : debounce as Duration,
    );
  }
}

class FormSpecMockData {
  FormSpecMockData._();

  static FormSpec single({int seed = 0, int depth = 0}) {
    return FormSpec.fromTrusted(
      entity: 'entity-${seed}',
      debounce: Duration(hours: seed + 937),
    );
  }

  static FormSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FormSpec> list({int count = 10}) {
    return List<FormSpec>.generate(count, (index) => single(seed: index));
  }
}

class FormSpecWireFixtures {
  FormSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FormSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('entity'));
    maps.add(Map<String, Object?>.of(base)..['entity'] = 12345);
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

/// Typed lenses over [FormSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FormSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FormSpecLenses {
  const FormSpecLenses();

  ZorphyLens<FormSpec, String> get entity => const ZorphyLens<FormSpec, String>(
    path: FormSpec.entityPointer,
    get: _getEntity,
    set: _setEntity,
  );

  static String _getEntity(FormSpec root) => root.entity;

  static FormSpec _setEntity(FormSpec root, String value) =>
      root.copyWith(entity: value);

  ZorphyLens<FormSpec, Duration> get debounce =>
      const ZorphyLens<FormSpec, Duration>(
        path: FormSpec.debouncePointer,
        get: _getDebounce,
        set: _setDebounce,
      );

  static Duration _getDebounce(FormSpec root) => root.debounce;

  static FormSpec _setDebounce(FormSpec root, Duration value) =>
      root.copyWith(debounce: value);
}

/// Typed field descriptors over [FormSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FormSpecFields.all`.
abstract final class FormSpecFields {
  static const ZorphyField<FormSpec, String> entity =
      ZorphyField<FormSpec, String>(
        name: 'entity',
        jsonKey: 'entity',
        pointer: FormSpec.entityPointer,
        get: _getEntity,
        set: _setEntity,
      );

  static const ZorphyField<FormSpec, Duration> debounce =
      ZorphyField<FormSpec, Duration>(
        name: 'debounce',
        jsonKey: 'debounce',
        pointer: FormSpec.debouncePointer,
        get: _getDebounce,
        set: _setDebounce,
      );

  static final List<ZorphyField<FormSpec, Object?>> all = List.unmodifiable([
    entity.asObject,
    debounce.asObject,
  ]);

  static String _getEntity(FormSpec root) => root.entity;

  static FormSpec _setEntity(FormSpec root, String value) =>
      root.copyWith(entity: value);

  static Duration _getDebounce(FormSpec root) => root.debounce;

  static FormSpec _setDebounce(FormSpec root, Duration value) =>
      root.copyWith(debounce: value);
}

/// The reflection-free value descriptor for [FormSpec] (arrrrny/zorphy#1167).
final class _FormSpecDescriptor implements ZorphyValueDescriptor<FormSpec> {
  const _FormSpecDescriptor._();

  static final List<ZorphyDescriptorField<FormSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FormSpec, Object?>(
      'entity',
      (entity) => entity.entity,
      (entity, value) => entity.copyWith(entity: value as String),
    )),
    (ZorphyDescriptorField<FormSpec, Object?>(
      'debounce',
      (entity) => entity.debounce,
      (entity, value) => entity.copyWith(debounce: value as Duration),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FormSpec.entityPointer,
    FormSpec.debouncePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FormSpec.entityPointer,
    FormSpec.debouncePointer,
  ];

  String get typeName {
    return 'FormSpec';
  }

  List<ZorphyDescriptorField<FormSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<FormSpec, Object?>(
        'entity',
        (entity) => entity.entity,
        (entity, value) => entity.copyWith(entity: value as String),
      ),
      ZorphyDescriptorField<FormSpec, Object?>(
        'debounce',
        (entity) => entity.debounce,
        (entity, value) => entity.copyWith(debounce: value as Duration),
      ),
    ];
  }

  Map<String, Object?> toWire(FormSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FormSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FormSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FormSpec, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FormSpec, Object?>? _descriptorByPointer(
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
