// dart format width=80
part of 'update_order_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateOrderInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateOrderInput.fromTrusted({this.customFields});

  final Object? customFields;

  static const UpdateOrderInputLenses lenses = UpdateOrderInputLenses();

  static const ZorphyValueDescriptor<UpdateOrderInput> descriptor =
      _UpdateOrderInputDescriptor._();

  static const String customFieldsPointer = '/customFields';

  UpdateOrderInputCopyWith get copyWith => _UpdateOrderInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateOrderInput && this.customFields == other.customFields;
  }

  @override
  int get hashCode => Object.hashAll([customFields]);

  @override
  String toString() => 'UpdateOrderInput(customFields: ${customFields})';

  static ZorphyBoundaryResult<UpdateOrderInput> fromWire(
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
      return BoundaryErr<UpdateOrderInput>(
        targetType: 'UpdateOrderInput',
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
        if (!<String>{'customFields'}.contains(key)) {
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
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateOrderInput>(
        targetType: 'UpdateOrderInput',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateOrderInput>(
      UpdateOrderInput.fromTrusted(customFields: _customFields),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateOrderInput',
      );
    }
    final map = <String, Object?>{};
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateOrderInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateOrderInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      customFieldsPointer => ZorphyLens<UpdateOrderInput, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateOrderInputCopyWith {
  UpdateOrderInput call({Object? customFields = _sentinel});
}

final class _UpdateOrderInputCopyWith implements UpdateOrderInputCopyWith {
  const _UpdateOrderInputCopyWith(this._value);

  final UpdateOrderInput _value;

  @override
  UpdateOrderInput call({Object? customFields = _sentinel}) {
    _value;
    return UpdateOrderInput.fromTrusted(
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
    );
  }
}

class UpdateOrderInputMockData {
  UpdateOrderInputMockData._();

  static UpdateOrderInput single({int seed = 0, int depth = 0}) {
    return UpdateOrderInput.fromTrusted();
  }

  static UpdateOrderInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderInput> list({int count = 10}) {
    return List<UpdateOrderInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateOrderInputWireFixtures {
  UpdateOrderInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateOrderInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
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

/// Typed lenses over [UpdateOrderInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateOrderInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateOrderInputLenses {
  const UpdateOrderInputLenses();

  ZorphyLens<UpdateOrderInput, Object?> get customFields =>
      const ZorphyLens<UpdateOrderInput, Object?>(
        path: UpdateOrderInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(UpdateOrderInput root) => root.customFields;

  static UpdateOrderInput _setCustomFields(
    UpdateOrderInput root,
    Object? value,
  ) => root.copyWith(customFields: value);
}

/// Typed field descriptors over [UpdateOrderInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateOrderInputFields.all`.
abstract final class UpdateOrderInputFields {
  static const ZorphyField<UpdateOrderInput, Object?> customFields =
      ZorphyField<UpdateOrderInput, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: UpdateOrderInput.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static final List<ZorphyField<UpdateOrderInput, Object?>> all =
      List.unmodifiable([customFields.asObject]);

  static Object? _getCustomFields(UpdateOrderInput root) => root.customFields;

  static UpdateOrderInput _setCustomFields(
    UpdateOrderInput root,
    Object? value,
  ) => root.copyWith(customFields: value);
}

/// The reflection-free value descriptor for [UpdateOrderInput] (arrrrny/zorphy#1167).
final class _UpdateOrderInputDescriptor
    implements ZorphyValueDescriptor<UpdateOrderInput> {
  const _UpdateOrderInputDescriptor._();

  static final List<ZorphyDescriptorField<UpdateOrderInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateOrderInput, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateOrderInput.customFieldsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateOrderInput.customFieldsPointer,
  ];

  String get typeName {
    return 'UpdateOrderInput';
  }

  List<ZorphyDescriptorField<UpdateOrderInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateOrderInput, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateOrderInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateOrderInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateOrderInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateOrderInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateOrderInput, Object?>? _descriptorByPointer(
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
