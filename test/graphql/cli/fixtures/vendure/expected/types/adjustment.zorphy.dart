// dart format width=80
part of 'adjustment.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Adjustment implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const Adjustment.fromTrusted({
    required this.adjustmentSource,
    required this.amount,
    this.data,
    required this.description,
    required this.type,
  });

  final String adjustmentSource;

  final double amount;

  final Object? data;

  final String description;

  final AdjustmentType type;

  static const AdjustmentLenses lenses = AdjustmentLenses();

  static const ZorphyValueDescriptor<Adjustment> descriptor =
      _AdjustmentDescriptor._();

  static const String adjustmentSourcePointer = '/adjustmentSource';

  static const String amountPointer = '/amount';

  static const String dataPointer = '/data';

  static const String descriptionPointer = '/description';

  static const String typePointer = '/type';

  AdjustmentCopyWith get copyWith => _AdjustmentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Adjustment &&
        this.adjustmentSource == other.adjustmentSource &&
        this.amount == other.amount &&
        this.data == other.data &&
        this.description == other.description &&
        this.type == other.type;
  }

  @override
  int get hashCode =>
      Object.hashAll([adjustmentSource, amount, data, description, type]);

  @override
  String toString() =>
      'Adjustment(adjustmentSource: ${adjustmentSource}, amount: ${amount}, data: ${data}, description: ${description}, type: ${type})';

  static ZorphyBoundaryResult<Adjustment> fromWire(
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
      return BoundaryErr<Adjustment>(
        targetType: 'Adjustment',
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
          'adjustmentSource',
          'amount',
          'data',
          'description',
          'type',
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
    final Object? raw_adjustmentSource = rawMap['adjustmentSource'];
    final String? _adjustmentSource = _boundaryAs<String>(
      raw_adjustmentSource,
      adjustmentSourcePointer,
      violations,
    );
    final Object? raw_amount = rawMap['amount'];
    final double? _amount = _boundaryDouble(
      raw_amount,
      amountPointer,
      violations,
    );
    final Object? raw_data = rawMap['data'];
    Object? _data;
    if (raw_data != null) {
      _data = _boundaryAs<Object>(raw_data, dataPointer, violations);
    }
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final AdjustmentType? _type = _boundaryEnumFromWire<AdjustmentType>(
      AdjustmentType.values,
      raw_type,
      (v) => AdjustmentType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Adjustment>(
        targetType: 'Adjustment',
        violations: violations,
      );
    }
    return BoundaryOk<Adjustment>(
      Adjustment.fromTrusted(
        adjustmentSource: _adjustmentSource!,
        amount: _amount!,
        data: _data,
        description: _description!,
        type: _type!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Adjustment',
      );
    }
    final map = <String, Object?>{};
    map['adjustmentSource'] = this.adjustmentSource;
    map['amount'] = this.amount;
    final _data = this.data;
    if (_data != null) {
      map['data'] = _data;
    }
    map['description'] = this.description;
    map['type'] = this.type.toWire();
    return map;
  }

  static ZorphyBoundaryResult<Adjustment> fromJson(Map<String, dynamic> json) {
    return Adjustment.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Adjustment].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Adjustment, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      adjustmentSourcePointer => ZorphyLens<Adjustment, Object?>(
        path: adjustmentSourcePointer,
        get: (root) => root.adjustmentSource,
        set: (root, value) => root.copyWith(adjustmentSource: value as String),
      ),
      amountPointer => ZorphyLens<Adjustment, Object?>(
        path: amountPointer,
        get: (root) => root.amount,
        set: (root, value) => root.copyWith(amount: value as double),
      ),
      dataPointer => ZorphyLens<Adjustment, Object?>(
        path: dataPointer,
        get: (root) => root.data,
        set: (root, value) => root.copyWith(data: value),
      ),
      descriptionPointer => ZorphyLens<Adjustment, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      typePointer => ZorphyLens<Adjustment, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as AdjustmentType),
      ),
      _ => null,
    };
  }
}

abstract interface class AdjustmentCopyWith {
  Adjustment call({
    String? adjustmentSource,
    double? amount,
    Object? data = _sentinel,
    String? description,
    AdjustmentType? type,
  });
}

