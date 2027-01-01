// dart format width=80
part of 'update_order_items_result.dart';

// ignore_for_file: type=lint
sealed class UpdateOrderItemsResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        UpdateOrderItemsResultGraphqlWire {
  const UpdateOrderItemsResult();

  static const ZorphyValueDescriptor<UpdateOrderItemsResult> descriptor =
      _UpdateOrderItemsResultDescriptor._();

  static const String insufficientStockErrorPointer = '/insufficientStockError';

  static const String negativeQuantityErrorPointer = '/negativeQuantityError';

  static const String orderPointer = '/order';

  static const String orderLimitErrorPointer = '/orderLimitError';

  static const String orderModificationErrorPointer = '/orderModificationError';

  static ZorphyBoundaryResult<UpdateOrderItemsResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'update_order_items_result_insufficient_stock_error':
          return UpdateOrderItemsResultInsufficientStockError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateOrderItemsResult>>(
            (value) => BoundaryOk<UpdateOrderItemsResult>(value),
            (error) => BoundaryErr<UpdateOrderItemsResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_order_items_result_negative_quantity_error':
          return UpdateOrderItemsResultNegativeQuantityError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateOrderItemsResult>>(
            (value) => BoundaryOk<UpdateOrderItemsResult>(value),
            (error) => BoundaryErr<UpdateOrderItemsResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_order_items_result_order':
          return UpdateOrderItemsResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateOrderItemsResult>>(
            (value) => BoundaryOk<UpdateOrderItemsResult>(value),
            (error) => BoundaryErr<UpdateOrderItemsResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_order_items_result_order_limit_error':
          return UpdateOrderItemsResultOrderLimitError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateOrderItemsResult>>(
            (value) => BoundaryOk<UpdateOrderItemsResult>(value),
            (error) => BoundaryErr<UpdateOrderItemsResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_order_items_result_order_modification_error':
          return UpdateOrderItemsResultOrderModificationError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateOrderItemsResult>>(
            (value) => BoundaryOk<UpdateOrderItemsResult>(value),
            (error) => BoundaryErr<UpdateOrderItemsResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<UpdateOrderItemsResult>(
      targetType: 'UpdateOrderItemsResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: update_order_items_result_insufficient_stock_error, update_order_items_result_negative_quantity_error, update_order_items_result_order, update_order_items_result_order_limit_error, update_order_items_result_order_modification_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<UpdateOrderItemsResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateOrderItemsResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderItemsResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderItemsResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      insufficientStockErrorPointer =>
        ZorphyLens<UpdateOrderItemsResult, Object?>(
          path: insufficientStockErrorPointer,
          get: (root) => switch (root) {
            UpdateOrderItemsResultInsufficientStockError _node =>
              _node.insufficientStockError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateOrderItemsResultInsufficientStockError _node =>
              _node.copyWith(
                insufficientStockError: value as InsufficientStockError,
              ),
            _ => root,
          },
        ),
      negativeQuantityErrorPointer =>
        ZorphyLens<UpdateOrderItemsResult, Object?>(
          path: negativeQuantityErrorPointer,
          get: (root) => switch (root) {
            UpdateOrderItemsResultNegativeQuantityError _node =>
              _node.negativeQuantityError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateOrderItemsResultNegativeQuantityError _node => _node.copyWith(
              negativeQuantityError: value as NegativeQuantityError,
            ),
            _ => root,
          },
        ),
      orderPointer => ZorphyLens<UpdateOrderItemsResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          UpdateOrderItemsResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          UpdateOrderItemsResultOrder _node => _node.copyWith(
            order: value as Order,
          ),
          _ => root,
        },
      ),
      orderLimitErrorPointer => ZorphyLens<UpdateOrderItemsResult, Object?>(
        path: orderLimitErrorPointer,
        get: (root) => switch (root) {
          UpdateOrderItemsResultOrderLimitError _node => _node.orderLimitError,
          _ => null,
        },
        set: (root, value) => switch (root) {
          UpdateOrderItemsResultOrderLimitError _node => _node.copyWith(
            orderLimitError: value as OrderLimitError,
          ),
          _ => root,
        },
      ),
      orderModificationErrorPointer =>
        ZorphyLens<UpdateOrderItemsResult, Object?>(
          path: orderModificationErrorPointer,
          get: (root) => switch (root) {
            UpdateOrderItemsResultOrderModificationError _node =>
              _node.orderModificationError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateOrderItemsResultOrderModificationError _node =>
              _node.copyWith(
                orderModificationError: value as OrderModificationError,
              ),
            _ => root,
          },
        ),
      _ => null,
    };
  }
}

final class UpdateOrderItemsResultInsufficientStockError
    extends UpdateOrderItemsResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateOrderItemsResultInsufficientStockError.fromTrusted({
    required this.insufficientStockError,
  });

  final InsufficientStockError insufficientStockError;

  static const UpdateOrderItemsResultInsufficientStockErrorLenses lenses =
      UpdateOrderItemsResultInsufficientStockErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateOrderItemsResultInsufficientStockError
  >
  descriptor = _UpdateOrderItemsResultInsufficientStockErrorDescriptor._();

  static const String insufficientStockErrorPointer = '/insufficientStockError';

  UpdateOrderItemsResultInsufficientStockErrorCopyWith get copyWith =>
      _UpdateOrderItemsResultInsufficientStockErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateOrderItemsResultInsufficientStockError &&
        this.insufficientStockError == other.insufficientStockError;
  }

  @override
  int get hashCode => Object.hashAll([insufficientStockError]);

  @override
  String toString() =>
      'UpdateOrderItemsResultInsufficientStockError(insufficientStockError: ${insufficientStockError})';

