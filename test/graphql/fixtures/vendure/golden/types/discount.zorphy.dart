// dart format width=80
part of 'discount.dart';

// ignore_for_file: type=lint
final class Discount implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const Discount.fromTrusted({
    required this.adjustmentSource,
    required this.amount,
    required this.amountWithTax,
    required this.description,
    required this.type,
  });

  final String adjustmentSource;

  final ZfaMoney amount;

  final ZfaMoney amountWithTax;

  final String description;

  final AdjustmentType type;

  static const DiscountLenses lenses = DiscountLenses();

  static const ZorphyValueDescriptor<Discount> descriptor =
      _DiscountDescriptor._();

  static const String adjustmentSourcePointer = '/adjustmentSource';

  static const String amountPointer = '/amount';

  static const String amountWithTaxPointer = '/amountWithTax';

  static const String descriptionPointer = '/description';

  static const String typePointer = '/type';

  DiscountCopyWith get copyWith => _DiscountCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Discount &&
        this.adjustmentSource == other.adjustmentSource &&
        this.amount == other.amount &&
        this.amountWithTax == other.amountWithTax &&
        this.description == other.description &&
        this.type == other.type;
  }

  @override
  int get hashCode => Object.hashAll([
    adjustmentSource,
    amount,
    amountWithTax,
    description,
    type,
  ]);

  @override
  String toString() =>
      'Discount(adjustmentSource: ${adjustmentSource}, amount: ${amount}, amountWithTax: ${amountWithTax}, description: ${description}, type: ${type})';

  static ZorphyBoundaryResult<Discount> fromWire(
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
      return BoundaryErr<Discount>(
        targetType: 'Discount',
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
          'amountWithTax',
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
    ZfaMoney? _amount;
    final map_amount = _boundaryObject(raw_amount, amountPointer, violations);
    if (map_amount != null) {
      ZfaMoney.fromWire(
        map_amount,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _amount = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, amountPointer)),
      );
    }
    final Object? raw_amountWithTax = rawMap['amountWithTax'];
    ZfaMoney? _amountWithTax;
    final map_amountWithTax = _boundaryObject(
      raw_amountWithTax,
      amountWithTaxPointer,
      violations,
    );
    if (map_amountWithTax != null) {
      ZfaMoney.fromWire(
        map_amountWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _amountWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, amountWithTaxPointer),
        ),
      );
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
      return BoundaryErr<Discount>(
        targetType: 'Discount',
        violations: violations,
      );
    }
    return BoundaryOk<Discount>(
      Discount.fromTrusted(
        adjustmentSource: _adjustmentSource!,
        amount: _amount!,
        amountWithTax: _amountWithTax!,
        description: _description!,
        type: _type!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Discount',
      );
    }
    final map = <String, Object?>{};
    map['adjustmentSource'] = this.adjustmentSource;
    map['amount'] = this.amount.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['amountWithTax'] = this.amountWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['description'] = this.description;
    map['type'] = this.type.toWire();
    return map;
  }

  static ZorphyBoundaryResult<Discount> fromJson(Map<String, dynamic> json) {
    return Discount.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Discount].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Discount, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      adjustmentSourcePointer => ZorphyLens<Discount, Object?>(
        path: adjustmentSourcePointer,
        get: (root) => root.adjustmentSource,
        set: (root, value) => root.copyWith(adjustmentSource: value as String),
      ),
      amountPointer => ZorphyLens<Discount, Object?>(
        path: amountPointer,
        get: (root) => root.amount,
        set: (root, value) => root.copyWith(amount: value as ZfaMoney),
      ),
      amountWithTaxPointer => ZorphyLens<Discount, Object?>(
        path: amountWithTaxPointer,
        get: (root) => root.amountWithTax,
        set: (root, value) => root.copyWith(amountWithTax: value as ZfaMoney),
      ),
      descriptionPointer => ZorphyLens<Discount, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      typePointer => ZorphyLens<Discount, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as AdjustmentType),
      ),
      _ => null,
    };
  }
}