final class _AdjustmentCopyWith implements AdjustmentCopyWith {
  const _AdjustmentCopyWith(this._value);

  final Adjustment _value;

  @override
  Adjustment call({
    Object? adjustmentSource,
    Object? amount,
    Object? data = _sentinel,
    Object? description,
    Object? type,
  }) {
    _value;
    return Adjustment.fromTrusted(
      adjustmentSource: adjustmentSource == null
          ? _value.adjustmentSource
          : adjustmentSource as String,
      amount: amount == null ? _value.amount : amount as double,
      data: _zorphyCopyWithIdentical(data, _sentinel) ? _value.data : data,
      description: description == null
          ? _value.description
          : description as String,
      type: type == null ? _value.type : type as AdjustmentType,
    );
  }
}

class AdjustmentMockData {
  AdjustmentMockData._();

  static Adjustment single({int seed = 0, int depth = 0}) {
    return Adjustment.fromTrusted(
      adjustmentSource: 'adjustmentsource-${seed}',
      amount: (seed % 97 + 200).toDouble() + 0.5,
      description: 'description-${seed}',
      type: AdjustmentType.values[seed % AdjustmentType.values.length],
    );
  }

  static Adjustment? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Adjustment> list({int count = 10}) {
    return List<Adjustment>.generate(count, (index) => single(seed: index));
  }
}