  static ZorphyBoundaryResult<UpdateOrderItemsResultInsufficientStockError>
  fromWire(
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
      return BoundaryErr<UpdateOrderItemsResultInsufficientStockError>(
        targetType: 'UpdateOrderItemsResultInsufficientStockError',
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
        if (!<String>{'insufficientStockError', 'kind'}.contains(key)) {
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
    final Object? raw_insufficientStockError = rawMap['insufficientStockError'];
    InsufficientStockError? _insufficientStockError;
    final map_insufficientStockError = _boundaryObject(
      raw_insufficientStockError,
      insufficientStockErrorPointer,
      violations,
    );
    if (map_insufficientStockError != null) {
      InsufficientStockError.fromWire(
        map_insufficientStockError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _insufficientStockError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, insufficientStockErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateOrderItemsResultInsufficientStockError>(
        targetType: 'UpdateOrderItemsResultInsufficientStockError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateOrderItemsResultInsufficientStockError>(
      UpdateOrderItemsResultInsufficientStockError.fromTrusted(
        insufficientStockError: _insufficientStockError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateOrderItemsResultInsufficientStockError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_order_items_result_insufficient_stock_error',
    };
    map['insufficientStockError'] = this.insufficientStockError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateOrderItemsResultInsufficientStockError>
  fromJson(Map<String, dynamic> json) {
    return UpdateOrderItemsResultInsufficientStockError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderItemsResultInsufficientStockError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderItemsResultInsufficientStockError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      insufficientStockErrorPointer =>
        ZorphyLens<UpdateOrderItemsResultInsufficientStockError, Object?>(
          path: insufficientStockErrorPointer,
          get: (root) => root.insufficientStockError,
          set: (root, value) => root.copyWith(
            insufficientStockError: value as InsufficientStockError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateOrderItemsResultInsufficientStockErrorCopyWith {
  UpdateOrderItemsResultInsufficientStockError call({
    InsufficientStockError? insufficientStockError,
  });
}

final class _UpdateOrderItemsResultInsufficientStockErrorCopyWith
    implements UpdateOrderItemsResultInsufficientStockErrorCopyWith {
  const _UpdateOrderItemsResultInsufficientStockErrorCopyWith(this._value);

  final UpdateOrderItemsResultInsufficientStockError _value;

  @override
  UpdateOrderItemsResultInsufficientStockError call({
    Object? insufficientStockError,
  }) {
    _value;
    return UpdateOrderItemsResultInsufficientStockError.fromTrusted(
      insufficientStockError: insufficientStockError == null
          ? _value.insufficientStockError
          : insufficientStockError as InsufficientStockError,
    );
  }
}

final class UpdateOrderItemsResultNegativeQuantityError
    extends UpdateOrderItemsResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateOrderItemsResultNegativeQuantityError.fromTrusted({
    required this.negativeQuantityError,
  });

  final NegativeQuantityError negativeQuantityError;

  static const UpdateOrderItemsResultNegativeQuantityErrorLenses lenses =
      UpdateOrderItemsResultNegativeQuantityErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateOrderItemsResultNegativeQuantityError
  >
  descriptor = _UpdateOrderItemsResultNegativeQuantityErrorDescriptor._();

  static const String negativeQuantityErrorPointer = '/negativeQuantityError';

  UpdateOrderItemsResultNegativeQuantityErrorCopyWith get copyWith =>
      _UpdateOrderItemsResultNegativeQuantityErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateOrderItemsResultNegativeQuantityError &&
        this.negativeQuantityError == other.negativeQuantityError;
  }

  @override
  int get hashCode => Object.hashAll([negativeQuantityError]);

  @override
  String toString() =>
      'UpdateOrderItemsResultNegativeQuantityError(negativeQuantityError: ${negativeQuantityError})';

  static ZorphyBoundaryResult<UpdateOrderItemsResultNegativeQuantityError>
  fromWire(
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
      return BoundaryErr<UpdateOrderItemsResultNegativeQuantityError>(
        targetType: 'UpdateOrderItemsResultNegativeQuantityError',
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
        if (!<String>{'negativeQuantityError', 'kind'}.contains(key)) {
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
    final Object? raw_negativeQuantityError = rawMap['negativeQuantityError'];
    NegativeQuantityError? _negativeQuantityError;
    final map_negativeQuantityError = _boundaryObject(
      raw_negativeQuantityError,
      negativeQuantityErrorPointer,
      violations,
    );
    if (map_negativeQuantityError != null) {
      NegativeQuantityError.fromWire(
        map_negativeQuantityError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _negativeQuantityError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, negativeQuantityErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateOrderItemsResultNegativeQuantityError>(
        targetType: 'UpdateOrderItemsResultNegativeQuantityError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateOrderItemsResultNegativeQuantityError>(
      UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
        negativeQuantityError: _negativeQuantityError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateOrderItemsResultNegativeQuantityError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_order_items_result_negative_quantity_error',
    };
    map['negativeQuantityError'] = this.negativeQuantityError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateOrderItemsResultNegativeQuantityError>
  fromJson(Map<String, dynamic> json) {
    return UpdateOrderItemsResultNegativeQuantityError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderItemsResultNegativeQuantityError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderItemsResultNegativeQuantityError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      negativeQuantityErrorPointer =>
        ZorphyLens<UpdateOrderItemsResultNegativeQuantityError, Object?>(
          path: negativeQuantityErrorPointer,
          get: (root) => root.negativeQuantityError,
          set: (root, value) => root.copyWith(
            negativeQuantityError: value as NegativeQuantityError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateOrderItemsResultNegativeQuantityErrorCopyWith {
  UpdateOrderItemsResultNegativeQuantityError call({
    NegativeQuantityError? negativeQuantityError,
  });
}

final class _UpdateOrderItemsResultNegativeQuantityErrorCopyWith
    implements UpdateOrderItemsResultNegativeQuantityErrorCopyWith {
  const _UpdateOrderItemsResultNegativeQuantityErrorCopyWith(this._value);

  final UpdateOrderItemsResultNegativeQuantityError _value;

  @override
  UpdateOrderItemsResultNegativeQuantityError call({
    Object? negativeQuantityError,
  }) {
    _value;
    return UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
      negativeQuantityError: negativeQuantityError == null
          ? _value.negativeQuantityError
          : negativeQuantityError as NegativeQuantityError,
    );
  }
}

final class UpdateOrderItemsResultOrder extends UpdateOrderItemsResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateOrderItemsResultOrder.fromTrusted({required this.order});

  final Order order;

  static const UpdateOrderItemsResultOrderLenses lenses =
      UpdateOrderItemsResultOrderLenses();

  static const ZorphyValueDescriptor<UpdateOrderItemsResultOrder> descriptor =
      _UpdateOrderItemsResultOrderDescriptor._();

  static const String orderPointer = '/order';

  UpdateOrderItemsResultOrderCopyWith get copyWith =>
      _UpdateOrderItemsResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateOrderItemsResultOrder && this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'UpdateOrderItemsResultOrder(order: ${order})';

  static ZorphyBoundaryResult<UpdateOrderItemsResultOrder> fromWire(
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
      return BoundaryErr<UpdateOrderItemsResultOrder>(
        targetType: 'UpdateOrderItemsResultOrder',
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
      return BoundaryErr<UpdateOrderItemsResultOrder>(
        targetType: 'UpdateOrderItemsResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateOrderItemsResultOrder>(
      UpdateOrderItemsResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateOrderItemsResultOrder',
      );
    }
    final map = <String, Object?>{'kind': 'update_order_items_result_order'};
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<UpdateOrderItemsResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateOrderItemsResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderItemsResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderItemsResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<UpdateOrderItemsResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateOrderItemsResultOrderCopyWith {
  UpdateOrderItemsResultOrder call({Order? order});
}

final class _UpdateOrderItemsResultOrderCopyWith
    implements UpdateOrderItemsResultOrderCopyWith {
  const _UpdateOrderItemsResultOrderCopyWith(this._value);

  final UpdateOrderItemsResultOrder _value;

  @override
  UpdateOrderItemsResultOrder call({Object? order}) {
    _value;
    return UpdateOrderItemsResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

final class UpdateOrderItemsResultOrderLimitError extends UpdateOrderItemsResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateOrderItemsResultOrderLimitError.fromTrusted({
    required this.orderLimitError,
  });

  final OrderLimitError orderLimitError;

  static const UpdateOrderItemsResultOrderLimitErrorLenses lenses =
      UpdateOrderItemsResultOrderLimitErrorLenses();

  static const ZorphyValueDescriptor<UpdateOrderItemsResultOrderLimitError>
  descriptor = _UpdateOrderItemsResultOrderLimitErrorDescriptor._();

  static const String orderLimitErrorPointer = '/orderLimitError';

  UpdateOrderItemsResultOrderLimitErrorCopyWith get copyWith =>
      _UpdateOrderItemsResultOrderLimitErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateOrderItemsResultOrderLimitError &&
        this.orderLimitError == other.orderLimitError;
  }

  @override
  int get hashCode => Object.hashAll([orderLimitError]);

  @override
  String toString() =>
      'UpdateOrderItemsResultOrderLimitError(orderLimitError: ${orderLimitError})';

  static ZorphyBoundaryResult<UpdateOrderItemsResultOrderLimitError> fromWire(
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
      return BoundaryErr<UpdateOrderItemsResultOrderLimitError>(
        targetType: 'UpdateOrderItemsResultOrderLimitError',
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
        if (!<String>{'orderLimitError', 'kind'}.contains(key)) {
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
    final Object? raw_orderLimitError = rawMap['orderLimitError'];
    OrderLimitError? _orderLimitError;
    final map_orderLimitError = _boundaryObject(
      raw_orderLimitError,
      orderLimitErrorPointer,
      violations,
    );
    if (map_orderLimitError != null) {
      OrderLimitError.fromWire(
        map_orderLimitError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orderLimitError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, orderLimitErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateOrderItemsResultOrderLimitError>(
        targetType: 'UpdateOrderItemsResultOrderLimitError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateOrderItemsResultOrderLimitError>(
      UpdateOrderItemsResultOrderLimitError.fromTrusted(
        orderLimitError: _orderLimitError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateOrderItemsResultOrderLimitError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_order_items_result_order_limit_error',
    };
    map['orderLimitError'] = this.orderLimitError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateOrderItemsResultOrderLimitError> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateOrderItemsResultOrderLimitError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderItemsResultOrderLimitError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderItemsResultOrderLimitError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      orderLimitErrorPointer =>
        ZorphyLens<UpdateOrderItemsResultOrderLimitError, Object?>(
          path: orderLimitErrorPointer,
          get: (root) => root.orderLimitError,
          set: (root, value) =>
              root.copyWith(orderLimitError: value as OrderLimitError),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateOrderItemsResultOrderLimitErrorCopyWith {
  UpdateOrderItemsResultOrderLimitError call({
    OrderLimitError? orderLimitError,
  });
}

final class _UpdateOrderItemsResultOrderLimitErrorCopyWith
    implements UpdateOrderItemsResultOrderLimitErrorCopyWith {
  const _UpdateOrderItemsResultOrderLimitErrorCopyWith(this._value);

  final UpdateOrderItemsResultOrderLimitError _value;

  @override
  UpdateOrderItemsResultOrderLimitError call({Object? orderLimitError}) {
    _value;
    return UpdateOrderItemsResultOrderLimitError.fromTrusted(
      orderLimitError: orderLimitError == null
          ? _value.orderLimitError
          : orderLimitError as OrderLimitError,
    );
  }
}

final class UpdateOrderItemsResultOrderModificationError
    extends UpdateOrderItemsResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateOrderItemsResultOrderModificationError.fromTrusted({
    required this.orderModificationError,
  });

  final OrderModificationError orderModificationError;

  static const UpdateOrderItemsResultOrderModificationErrorLenses lenses =
      UpdateOrderItemsResultOrderModificationErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateOrderItemsResultOrderModificationError
  >
  descriptor = _UpdateOrderItemsResultOrderModificationErrorDescriptor._();

  static const String orderModificationErrorPointer = '/orderModificationError';

  UpdateOrderItemsResultOrderModificationErrorCopyWith get copyWith =>
      _UpdateOrderItemsResultOrderModificationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateOrderItemsResultOrderModificationError &&
        this.orderModificationError == other.orderModificationError;
  }

  @override
  int get hashCode => Object.hashAll([orderModificationError]);

  @override
  String toString() =>
      'UpdateOrderItemsResultOrderModificationError(orderModificationError: ${orderModificationError})';

  static ZorphyBoundaryResult<UpdateOrderItemsResultOrderModificationError>
  fromWire(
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
      return BoundaryErr<UpdateOrderItemsResultOrderModificationError>(
        targetType: 'UpdateOrderItemsResultOrderModificationError',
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
        if (!<String>{'orderModificationError', 'kind'}.contains(key)) {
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
    final Object? raw_orderModificationError = rawMap['orderModificationError'];
    OrderModificationError? _orderModificationError;
    final map_orderModificationError = _boundaryObject(
      raw_orderModificationError,
      orderModificationErrorPointer,
      violations,
    );
    if (map_orderModificationError != null) {
      OrderModificationError.fromWire(
        map_orderModificationError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orderModificationError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, orderModificationErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateOrderItemsResultOrderModificationError>(
        targetType: 'UpdateOrderItemsResultOrderModificationError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateOrderItemsResultOrderModificationError>(
      UpdateOrderItemsResultOrderModificationError.fromTrusted(
        orderModificationError: _orderModificationError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateOrderItemsResultOrderModificationError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_order_items_result_order_modification_error',
    };
    map['orderModificationError'] = this.orderModificationError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateOrderItemsResultOrderModificationError>
  fromJson(Map<String, dynamic> json) {
    return UpdateOrderItemsResultOrderModificationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateOrderItemsResultOrderModificationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateOrderItemsResultOrderModificationError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      orderModificationErrorPointer =>
        ZorphyLens<UpdateOrderItemsResultOrderModificationError, Object?>(
          path: orderModificationErrorPointer,
          get: (root) => root.orderModificationError,
          set: (root, value) => root.copyWith(
            orderModificationError: value as OrderModificationError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateOrderItemsResultOrderModificationErrorCopyWith {
  UpdateOrderItemsResultOrderModificationError call({
    OrderModificationError? orderModificationError,
  });
}

final class _UpdateOrderItemsResultOrderModificationErrorCopyWith
    implements UpdateOrderItemsResultOrderModificationErrorCopyWith {
  const _UpdateOrderItemsResultOrderModificationErrorCopyWith(this._value);

  final UpdateOrderItemsResultOrderModificationError _value;

  @override
  UpdateOrderItemsResultOrderModificationError call({
    Object? orderModificationError,
  }) {
    _value;
    return UpdateOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError == null
          ? _value.orderModificationError
          : orderModificationError as OrderModificationError,
    );
  }
}

class UpdateOrderItemsResultMockData {
  UpdateOrderItemsResultMockData._();

  static UpdateOrderItemsResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 5) {
      0 => UpdateOrderItemsResultInsufficientStockErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => UpdateOrderItemsResultNegativeQuantityErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => UpdateOrderItemsResultOrderMockData.single(seed: seed, depth: depth),
      3 => UpdateOrderItemsResultOrderLimitErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      4 => UpdateOrderItemsResultOrderModificationErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static UpdateOrderItemsResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderItemsResult> list({int count = 10}) {
    return List<UpdateOrderItemsResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateOrderItemsResultWireFixtures {
  UpdateOrderItemsResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateOrderItemsResultMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('kind'),
    ); // missing discriminator
    maps.add(
      Map<String, Object?>.of(base)..['kind'] = '__unknown_discriminator__',
    ); // unknown discriminator
    maps.add(Map<String, Object?>.of(base)..remove('insufficientStockError'));
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('negativeQuantityError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('order'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('orderLimitError'));
    final base4 = validMap(seed: 4);
    maps.add(Map<String, Object?>.of(base4)..remove('orderModificationError'));
    return maps;
  }
}

class UpdateOrderItemsResultInsufficientStockErrorMockData {
  UpdateOrderItemsResultInsufficientStockErrorMockData._();

  static UpdateOrderItemsResultInsufficientStockError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateOrderItemsResultInsufficientStockErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateOrderItemsResultInsufficientStockError.fromTrusted(
      insufficientStockError: InsufficientStockErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateOrderItemsResultInsufficientStockError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderItemsResultInsufficientStockError> list({
    int count = 10,
  }) {
    return List<UpdateOrderItemsResultInsufficientStockError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateOrderItemsResultInsufficientStockErrorWireFixtures {
  UpdateOrderItemsResultInsufficientStockErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateOrderItemsResultInsufficientStockErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('insufficientStockError'));
    return maps;
  }
}

class UpdateOrderItemsResultNegativeQuantityErrorMockData {
  UpdateOrderItemsResultNegativeQuantityErrorMockData._();

  static UpdateOrderItemsResultNegativeQuantityError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateOrderItemsResultNegativeQuantityErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
      negativeQuantityError: NegativeQuantityErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateOrderItemsResultNegativeQuantityError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderItemsResultNegativeQuantityError> list({
    int count = 10,
  }) {
    return List<UpdateOrderItemsResultNegativeQuantityError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateOrderItemsResultNegativeQuantityErrorWireFixtures {
  UpdateOrderItemsResultNegativeQuantityErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateOrderItemsResultNegativeQuantityErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('negativeQuantityError'));
    return maps;
  }
}

class UpdateOrderItemsResultOrderMockData {
  UpdateOrderItemsResultOrderMockData._();

  static UpdateOrderItemsResultOrder single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateOrderItemsResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateOrderItemsResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static UpdateOrderItemsResultOrder? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderItemsResultOrder> list({int count = 10}) {
    return List<UpdateOrderItemsResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateOrderItemsResultOrderWireFixtures {
  UpdateOrderItemsResultOrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateOrderItemsResultOrderMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    return maps;
  }
}

class UpdateOrderItemsResultOrderLimitErrorMockData {
  UpdateOrderItemsResultOrderLimitErrorMockData._();

  static UpdateOrderItemsResultOrderLimitError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateOrderItemsResultOrderLimitErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateOrderItemsResultOrderLimitError.fromTrusted(
      orderLimitError: OrderLimitErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateOrderItemsResultOrderLimitError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderItemsResultOrderLimitError> list({int count = 10}) {
    return List<UpdateOrderItemsResultOrderLimitError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateOrderItemsResultOrderLimitErrorWireFixtures {
  UpdateOrderItemsResultOrderLimitErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateOrderItemsResultOrderLimitErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderLimitError'));
    return maps;
  }
}

class UpdateOrderItemsResultOrderModificationErrorMockData {
  UpdateOrderItemsResultOrderModificationErrorMockData._();

  static UpdateOrderItemsResultOrderModificationError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateOrderItemsResultOrderModificationErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: OrderModificationErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateOrderItemsResultOrderModificationError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateOrderItemsResultOrderModificationError> list({
    int count = 10,
  }) {
    return List<UpdateOrderItemsResultOrderModificationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateOrderItemsResultOrderModificationErrorWireFixtures {
  UpdateOrderItemsResultOrderModificationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateOrderItemsResultOrderModificationErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderModificationError'));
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

/// Typed lenses over [UpdateOrderItemsResultInsufficientStockError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateOrderItemsResultInsufficientStockError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateOrderItemsResultInsufficientStockErrorLenses {
  const UpdateOrderItemsResultInsufficientStockErrorLenses();

  ZorphyLens<
    UpdateOrderItemsResultInsufficientStockError,
    InsufficientStockError
  >
  get insufficientStockError =>
      const ZorphyLens<
        UpdateOrderItemsResultInsufficientStockError,
        InsufficientStockError
      >(
        path: UpdateOrderItemsResultInsufficientStockError
            .insufficientStockErrorPointer,
        get: _getInsufficientStockError,
        set: _setInsufficientStockError,
      );

  static InsufficientStockError _getInsufficientStockError(
    UpdateOrderItemsResultInsufficientStockError root,
  ) => root.insufficientStockError;

  static UpdateOrderItemsResultInsufficientStockError
  _setInsufficientStockError(
    UpdateOrderItemsResultInsufficientStockError root,
    InsufficientStockError value,
  ) => root.copyWith(insufficientStockError: value);
}

/// Typed lenses over [UpdateOrderItemsResultNegativeQuantityError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateOrderItemsResultNegativeQuantityError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateOrderItemsResultNegativeQuantityErrorLenses {
  const UpdateOrderItemsResultNegativeQuantityErrorLenses();

  ZorphyLens<UpdateOrderItemsResultNegativeQuantityError, NegativeQuantityError>
  get negativeQuantityError =>
      const ZorphyLens<
        UpdateOrderItemsResultNegativeQuantityError,
        NegativeQuantityError
      >(
        path: UpdateOrderItemsResultNegativeQuantityError
            .negativeQuantityErrorPointer,
        get: _getNegativeQuantityError,
        set: _setNegativeQuantityError,
      );

  static NegativeQuantityError _getNegativeQuantityError(
    UpdateOrderItemsResultNegativeQuantityError root,
  ) => root.negativeQuantityError;

  static UpdateOrderItemsResultNegativeQuantityError _setNegativeQuantityError(
    UpdateOrderItemsResultNegativeQuantityError root,
    NegativeQuantityError value,
  ) => root.copyWith(negativeQuantityError: value);
}

/// Typed lenses over [UpdateOrderItemsResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateOrderItemsResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateOrderItemsResultOrderLenses {
  const UpdateOrderItemsResultOrderLenses();

  ZorphyLens<UpdateOrderItemsResultOrder, Order> get order =>
      const ZorphyLens<UpdateOrderItemsResultOrder, Order>(
        path: UpdateOrderItemsResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(UpdateOrderItemsResultOrder root) => root.order;

  static UpdateOrderItemsResultOrder _setOrder(
    UpdateOrderItemsResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed lenses over [UpdateOrderItemsResultOrderLimitError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateOrderItemsResultOrderLimitError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateOrderItemsResultOrderLimitErrorLenses {
  const UpdateOrderItemsResultOrderLimitErrorLenses();

  ZorphyLens<UpdateOrderItemsResultOrderLimitError, OrderLimitError>
  get orderLimitError =>
      const ZorphyLens<UpdateOrderItemsResultOrderLimitError, OrderLimitError>(
        path: UpdateOrderItemsResultOrderLimitError.orderLimitErrorPointer,
        get: _getOrderLimitError,
        set: _setOrderLimitError,
      );

  static OrderLimitError _getOrderLimitError(
    UpdateOrderItemsResultOrderLimitError root,
  ) => root.orderLimitError;

  static UpdateOrderItemsResultOrderLimitError _setOrderLimitError(
    UpdateOrderItemsResultOrderLimitError root,
    OrderLimitError value,
  ) => root.copyWith(orderLimitError: value);
}

/// Typed lenses over [UpdateOrderItemsResultOrderModificationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateOrderItemsResultOrderModificationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateOrderItemsResultOrderModificationErrorLenses {
  const UpdateOrderItemsResultOrderModificationErrorLenses();

  ZorphyLens<
    UpdateOrderItemsResultOrderModificationError,
    OrderModificationError
  >
  get orderModificationError =>
      const ZorphyLens<
        UpdateOrderItemsResultOrderModificationError,
        OrderModificationError
      >(
        path: UpdateOrderItemsResultOrderModificationError
            .orderModificationErrorPointer,
        get: _getOrderModificationError,
        set: _setOrderModificationError,
      );

  static OrderModificationError _getOrderModificationError(
    UpdateOrderItemsResultOrderModificationError root,
  ) => root.orderModificationError;

  static UpdateOrderItemsResultOrderModificationError
  _setOrderModificationError(
    UpdateOrderItemsResultOrderModificationError root,
    OrderModificationError value,
  ) => root.copyWith(orderModificationError: value);
}

/// Typed field descriptors over [UpdateOrderItemsResultInsufficientStockError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateOrderItemsResultInsufficientStockErrorFields.all`.
abstract final class UpdateOrderItemsResultInsufficientStockErrorFields {
  static const ZorphyField<
    UpdateOrderItemsResultInsufficientStockError,
    InsufficientStockError
  >
  insufficientStockError =
      ZorphyField<
        UpdateOrderItemsResultInsufficientStockError,
        InsufficientStockError
      >(
        name: 'insufficientStockError',
        jsonKey: 'insufficientStockError',
        pointer: UpdateOrderItemsResultInsufficientStockError
            .insufficientStockErrorPointer,
        get: _getInsufficientStockError,
        set: _setInsufficientStockError,
      );

  static final List<
    ZorphyField<UpdateOrderItemsResultInsufficientStockError, Object?>
  >
  all = List.unmodifiable([insufficientStockError.asObject]);

  static InsufficientStockError _getInsufficientStockError(
    UpdateOrderItemsResultInsufficientStockError root,
  ) => root.insufficientStockError;

  static UpdateOrderItemsResultInsufficientStockError
  _setInsufficientStockError(
    UpdateOrderItemsResultInsufficientStockError root,
    InsufficientStockError value,
  ) => root.copyWith(insufficientStockError: value);
}

/// Typed field descriptors over [UpdateOrderItemsResultNegativeQuantityError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateOrderItemsResultNegativeQuantityErrorFields.all`.
abstract final class UpdateOrderItemsResultNegativeQuantityErrorFields {
  static const ZorphyField<
    UpdateOrderItemsResultNegativeQuantityError,
    NegativeQuantityError
  >
  negativeQuantityError =
      ZorphyField<
        UpdateOrderItemsResultNegativeQuantityError,
        NegativeQuantityError
      >(
        name: 'negativeQuantityError',
        jsonKey: 'negativeQuantityError',
        pointer: UpdateOrderItemsResultNegativeQuantityError
            .negativeQuantityErrorPointer,
        get: _getNegativeQuantityError,
        set: _setNegativeQuantityError,
      );

  static final List<
    ZorphyField<UpdateOrderItemsResultNegativeQuantityError, Object?>
  >
  all = List.unmodifiable([negativeQuantityError.asObject]);

  static NegativeQuantityError _getNegativeQuantityError(
    UpdateOrderItemsResultNegativeQuantityError root,
  ) => root.negativeQuantityError;

  static UpdateOrderItemsResultNegativeQuantityError _setNegativeQuantityError(
    UpdateOrderItemsResultNegativeQuantityError root,
    NegativeQuantityError value,
  ) => root.copyWith(negativeQuantityError: value);
}

/// Typed field descriptors over [UpdateOrderItemsResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateOrderItemsResultOrderFields.all`.
abstract final class UpdateOrderItemsResultOrderFields {
  static const ZorphyField<UpdateOrderItemsResultOrder, Order> order =
      ZorphyField<UpdateOrderItemsResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: UpdateOrderItemsResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<UpdateOrderItemsResultOrder, Object?>> all =
      List.unmodifiable([order.asObject]);

  static Order _getOrder(UpdateOrderItemsResultOrder root) => root.order;

  static UpdateOrderItemsResultOrder _setOrder(
    UpdateOrderItemsResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [UpdateOrderItemsResultOrderLimitError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateOrderItemsResultOrderLimitErrorFields.all`.
abstract final class UpdateOrderItemsResultOrderLimitErrorFields {
  static const ZorphyField<
    UpdateOrderItemsResultOrderLimitError,
    OrderLimitError
  >
  orderLimitError =
      ZorphyField<UpdateOrderItemsResultOrderLimitError, OrderLimitError>(
        name: 'orderLimitError',
        jsonKey: 'orderLimitError',
        pointer: UpdateOrderItemsResultOrderLimitError.orderLimitErrorPointer,
        get: _getOrderLimitError,
        set: _setOrderLimitError,
      );

  static final List<ZorphyField<UpdateOrderItemsResultOrderLimitError, Object?>>
  all = List.unmodifiable([orderLimitError.asObject]);

  static OrderLimitError _getOrderLimitError(
    UpdateOrderItemsResultOrderLimitError root,
  ) => root.orderLimitError;

  static UpdateOrderItemsResultOrderLimitError _setOrderLimitError(
    UpdateOrderItemsResultOrderLimitError root,
    OrderLimitError value,
  ) => root.copyWith(orderLimitError: value);
}

/// Typed field descriptors over [UpdateOrderItemsResultOrderModificationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateOrderItemsResultOrderModificationErrorFields.all`.
abstract final class UpdateOrderItemsResultOrderModificationErrorFields {
  static const ZorphyField<
    UpdateOrderItemsResultOrderModificationError,
    OrderModificationError
  >
  orderModificationError =
      ZorphyField<
        UpdateOrderItemsResultOrderModificationError,
        OrderModificationError
      >(
        name: 'orderModificationError',
        jsonKey: 'orderModificationError',
        pointer: UpdateOrderItemsResultOrderModificationError
            .orderModificationErrorPointer,
        get: _getOrderModificationError,
        set: _setOrderModificationError,
      );

  static final List<
    ZorphyField<UpdateOrderItemsResultOrderModificationError, Object?>
  >
  all = List.unmodifiable([orderModificationError.asObject]);

  static OrderModificationError _getOrderModificationError(
    UpdateOrderItemsResultOrderModificationError root,
  ) => root.orderModificationError;

  static UpdateOrderItemsResultOrderModificationError
  _setOrderModificationError(
    UpdateOrderItemsResultOrderModificationError root,
    OrderModificationError value,
  ) => root.copyWith(orderModificationError: value);
}

/// The reflection-free value descriptor for [UpdateOrderItemsResultInsufficientStockError] (arrrrny/zorphy#1167).
final class _UpdateOrderItemsResultInsufficientStockErrorDescriptor
    implements
        ZorphyValueDescriptor<UpdateOrderItemsResultInsufficientStockError> {
  const _UpdateOrderItemsResultInsufficientStockErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateOrderItemsResultInsufficientStockError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateOrderItemsResultInsufficientStockError,
      Object?
    >(
      'insufficientStockError',
      (entity) => entity.insufficientStockError,
      (entity, value) => entity.copyWith(
        insufficientStockError: value as InsufficientStockError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateOrderItemsResultInsufficientStockError.insufficientStockErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateOrderItemsResultInsufficientStockError.insufficientStockErrorPointer,
  ];

  String get typeName {
    return 'UpdateOrderItemsResultInsufficientStockError';
  }

  List<
    ZorphyDescriptorField<UpdateOrderItemsResultInsufficientStockError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateOrderItemsResultInsufficientStockError,
        Object?
      >(
        'insufficientStockError',
        (entity) => entity.insufficientStockError,
        (entity, value) => entity.copyWith(
          insufficientStockError: value as InsufficientStockError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateOrderItemsResultInsufficientStockError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateOrderItemsResultInsufficientStockError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateOrderItemsResultInsufficientStockError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UpdateOrderItemsResultInsufficientStockError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateOrderItemsResultInsufficientStockError,
    Object?
  >?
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

/// The reflection-free value descriptor for [UpdateOrderItemsResultNegativeQuantityError] (arrrrny/zorphy#1167).
final class _UpdateOrderItemsResultNegativeQuantityErrorDescriptor
    implements
        ZorphyValueDescriptor<UpdateOrderItemsResultNegativeQuantityError> {
  const _UpdateOrderItemsResultNegativeQuantityErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateOrderItemsResultNegativeQuantityError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateOrderItemsResultNegativeQuantityError,
      Object?
    >(
      'negativeQuantityError',
      (entity) => entity.negativeQuantityError,
      (entity, value) => entity.copyWith(
        negativeQuantityError: value as NegativeQuantityError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateOrderItemsResultNegativeQuantityError.negativeQuantityErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateOrderItemsResultNegativeQuantityError.negativeQuantityErrorPointer,
  ];

  String get typeName {
    return 'UpdateOrderItemsResultNegativeQuantityError';
  }

  List<
    ZorphyDescriptorField<UpdateOrderItemsResultNegativeQuantityError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateOrderItemsResultNegativeQuantityError,
        Object?
      >(
        'negativeQuantityError',
        (entity) => entity.negativeQuantityError,
        (entity, value) => entity.copyWith(
          negativeQuantityError: value as NegativeQuantityError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateOrderItemsResultNegativeQuantityError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateOrderItemsResultNegativeQuantityError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateOrderItemsResultNegativeQuantityError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UpdateOrderItemsResultNegativeQuantityError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateOrderItemsResultNegativeQuantityError,
    Object?
  >?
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

/// The reflection-free value descriptor for [UpdateOrderItemsResultOrder] (arrrrny/zorphy#1167).
final class _UpdateOrderItemsResultOrderDescriptor
    implements ZorphyValueDescriptor<UpdateOrderItemsResultOrder> {
  const _UpdateOrderItemsResultOrderDescriptor._();

  static final List<ZorphyDescriptorField<UpdateOrderItemsResultOrder, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateOrderItemsResultOrder, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateOrderItemsResultOrder.orderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateOrderItemsResultOrder.orderPointer,
  ];

  String get typeName {
    return 'UpdateOrderItemsResultOrder';
  }

  List<ZorphyDescriptorField<UpdateOrderItemsResultOrder, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateOrderItemsResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateOrderItemsResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateOrderItemsResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateOrderItemsResultOrder.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateOrderItemsResultOrder, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateOrderItemsResultOrder, Object?>?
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

/// The reflection-free value descriptor for [UpdateOrderItemsResultOrderLimitError] (arrrrny/zorphy#1167).
final class _UpdateOrderItemsResultOrderLimitErrorDescriptor
    implements ZorphyValueDescriptor<UpdateOrderItemsResultOrderLimitError> {
  const _UpdateOrderItemsResultOrderLimitErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateOrderItemsResultOrderLimitError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateOrderItemsResultOrderLimitError, Object?>(
      'orderLimitError',
      (entity) => entity.orderLimitError,
      (entity, value) =>
          entity.copyWith(orderLimitError: value as OrderLimitError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateOrderItemsResultOrderLimitError.orderLimitErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateOrderItemsResultOrderLimitError.orderLimitErrorPointer,
  ];

  String get typeName {
    return 'UpdateOrderItemsResultOrderLimitError';
  }

  List<ZorphyDescriptorField<UpdateOrderItemsResultOrderLimitError, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateOrderItemsResultOrderLimitError, Object?>(
        'orderLimitError',
        (entity) => entity.orderLimitError,
        (entity, value) =>
            entity.copyWith(orderLimitError: value as OrderLimitError),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateOrderItemsResultOrderLimitError entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateOrderItemsResultOrderLimitError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateOrderItemsResultOrderLimitError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateOrderItemsResultOrderLimitError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateOrderItemsResultOrderLimitError, Object?>?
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

/// The reflection-free value descriptor for [UpdateOrderItemsResultOrderModificationError] (arrrrny/zorphy#1167).
final class _UpdateOrderItemsResultOrderModificationErrorDescriptor
    implements
        ZorphyValueDescriptor<UpdateOrderItemsResultOrderModificationError> {
  const _UpdateOrderItemsResultOrderModificationErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateOrderItemsResultOrderModificationError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateOrderItemsResultOrderModificationError,
      Object?
    >(
      'orderModificationError',
      (entity) => entity.orderModificationError,
      (entity, value) => entity.copyWith(
        orderModificationError: value as OrderModificationError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateOrderItemsResultOrderModificationError.orderModificationErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateOrderItemsResultOrderModificationError.orderModificationErrorPointer,
  ];

  String get typeName {
    return 'UpdateOrderItemsResultOrderModificationError';
  }

  List<
    ZorphyDescriptorField<UpdateOrderItemsResultOrderModificationError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateOrderItemsResultOrderModificationError,
        Object?
      >(
        'orderModificationError',
        (entity) => entity.orderModificationError,
        (entity, value) => entity.copyWith(
          orderModificationError: value as OrderModificationError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateOrderItemsResultOrderModificationError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateOrderItemsResultOrderModificationError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateOrderItemsResultOrderModificationError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UpdateOrderItemsResultOrderModificationError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateOrderItemsResultOrderModificationError,
    Object?
  >?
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

/// The reflection-free value descriptor for [UpdateOrderItemsResult] (arrrrny/zorphy#1167).
final class _UpdateOrderItemsResultDescriptor
    implements ZorphyValueDescriptor<UpdateOrderItemsResult> {
  const _UpdateOrderItemsResultDescriptor._();

  static final List<ZorphyDescriptorField<UpdateOrderItemsResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'UpdateOrderItemsResult';
  }

  List<ZorphyDescriptorField<UpdateOrderItemsResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(UpdateOrderItemsResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateOrderItemsResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateOrderItemsResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateOrderItemsResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateOrderItemsResult, Object?>?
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

extension UpdateOrderItemsResultWhenE on UpdateOrderItemsResult {
  T when<T>({
    required T Function(UpdateOrderItemsResultInsufficientStockError)
    updateOrderItemsResultInsufficientStockError,
    required T Function(UpdateOrderItemsResultNegativeQuantityError)
    updateOrderItemsResultNegativeQuantityError,
    required T Function(UpdateOrderItemsResultOrder)
    updateOrderItemsResultOrder,
    required T Function(UpdateOrderItemsResultOrderLimitError)
    updateOrderItemsResultOrderLimitError,
    required T Function(UpdateOrderItemsResultOrderModificationError)
    updateOrderItemsResultOrderModificationError,
  }) {
    return switch (this) {
      UpdateOrderItemsResultInsufficientStockError value =>
        updateOrderItemsResultInsufficientStockError(value),
      UpdateOrderItemsResultNegativeQuantityError value =>
        updateOrderItemsResultNegativeQuantityError(value),
      UpdateOrderItemsResultOrder value => updateOrderItemsResultOrder(value),
      UpdateOrderItemsResultOrderLimitError value =>
        updateOrderItemsResultOrderLimitError(value),
      UpdateOrderItemsResultOrderModificationError value =>
        updateOrderItemsResultOrderModificationError(value),
    };
  }

  T maybeWhen<T>({
    T Function(UpdateOrderItemsResultInsufficientStockError)?
    updateOrderItemsResultInsufficientStockError,
    T Function(UpdateOrderItemsResultNegativeQuantityError)?
    updateOrderItemsResultNegativeQuantityError,
    T Function(UpdateOrderItemsResultOrder)? updateOrderItemsResultOrder,
    T Function(UpdateOrderItemsResultOrderLimitError)?
    updateOrderItemsResultOrderLimitError,
    T Function(UpdateOrderItemsResultOrderModificationError)?
    updateOrderItemsResultOrderModificationError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is UpdateOrderItemsResultInsufficientStockError) {
      final callback = updateOrderItemsResultInsufficientStockError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateOrderItemsResultNegativeQuantityError) {
      final callback = updateOrderItemsResultNegativeQuantityError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateOrderItemsResultOrder) {
      final callback = updateOrderItemsResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateOrderItemsResultOrderLimitError) {
      final callback = updateOrderItemsResultOrderLimitError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateOrderItemsResultOrderModificationError) {
      final callback = updateOrderItemsResultOrderModificationError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension UpdateOrderItemsResultInsufficientStockErrorMorphing
    on UpdateOrderItemsResultInsufficientStockError {
  UpdateOrderItemsResultNegativeQuantityError
  changeToUpdateOrderItemsResultNegativeQuantityError({
    required NegativeQuantityError negativeQuantityError,
  }) {
    return UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
      negativeQuantityError: negativeQuantityError,
    );
  }

  UpdateOrderItemsResultOrder changeToUpdateOrderItemsResultOrder({
    required Order order,
  }) {
    return UpdateOrderItemsResultOrder.fromTrusted(order: order);
  }

  UpdateOrderItemsResultOrderLimitError
  changeToUpdateOrderItemsResultOrderLimitError({
    required OrderLimitError orderLimitError,
  }) {
    return UpdateOrderItemsResultOrderLimitError.fromTrusted(
      orderLimitError: orderLimitError,
    );
  }

  UpdateOrderItemsResultOrderModificationError
  changeToUpdateOrderItemsResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return UpdateOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension UpdateOrderItemsResultNegativeQuantityErrorMorphing
    on UpdateOrderItemsResultNegativeQuantityError {
  UpdateOrderItemsResultInsufficientStockError
  changeToUpdateOrderItemsResultInsufficientStockError({
    required InsufficientStockError insufficientStockError,
  }) {
    return UpdateOrderItemsResultInsufficientStockError.fromTrusted(
      insufficientStockError: insufficientStockError,
    );
  }

  UpdateOrderItemsResultOrder changeToUpdateOrderItemsResultOrder({
    required Order order,
  }) {
    return UpdateOrderItemsResultOrder.fromTrusted(order: order);
  }

  UpdateOrderItemsResultOrderLimitError
  changeToUpdateOrderItemsResultOrderLimitError({
    required OrderLimitError orderLimitError,
  }) {
    return UpdateOrderItemsResultOrderLimitError.fromTrusted(
      orderLimitError: orderLimitError,
    );
  }

  UpdateOrderItemsResultOrderModificationError
  changeToUpdateOrderItemsResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return UpdateOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension UpdateOrderItemsResultOrderMorphing on UpdateOrderItemsResultOrder {
  UpdateOrderItemsResultInsufficientStockError
  changeToUpdateOrderItemsResultInsufficientStockError({
    required InsufficientStockError insufficientStockError,
  }) {
    return UpdateOrderItemsResultInsufficientStockError.fromTrusted(
      insufficientStockError: insufficientStockError,
    );
  }

  UpdateOrderItemsResultNegativeQuantityError
  changeToUpdateOrderItemsResultNegativeQuantityError({
    required NegativeQuantityError negativeQuantityError,
  }) {
    return UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
      negativeQuantityError: negativeQuantityError,
    );
  }

  UpdateOrderItemsResultOrderLimitError
  changeToUpdateOrderItemsResultOrderLimitError({
    required OrderLimitError orderLimitError,
  }) {
    return UpdateOrderItemsResultOrderLimitError.fromTrusted(
      orderLimitError: orderLimitError,
    );
  }

  UpdateOrderItemsResultOrderModificationError
  changeToUpdateOrderItemsResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return UpdateOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension UpdateOrderItemsResultOrderLimitErrorMorphing
    on UpdateOrderItemsResultOrderLimitError {
  UpdateOrderItemsResultInsufficientStockError
  changeToUpdateOrderItemsResultInsufficientStockError({
    required InsufficientStockError insufficientStockError,
  }) {
    return UpdateOrderItemsResultInsufficientStockError.fromTrusted(
      insufficientStockError: insufficientStockError,
    );
  }

  UpdateOrderItemsResultNegativeQuantityError
  changeToUpdateOrderItemsResultNegativeQuantityError({
    required NegativeQuantityError negativeQuantityError,
  }) {
    return UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
      negativeQuantityError: negativeQuantityError,
    );
  }

  UpdateOrderItemsResultOrder changeToUpdateOrderItemsResultOrder({
    required Order order,
  }) {
    return UpdateOrderItemsResultOrder.fromTrusted(order: order);
  }

  UpdateOrderItemsResultOrderModificationError
  changeToUpdateOrderItemsResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return UpdateOrderItemsResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension UpdateOrderItemsResultOrderModificationErrorMorphing
    on UpdateOrderItemsResultOrderModificationError {
  UpdateOrderItemsResultInsufficientStockError
  changeToUpdateOrderItemsResultInsufficientStockError({
    required InsufficientStockError insufficientStockError,
  }) {
    return UpdateOrderItemsResultInsufficientStockError.fromTrusted(
      insufficientStockError: insufficientStockError,
    );
  }

  UpdateOrderItemsResultNegativeQuantityError
  changeToUpdateOrderItemsResultNegativeQuantityError({
    required NegativeQuantityError negativeQuantityError,
  }) {
    return UpdateOrderItemsResultNegativeQuantityError.fromTrusted(
      negativeQuantityError: negativeQuantityError,
    );
  }

  UpdateOrderItemsResultOrder changeToUpdateOrderItemsResultOrder({
    required Order order,
  }) {
    return UpdateOrderItemsResultOrder.fromTrusted(order: order);
  }

  UpdateOrderItemsResultOrderLimitError
  changeToUpdateOrderItemsResultOrderLimitError({
    required OrderLimitError orderLimitError,
  }) {
    return UpdateOrderItemsResultOrderLimitError.fromTrusted(
      orderLimitError: orderLimitError,
    );
  }
}

final class UpdateOrderItemsResultWireCodecs {
  UpdateOrderItemsResultWireCodecs._();

  static final ZorphyWireCodecTable<UpdateOrderItemsResult>
  table = ZorphyWireCodecTable<UpdateOrderItemsResult>(<
    ZorphyWireCodecEntry<UpdateOrderItemsResult>
  >[
    ZorphyWireCodecEntry<UpdateOrderItemsResult>(
      typeName: 'update_order_items_result_insufficient_stock_error',
      matches: (Object? value) =>
          value is UpdateOrderItemsResultInsufficientStockError,
      encode: (UpdateOrderItemsResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateOrderItemsResultInsufficientStockError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateOrderItemsResultInsufficientStockError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateOrderItemsResult>(
      typeName: 'update_order_items_result_negative_quantity_error',
      matches: (Object? value) =>
          value is UpdateOrderItemsResultNegativeQuantityError,
      encode: (UpdateOrderItemsResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateOrderItemsResultNegativeQuantityError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateOrderItemsResultNegativeQuantityError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateOrderItemsResult>(
      typeName: 'update_order_items_result_order',
      matches: (Object? value) => value is UpdateOrderItemsResultOrder,
      encode: (UpdateOrderItemsResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateOrderItemsResultOrder.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateOrderItemsResultOrder.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateOrderItemsResult>(
      typeName: 'update_order_items_result_order_limit_error',
      matches: (Object? value) =>
          value is UpdateOrderItemsResultOrderLimitError,
      encode: (UpdateOrderItemsResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateOrderItemsResultOrderLimitError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateOrderItemsResultOrderLimitError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateOrderItemsResult>(
      typeName: 'update_order_items_result_order_modification_error',
      matches: (Object? value) =>
          value is UpdateOrderItemsResultOrderModificationError,
      encode: (UpdateOrderItemsResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateOrderItemsResultOrderModificationError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateOrderItemsResultOrderModificationError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
