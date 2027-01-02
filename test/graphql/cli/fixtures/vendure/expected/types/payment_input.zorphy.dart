// dart format width=80
part of 'payment_input.dart';

// ignore_for_file: type=lint
final class PaymentInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PaymentInput.fromTrusted({
    required this.metadata,
    required this.method,
  });

  final Object metadata;

  final String method;

  static const PaymentInputLenses lenses = PaymentInputLenses();

  static const ZorphyValueDescriptor<PaymentInput> descriptor =
      _PaymentInputDescriptor._();

  static const String metadataPointer = '/metadata';

  static const String methodPointer = '/method';

  PaymentInputCopyWith get copyWith => _PaymentInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentInput &&
        this.metadata == other.metadata &&
        this.method == other.method;
  }

  @override
  int get hashCode => Object.hashAll([metadata, method]);

  @override
  String toString() => 'PaymentInput(metadata: ${metadata}, method: ${method})';

  static ZorphyBoundaryResult<PaymentInput> fromWire(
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
      return BoundaryErr<PaymentInput>(
        targetType: 'PaymentInput',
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
        if (!<String>{'metadata', 'method'}.contains(key)) {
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
    final Object? raw_metadata = rawMap['metadata'];
    final Object? _metadata = _boundaryAs<Object>(
      raw_metadata,
      metadataPointer,
      violations,
    );
    final Object? raw_method = rawMap['method'];
    final String? _method = _boundaryAs<String>(
      raw_method,
      methodPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<PaymentInput>(
        targetType: 'PaymentInput',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentInput>(
      PaymentInput.fromTrusted(metadata: _metadata!, method: _method!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaymentInput',
      );
    }
    final map = <String, Object?>{};
    map['metadata'] = this.metadata;
    map['method'] = this.method;
    return map;
  }

  static ZorphyBoundaryResult<PaymentInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaymentInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaymentInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      metadataPointer => ZorphyLens<PaymentInput, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) => root.copyWith(metadata: value as Object),
      ),
      methodPointer => ZorphyLens<PaymentInput, Object?>(
        path: methodPointer,
        get: (root) => root.method,
        set: (root, value) => root.copyWith(method: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentInputCopyWith {
  PaymentInput call({Object? metadata, String? method});
}

final class _PaymentInputCopyWith implements PaymentInputCopyWith {
  const _PaymentInputCopyWith(this._value);

  final PaymentInput _value;

  @override
  PaymentInput call({Object? metadata, Object? method}) {
    _value;
    return PaymentInput.fromTrusted(
      metadata: metadata == null ? _value.metadata : metadata,
      method: method == null ? _value.method : method as String,
    );
  }
}

class PaymentInputMockData {
  PaymentInputMockData._();

  static PaymentInput single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'PaymentInputMockData has no seedable value: metadata is Object, which this emitter cannot seed',
    );
  }

  static PaymentInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaymentInput> list({int count = 10}) {
    return List<PaymentInput>.generate(count, (index) => single(seed: index));
  }
}

class PaymentInputWireFixtures {
  PaymentInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PaymentInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('metadata'));
    maps.add(Map<String, Object?>.of(base)..remove('method'));
    maps.add(Map<String, Object?>.of(base)..['method'] = 12345);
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

/// Typed lenses over [PaymentInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaymentInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentInputLenses {
  const PaymentInputLenses();

  ZorphyLens<PaymentInput, Object> get metadata =>
      const ZorphyLens<PaymentInput, Object>(
        path: PaymentInput.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Object _getMetadata(PaymentInput root) => root.metadata;

  static PaymentInput _setMetadata(PaymentInput root, Object value) =>
      root.copyWith(metadata: value);

  ZorphyLens<PaymentInput, String> get method =>
      const ZorphyLens<PaymentInput, String>(
        path: PaymentInput.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static String _getMethod(PaymentInput root) => root.method;

  static PaymentInput _setMethod(PaymentInput root, String value) =>
      root.copyWith(method: value);
}

/// Typed field descriptors over [PaymentInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentInputFields.all`.
abstract final class PaymentInputFields {
  static const ZorphyField<PaymentInput, Object> metadata =
      ZorphyField<PaymentInput, Object>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: PaymentInput.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<PaymentInput, String> method =
      ZorphyField<PaymentInput, String>(
        name: 'method',
        jsonKey: 'method',
        pointer: PaymentInput.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static final List<ZorphyField<PaymentInput, Object?>> all = List.unmodifiable(
    [metadata.asObject, method.asObject],
  );

  static Object _getMetadata(PaymentInput root) => root.metadata;

  static PaymentInput _setMetadata(PaymentInput root, Object value) =>
      root.copyWith(metadata: value);

  static String _getMethod(PaymentInput root) => root.method;

  static PaymentInput _setMethod(PaymentInput root, String value) =>
      root.copyWith(method: value);
}

/// The reflection-free value descriptor for [PaymentInput] (arrrrny/zorphy#1167).
final class _PaymentInputDescriptor
    implements ZorphyValueDescriptor<PaymentInput> {
  const _PaymentInputDescriptor._();

  static final List<ZorphyDescriptorField<PaymentInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PaymentInput, Object?>(
      'metadata',
      (entity) => entity.metadata,
      (entity, value) => entity.copyWith(metadata: value as Object),
    )),
    (ZorphyDescriptorField<PaymentInput, Object?>(
      'method',
      (entity) => entity.method,
      (entity, value) => entity.copyWith(method: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PaymentInput.metadataPointer,
    PaymentInput.methodPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PaymentInput.metadataPointer,
    PaymentInput.methodPointer,
  ];

  String get typeName {
    return 'PaymentInput';
  }

  List<ZorphyDescriptorField<PaymentInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<PaymentInput, Object?>(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value as Object),
      ),
      ZorphyDescriptorField<PaymentInput, Object?>(
        'method',
        (entity) => entity.method,
        (entity, value) => entity.copyWith(method: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(PaymentInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PaymentInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PaymentInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PaymentInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PaymentInput, Object?>? _descriptorByPointer(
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