class AdjustmentWireFixtures {
  AdjustmentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AdjustmentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('adjustmentSource'));
    maps.add(Map<String, Object?>.of(base)..['adjustmentSource'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('amount'));
    maps.add(Map<String, Object?>.of(base)..['amount'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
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

/// Typed lenses over [Adjustment] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Adjustment.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AdjustmentLenses {
  const AdjustmentLenses();

  ZorphyLens<Adjustment, String> get adjustmentSource =>
      const ZorphyLens<Adjustment, String>(
        path: Adjustment.adjustmentSourcePointer,
        get: _getAdjustmentSource,
        set: _setAdjustmentSource,
      );

  static String _getAdjustmentSource(Adjustment root) => root.adjustmentSource;

  static Adjustment _setAdjustmentSource(Adjustment root, String value) =>
      root.copyWith(adjustmentSource: value);

  ZorphyLens<Adjustment, double> get amount =>
      const ZorphyLens<Adjustment, double>(
        path: Adjustment.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static double _getAmount(Adjustment root) => root.amount;

  static Adjustment _setAmount(Adjustment root, double value) =>
      root.copyWith(amount: value);

  ZorphyLens<Adjustment, Object?> get data =>
      const ZorphyLens<Adjustment, Object?>(
        path: Adjustment.dataPointer,
        get: _getData,
        set: _setData,
      );

  static Object? _getData(Adjustment root) => root.data;

  static Adjustment _setData(Adjustment root, Object? value) =>
      root.copyWith(data: value);

  ZorphyLens<Adjustment, String> get description =>
      const ZorphyLens<Adjustment, String>(
        path: Adjustment.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(Adjustment root) => root.description;

  static Adjustment _setDescription(Adjustment root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Adjustment, AdjustmentType> get type =>
      const ZorphyLens<Adjustment, AdjustmentType>(
        path: Adjustment.typePointer,
        get: _getType,
        set: _setType,
      );

  static AdjustmentType _getType(Adjustment root) => root.type;

  static Adjustment _setType(Adjustment root, AdjustmentType value) =>
      root.copyWith(type: value);
}

/// Typed field descriptors over [Adjustment] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AdjustmentFields.all`.
abstract final class AdjustmentFields {
  static const ZorphyField<Adjustment, String> adjustmentSource =
      ZorphyField<Adjustment, String>(
        name: 'adjustmentSource',
        jsonKey: 'adjustmentSource',
        pointer: Adjustment.adjustmentSourcePointer,
        get: _getAdjustmentSource,
        set: _setAdjustmentSource,
      );

  static const ZorphyField<Adjustment, double> amount =
      ZorphyField<Adjustment, double>(
        name: 'amount',
        jsonKey: 'amount',
        pointer: Adjustment.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static const ZorphyField<Adjustment, Object?> data =
      ZorphyField<Adjustment, Object?>(
        name: 'data',
        jsonKey: 'data',
        pointer: Adjustment.dataPointer,
        get: _getData,
        set: _setData,
      );

  static const ZorphyField<Adjustment, String> description =
      ZorphyField<Adjustment, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Adjustment.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Adjustment, AdjustmentType> type =
      ZorphyField<Adjustment, AdjustmentType>(
        name: 'type',
        jsonKey: 'type',
        pointer: Adjustment.typePointer,
        get: _getType,
        set: _setType,
      );

  static final List<ZorphyField<Adjustment, Object?>> all = List.unmodifiable([
    adjustmentSource.asObject,
    amount.asObject,
    data.asObject,
    description.asObject,
    type.asObject,
  ]);

  static String _getAdjustmentSource(Adjustment root) => root.adjustmentSource;

  static Adjustment _setAdjustmentSource(Adjustment root, String value) =>
      root.copyWith(adjustmentSource: value);

  static double _getAmount(Adjustment root) => root.amount;

  static Adjustment _setAmount(Adjustment root, double value) =>
      root.copyWith(amount: value);

  static Object? _getData(Adjustment root) => root.data;

  static Adjustment _setData(Adjustment root, Object? value) =>
      root.copyWith(data: value);

  static String _getDescription(Adjustment root) => root.description;

  static Adjustment _setDescription(Adjustment root, String value) =>
      root.copyWith(description: value);

  static AdjustmentType _getType(Adjustment root) => root.type;

  static Adjustment _setType(Adjustment root, AdjustmentType value) =>
      root.copyWith(type: value);
}

/// The reflection-free value descriptor for [Adjustment] (arrrrny/zorphy#1167).
final class _AdjustmentDescriptor implements ZorphyValueDescriptor<Adjustment> {
  const _AdjustmentDescriptor._();

  static final List<ZorphyDescriptorField<Adjustment, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Adjustment, Object?>(
      'adjustmentSource',
      (entity) => entity.adjustmentSource,
      (entity, value) => entity.copyWith(adjustmentSource: value as String),
    )),
    (ZorphyDescriptorField<Adjustment, Object?>(
      'amount',
      (entity) => entity.amount,
      (entity, value) => entity.copyWith(amount: value as double),
    )),
    (ZorphyDescriptorField<Adjustment, Object?>(
      'data',
      (entity) => entity.data,
      (entity, value) => entity.copyWith(data: value),
    )),
    (ZorphyDescriptorField<Adjustment, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<Adjustment, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as AdjustmentType),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Adjustment.adjustmentSourcePointer,
    Adjustment.amountPointer,
    Adjustment.dataPointer,
    Adjustment.descriptionPointer,
    Adjustment.typePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Adjustment.adjustmentSourcePointer,
    Adjustment.amountPointer,
    Adjustment.dataPointer,
    Adjustment.descriptionPointer,
    Adjustment.typePointer,
  ];

  String get typeName {
    return 'Adjustment';
  }

  List<ZorphyDescriptorField<Adjustment, Object?>> get fields {
    return [
      ZorphyDescriptorField<Adjustment, Object?>(
        'adjustmentSource',
        (entity) => entity.adjustmentSource,
        (entity, value) => entity.copyWith(adjustmentSource: value as String),
      ),
      ZorphyDescriptorField<Adjustment, Object?>(
        'amount',
        (entity) => entity.amount,
        (entity, value) => entity.copyWith(amount: value as double),
      ),
      ZorphyDescriptorField<Adjustment, Object?>(
        'data',
        (entity) => entity.data,
        (entity, value) => entity.copyWith(data: value),
      ),
      ZorphyDescriptorField<Adjustment, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<Adjustment, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as AdjustmentType),
      ),
    ];
  }

  Map<String, Object?> toWire(Adjustment entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Adjustment> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Adjustment.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<Adjustment, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<Adjustment, Object?>? _descriptorByPointer(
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
