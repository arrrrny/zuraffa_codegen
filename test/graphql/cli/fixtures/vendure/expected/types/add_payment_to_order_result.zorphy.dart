// dart format width=80
part of 'add_payment_to_order_result.dart';

// ignore_for_file: type=lint
sealed class AddPaymentToOrderResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        AddPaymentToOrderResultGraphqlWire {
  const AddPaymentToOrderResult();

  static const ZorphyValueDescriptor<AddPaymentToOrderResult> descriptor =
      _AddPaymentToOrderResultDescriptor._();

  static const String ineligiblePaymentMethodErrorPointer =
      '/ineligiblePaymentMethodError';

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  static const String orderPointer = '/order';

  static const String orderPaymentStateErrorPointer = '/orderPaymentStateError';

  static const String orderStateTransitionErrorPointer =
      '/orderStateTransitionError';

  static const String paymentDeclinedErrorPointer = '/paymentDeclinedError';

  static const String paymentFailedErrorPointer = '/paymentFailedError';

  static ZorphyBoundaryResult<AddPaymentToOrderResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'add_payment_to_order_result_ineligible_payment_method_error':
          return AddPaymentToOrderResultIneligiblePaymentMethodError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AddPaymentToOrderResult>>(
            (value) => BoundaryOk<AddPaymentToOrderResult>(value),
            (error) => BoundaryErr<AddPaymentToOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'add_payment_to_order_result_no_active_order_error':
          return AddPaymentToOrderResultNoActiveOrderError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AddPaymentToOrderResult>>(
            (value) => BoundaryOk<AddPaymentToOrderResult>(value),
            (error) => BoundaryErr<AddPaymentToOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'add_payment_to_order_result_order':
          return AddPaymentToOrderResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AddPaymentToOrderResult>>(
            (value) => BoundaryOk<AddPaymentToOrderResult>(value),
            (error) => BoundaryErr<AddPaymentToOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'add_payment_to_order_result_order_payment_state_error':
          return AddPaymentToOrderResultOrderPaymentStateError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AddPaymentToOrderResult>>(
            (value) => BoundaryOk<AddPaymentToOrderResult>(value),
            (error) => BoundaryErr<AddPaymentToOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'add_payment_to_order_result_order_state_transition_error':
          return AddPaymentToOrderResultOrderStateTransitionError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AddPaymentToOrderResult>>(
            (value) => BoundaryOk<AddPaymentToOrderResult>(value),
            (error) => BoundaryErr<AddPaymentToOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'add_payment_to_order_result_payment_declined_error':
          return AddPaymentToOrderResultPaymentDeclinedError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AddPaymentToOrderResult>>(
            (value) => BoundaryOk<AddPaymentToOrderResult>(value),
            (error) => BoundaryErr<AddPaymentToOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'add_payment_to_order_result_payment_failed_error':
          return AddPaymentToOrderResultPaymentFailedError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<AddPaymentToOrderResult>>(
            (value) => BoundaryOk<AddPaymentToOrderResult>(value),
            (error) => BoundaryErr<AddPaymentToOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<AddPaymentToOrderResult>(
      targetType: 'AddPaymentToOrderResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: add_payment_to_order_result_ineligible_payment_method_error, add_payment_to_order_result_no_active_order_error, add_payment_to_order_result_order, add_payment_to_order_result_order_payment_state_error, add_payment_to_order_result_order_state_transition_error, add_payment_to_order_result_payment_declined_error, add_payment_to_order_result_payment_failed_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<AddPaymentToOrderResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return AddPaymentToOrderResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      ineligiblePaymentMethodErrorPointer =>
        ZorphyLens<AddPaymentToOrderResult, Object?>(
          path: ineligiblePaymentMethodErrorPointer,
          get: (root) => switch (root) {
            AddPaymentToOrderResultIneligiblePaymentMethodError _node =>
              _node.ineligiblePaymentMethodError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            AddPaymentToOrderResultIneligiblePaymentMethodError _node =>
              _node.copyWith(
                ineligiblePaymentMethodError:
                    value as IneligiblePaymentMethodError,
              ),
            _ => root,
          },
        ),
      noActiveOrderErrorPointer => ZorphyLens<AddPaymentToOrderResult, Object?>(
        path: noActiveOrderErrorPointer,
        get: (root) => switch (root) {
          AddPaymentToOrderResultNoActiveOrderError _node =>
            _node.noActiveOrderError,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AddPaymentToOrderResultNoActiveOrderError _node => _node.copyWith(
            noActiveOrderError: value as NoActiveOrderError,
          ),
          _ => root,
        },
      ),
      orderPointer => ZorphyLens<AddPaymentToOrderResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          AddPaymentToOrderResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AddPaymentToOrderResultOrder _node => _node.copyWith(
            order: value as Order,
          ),
          _ => root,
        },
      ),
      orderPaymentStateErrorPointer =>
        ZorphyLens<AddPaymentToOrderResult, Object?>(
          path: orderPaymentStateErrorPointer,
          get: (root) => switch (root) {
            AddPaymentToOrderResultOrderPaymentStateError _node =>
              _node.orderPaymentStateError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            AddPaymentToOrderResultOrderPaymentStateError _node =>
              _node.copyWith(
                orderPaymentStateError: value as OrderPaymentStateError,
              ),
            _ => root,
          },
        ),
      orderStateTransitionErrorPointer =>
        ZorphyLens<AddPaymentToOrderResult, Object?>(
          path: orderStateTransitionErrorPointer,
          get: (root) => switch (root) {
            AddPaymentToOrderResultOrderStateTransitionError _node =>
              _node.orderStateTransitionError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            AddPaymentToOrderResultOrderStateTransitionError _node =>
              _node.copyWith(
                orderStateTransitionError: value as OrderStateTransitionError,
              ),
            _ => root,
          },
        ),
      paymentDeclinedErrorPointer =>
        ZorphyLens<AddPaymentToOrderResult, Object?>(
          path: paymentDeclinedErrorPointer,
          get: (root) => switch (root) {
            AddPaymentToOrderResultPaymentDeclinedError _node =>
              _node.paymentDeclinedError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            AddPaymentToOrderResultPaymentDeclinedError _node => _node.copyWith(
              paymentDeclinedError: value as PaymentDeclinedError,
            ),
            _ => root,
          },
        ),
      paymentFailedErrorPointer => ZorphyLens<AddPaymentToOrderResult, Object?>(
        path: paymentFailedErrorPointer,
        get: (root) => switch (root) {
          AddPaymentToOrderResultPaymentFailedError _node =>
            _node.paymentFailedError,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AddPaymentToOrderResultPaymentFailedError _node => _node.copyWith(
            paymentFailedError: value as PaymentFailedError,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class AddPaymentToOrderResultIneligiblePaymentMethodError
    extends AddPaymentToOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted({
    required this.ineligiblePaymentMethodError,
  });

  final IneligiblePaymentMethodError ineligiblePaymentMethodError;

  static const AddPaymentToOrderResultIneligiblePaymentMethodErrorLenses
  lenses = AddPaymentToOrderResultIneligiblePaymentMethodErrorLenses();

  static const ZorphyValueDescriptor<
    AddPaymentToOrderResultIneligiblePaymentMethodError
  >
  descriptor =
      _AddPaymentToOrderResultIneligiblePaymentMethodErrorDescriptor._();

  static const String ineligiblePaymentMethodErrorPointer =
      '/ineligiblePaymentMethodError';

  AddPaymentToOrderResultIneligiblePaymentMethodErrorCopyWith get copyWith =>
      _AddPaymentToOrderResultIneligiblePaymentMethodErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderResultIneligiblePaymentMethodError &&
        this.ineligiblePaymentMethodError == other.ineligiblePaymentMethodError;
  }

  @override
  int get hashCode => Object.hashAll([ineligiblePaymentMethodError]);

  @override
  String toString() =>
      'AddPaymentToOrderResultIneligiblePaymentMethodError(ineligiblePaymentMethodError: ${ineligiblePaymentMethodError})';

  static ZorphyBoundaryResult<
    AddPaymentToOrderResultIneligiblePaymentMethodError
  >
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
      return BoundaryErr<AddPaymentToOrderResultIneligiblePaymentMethodError>(
        targetType: 'AddPaymentToOrderResultIneligiblePaymentMethodError',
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
        if (!<String>{'ineligiblePaymentMethodError', 'kind'}.contains(key)) {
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
    final Object? raw_ineligiblePaymentMethodError =
        rawMap['ineligiblePaymentMethodError'];
    IneligiblePaymentMethodError? _ineligiblePaymentMethodError;
    final map_ineligiblePaymentMethodError = _boundaryObject(
      raw_ineligiblePaymentMethodError,
      ineligiblePaymentMethodErrorPointer,
      violations,
    );
    if (map_ineligiblePaymentMethodError != null) {
      IneligiblePaymentMethodError.fromWire(
        map_ineligiblePaymentMethodError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _ineligiblePaymentMethodError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            ineligiblePaymentMethodErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddPaymentToOrderResultIneligiblePaymentMethodError>(
        targetType: 'AddPaymentToOrderResultIneligiblePaymentMethodError',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderResultIneligiblePaymentMethodError>(
      AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
        ineligiblePaymentMethodError: _ineligiblePaymentMethodError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderResultIneligiblePaymentMethodError',
      );
    }
    final map = <String, Object?>{
      'kind': 'add_payment_to_order_result_ineligible_payment_method_error',
    };
    map['ineligiblePaymentMethodError'] = this.ineligiblePaymentMethodError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<
    AddPaymentToOrderResultIneligiblePaymentMethodError
  >
  fromJson(Map<String, dynamic> json) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResultIneligiblePaymentMethodError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    AddPaymentToOrderResultIneligiblePaymentMethodError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      ineligiblePaymentMethodErrorPointer =>
        ZorphyLens<
          AddPaymentToOrderResultIneligiblePaymentMethodError,
          Object?
        >(
          path: ineligiblePaymentMethodErrorPointer,
          get: (root) => root.ineligiblePaymentMethodError,
          set: (root, value) => root.copyWith(
            ineligiblePaymentMethodError: value as IneligiblePaymentMethodError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderResultIneligiblePaymentMethodErrorCopyWith {
  AddPaymentToOrderResultIneligiblePaymentMethodError call({
    IneligiblePaymentMethodError? ineligiblePaymentMethodError,
  });
}

final class _AddPaymentToOrderResultIneligiblePaymentMethodErrorCopyWith
    implements AddPaymentToOrderResultIneligiblePaymentMethodErrorCopyWith {
  const _AddPaymentToOrderResultIneligiblePaymentMethodErrorCopyWith(
    this._value,
  );

  final AddPaymentToOrderResultIneligiblePaymentMethodError _value;

  @override
  AddPaymentToOrderResultIneligiblePaymentMethodError call({
    Object? ineligiblePaymentMethodError,
  }) {
    _value;
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: ineligiblePaymentMethodError == null
          ? _value.ineligiblePaymentMethodError
          : ineligiblePaymentMethodError as IneligiblePaymentMethodError,
    );
  }
}

final class AddPaymentToOrderResultNoActiveOrderError
    extends AddPaymentToOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderResultNoActiveOrderError.fromTrusted({
    required this.noActiveOrderError,
  });

  final NoActiveOrderError noActiveOrderError;

  static const AddPaymentToOrderResultNoActiveOrderErrorLenses lenses =
      AddPaymentToOrderResultNoActiveOrderErrorLenses();

  static const ZorphyValueDescriptor<AddPaymentToOrderResultNoActiveOrderError>
  descriptor = _AddPaymentToOrderResultNoActiveOrderErrorDescriptor._();

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  AddPaymentToOrderResultNoActiveOrderErrorCopyWith get copyWith =>
      _AddPaymentToOrderResultNoActiveOrderErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderResultNoActiveOrderError &&
        this.noActiveOrderError == other.noActiveOrderError;
  }

  @override
  int get hashCode => Object.hashAll([noActiveOrderError]);

  @override
  String toString() =>
      'AddPaymentToOrderResultNoActiveOrderError(noActiveOrderError: ${noActiveOrderError})';

  static ZorphyBoundaryResult<AddPaymentToOrderResultNoActiveOrderError>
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
      return BoundaryErr<AddPaymentToOrderResultNoActiveOrderError>(
        targetType: 'AddPaymentToOrderResultNoActiveOrderError',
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
      return BoundaryErr<AddPaymentToOrderResultNoActiveOrderError>(
        targetType: 'AddPaymentToOrderResultNoActiveOrderError',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderResultNoActiveOrderError>(
      AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
        noActiveOrderError: _noActiveOrderError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderResultNoActiveOrderError',
      );
    }
    final map = <String, Object?>{
      'kind': 'add_payment_to_order_result_no_active_order_error',
    };
    map['noActiveOrderError'] = this.noActiveOrderError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderResultNoActiveOrderError>
  fromJson(Map<String, dynamic> json) {
    return AddPaymentToOrderResultNoActiveOrderError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResultNoActiveOrderError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderResultNoActiveOrderError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      noActiveOrderErrorPointer =>
        ZorphyLens<AddPaymentToOrderResultNoActiveOrderError, Object?>(
          path: noActiveOrderErrorPointer,
          get: (root) => root.noActiveOrderError,
          set: (root, value) =>
              root.copyWith(noActiveOrderError: value as NoActiveOrderError),
        ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderResultNoActiveOrderErrorCopyWith {
  AddPaymentToOrderResultNoActiveOrderError call({
    NoActiveOrderError? noActiveOrderError,
  });
}

final class _AddPaymentToOrderResultNoActiveOrderErrorCopyWith
    implements AddPaymentToOrderResultNoActiveOrderErrorCopyWith {
  const _AddPaymentToOrderResultNoActiveOrderErrorCopyWith(this._value);

  final AddPaymentToOrderResultNoActiveOrderError _value;

  @override
  AddPaymentToOrderResultNoActiveOrderError call({Object? noActiveOrderError}) {
    _value;
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError == null
          ? _value.noActiveOrderError
          : noActiveOrderError as NoActiveOrderError,
    );
  }
}

final class AddPaymentToOrderResultOrder extends AddPaymentToOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderResultOrder.fromTrusted({required this.order});

  final Order order;

  static const AddPaymentToOrderResultOrderLenses lenses =
      AddPaymentToOrderResultOrderLenses();

  static const ZorphyValueDescriptor<AddPaymentToOrderResultOrder> descriptor =
      _AddPaymentToOrderResultOrderDescriptor._();

  static const String orderPointer = '/order';

  AddPaymentToOrderResultOrderCopyWith get copyWith =>
      _AddPaymentToOrderResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderResultOrder && this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'AddPaymentToOrderResultOrder(order: ${order})';

  static ZorphyBoundaryResult<AddPaymentToOrderResultOrder> fromWire(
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
      return BoundaryErr<AddPaymentToOrderResultOrder>(
        targetType: 'AddPaymentToOrderResultOrder',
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
      return BoundaryErr<AddPaymentToOrderResultOrder>(
        targetType: 'AddPaymentToOrderResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderResultOrder>(
      AddPaymentToOrderResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderResultOrder',
      );
    }
    final map = <String, Object?>{'kind': 'add_payment_to_order_result_order'};
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return AddPaymentToOrderResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<AddPaymentToOrderResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderResultOrderCopyWith {
  AddPaymentToOrderResultOrder call({Order? order});
}

final class _AddPaymentToOrderResultOrderCopyWith
    implements AddPaymentToOrderResultOrderCopyWith {
  const _AddPaymentToOrderResultOrderCopyWith(this._value);

  final AddPaymentToOrderResultOrder _value;

  @override
  AddPaymentToOrderResultOrder call({Object? order}) {
    _value;
    return AddPaymentToOrderResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

final class AddPaymentToOrderResultOrderPaymentStateError
    extends AddPaymentToOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderResultOrderPaymentStateError.fromTrusted({
    required this.orderPaymentStateError,
  });

  final OrderPaymentStateError orderPaymentStateError;

  static const AddPaymentToOrderResultOrderPaymentStateErrorLenses lenses =
      AddPaymentToOrderResultOrderPaymentStateErrorLenses();

  static const ZorphyValueDescriptor<
    AddPaymentToOrderResultOrderPaymentStateError
  >
  descriptor = _AddPaymentToOrderResultOrderPaymentStateErrorDescriptor._();

  static const String orderPaymentStateErrorPointer = '/orderPaymentStateError';

  AddPaymentToOrderResultOrderPaymentStateErrorCopyWith get copyWith =>
      _AddPaymentToOrderResultOrderPaymentStateErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderResultOrderPaymentStateError &&
        this.orderPaymentStateError == other.orderPaymentStateError;
  }

  @override
  int get hashCode => Object.hashAll([orderPaymentStateError]);

  @override
  String toString() =>
      'AddPaymentToOrderResultOrderPaymentStateError(orderPaymentStateError: ${orderPaymentStateError})';

  static ZorphyBoundaryResult<AddPaymentToOrderResultOrderPaymentStateError>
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
      return BoundaryErr<AddPaymentToOrderResultOrderPaymentStateError>(
        targetType: 'AddPaymentToOrderResultOrderPaymentStateError',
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
        if (!<String>{'orderPaymentStateError', 'kind'}.contains(key)) {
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
    final Object? raw_orderPaymentStateError = rawMap['orderPaymentStateError'];
    OrderPaymentStateError? _orderPaymentStateError;
    final map_orderPaymentStateError = _boundaryObject(
      raw_orderPaymentStateError,
      orderPaymentStateErrorPointer,
      violations,
    );
    if (map_orderPaymentStateError != null) {
      OrderPaymentStateError.fromWire(
        map_orderPaymentStateError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orderPaymentStateError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, orderPaymentStateErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddPaymentToOrderResultOrderPaymentStateError>(
        targetType: 'AddPaymentToOrderResultOrderPaymentStateError',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderResultOrderPaymentStateError>(
      AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
        orderPaymentStateError: _orderPaymentStateError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderResultOrderPaymentStateError',
      );
    }
    final map = <String, Object?>{
      'kind': 'add_payment_to_order_result_order_payment_state_error',
    };
    map['orderPaymentStateError'] = this.orderPaymentStateError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderResultOrderPaymentStateError>
  fromJson(Map<String, dynamic> json) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResultOrderPaymentStateError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderResultOrderPaymentStateError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      orderPaymentStateErrorPointer =>
        ZorphyLens<AddPaymentToOrderResultOrderPaymentStateError, Object?>(
          path: orderPaymentStateErrorPointer,
          get: (root) => root.orderPaymentStateError,
          set: (root, value) => root.copyWith(
            orderPaymentStateError: value as OrderPaymentStateError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderResultOrderPaymentStateErrorCopyWith {
  AddPaymentToOrderResultOrderPaymentStateError call({
    OrderPaymentStateError? orderPaymentStateError,
  });
}

final class _AddPaymentToOrderResultOrderPaymentStateErrorCopyWith
    implements AddPaymentToOrderResultOrderPaymentStateErrorCopyWith {
  const _AddPaymentToOrderResultOrderPaymentStateErrorCopyWith(this._value);

  final AddPaymentToOrderResultOrderPaymentStateError _value;

  @override
  AddPaymentToOrderResultOrderPaymentStateError call({
    Object? orderPaymentStateError,
  }) {
    _value;
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: orderPaymentStateError == null
          ? _value.orderPaymentStateError
          : orderPaymentStateError as OrderPaymentStateError,
    );
  }
}

final class AddPaymentToOrderResultOrderStateTransitionError
    extends AddPaymentToOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderResultOrderStateTransitionError.fromTrusted({
    required this.orderStateTransitionError,
  });

  final OrderStateTransitionError orderStateTransitionError;

  static const AddPaymentToOrderResultOrderStateTransitionErrorLenses lenses =
      AddPaymentToOrderResultOrderStateTransitionErrorLenses();

  static const ZorphyValueDescriptor<
    AddPaymentToOrderResultOrderStateTransitionError
  >
  descriptor = _AddPaymentToOrderResultOrderStateTransitionErrorDescriptor._();

  static const String orderStateTransitionErrorPointer =
      '/orderStateTransitionError';

  AddPaymentToOrderResultOrderStateTransitionErrorCopyWith get copyWith =>
      _AddPaymentToOrderResultOrderStateTransitionErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderResultOrderStateTransitionError &&
        this.orderStateTransitionError == other.orderStateTransitionError;
  }

  @override
  int get hashCode => Object.hashAll([orderStateTransitionError]);

  @override
  String toString() =>
      'AddPaymentToOrderResultOrderStateTransitionError(orderStateTransitionError: ${orderStateTransitionError})';

  static ZorphyBoundaryResult<AddPaymentToOrderResultOrderStateTransitionError>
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
      return BoundaryErr<AddPaymentToOrderResultOrderStateTransitionError>(
        targetType: 'AddPaymentToOrderResultOrderStateTransitionError',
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
        if (!<String>{'orderStateTransitionError', 'kind'}.contains(key)) {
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
    final Object? raw_orderStateTransitionError =
        rawMap['orderStateTransitionError'];
    OrderStateTransitionError? _orderStateTransitionError;
    final map_orderStateTransitionError = _boundaryObject(
      raw_orderStateTransitionError,
      orderStateTransitionErrorPointer,
      violations,
    );
    if (map_orderStateTransitionError != null) {
      OrderStateTransitionError.fromWire(
        map_orderStateTransitionError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _orderStateTransitionError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, orderStateTransitionErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddPaymentToOrderResultOrderStateTransitionError>(
        targetType: 'AddPaymentToOrderResultOrderStateTransitionError',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderResultOrderStateTransitionError>(
      AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
        orderStateTransitionError: _orderStateTransitionError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderResultOrderStateTransitionError',
      );
    }
    final map = <String, Object?>{
      'kind': 'add_payment_to_order_result_order_state_transition_error',
    };
    map['orderStateTransitionError'] = this.orderStateTransitionError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderResultOrderStateTransitionError>
  fromJson(Map<String, dynamic> json) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResultOrderStateTransitionError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderResultOrderStateTransitionError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      orderStateTransitionErrorPointer =>
        ZorphyLens<AddPaymentToOrderResultOrderStateTransitionError, Object?>(
          path: orderStateTransitionErrorPointer,
          get: (root) => root.orderStateTransitionError,
          set: (root, value) => root.copyWith(
            orderStateTransitionError: value as OrderStateTransitionError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderResultOrderStateTransitionErrorCopyWith {
  AddPaymentToOrderResultOrderStateTransitionError call({
    OrderStateTransitionError? orderStateTransitionError,
  });
}

final class _AddPaymentToOrderResultOrderStateTransitionErrorCopyWith
    implements AddPaymentToOrderResultOrderStateTransitionErrorCopyWith {
  const _AddPaymentToOrderResultOrderStateTransitionErrorCopyWith(this._value);

  final AddPaymentToOrderResultOrderStateTransitionError _value;

  @override
  AddPaymentToOrderResultOrderStateTransitionError call({
    Object? orderStateTransitionError,
  }) {
    _value;
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError == null
          ? _value.orderStateTransitionError
          : orderStateTransitionError as OrderStateTransitionError,
    );
  }
}

final class AddPaymentToOrderResultPaymentDeclinedError
    extends AddPaymentToOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderResultPaymentDeclinedError.fromTrusted({
    required this.paymentDeclinedError,
  });

  final PaymentDeclinedError paymentDeclinedError;

  static const AddPaymentToOrderResultPaymentDeclinedErrorLenses lenses =
      AddPaymentToOrderResultPaymentDeclinedErrorLenses();

  static const ZorphyValueDescriptor<
    AddPaymentToOrderResultPaymentDeclinedError
  >
  descriptor = _AddPaymentToOrderResultPaymentDeclinedErrorDescriptor._();

  static const String paymentDeclinedErrorPointer = '/paymentDeclinedError';

  AddPaymentToOrderResultPaymentDeclinedErrorCopyWith get copyWith =>
      _AddPaymentToOrderResultPaymentDeclinedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderResultPaymentDeclinedError &&
        this.paymentDeclinedError == other.paymentDeclinedError;
  }

  @override
  int get hashCode => Object.hashAll([paymentDeclinedError]);

  @override
  String toString() =>
      'AddPaymentToOrderResultPaymentDeclinedError(paymentDeclinedError: ${paymentDeclinedError})';

  static ZorphyBoundaryResult<AddPaymentToOrderResultPaymentDeclinedError>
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
      return BoundaryErr<AddPaymentToOrderResultPaymentDeclinedError>(
        targetType: 'AddPaymentToOrderResultPaymentDeclinedError',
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
        if (!<String>{'paymentDeclinedError', 'kind'}.contains(key)) {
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
    final Object? raw_paymentDeclinedError = rawMap['paymentDeclinedError'];
    PaymentDeclinedError? _paymentDeclinedError;
    final map_paymentDeclinedError = _boundaryObject(
      raw_paymentDeclinedError,
      paymentDeclinedErrorPointer,
      violations,
    );
    if (map_paymentDeclinedError != null) {
      PaymentDeclinedError.fromWire(
        map_paymentDeclinedError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _paymentDeclinedError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, paymentDeclinedErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddPaymentToOrderResultPaymentDeclinedError>(
        targetType: 'AddPaymentToOrderResultPaymentDeclinedError',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderResultPaymentDeclinedError>(
      AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
        paymentDeclinedError: _paymentDeclinedError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderResultPaymentDeclinedError',
      );
    }
    final map = <String, Object?>{
      'kind': 'add_payment_to_order_result_payment_declined_error',
    };
    map['paymentDeclinedError'] = this.paymentDeclinedError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderResultPaymentDeclinedError>
  fromJson(Map<String, dynamic> json) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResultPaymentDeclinedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderResultPaymentDeclinedError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      paymentDeclinedErrorPointer =>
        ZorphyLens<AddPaymentToOrderResultPaymentDeclinedError, Object?>(
          path: paymentDeclinedErrorPointer,
          get: (root) => root.paymentDeclinedError,
          set: (root, value) => root.copyWith(
            paymentDeclinedError: value as PaymentDeclinedError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderResultPaymentDeclinedErrorCopyWith {
  AddPaymentToOrderResultPaymentDeclinedError call({
    PaymentDeclinedError? paymentDeclinedError,
  });
}

final class _AddPaymentToOrderResultPaymentDeclinedErrorCopyWith
    implements AddPaymentToOrderResultPaymentDeclinedErrorCopyWith {
  const _AddPaymentToOrderResultPaymentDeclinedErrorCopyWith(this._value);

  final AddPaymentToOrderResultPaymentDeclinedError _value;

  @override
  AddPaymentToOrderResultPaymentDeclinedError call({
    Object? paymentDeclinedError,
  }) {
    _value;
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: paymentDeclinedError == null
          ? _value.paymentDeclinedError
          : paymentDeclinedError as PaymentDeclinedError,
    );
  }
}

final class AddPaymentToOrderResultPaymentFailedError
    extends AddPaymentToOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AddPaymentToOrderResultPaymentFailedError.fromTrusted({
    required this.paymentFailedError,
  });

  final PaymentFailedError paymentFailedError;

  static const AddPaymentToOrderResultPaymentFailedErrorLenses lenses =
      AddPaymentToOrderResultPaymentFailedErrorLenses();

  static const ZorphyValueDescriptor<AddPaymentToOrderResultPaymentFailedError>
  descriptor = _AddPaymentToOrderResultPaymentFailedErrorDescriptor._();

  static const String paymentFailedErrorPointer = '/paymentFailedError';

  AddPaymentToOrderResultPaymentFailedErrorCopyWith get copyWith =>
      _AddPaymentToOrderResultPaymentFailedErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddPaymentToOrderResultPaymentFailedError &&
        this.paymentFailedError == other.paymentFailedError;
  }

  @override
  int get hashCode => Object.hashAll([paymentFailedError]);

  @override
  String toString() =>
      'AddPaymentToOrderResultPaymentFailedError(paymentFailedError: ${paymentFailedError})';

  static ZorphyBoundaryResult<AddPaymentToOrderResultPaymentFailedError>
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
      return BoundaryErr<AddPaymentToOrderResultPaymentFailedError>(
        targetType: 'AddPaymentToOrderResultPaymentFailedError',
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
        if (!<String>{'paymentFailedError', 'kind'}.contains(key)) {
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
    final Object? raw_paymentFailedError = rawMap['paymentFailedError'];
    PaymentFailedError? _paymentFailedError;
    final map_paymentFailedError = _boundaryObject(
      raw_paymentFailedError,
      paymentFailedErrorPointer,
      violations,
    );
    if (map_paymentFailedError != null) {
      PaymentFailedError.fromWire(
        map_paymentFailedError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _paymentFailedError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, paymentFailedErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddPaymentToOrderResultPaymentFailedError>(
        targetType: 'AddPaymentToOrderResultPaymentFailedError',
        violations: violations,
      );
    }
    return BoundaryOk<AddPaymentToOrderResultPaymentFailedError>(
      AddPaymentToOrderResultPaymentFailedError.fromTrusted(
        paymentFailedError: _paymentFailedError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AddPaymentToOrderResultPaymentFailedError',
      );
    }
    final map = <String, Object?>{
      'kind': 'add_payment_to_order_result_payment_failed_error',
    };
    map['paymentFailedError'] = this.paymentFailedError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<AddPaymentToOrderResultPaymentFailedError>
  fromJson(Map<String, dynamic> json) {
    return AddPaymentToOrderResultPaymentFailedError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddPaymentToOrderResultPaymentFailedError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddPaymentToOrderResultPaymentFailedError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      paymentFailedErrorPointer =>
        ZorphyLens<AddPaymentToOrderResultPaymentFailedError, Object?>(
          path: paymentFailedErrorPointer,
          get: (root) => root.paymentFailedError,
          set: (root, value) =>
              root.copyWith(paymentFailedError: value as PaymentFailedError),
        ),
      _ => null,
    };
  }
}

abstract interface class AddPaymentToOrderResultPaymentFailedErrorCopyWith {
  AddPaymentToOrderResultPaymentFailedError call({
    PaymentFailedError? paymentFailedError,
  });
}

final class _AddPaymentToOrderResultPaymentFailedErrorCopyWith
    implements AddPaymentToOrderResultPaymentFailedErrorCopyWith {
  const _AddPaymentToOrderResultPaymentFailedErrorCopyWith(this._value);

  final AddPaymentToOrderResultPaymentFailedError _value;

  @override
  AddPaymentToOrderResultPaymentFailedError call({Object? paymentFailedError}) {
    _value;
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: paymentFailedError == null
          ? _value.paymentFailedError
          : paymentFailedError as PaymentFailedError,
    );
  }
}

class AddPaymentToOrderResultMockData {
  AddPaymentToOrderResultMockData._();

  static AddPaymentToOrderResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 7) {
      0 => AddPaymentToOrderResultIneligiblePaymentMethodErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => AddPaymentToOrderResultNoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => AddPaymentToOrderResultOrderMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => AddPaymentToOrderResultOrderPaymentStateErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      4 => AddPaymentToOrderResultOrderStateTransitionErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      5 => AddPaymentToOrderResultPaymentDeclinedErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      6 => AddPaymentToOrderResultPaymentFailedErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static AddPaymentToOrderResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResult> list({int count = 10}) {
    return List<AddPaymentToOrderResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultWireFixtures {
  AddPaymentToOrderResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultMockData.single(seed: seed).toWire();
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
    maps.add(
      Map<String, Object?>.of(base)..remove('ineligiblePaymentMethodError'),
    );
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('noActiveOrderError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('order'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('orderPaymentStateError'));
    final base4 = validMap(seed: 4);
    maps.add(
      Map<String, Object?>.of(base4)..remove('orderStateTransitionError'),
    );
    final base5 = validMap(seed: 5);
    maps.add(Map<String, Object?>.of(base5)..remove('paymentDeclinedError'));
    final base6 = validMap(seed: 6);
    maps.add(Map<String, Object?>.of(base6)..remove('paymentFailedError'));
    return maps;
  }
}

class AddPaymentToOrderResultIneligiblePaymentMethodErrorMockData {
  AddPaymentToOrderResultIneligiblePaymentMethodErrorMockData._();

  static AddPaymentToOrderResultIneligiblePaymentMethodError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderResultIneligiblePaymentMethodErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: IneligiblePaymentMethodErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AddPaymentToOrderResultIneligiblePaymentMethodError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResultIneligiblePaymentMethodError> list({
    int count = 10,
  }) {
    return List<AddPaymentToOrderResultIneligiblePaymentMethodError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultIneligiblePaymentMethodErrorWireFixtures {
  AddPaymentToOrderResultIneligiblePaymentMethodErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultIneligiblePaymentMethodErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('ineligiblePaymentMethodError'),
    );
    return maps;
  }
}

class AddPaymentToOrderResultNoActiveOrderErrorMockData {
  AddPaymentToOrderResultNoActiveOrderErrorMockData._();

  static AddPaymentToOrderResultNoActiveOrderError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderResultNoActiveOrderErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: NoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AddPaymentToOrderResultNoActiveOrderError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResultNoActiveOrderError> list({
    int count = 10,
  }) {
    return List<AddPaymentToOrderResultNoActiveOrderError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultNoActiveOrderErrorWireFixtures {
  AddPaymentToOrderResultNoActiveOrderErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultNoActiveOrderErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('noActiveOrderError'));
    return maps;
  }
}

class AddPaymentToOrderResultOrderMockData {
  AddPaymentToOrderResultOrderMockData._();

  static AddPaymentToOrderResultOrder single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static AddPaymentToOrderResultOrder? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResultOrder> list({int count = 10}) {
    return List<AddPaymentToOrderResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultOrderWireFixtures {
  AddPaymentToOrderResultOrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultOrderMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    return maps;
  }
}

class AddPaymentToOrderResultOrderPaymentStateErrorMockData {
  AddPaymentToOrderResultOrderPaymentStateErrorMockData._();

  static AddPaymentToOrderResultOrderPaymentStateError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderResultOrderPaymentStateErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: OrderPaymentStateErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AddPaymentToOrderResultOrderPaymentStateError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResultOrderPaymentStateError> list({
    int count = 10,
  }) {
    return List<AddPaymentToOrderResultOrderPaymentStateError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultOrderPaymentStateErrorWireFixtures {
  AddPaymentToOrderResultOrderPaymentStateErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultOrderPaymentStateErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('orderPaymentStateError'));
    return maps;
  }
}

class AddPaymentToOrderResultOrderStateTransitionErrorMockData {
  AddPaymentToOrderResultOrderStateTransitionErrorMockData._();

  static AddPaymentToOrderResultOrderStateTransitionError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderResultOrderStateTransitionErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: OrderStateTransitionErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AddPaymentToOrderResultOrderStateTransitionError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResultOrderStateTransitionError> list({
    int count = 10,
  }) {
    return List<AddPaymentToOrderResultOrderStateTransitionError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultOrderStateTransitionErrorWireFixtures {
  AddPaymentToOrderResultOrderStateTransitionErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultOrderStateTransitionErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('orderStateTransitionError'),
    );
    return maps;
  }
}

class AddPaymentToOrderResultPaymentDeclinedErrorMockData {
  AddPaymentToOrderResultPaymentDeclinedErrorMockData._();

  static AddPaymentToOrderResultPaymentDeclinedError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderResultPaymentDeclinedErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: PaymentDeclinedErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AddPaymentToOrderResultPaymentDeclinedError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResultPaymentDeclinedError> list({
    int count = 10,
  }) {
    return List<AddPaymentToOrderResultPaymentDeclinedError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultPaymentDeclinedErrorWireFixtures {
  AddPaymentToOrderResultPaymentDeclinedErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultPaymentDeclinedErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('paymentDeclinedError'));
    return maps;
  }
}

class AddPaymentToOrderResultPaymentFailedErrorMockData {
  AddPaymentToOrderResultPaymentFailedErrorMockData._();

  static AddPaymentToOrderResultPaymentFailedError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'AddPaymentToOrderResultPaymentFailedErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: PaymentFailedErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static AddPaymentToOrderResultPaymentFailedError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddPaymentToOrderResultPaymentFailedError> list({
    int count = 10,
  }) {
    return List<AddPaymentToOrderResultPaymentFailedError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AddPaymentToOrderResultPaymentFailedErrorWireFixtures {
  AddPaymentToOrderResultPaymentFailedErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddPaymentToOrderResultPaymentFailedErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('paymentFailedError'));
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

/// Typed lenses over [AddPaymentToOrderResultIneligiblePaymentMethodError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderResultIneligiblePaymentMethodError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderResultIneligiblePaymentMethodErrorLenses {
  const AddPaymentToOrderResultIneligiblePaymentMethodErrorLenses();

  ZorphyLens<
    AddPaymentToOrderResultIneligiblePaymentMethodError,
    IneligiblePaymentMethodError
  >
  get ineligiblePaymentMethodError =>
      const ZorphyLens<
        AddPaymentToOrderResultIneligiblePaymentMethodError,
        IneligiblePaymentMethodError
      >(
        path: AddPaymentToOrderResultIneligiblePaymentMethodError
            .ineligiblePaymentMethodErrorPointer,
        get: _getIneligiblePaymentMethodError,
        set: _setIneligiblePaymentMethodError,
      );

  static IneligiblePaymentMethodError _getIneligiblePaymentMethodError(
    AddPaymentToOrderResultIneligiblePaymentMethodError root,
  ) => root.ineligiblePaymentMethodError;

  static AddPaymentToOrderResultIneligiblePaymentMethodError
  _setIneligiblePaymentMethodError(
    AddPaymentToOrderResultIneligiblePaymentMethodError root,
    IneligiblePaymentMethodError value,
  ) => root.copyWith(ineligiblePaymentMethodError: value);
}

/// Typed lenses over [AddPaymentToOrderResultNoActiveOrderError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderResultNoActiveOrderError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderResultNoActiveOrderErrorLenses {
  const AddPaymentToOrderResultNoActiveOrderErrorLenses();

  ZorphyLens<AddPaymentToOrderResultNoActiveOrderError, NoActiveOrderError>
  get noActiveOrderError =>
      const ZorphyLens<
        AddPaymentToOrderResultNoActiveOrderError,
        NoActiveOrderError
      >(
        path:
            AddPaymentToOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static NoActiveOrderError _getNoActiveOrderError(
    AddPaymentToOrderResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static AddPaymentToOrderResultNoActiveOrderError _setNoActiveOrderError(
    AddPaymentToOrderResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed lenses over [AddPaymentToOrderResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderResultOrderLenses {
  const AddPaymentToOrderResultOrderLenses();

  ZorphyLens<AddPaymentToOrderResultOrder, Order> get order =>
      const ZorphyLens<AddPaymentToOrderResultOrder, Order>(
        path: AddPaymentToOrderResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(AddPaymentToOrderResultOrder root) => root.order;

  static AddPaymentToOrderResultOrder _setOrder(
    AddPaymentToOrderResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed lenses over [AddPaymentToOrderResultOrderPaymentStateError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderResultOrderPaymentStateError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderResultOrderPaymentStateErrorLenses {
  const AddPaymentToOrderResultOrderPaymentStateErrorLenses();

  ZorphyLens<
    AddPaymentToOrderResultOrderPaymentStateError,
    OrderPaymentStateError
  >
  get orderPaymentStateError =>
      const ZorphyLens<
        AddPaymentToOrderResultOrderPaymentStateError,
        OrderPaymentStateError
      >(
        path: AddPaymentToOrderResultOrderPaymentStateError
            .orderPaymentStateErrorPointer,
        get: _getOrderPaymentStateError,
        set: _setOrderPaymentStateError,
      );

  static OrderPaymentStateError _getOrderPaymentStateError(
    AddPaymentToOrderResultOrderPaymentStateError root,
  ) => root.orderPaymentStateError;

  static AddPaymentToOrderResultOrderPaymentStateError
  _setOrderPaymentStateError(
    AddPaymentToOrderResultOrderPaymentStateError root,
    OrderPaymentStateError value,
  ) => root.copyWith(orderPaymentStateError: value);
}

/// Typed lenses over [AddPaymentToOrderResultOrderStateTransitionError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderResultOrderStateTransitionError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderResultOrderStateTransitionErrorLenses {
  const AddPaymentToOrderResultOrderStateTransitionErrorLenses();

  ZorphyLens<
    AddPaymentToOrderResultOrderStateTransitionError,
    OrderStateTransitionError
  >
  get orderStateTransitionError =>
      const ZorphyLens<
        AddPaymentToOrderResultOrderStateTransitionError,
        OrderStateTransitionError
      >(
        path: AddPaymentToOrderResultOrderStateTransitionError
            .orderStateTransitionErrorPointer,
        get: _getOrderStateTransitionError,
        set: _setOrderStateTransitionError,
      );

  static OrderStateTransitionError _getOrderStateTransitionError(
    AddPaymentToOrderResultOrderStateTransitionError root,
  ) => root.orderStateTransitionError;

  static AddPaymentToOrderResultOrderStateTransitionError
  _setOrderStateTransitionError(
    AddPaymentToOrderResultOrderStateTransitionError root,
    OrderStateTransitionError value,
  ) => root.copyWith(orderStateTransitionError: value);
}

/// Typed lenses over [AddPaymentToOrderResultPaymentDeclinedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderResultPaymentDeclinedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderResultPaymentDeclinedErrorLenses {
  const AddPaymentToOrderResultPaymentDeclinedErrorLenses();

  ZorphyLens<AddPaymentToOrderResultPaymentDeclinedError, PaymentDeclinedError>
  get paymentDeclinedError =>
      const ZorphyLens<
        AddPaymentToOrderResultPaymentDeclinedError,
        PaymentDeclinedError
      >(
        path: AddPaymentToOrderResultPaymentDeclinedError
            .paymentDeclinedErrorPointer,
        get: _getPaymentDeclinedError,
        set: _setPaymentDeclinedError,
      );

  static PaymentDeclinedError _getPaymentDeclinedError(
    AddPaymentToOrderResultPaymentDeclinedError root,
  ) => root.paymentDeclinedError;

  static AddPaymentToOrderResultPaymentDeclinedError _setPaymentDeclinedError(
    AddPaymentToOrderResultPaymentDeclinedError root,
    PaymentDeclinedError value,
  ) => root.copyWith(paymentDeclinedError: value);
}

/// Typed lenses over [AddPaymentToOrderResultPaymentFailedError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddPaymentToOrderResultPaymentFailedError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddPaymentToOrderResultPaymentFailedErrorLenses {
  const AddPaymentToOrderResultPaymentFailedErrorLenses();

  ZorphyLens<AddPaymentToOrderResultPaymentFailedError, PaymentFailedError>
  get paymentFailedError =>
      const ZorphyLens<
        AddPaymentToOrderResultPaymentFailedError,
        PaymentFailedError
      >(
        path:
            AddPaymentToOrderResultPaymentFailedError.paymentFailedErrorPointer,
        get: _getPaymentFailedError,
        set: _setPaymentFailedError,
      );

  static PaymentFailedError _getPaymentFailedError(
    AddPaymentToOrderResultPaymentFailedError root,
  ) => root.paymentFailedError;

  static AddPaymentToOrderResultPaymentFailedError _setPaymentFailedError(
    AddPaymentToOrderResultPaymentFailedError root,
    PaymentFailedError value,
  ) => root.copyWith(paymentFailedError: value);
}

/// Typed field descriptors over [AddPaymentToOrderResultIneligiblePaymentMethodError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderResultIneligiblePaymentMethodErrorFields.all`.
abstract final class AddPaymentToOrderResultIneligiblePaymentMethodErrorFields {
  static const ZorphyField<
    AddPaymentToOrderResultIneligiblePaymentMethodError,
    IneligiblePaymentMethodError
  >
  ineligiblePaymentMethodError =
      ZorphyField<
        AddPaymentToOrderResultIneligiblePaymentMethodError,
        IneligiblePaymentMethodError
      >(
        name: 'ineligiblePaymentMethodError',
        jsonKey: 'ineligiblePaymentMethodError',
        pointer: AddPaymentToOrderResultIneligiblePaymentMethodError
            .ineligiblePaymentMethodErrorPointer,
        get: _getIneligiblePaymentMethodError,
        set: _setIneligiblePaymentMethodError,
      );

  static final List<
    ZorphyField<AddPaymentToOrderResultIneligiblePaymentMethodError, Object?>
  >
  all = List.unmodifiable([ineligiblePaymentMethodError.asObject]);

  static IneligiblePaymentMethodError _getIneligiblePaymentMethodError(
    AddPaymentToOrderResultIneligiblePaymentMethodError root,
  ) => root.ineligiblePaymentMethodError;

  static AddPaymentToOrderResultIneligiblePaymentMethodError
  _setIneligiblePaymentMethodError(
    AddPaymentToOrderResultIneligiblePaymentMethodError root,
    IneligiblePaymentMethodError value,
  ) => root.copyWith(ineligiblePaymentMethodError: value);
}

/// Typed field descriptors over [AddPaymentToOrderResultNoActiveOrderError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderResultNoActiveOrderErrorFields.all`.
abstract final class AddPaymentToOrderResultNoActiveOrderErrorFields {
  static const ZorphyField<
    AddPaymentToOrderResultNoActiveOrderError,
    NoActiveOrderError
  >
  noActiveOrderError =
      ZorphyField<
        AddPaymentToOrderResultNoActiveOrderError,
        NoActiveOrderError
      >(
        name: 'noActiveOrderError',
        jsonKey: 'noActiveOrderError',
        pointer:
            AddPaymentToOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static final List<
    ZorphyField<AddPaymentToOrderResultNoActiveOrderError, Object?>
  >
  all = List.unmodifiable([noActiveOrderError.asObject]);

  static NoActiveOrderError _getNoActiveOrderError(
    AddPaymentToOrderResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static AddPaymentToOrderResultNoActiveOrderError _setNoActiveOrderError(
    AddPaymentToOrderResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed field descriptors over [AddPaymentToOrderResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderResultOrderFields.all`.
abstract final class AddPaymentToOrderResultOrderFields {
  static const ZorphyField<AddPaymentToOrderResultOrder, Order> order =
      ZorphyField<AddPaymentToOrderResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: AddPaymentToOrderResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<AddPaymentToOrderResultOrder, Object?>> all =
      List.unmodifiable([order.asObject]);

  static Order _getOrder(AddPaymentToOrderResultOrder root) => root.order;

  static AddPaymentToOrderResultOrder _setOrder(
    AddPaymentToOrderResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [AddPaymentToOrderResultOrderPaymentStateError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderResultOrderPaymentStateErrorFields.all`.
abstract final class AddPaymentToOrderResultOrderPaymentStateErrorFields {
  static const ZorphyField<
    AddPaymentToOrderResultOrderPaymentStateError,
    OrderPaymentStateError
  >
  orderPaymentStateError =
      ZorphyField<
        AddPaymentToOrderResultOrderPaymentStateError,
        OrderPaymentStateError
      >(
        name: 'orderPaymentStateError',
        jsonKey: 'orderPaymentStateError',
        pointer: AddPaymentToOrderResultOrderPaymentStateError
            .orderPaymentStateErrorPointer,
        get: _getOrderPaymentStateError,
        set: _setOrderPaymentStateError,
      );

  static final List<
    ZorphyField<AddPaymentToOrderResultOrderPaymentStateError, Object?>
  >
  all = List.unmodifiable([orderPaymentStateError.asObject]);

  static OrderPaymentStateError _getOrderPaymentStateError(
    AddPaymentToOrderResultOrderPaymentStateError root,
  ) => root.orderPaymentStateError;

  static AddPaymentToOrderResultOrderPaymentStateError
  _setOrderPaymentStateError(
    AddPaymentToOrderResultOrderPaymentStateError root,
    OrderPaymentStateError value,
  ) => root.copyWith(orderPaymentStateError: value);
}

/// Typed field descriptors over [AddPaymentToOrderResultOrderStateTransitionError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderResultOrderStateTransitionErrorFields.all`.
abstract final class AddPaymentToOrderResultOrderStateTransitionErrorFields {
  static const ZorphyField<
    AddPaymentToOrderResultOrderStateTransitionError,
    OrderStateTransitionError
  >
  orderStateTransitionError =
      ZorphyField<
        AddPaymentToOrderResultOrderStateTransitionError,
        OrderStateTransitionError
      >(
        name: 'orderStateTransitionError',
        jsonKey: 'orderStateTransitionError',
        pointer: AddPaymentToOrderResultOrderStateTransitionError
            .orderStateTransitionErrorPointer,
        get: _getOrderStateTransitionError,
        set: _setOrderStateTransitionError,
      );

  static final List<
    ZorphyField<AddPaymentToOrderResultOrderStateTransitionError, Object?>
  >
  all = List.unmodifiable([orderStateTransitionError.asObject]);

  static OrderStateTransitionError _getOrderStateTransitionError(
    AddPaymentToOrderResultOrderStateTransitionError root,
  ) => root.orderStateTransitionError;

  static AddPaymentToOrderResultOrderStateTransitionError
  _setOrderStateTransitionError(
    AddPaymentToOrderResultOrderStateTransitionError root,
    OrderStateTransitionError value,
  ) => root.copyWith(orderStateTransitionError: value);
}

/// Typed field descriptors over [AddPaymentToOrderResultPaymentDeclinedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderResultPaymentDeclinedErrorFields.all`.
abstract final class AddPaymentToOrderResultPaymentDeclinedErrorFields {
  static const ZorphyField<
    AddPaymentToOrderResultPaymentDeclinedError,
    PaymentDeclinedError
  >
  paymentDeclinedError =
      ZorphyField<
        AddPaymentToOrderResultPaymentDeclinedError,
        PaymentDeclinedError
      >(
        name: 'paymentDeclinedError',
        jsonKey: 'paymentDeclinedError',
        pointer: AddPaymentToOrderResultPaymentDeclinedError
            .paymentDeclinedErrorPointer,
        get: _getPaymentDeclinedError,
        set: _setPaymentDeclinedError,
      );

  static final List<
    ZorphyField<AddPaymentToOrderResultPaymentDeclinedError, Object?>
  >
  all = List.unmodifiable([paymentDeclinedError.asObject]);

  static PaymentDeclinedError _getPaymentDeclinedError(
    AddPaymentToOrderResultPaymentDeclinedError root,
  ) => root.paymentDeclinedError;

  static AddPaymentToOrderResultPaymentDeclinedError _setPaymentDeclinedError(
    AddPaymentToOrderResultPaymentDeclinedError root,
    PaymentDeclinedError value,
  ) => root.copyWith(paymentDeclinedError: value);
}

/// Typed field descriptors over [AddPaymentToOrderResultPaymentFailedError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AddPaymentToOrderResultPaymentFailedErrorFields.all`.
abstract final class AddPaymentToOrderResultPaymentFailedErrorFields {
  static const ZorphyField<
    AddPaymentToOrderResultPaymentFailedError,
    PaymentFailedError
  >
  paymentFailedError =
      ZorphyField<
        AddPaymentToOrderResultPaymentFailedError,
        PaymentFailedError
      >(
        name: 'paymentFailedError',
        jsonKey: 'paymentFailedError',
        pointer:
            AddPaymentToOrderResultPaymentFailedError.paymentFailedErrorPointer,
        get: _getPaymentFailedError,
        set: _setPaymentFailedError,
      );

  static final List<
    ZorphyField<AddPaymentToOrderResultPaymentFailedError, Object?>
  >
  all = List.unmodifiable([paymentFailedError.asObject]);

  static PaymentFailedError _getPaymentFailedError(
    AddPaymentToOrderResultPaymentFailedError root,
  ) => root.paymentFailedError;

  static AddPaymentToOrderResultPaymentFailedError _setPaymentFailedError(
    AddPaymentToOrderResultPaymentFailedError root,
    PaymentFailedError value,
  ) => root.copyWith(paymentFailedError: value);
}

/// The reflection-free value descriptor for [AddPaymentToOrderResultIneligiblePaymentMethodError] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultIneligiblePaymentMethodErrorDescriptor
    implements
        ZorphyValueDescriptor<
          AddPaymentToOrderResultIneligiblePaymentMethodError
        > {
  const _AddPaymentToOrderResultIneligiblePaymentMethodErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      AddPaymentToOrderResultIneligiblePaymentMethodError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      AddPaymentToOrderResultIneligiblePaymentMethodError,
      Object?
    >(
      'ineligiblePaymentMethodError',
      (entity) => entity.ineligiblePaymentMethodError,
      (entity, value) => entity.copyWith(
        ineligiblePaymentMethodError: value as IneligiblePaymentMethodError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderResultIneligiblePaymentMethodError
        .ineligiblePaymentMethodErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderResultIneligiblePaymentMethodError
        .ineligiblePaymentMethodErrorPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderResultIneligiblePaymentMethodError';
  }

  List<
    ZorphyDescriptorField<
      AddPaymentToOrderResultIneligiblePaymentMethodError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        AddPaymentToOrderResultIneligiblePaymentMethodError,
        Object?
      >(
        'ineligiblePaymentMethodError',
        (entity) => entity.ineligiblePaymentMethodError,
        (entity, value) => entity.copyWith(
          ineligiblePaymentMethodError: value as IneligiblePaymentMethodError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    AddPaymentToOrderResultIneligiblePaymentMethodError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResultIneligiblePaymentMethodError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    AddPaymentToOrderResultIneligiblePaymentMethodError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    AddPaymentToOrderResultIneligiblePaymentMethodError,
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

/// The reflection-free value descriptor for [AddPaymentToOrderResultNoActiveOrderError] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultNoActiveOrderErrorDescriptor
    implements
        ZorphyValueDescriptor<AddPaymentToOrderResultNoActiveOrderError> {
  const _AddPaymentToOrderResultNoActiveOrderErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<AddPaymentToOrderResultNoActiveOrderError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<AddPaymentToOrderResultNoActiveOrderError, Object?>(
      'noActiveOrderError',
      (entity) => entity.noActiveOrderError,
      (entity, value) =>
          entity.copyWith(noActiveOrderError: value as NoActiveOrderError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderResultNoActiveOrderError';
  }

  List<
    ZorphyDescriptorField<AddPaymentToOrderResultNoActiveOrderError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<AddPaymentToOrderResultNoActiveOrderError, Object?>(
        'noActiveOrderError',
        (entity) => entity.noActiveOrderError,
        (entity, value) =>
            entity.copyWith(noActiveOrderError: value as NoActiveOrderError),
      ),
    ];
  }

  Map<String, Object?> toWire(
    AddPaymentToOrderResultNoActiveOrderError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResultNoActiveOrderError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResultNoActiveOrderError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddPaymentToOrderResultNoActiveOrderError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    AddPaymentToOrderResultNoActiveOrderError,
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

/// The reflection-free value descriptor for [AddPaymentToOrderResultOrder] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultOrderDescriptor
    implements ZorphyValueDescriptor<AddPaymentToOrderResultOrder> {
  const _AddPaymentToOrderResultOrderDescriptor._();

  static final List<
    ZorphyDescriptorField<AddPaymentToOrderResultOrder, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<AddPaymentToOrderResultOrder, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderResultOrder.orderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderResultOrder.orderPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderResultOrder';
  }

  List<ZorphyDescriptorField<AddPaymentToOrderResultOrder, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<AddPaymentToOrderResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(AddPaymentToOrderResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResultOrder.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddPaymentToOrderResultOrder, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AddPaymentToOrderResultOrder, Object?>?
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

/// The reflection-free value descriptor for [AddPaymentToOrderResultOrderPaymentStateError] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultOrderPaymentStateErrorDescriptor
    implements
        ZorphyValueDescriptor<AddPaymentToOrderResultOrderPaymentStateError> {
  const _AddPaymentToOrderResultOrderPaymentStateErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      AddPaymentToOrderResultOrderPaymentStateError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      AddPaymentToOrderResultOrderPaymentStateError,
      Object?
    >(
      'orderPaymentStateError',
      (entity) => entity.orderPaymentStateError,
      (entity, value) => entity.copyWith(
        orderPaymentStateError: value as OrderPaymentStateError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderResultOrderPaymentStateError.orderPaymentStateErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderResultOrderPaymentStateError.orderPaymentStateErrorPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderResultOrderPaymentStateError';
  }

  List<
    ZorphyDescriptorField<
      AddPaymentToOrderResultOrderPaymentStateError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        AddPaymentToOrderResultOrderPaymentStateError,
        Object?
      >(
        'orderPaymentStateError',
        (entity) => entity.orderPaymentStateError,
        (entity, value) => entity.copyWith(
          orderPaymentStateError: value as OrderPaymentStateError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    AddPaymentToOrderResultOrderPaymentStateError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResultOrderPaymentStateError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<AddPaymentToOrderResultOrderPaymentStateError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    AddPaymentToOrderResultOrderPaymentStateError,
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

/// The reflection-free value descriptor for [AddPaymentToOrderResultOrderStateTransitionError] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultOrderStateTransitionErrorDescriptor
    implements
        ZorphyValueDescriptor<
          AddPaymentToOrderResultOrderStateTransitionError
        > {
  const _AddPaymentToOrderResultOrderStateTransitionErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      AddPaymentToOrderResultOrderStateTransitionError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      AddPaymentToOrderResultOrderStateTransitionError,
      Object?
    >(
      'orderStateTransitionError',
      (entity) => entity.orderStateTransitionError,
      (entity, value) => entity.copyWith(
        orderStateTransitionError: value as OrderStateTransitionError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderResultOrderStateTransitionError
        .orderStateTransitionErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderResultOrderStateTransitionError
        .orderStateTransitionErrorPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderResultOrderStateTransitionError';
  }

  List<
    ZorphyDescriptorField<
      AddPaymentToOrderResultOrderStateTransitionError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        AddPaymentToOrderResultOrderStateTransitionError,
        Object?
      >(
        'orderStateTransitionError',
        (entity) => entity.orderStateTransitionError,
        (entity, value) => entity.copyWith(
          orderStateTransitionError: value as OrderStateTransitionError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    AddPaymentToOrderResultOrderStateTransitionError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResultOrderStateTransitionError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    AddPaymentToOrderResultOrderStateTransitionError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    AddPaymentToOrderResultOrderStateTransitionError,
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

/// The reflection-free value descriptor for [AddPaymentToOrderResultPaymentDeclinedError] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultPaymentDeclinedErrorDescriptor
    implements
        ZorphyValueDescriptor<AddPaymentToOrderResultPaymentDeclinedError> {
  const _AddPaymentToOrderResultPaymentDeclinedErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<AddPaymentToOrderResultPaymentDeclinedError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      AddPaymentToOrderResultPaymentDeclinedError,
      Object?
    >(
      'paymentDeclinedError',
      (entity) => entity.paymentDeclinedError,
      (entity, value) =>
          entity.copyWith(paymentDeclinedError: value as PaymentDeclinedError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderResultPaymentDeclinedError.paymentDeclinedErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderResultPaymentDeclinedError.paymentDeclinedErrorPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderResultPaymentDeclinedError';
  }

  List<
    ZorphyDescriptorField<AddPaymentToOrderResultPaymentDeclinedError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        AddPaymentToOrderResultPaymentDeclinedError,
        Object?
      >(
        'paymentDeclinedError',
        (entity) => entity.paymentDeclinedError,
        (entity, value) => entity.copyWith(
          paymentDeclinedError: value as PaymentDeclinedError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    AddPaymentToOrderResultPaymentDeclinedError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResultPaymentDeclinedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<AddPaymentToOrderResultPaymentDeclinedError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    AddPaymentToOrderResultPaymentDeclinedError,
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

/// The reflection-free value descriptor for [AddPaymentToOrderResultPaymentFailedError] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultPaymentFailedErrorDescriptor
    implements
        ZorphyValueDescriptor<AddPaymentToOrderResultPaymentFailedError> {
  const _AddPaymentToOrderResultPaymentFailedErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<AddPaymentToOrderResultPaymentFailedError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<AddPaymentToOrderResultPaymentFailedError, Object?>(
      'paymentFailedError',
      (entity) => entity.paymentFailedError,
      (entity, value) =>
          entity.copyWith(paymentFailedError: value as PaymentFailedError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AddPaymentToOrderResultPaymentFailedError.paymentFailedErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AddPaymentToOrderResultPaymentFailedError.paymentFailedErrorPointer,
  ];

  String get typeName {
    return 'AddPaymentToOrderResultPaymentFailedError';
  }

  List<
    ZorphyDescriptorField<AddPaymentToOrderResultPaymentFailedError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<AddPaymentToOrderResultPaymentFailedError, Object?>(
        'paymentFailedError',
        (entity) => entity.paymentFailedError,
        (entity, value) =>
            entity.copyWith(paymentFailedError: value as PaymentFailedError),
      ),
    ];
  }

  Map<String, Object?> toWire(
    AddPaymentToOrderResultPaymentFailedError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResultPaymentFailedError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResultPaymentFailedError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddPaymentToOrderResultPaymentFailedError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    AddPaymentToOrderResultPaymentFailedError,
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

/// The reflection-free value descriptor for [AddPaymentToOrderResult] (arrrrny/zorphy#1167).
final class _AddPaymentToOrderResultDescriptor
    implements ZorphyValueDescriptor<AddPaymentToOrderResult> {
  const _AddPaymentToOrderResultDescriptor._();

  static final List<ZorphyDescriptorField<AddPaymentToOrderResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'AddPaymentToOrderResult';
  }

  List<ZorphyDescriptorField<AddPaymentToOrderResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(AddPaymentToOrderResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AddPaymentToOrderResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AddPaymentToOrderResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AddPaymentToOrderResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AddPaymentToOrderResult, Object?>?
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

extension AddPaymentToOrderResultWhenE on AddPaymentToOrderResult {
  T when<T>({
    required T Function(AddPaymentToOrderResultIneligiblePaymentMethodError)
    addPaymentToOrderResultIneligiblePaymentMethodError,
    required T Function(AddPaymentToOrderResultNoActiveOrderError)
    addPaymentToOrderResultNoActiveOrderError,
    required T Function(AddPaymentToOrderResultOrder)
    addPaymentToOrderResultOrder,
    required T Function(AddPaymentToOrderResultOrderPaymentStateError)
    addPaymentToOrderResultOrderPaymentStateError,
    required T Function(AddPaymentToOrderResultOrderStateTransitionError)
    addPaymentToOrderResultOrderStateTransitionError,
    required T Function(AddPaymentToOrderResultPaymentDeclinedError)
    addPaymentToOrderResultPaymentDeclinedError,
    required T Function(AddPaymentToOrderResultPaymentFailedError)
    addPaymentToOrderResultPaymentFailedError,
  }) {
    return switch (this) {
      AddPaymentToOrderResultIneligiblePaymentMethodError value =>
        addPaymentToOrderResultIneligiblePaymentMethodError(value),
      AddPaymentToOrderResultNoActiveOrderError value =>
        addPaymentToOrderResultNoActiveOrderError(value),
      AddPaymentToOrderResultOrder value => addPaymentToOrderResultOrder(value),
      AddPaymentToOrderResultOrderPaymentStateError value =>
        addPaymentToOrderResultOrderPaymentStateError(value),
      AddPaymentToOrderResultOrderStateTransitionError value =>
        addPaymentToOrderResultOrderStateTransitionError(value),
      AddPaymentToOrderResultPaymentDeclinedError value =>
        addPaymentToOrderResultPaymentDeclinedError(value),
      AddPaymentToOrderResultPaymentFailedError value =>
        addPaymentToOrderResultPaymentFailedError(value),
    };
  }

  T maybeWhen<T>({
    T Function(AddPaymentToOrderResultIneligiblePaymentMethodError)?
    addPaymentToOrderResultIneligiblePaymentMethodError,
    T Function(AddPaymentToOrderResultNoActiveOrderError)?
    addPaymentToOrderResultNoActiveOrderError,
    T Function(AddPaymentToOrderResultOrder)? addPaymentToOrderResultOrder,
    T Function(AddPaymentToOrderResultOrderPaymentStateError)?
    addPaymentToOrderResultOrderPaymentStateError,
    T Function(AddPaymentToOrderResultOrderStateTransitionError)?
    addPaymentToOrderResultOrderStateTransitionError,
    T Function(AddPaymentToOrderResultPaymentDeclinedError)?
    addPaymentToOrderResultPaymentDeclinedError,
    T Function(AddPaymentToOrderResultPaymentFailedError)?
    addPaymentToOrderResultPaymentFailedError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is AddPaymentToOrderResultIneligiblePaymentMethodError) {
      final callback = addPaymentToOrderResultIneligiblePaymentMethodError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AddPaymentToOrderResultNoActiveOrderError) {
      final callback = addPaymentToOrderResultNoActiveOrderError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AddPaymentToOrderResultOrder) {
      final callback = addPaymentToOrderResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AddPaymentToOrderResultOrderPaymentStateError) {
      final callback = addPaymentToOrderResultOrderPaymentStateError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AddPaymentToOrderResultOrderStateTransitionError) {
      final callback = addPaymentToOrderResultOrderStateTransitionError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AddPaymentToOrderResultPaymentDeclinedError) {
      final callback = addPaymentToOrderResultPaymentDeclinedError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is AddPaymentToOrderResultPaymentFailedError) {
      final callback = addPaymentToOrderResultPaymentFailedError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension AddPaymentToOrderResultIneligiblePaymentMethodErrorMorphing
    on AddPaymentToOrderResultIneligiblePaymentMethodError {
  AddPaymentToOrderResultNoActiveOrderError
  changeToAddPaymentToOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  AddPaymentToOrderResultOrder changeToAddPaymentToOrderResultOrder({
    required Order order,
  }) {
    return AddPaymentToOrderResultOrder.fromTrusted(order: order);
  }

  AddPaymentToOrderResultOrderPaymentStateError
  changeToAddPaymentToOrderResultOrderPaymentStateError({
    required OrderPaymentStateError orderPaymentStateError,
  }) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: orderPaymentStateError,
    );
  }

  AddPaymentToOrderResultOrderStateTransitionError
  changeToAddPaymentToOrderResultOrderStateTransitionError({
    required OrderStateTransitionError orderStateTransitionError,
  }) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError,
    );
  }

  AddPaymentToOrderResultPaymentDeclinedError
  changeToAddPaymentToOrderResultPaymentDeclinedError({
    required PaymentDeclinedError paymentDeclinedError,
  }) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: paymentDeclinedError,
    );
  }

  AddPaymentToOrderResultPaymentFailedError
  changeToAddPaymentToOrderResultPaymentFailedError({
    required PaymentFailedError paymentFailedError,
  }) {
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: paymentFailedError,
    );
  }
}

extension AddPaymentToOrderResultNoActiveOrderErrorMorphing
    on AddPaymentToOrderResultNoActiveOrderError {
  AddPaymentToOrderResultIneligiblePaymentMethodError
  changeToAddPaymentToOrderResultIneligiblePaymentMethodError({
    required IneligiblePaymentMethodError ineligiblePaymentMethodError,
  }) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: ineligiblePaymentMethodError,
    );
  }

  AddPaymentToOrderResultOrder changeToAddPaymentToOrderResultOrder({
    required Order order,
  }) {
    return AddPaymentToOrderResultOrder.fromTrusted(order: order);
  }

  AddPaymentToOrderResultOrderPaymentStateError
  changeToAddPaymentToOrderResultOrderPaymentStateError({
    required OrderPaymentStateError orderPaymentStateError,
  }) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: orderPaymentStateError,
    );
  }

  AddPaymentToOrderResultOrderStateTransitionError
  changeToAddPaymentToOrderResultOrderStateTransitionError({
    required OrderStateTransitionError orderStateTransitionError,
  }) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError,
    );
  }

  AddPaymentToOrderResultPaymentDeclinedError
  changeToAddPaymentToOrderResultPaymentDeclinedError({
    required PaymentDeclinedError paymentDeclinedError,
  }) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: paymentDeclinedError,
    );
  }

  AddPaymentToOrderResultPaymentFailedError
  changeToAddPaymentToOrderResultPaymentFailedError({
    required PaymentFailedError paymentFailedError,
  }) {
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: paymentFailedError,
    );
  }
}

extension AddPaymentToOrderResultOrderMorphing on AddPaymentToOrderResultOrder {
  AddPaymentToOrderResultIneligiblePaymentMethodError
  changeToAddPaymentToOrderResultIneligiblePaymentMethodError({
    required IneligiblePaymentMethodError ineligiblePaymentMethodError,
  }) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: ineligiblePaymentMethodError,
    );
  }

  AddPaymentToOrderResultNoActiveOrderError
  changeToAddPaymentToOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  AddPaymentToOrderResultOrderPaymentStateError
  changeToAddPaymentToOrderResultOrderPaymentStateError({
    required OrderPaymentStateError orderPaymentStateError,
  }) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: orderPaymentStateError,
    );
  }

  AddPaymentToOrderResultOrderStateTransitionError
  changeToAddPaymentToOrderResultOrderStateTransitionError({
    required OrderStateTransitionError orderStateTransitionError,
  }) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError,
    );
  }

  AddPaymentToOrderResultPaymentDeclinedError
  changeToAddPaymentToOrderResultPaymentDeclinedError({
    required PaymentDeclinedError paymentDeclinedError,
  }) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: paymentDeclinedError,
    );
  }

  AddPaymentToOrderResultPaymentFailedError
  changeToAddPaymentToOrderResultPaymentFailedError({
    required PaymentFailedError paymentFailedError,
  }) {
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: paymentFailedError,
    );
  }
}

extension AddPaymentToOrderResultOrderPaymentStateErrorMorphing
    on AddPaymentToOrderResultOrderPaymentStateError {
  AddPaymentToOrderResultIneligiblePaymentMethodError
  changeToAddPaymentToOrderResultIneligiblePaymentMethodError({
    required IneligiblePaymentMethodError ineligiblePaymentMethodError,
  }) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: ineligiblePaymentMethodError,
    );
  }

  AddPaymentToOrderResultNoActiveOrderError
  changeToAddPaymentToOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  AddPaymentToOrderResultOrder changeToAddPaymentToOrderResultOrder({
    required Order order,
  }) {
    return AddPaymentToOrderResultOrder.fromTrusted(order: order);
  }

  AddPaymentToOrderResultOrderStateTransitionError
  changeToAddPaymentToOrderResultOrderStateTransitionError({
    required OrderStateTransitionError orderStateTransitionError,
  }) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError,
    );
  }

  AddPaymentToOrderResultPaymentDeclinedError
  changeToAddPaymentToOrderResultPaymentDeclinedError({
    required PaymentDeclinedError paymentDeclinedError,
  }) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: paymentDeclinedError,
    );
  }

  AddPaymentToOrderResultPaymentFailedError
  changeToAddPaymentToOrderResultPaymentFailedError({
    required PaymentFailedError paymentFailedError,
  }) {
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: paymentFailedError,
    );
  }
}

extension AddPaymentToOrderResultOrderStateTransitionErrorMorphing
    on AddPaymentToOrderResultOrderStateTransitionError {
  AddPaymentToOrderResultIneligiblePaymentMethodError
  changeToAddPaymentToOrderResultIneligiblePaymentMethodError({
    required IneligiblePaymentMethodError ineligiblePaymentMethodError,
  }) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: ineligiblePaymentMethodError,
    );
  }

  AddPaymentToOrderResultNoActiveOrderError
  changeToAddPaymentToOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  AddPaymentToOrderResultOrder changeToAddPaymentToOrderResultOrder({
    required Order order,
  }) {
    return AddPaymentToOrderResultOrder.fromTrusted(order: order);
  }

  AddPaymentToOrderResultOrderPaymentStateError
  changeToAddPaymentToOrderResultOrderPaymentStateError({
    required OrderPaymentStateError orderPaymentStateError,
  }) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: orderPaymentStateError,
    );
  }

  AddPaymentToOrderResultPaymentDeclinedError
  changeToAddPaymentToOrderResultPaymentDeclinedError({
    required PaymentDeclinedError paymentDeclinedError,
  }) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: paymentDeclinedError,
    );
  }

  AddPaymentToOrderResultPaymentFailedError
  changeToAddPaymentToOrderResultPaymentFailedError({
    required PaymentFailedError paymentFailedError,
  }) {
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: paymentFailedError,
    );
  }
}

extension AddPaymentToOrderResultPaymentDeclinedErrorMorphing
    on AddPaymentToOrderResultPaymentDeclinedError {
  AddPaymentToOrderResultIneligiblePaymentMethodError
  changeToAddPaymentToOrderResultIneligiblePaymentMethodError({
    required IneligiblePaymentMethodError ineligiblePaymentMethodError,
  }) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: ineligiblePaymentMethodError,
    );
  }

  AddPaymentToOrderResultNoActiveOrderError
  changeToAddPaymentToOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  AddPaymentToOrderResultOrder changeToAddPaymentToOrderResultOrder({
    required Order order,
  }) {
    return AddPaymentToOrderResultOrder.fromTrusted(order: order);
  }

  AddPaymentToOrderResultOrderPaymentStateError
  changeToAddPaymentToOrderResultOrderPaymentStateError({
    required OrderPaymentStateError orderPaymentStateError,
  }) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: orderPaymentStateError,
    );
  }

  AddPaymentToOrderResultOrderStateTransitionError
  changeToAddPaymentToOrderResultOrderStateTransitionError({
    required OrderStateTransitionError orderStateTransitionError,
  }) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError,
    );
  }

  AddPaymentToOrderResultPaymentFailedError
  changeToAddPaymentToOrderResultPaymentFailedError({
    required PaymentFailedError paymentFailedError,
  }) {
    return AddPaymentToOrderResultPaymentFailedError.fromTrusted(
      paymentFailedError: paymentFailedError,
    );
  }
}

extension AddPaymentToOrderResultPaymentFailedErrorMorphing
    on AddPaymentToOrderResultPaymentFailedError {
  AddPaymentToOrderResultIneligiblePaymentMethodError
  changeToAddPaymentToOrderResultIneligiblePaymentMethodError({
    required IneligiblePaymentMethodError ineligiblePaymentMethodError,
  }) {
    return AddPaymentToOrderResultIneligiblePaymentMethodError.fromTrusted(
      ineligiblePaymentMethodError: ineligiblePaymentMethodError,
    );
  }

  AddPaymentToOrderResultNoActiveOrderError
  changeToAddPaymentToOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return AddPaymentToOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  AddPaymentToOrderResultOrder changeToAddPaymentToOrderResultOrder({
    required Order order,
  }) {
    return AddPaymentToOrderResultOrder.fromTrusted(order: order);
  }

  AddPaymentToOrderResultOrderPaymentStateError
  changeToAddPaymentToOrderResultOrderPaymentStateError({
    required OrderPaymentStateError orderPaymentStateError,
  }) {
    return AddPaymentToOrderResultOrderPaymentStateError.fromTrusted(
      orderPaymentStateError: orderPaymentStateError,
    );
  }

  AddPaymentToOrderResultOrderStateTransitionError
  changeToAddPaymentToOrderResultOrderStateTransitionError({
    required OrderStateTransitionError orderStateTransitionError,
  }) {
    return AddPaymentToOrderResultOrderStateTransitionError.fromTrusted(
      orderStateTransitionError: orderStateTransitionError,
    );
  }

  AddPaymentToOrderResultPaymentDeclinedError
  changeToAddPaymentToOrderResultPaymentDeclinedError({
    required PaymentDeclinedError paymentDeclinedError,
  }) {
    return AddPaymentToOrderResultPaymentDeclinedError.fromTrusted(
      paymentDeclinedError: paymentDeclinedError,
    );
  }
}

final class AddPaymentToOrderResultWireCodecs {
  AddPaymentToOrderResultWireCodecs._();

  static final ZorphyWireCodecTable<AddPaymentToOrderResult>
  table = ZorphyWireCodecTable<AddPaymentToOrderResult>(<
    ZorphyWireCodecEntry<AddPaymentToOrderResult>
  >[
    ZorphyWireCodecEntry<AddPaymentToOrderResult>(
      typeName: 'add_payment_to_order_result_ineligible_payment_method_error',
      matches: (Object? value) =>
          value is AddPaymentToOrderResultIneligiblePaymentMethodError,
      encode: (AddPaymentToOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          AddPaymentToOrderResultIneligiblePaymentMethodError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              AddPaymentToOrderResultIneligiblePaymentMethodError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<AddPaymentToOrderResult>(
      typeName: 'add_payment_to_order_result_no_active_order_error',
      matches: (Object? value) =>
          value is AddPaymentToOrderResultNoActiveOrderError,
      encode: (AddPaymentToOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          AddPaymentToOrderResultNoActiveOrderError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              AddPaymentToOrderResultNoActiveOrderError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<AddPaymentToOrderResult>(
      typeName: 'add_payment_to_order_result_order',
      matches: (Object? value) => value is AddPaymentToOrderResultOrder,
      encode: (AddPaymentToOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          AddPaymentToOrderResultOrder.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              AddPaymentToOrderResultOrder.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<AddPaymentToOrderResult>(
      typeName: 'add_payment_to_order_result_order_payment_state_error',
      matches: (Object? value) =>
          value is AddPaymentToOrderResultOrderPaymentStateError,
      encode: (AddPaymentToOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          AddPaymentToOrderResultOrderPaymentStateError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              AddPaymentToOrderResultOrderPaymentStateError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<AddPaymentToOrderResult>(
      typeName: 'add_payment_to_order_result_order_state_transition_error',
      matches: (Object? value) =>
          value is AddPaymentToOrderResultOrderStateTransitionError,
      encode: (AddPaymentToOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          AddPaymentToOrderResultOrderStateTransitionError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              AddPaymentToOrderResultOrderStateTransitionError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<AddPaymentToOrderResult>(
      typeName: 'add_payment_to_order_result_payment_declined_error',
      matches: (Object? value) =>
          value is AddPaymentToOrderResultPaymentDeclinedError,
      encode: (AddPaymentToOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          AddPaymentToOrderResultPaymentDeclinedError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              AddPaymentToOrderResultPaymentDeclinedError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<AddPaymentToOrderResult>(
      typeName: 'add_payment_to_order_result_payment_failed_error',
      matches: (Object? value) =>
          value is AddPaymentToOrderResultPaymentFailedError,
      encode: (AddPaymentToOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          AddPaymentToOrderResultPaymentFailedError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              AddPaymentToOrderResultPaymentFailedError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