abstract interface class DiscountCopyWith {
  Discount call({
    String? adjustmentSource,
    ZfaMoney? amount,
    ZfaMoney? amountWithTax,
    String? description,
    AdjustmentType? type,
  });
}

final class _DiscountCopyWith implements DiscountCopyWith {
  const _DiscountCopyWith(this._value);

  final Discount _value;

  @override
  Discount call({
    Object? adjustmentSource,
    Object? amount,
    Object? amountWithTax,
    Object? description,
    Object? type,
  }) {
    _value;
    return Discount.fromTrusted(
      adjustmentSource: adjustmentSource == null
          ? _value.adjustmentSource
          : adjustmentSource as String,
      amount: amount == null ? _value.amount : amount as ZfaMoney,
      amountWithTax: amountWithTax == null
          ? _value.amountWithTax
          : amountWithTax as ZfaMoney,
      description: description == null
          ? _value.description
          : description as String,
      type: type == null ? _value.type : type as AdjustmentType,
    );
  }
}

class DiscountMockData {
  DiscountMockData._();

  static Discount single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DiscountMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Discount.fromTrusted(
      adjustmentSource: 'adjustmentsource-${seed}',
      amount: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      amountWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      description: 'description-${seed}',
      type: AdjustmentType.values[seed % AdjustmentType.values.length],
    );
  }

  static Discount? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Discount> list({int count = 10}) {
    return List<Discount>.generate(count, (index) => single(seed: index));
  }
}

