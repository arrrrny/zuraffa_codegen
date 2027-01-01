// dart format width=80
part of 'active_order_result.dart';

// ignore_for_file: type=lint
sealed class ActiveOrderResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        ActiveOrderResultGraphqlWire {
  const ActiveOrderResult();

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  static const String orderPointer = '/order';

  static ZorphyBoundaryResult<ActiveOrderResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'active_order_result_no_active_order_error':
          return ActiveOrderResultNoActiveOrderError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ActiveOrderResult>>(
            (value) => BoundaryOk<ActiveOrderResult>(value),
            (error) => BoundaryErr<ActiveOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'active_order_result_order':
          return ActiveOrderResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ActiveOrderResult>>(
            (value) => BoundaryOk<ActiveOrderResult>(value),
            (error) => BoundaryErr<ActiveOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<ActiveOrderResult>(
      targetType: 'ActiveOrderResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: active_order_result_no_active_order_error, active_order_result_order)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<ActiveOrderResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return ActiveOrderResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ActiveOrderResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ActiveOrderResult, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      noActiveOrderErrorPointer => ZorphyLens<ActiveOrderResult, Object?>(
        path: noActiveOrderErrorPointer,
        get: (root) => switch (root) {
          ActiveOrderResultNoActiveOrderError _node => _node.noActiveOrderError,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ActiveOrderResultNoActiveOrderError _node => _node.copyWith(
            noActiveOrderError: value as NoActiveOrderError,
          ),
          _ => root,
        },
      ),
      orderPointer => ZorphyLens<ActiveOrderResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          ActiveOrderResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ActiveOrderResultOrder _node => _node.copyWith(order: value as Order),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class ActiveOrderResultNoActiveOrderError extends ActiveOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ActiveOrderResultNoActiveOrderError.fromTrusted({
    required this.noActiveOrderError,
  });

  final NoActiveOrderError noActiveOrderError;

  static const ActiveOrderResultNoActiveOrderErrorLenses lenses =
      ActiveOrderResultNoActiveOrderErrorLenses();

  static const ZorphyValueDescriptor<ActiveOrderResultNoActiveOrderError>
  descriptor = _ActiveOrderResultNoActiveOrderErrorDescriptor._();

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  ActiveOrderResultNoActiveOrderErrorCopyWith get copyWith =>
      _ActiveOrderResultNoActiveOrderErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ActiveOrderResultNoActiveOrderError &&
        this.noActiveOrderError == other.noActiveOrderError;
  }

  @override
  int get hashCode => Object.hashAll([noActiveOrderError]);

  @override
  String toString() =>
      'ActiveOrderResultNoActiveOrderError(noActiveOrderError: ${noActiveOrderError})';

  static ZorphyBoundaryResult<ActiveOrderResultNoActiveOrderError> fromWire(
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
      return BoundaryErr<ActiveOrderResultNoActiveOrderError>(
        targetType: 'ActiveOrderResultNoActiveOrderError',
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
        if (!<String>{'noActiveOrderError', 'kind'}.contains(key)) {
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
    final Object? raw_noActiveOrderError = rawMap['noActiveOrderError'];
    NoActiveOrderError? _noActiveOrderError;
    final map_noActiveOrderError = _boundaryObject(
      raw_noActiveOrderError,
      noActiveOrderErrorPointer,
      violations,
    );
    if (map_noActiveOrderError != null) {
      NoActiveOrderError.fromWire(
        map_noActiveOrderError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _noActiveOrderError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, noActiveOrderErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ActiveOrderResultNoActiveOrderError>(
        targetType: 'ActiveOrderResultNoActiveOrderError',
        violations: violations,
      );
    }
    return BoundaryOk<ActiveOrderResultNoActiveOrderError>(
      ActiveOrderResultNoActiveOrderError.fromTrusted(
        noActiveOrderError: _noActiveOrderError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ActiveOrderResultNoActiveOrderError',
      );
    }
    final map = <String, Object?>{
      'kind': 'active_order_result_no_active_order_error',
    };
    map['noActiveOrderError'] = this.noActiveOrderError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ActiveOrderResultNoActiveOrderError> fromJson(
    Map<String, dynamic> json,
  ) {
    return ActiveOrderResultNoActiveOrderError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ActiveOrderResultNoActiveOrderError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ActiveOrderResultNoActiveOrderError, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/noActiveOrderError/')) {
        final nested = NoActiveOrderError.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<
              ActiveOrderResultNoActiveOrderError,
              NoActiveOrderError
            >(
              path: noActiveOrderErrorPointer,
              get: (root) => root.noActiveOrderError,
              set: (root, value) => root.copyWith(noActiveOrderError: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      noActiveOrderErrorPointer =>
        ZorphyLens<ActiveOrderResultNoActiveOrderError, Object?>(
          path: noActiveOrderErrorPointer,
          get: (root) => root.noActiveOrderError,
          set: (root, value) =>
              root.copyWith(noActiveOrderError: value as NoActiveOrderError),
        ),
      _ => null,
    };
  }
}

abstract interface class ActiveOrderResultNoActiveOrderErrorCopyWith {
  ActiveOrderResultNoActiveOrderError call({
    NoActiveOrderError? noActiveOrderError,
  });
}

final class _ActiveOrderResultNoActiveOrderErrorCopyWith
    implements ActiveOrderResultNoActiveOrderErrorCopyWith {
  const _ActiveOrderResultNoActiveOrderErrorCopyWith(this._value);

  final ActiveOrderResultNoActiveOrderError _value;

  @override
  ActiveOrderResultNoActiveOrderError call({Object? noActiveOrderError}) {
    _value;
    return ActiveOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError == null
          ? _value.noActiveOrderError
          : noActiveOrderError as NoActiveOrderError,
    );
  }
}

final class ActiveOrderResultOrder extends ActiveOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ActiveOrderResultOrder.fromTrusted({required this.order});

  final Order order;

  static const ActiveOrderResultOrderLenses lenses =
      ActiveOrderResultOrderLenses();

  static const ZorphyValueDescriptor<ActiveOrderResultOrder> descriptor =
      _ActiveOrderResultOrderDescriptor._();

  static const String orderPointer = '/order';

  ActiveOrderResultOrderCopyWith get copyWith =>
      _ActiveOrderResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ActiveOrderResultOrder && this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'ActiveOrderResultOrder(order: ${order})';

  static ZorphyBoundaryResult<ActiveOrderResultOrder> fromWire(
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
      return BoundaryErr<ActiveOrderResultOrder>(
        targetType: 'ActiveOrderResultOrder',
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
        if (!<String>{'order', 'kind'}.contains(key)) {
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
    final Object? raw_order = rawMap['order'];
    Order? _order;
    final map_order = _boundaryObject(raw_order, orderPointer, violations);
    if (map_order != null) {
      Order.fromWire(
        map_order,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _order = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, orderPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ActiveOrderResultOrder>(
        targetType: 'ActiveOrderResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<ActiveOrderResultOrder>(
      ActiveOrderResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ActiveOrderResultOrder',
      );
    }
    final map = <String, Object?>{'kind': 'active_order_result_order'};
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<ActiveOrderResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return ActiveOrderResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ActiveOrderResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ActiveOrderResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/order/')) {
        final nested = Order.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<ActiveOrderResultOrder, Order>(
          path: orderPointer,
          get: (root) => root.order,
          set: (root, value) => root.copyWith(order: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      orderPointer => ZorphyLens<ActiveOrderResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class ActiveOrderResultOrderCopyWith {
  ActiveOrderResultOrder call({Order? order});
}

final class _ActiveOrderResultOrderCopyWith
    implements ActiveOrderResultOrderCopyWith {
  const _ActiveOrderResultOrderCopyWith(this._value);

  final ActiveOrderResultOrder _value;

  @override
  ActiveOrderResultOrder call({Object? order}) {
    _value;
    return ActiveOrderResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

class ActiveOrderResultMockData {
  ActiveOrderResultMockData._();

  static ActiveOrderResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 2) {
      0 => ActiveOrderResultNoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => ActiveOrderResultOrderMockData.single(seed: seed, depth: depth),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static ActiveOrderResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ActiveOrderResult> list({int count = 10}) {
    return List<ActiveOrderResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ActiveOrderResultNoActiveOrderErrorMockData {
  ActiveOrderResultNoActiveOrderErrorMockData._();

  static ActiveOrderResultNoActiveOrderError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ActiveOrderResultNoActiveOrderErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ActiveOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: NoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ActiveOrderResultNoActiveOrderError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ActiveOrderResultNoActiveOrderError> list({int count = 10}) {
    return List<ActiveOrderResultNoActiveOrderError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ActiveOrderResultOrderMockData {
  ActiveOrderResultOrderMockData._();

  static ActiveOrderResultOrder single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ActiveOrderResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ActiveOrderResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static ActiveOrderResultOrder? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ActiveOrderResultOrder> list({int count = 10}) {
    return List<ActiveOrderResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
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

/// Typed lenses over [ActiveOrderResultNoActiveOrderError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ActiveOrderResultNoActiveOrderError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ActiveOrderResultNoActiveOrderErrorLenses {
  const ActiveOrderResultNoActiveOrderErrorLenses();

  ZorphyLens<ActiveOrderResultNoActiveOrderError, NoActiveOrderError>
  get noActiveOrderError =>
      const ZorphyLens<ActiveOrderResultNoActiveOrderError, NoActiveOrderError>(
        path: ActiveOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static NoActiveOrderError _getNoActiveOrderError(
    ActiveOrderResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static ActiveOrderResultNoActiveOrderError _setNoActiveOrderError(
    ActiveOrderResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed lenses over [ActiveOrderResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ActiveOrderResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ActiveOrderResultOrderLenses {
  const ActiveOrderResultOrderLenses();

  ZorphyLens<ActiveOrderResultOrder, Order> get order =>
      const ZorphyLens<ActiveOrderResultOrder, Order>(
        path: ActiveOrderResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(ActiveOrderResultOrder root) => root.order;

  static ActiveOrderResultOrder _setOrder(
    ActiveOrderResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [ActiveOrderResultNoActiveOrderError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ActiveOrderResultNoActiveOrderErrorFields.all`.
abstract final class ActiveOrderResultNoActiveOrderErrorFields {
  static const ZorphyField<
    ActiveOrderResultNoActiveOrderError,
    NoActiveOrderError
  >
  noActiveOrderError =
      ZorphyField<ActiveOrderResultNoActiveOrderError, NoActiveOrderError>(
        name: 'noActiveOrderError',
        jsonKey: 'noActiveOrderError',
        pointer: ActiveOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static final List<ZorphyField<ActiveOrderResultNoActiveOrderError, Object?>>
  all = List.unmodifiable([noActiveOrderError.asObject]);

  static NoActiveOrderError _getNoActiveOrderError(
    ActiveOrderResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static ActiveOrderResultNoActiveOrderError _setNoActiveOrderError(
    ActiveOrderResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed field descriptors over [ActiveOrderResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ActiveOrderResultOrderFields.all`.
abstract final class ActiveOrderResultOrderFields {
  static const ZorphyField<ActiveOrderResultOrder, Order> order =
      ZorphyField<ActiveOrderResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: ActiveOrderResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<ActiveOrderResultOrder, Object?>> all =
      List.unmodifiable([order.asObject]);

  static Order _getOrder(ActiveOrderResultOrder root) => root.order;

  static ActiveOrderResultOrder _setOrder(
    ActiveOrderResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// The reflection-free value descriptor for [ActiveOrderResultNoActiveOrderError] (arrrrny/zorphy#1167).
final class _ActiveOrderResultNoActiveOrderErrorDescriptor
    implements ZorphyValueDescriptor<ActiveOrderResultNoActiveOrderError> {
  const _ActiveOrderResultNoActiveOrderErrorDescriptor._();

  String get typeName {
    return 'ActiveOrderResultNoActiveOrderError';
  }

  List<Field<ActiveOrderResultNoActiveOrderError, Object?>> get fields {
    return [
      Field<ActiveOrderResultNoActiveOrderError, Object?>(
        'noActiveOrderError',
        (entity) => entity.noActiveOrderError,
        (entity, value) =>
            entity.copyWith(noActiveOrderError: value as NoActiveOrderError),
      ),
    ];
  }

  Map<String, Object?> toWire(ActiveOrderResultNoActiveOrderError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ActiveOrderResultNoActiveOrderError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ActiveOrderResultNoActiveOrderError.fromWire(raw, mode: mode);
  }

  Field<ActiveOrderResultNoActiveOrderError, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ActiveOrderResultOrder] (arrrrny/zorphy#1167).
final class _ActiveOrderResultOrderDescriptor
    implements ZorphyValueDescriptor<ActiveOrderResultOrder> {
  const _ActiveOrderResultOrderDescriptor._();

  String get typeName {
    return 'ActiveOrderResultOrder';
  }

  List<Field<ActiveOrderResultOrder, Object?>> get fields {
    return [
      Field<ActiveOrderResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(ActiveOrderResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ActiveOrderResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ActiveOrderResultOrder.fromWire(raw, mode: mode);
  }

  Field<ActiveOrderResultOrder, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

extension ActiveOrderResultWhenE on ActiveOrderResult {
  T when<T>({
    required T Function(ActiveOrderResultNoActiveOrderError)
    activeOrderResultNoActiveOrderError,
    required T Function(ActiveOrderResultOrder) activeOrderResultOrder,
  }) {
    return switch (this) {
      ActiveOrderResultNoActiveOrderError value =>
        activeOrderResultNoActiveOrderError(value),
      ActiveOrderResultOrder value => activeOrderResultOrder(value),
    };
  }

  T maybeWhen<T>({
    T Function(ActiveOrderResultNoActiveOrderError)?
    activeOrderResultNoActiveOrderError,
    T Function(ActiveOrderResultOrder)? activeOrderResultOrder,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is ActiveOrderResultNoActiveOrderError) {
      final callback = activeOrderResultNoActiveOrderError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ActiveOrderResultOrder) {
      final callback = activeOrderResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension ActiveOrderResultNoActiveOrderErrorMorphing
    on ActiveOrderResultNoActiveOrderError {
  ActiveOrderResultOrder changeToActiveOrderResultOrder({
    required Order order,
  }) {
    return ActiveOrderResultOrder.fromTrusted(order: order);
  }
}

extension ActiveOrderResultOrderMorphing on ActiveOrderResultOrder {
  ActiveOrderResultNoActiveOrderError
  changeToActiveOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return ActiveOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }
}

final class ActiveOrderResultWireCodecs {
  ActiveOrderResultWireCodecs._();

  static final ZorphyWireCodecTable<ActiveOrderResult> table =
      ZorphyWireCodecTable<ActiveOrderResult>(
        <ZorphyWireCodecEntry<ActiveOrderResult>>[
          ZorphyWireCodecEntry<ActiveOrderResult>(
            typeName: 'active_order_result_no_active_order_error',
            matches: (Object? value) =>
                value is ActiveOrderResultNoActiveOrderError,
            encode: (ActiveOrderResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ActiveOrderResultNoActiveOrderError.fromWire(wire).valueOrNull,
          ),
          ZorphyWireCodecEntry<ActiveOrderResult>(
            typeName: 'active_order_result_order',
            matches: (Object? value) => value is ActiveOrderResultOrder,
            encode: (ActiveOrderResult value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ActiveOrderResultOrder.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