class DiscountWireFixtures {
  DiscountWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DiscountMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('adjustmentSource'));
    maps.add(Map<String, Object?>.of(base)..['adjustmentSource'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('amount'));
    maps.add(Map<String, Object?>.of(base)..remove('amountWithTax'));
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

/// Typed lenses over [Discount] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Discount.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DiscountLenses {
  const DiscountLenses();

  ZorphyLens<Discount, String> get adjustmentSource =>
      const ZorphyLens<Discount, String>(
        path: Discount.adjustmentSourcePointer,
        get: _getAdjustmentSource,
        set: _setAdjustmentSource,
      );

  static String _getAdjustmentSource(Discount root) => root.adjustmentSource;

  static Discount _setAdjustmentSource(Discount root, String value) =>
      root.copyWith(adjustmentSource: value);

  ZorphyLens<Discount, ZfaMoney> get amount =>
      const ZorphyLens<Discount, ZfaMoney>(
        path: Discount.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static ZfaMoney _getAmount(Discount root) => root.amount;

  static Discount _setAmount(Discount root, ZfaMoney value) =>
      root.copyWith(amount: value);

  ZorphyLens<Discount, ZfaMoney> get amountWithTax =>
      const ZorphyLens<Discount, ZfaMoney>(
        path: Discount.amountWithTaxPointer,
        get: _getAmountWithTax,
        set: _setAmountWithTax,
      );

  static ZfaMoney _getAmountWithTax(Discount root) => root.amountWithTax;

  static Discount _setAmountWithTax(Discount root, ZfaMoney value) =>
      root.copyWith(amountWithTax: value);

  ZorphyLens<Discount, String> get description =>
      const ZorphyLens<Discount, String>(
        path: Discount.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(Discount root) => root.description;

  static Discount _setDescription(Discount root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Discount, AdjustmentType> get type =>
      const ZorphyLens<Discount, AdjustmentType>(
        path: Discount.typePointer,
        get: _getType,
        set: _setType,
      );

  static AdjustmentType _getType(Discount root) => root.type;

  static Discount _setType(Discount root, AdjustmentType value) =>
      root.copyWith(type: value);
}

/// Typed field descriptors over [Discount] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DiscountFields.all`.
abstract final class DiscountFields {
  static const ZorphyField<Discount, String> adjustmentSource =
      ZorphyField<Discount, String>(
        name: 'adjustmentSource',
        jsonKey: 'adjustmentSource',
        pointer: Discount.adjustmentSourcePointer,
        get: _getAdjustmentSource,
        set: _setAdjustmentSource,
      );

  static const ZorphyField<Discount, ZfaMoney> amount =
      ZorphyField<Discount, ZfaMoney>(
        name: 'amount',
        jsonKey: 'amount',
        pointer: Discount.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static const ZorphyField<Discount, ZfaMoney> amountWithTax =
      ZorphyField<Discount, ZfaMoney>(
        name: 'amountWithTax',
        jsonKey: 'amountWithTax',
        pointer: Discount.amountWithTaxPointer,
        get: _getAmountWithTax,
        set: _setAmountWithTax,
      );

  static const ZorphyField<Discount, String> description =
      ZorphyField<Discount, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Discount.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Discount, AdjustmentType> type =
      ZorphyField<Discount, AdjustmentType>(
        name: 'type',
        jsonKey: 'type',
        pointer: Discount.typePointer,
        get: _getType,
        set: _setType,
      );

  static final List<ZorphyField<Discount, Object?>> all = List.unmodifiable([
    adjustmentSource.asObject,
    amount.asObject,
    amountWithTax.asObject,
    description.asObject,
    type.asObject,
  ]);

  static String _getAdjustmentSource(Discount root) => root.adjustmentSource;

  static Discount _setAdjustmentSource(Discount root, String value) =>
      root.copyWith(adjustmentSource: value);

  static ZfaMoney _getAmount(Discount root) => root.amount;

  static Discount _setAmount(Discount root, ZfaMoney value) =>
      root.copyWith(amount: value);

  static ZfaMoney _getAmountWithTax(Discount root) => root.amountWithTax;

  static Discount _setAmountWithTax(Discount root, ZfaMoney value) =>
      root.copyWith(amountWithTax: value);

  static String _getDescription(Discount root) => root.description;

  static Discount _setDescription(Discount root, String value) =>
      root.copyWith(description: value);

  static AdjustmentType _getType(Discount root) => root.type;

  static Discount _setType(Discount root, AdjustmentType value) =>
      root.copyWith(type: value);
}

/// The reflection-free value descriptor for [Discount] (arrrrny/zorphy#1167).
final class _DiscountDescriptor implements ZorphyValueDescriptor<Discount> {
  const _DiscountDescriptor._();

  static final List<ZorphyDescriptorField<Discount, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Discount, Object?>(
      'adjustmentSource',
      (entity) => entity.adjustmentSource,
      (entity, value) => entity.copyWith(adjustmentSource: value as String),
    )),
    (ZorphyDescriptorField<Discount, Object?>(
      'amount',
      (entity) => entity.amount,
      (entity, value) => entity.copyWith(amount: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Discount, Object?>(
      'amountWithTax',
      (entity) => entity.amountWithTax,
      (entity, value) => entity.copyWith(amountWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Discount, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<Discount, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as AdjustmentType),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Discount.adjustmentSourcePointer,
    Discount.amountPointer,
    Discount.amountWithTaxPointer,
    Discount.descriptionPointer,
    Discount.typePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Discount.adjustmentSourcePointer,
    Discount.amountPointer,
    Discount.amountWithTaxPointer,
    Discount.descriptionPointer,
    Discount.typePointer,
  ];

  String get typeName {
    return 'Discount';
  }

  List<ZorphyDescriptorField<Discount, Object?>> get fields {
    return [
      ZorphyDescriptorField<Discount, Object?>(
        'adjustmentSource',
        (entity) => entity.adjustmentSource,
        (entity, value) => entity.copyWith(adjustmentSource: value as String),
      ),
      ZorphyDescriptorField<Discount, Object?>(
        'amount',
        (entity) => entity.amount,
        (entity, value) => entity.copyWith(amount: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Discount, Object?>(
        'amountWithTax',
        (entity) => entity.amountWithTax,
        (entity, value) => entity.copyWith(amountWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Discount, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<Discount, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as AdjustmentType),
      ),
    ];
  }

  Map<String, Object?> toWire(Discount entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Discount> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Discount.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<Discount, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<Discount, Object?>? _descriptorByPointer(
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
