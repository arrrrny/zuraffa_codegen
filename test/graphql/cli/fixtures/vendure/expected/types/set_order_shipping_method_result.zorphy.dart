// dart format width=80
part of 'set_order_shipping_method_result.dart';

// ignore_for_file: type=lint
sealed class SetOrderShippingMethodResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        SetOrderShippingMethodResultGraphqlWire {
  const SetOrderShippingMethodResult();

  static const ZorphyValueDescriptor<SetOrderShippingMethodResult> descriptor =
      _SetOrderShippingMethodResultDescriptor._();

  static const String ineligibleShippingMethodErrorPointer =
      '/ineligibleShippingMethodError';

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  static const String orderPointer = '/order';

  static const String orderModificationErrorPointer = '/orderModificationError';

  static ZorphyBoundaryResult<SetOrderShippingMethodResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'set_order_shipping_method_result_ineligible_shipping_method_error':
          return SetOrderShippingMethodResultIneligibleShippingMethodError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetOrderShippingMethodResult>>(
            (value) => BoundaryOk<SetOrderShippingMethodResult>(value),
            (error) => BoundaryErr<SetOrderShippingMethodResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'set_order_shipping_method_result_no_active_order_error':
          return SetOrderShippingMethodResultNoActiveOrderError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetOrderShippingMethodResult>>(
            (value) => BoundaryOk<SetOrderShippingMethodResult>(value),
            (error) => BoundaryErr<SetOrderShippingMethodResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'set_order_shipping_method_result_order':
          return SetOrderShippingMethodResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetOrderShippingMethodResult>>(
            (value) => BoundaryOk<SetOrderShippingMethodResult>(value),
            (error) => BoundaryErr<SetOrderShippingMethodResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'set_order_shipping_method_result_order_modification_error':
          return SetOrderShippingMethodResultOrderModificationError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetOrderShippingMethodResult>>(
            (value) => BoundaryOk<SetOrderShippingMethodResult>(value),
            (error) => BoundaryErr<SetOrderShippingMethodResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<SetOrderShippingMethodResult>(
      targetType: 'SetOrderShippingMethodResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: set_order_shipping_method_result_ineligible_shipping_method_error, set_order_shipping_method_result_no_active_order_error, set_order_shipping_method_result_order, set_order_shipping_method_result_order_modification_error)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<SetOrderShippingMethodResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderShippingMethodResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingMethodResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderShippingMethodResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      ineligibleShippingMethodErrorPointer =>
        ZorphyLens<SetOrderShippingMethodResult, Object?>(
          path: ineligibleShippingMethodErrorPointer,
          get: (root) => switch (root) {
            SetOrderShippingMethodResultIneligibleShippingMethodError _node =>
              _node.ineligibleShippingMethodError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            SetOrderShippingMethodResultIneligibleShippingMethodError _node =>
              _node.copyWith(
                ineligibleShippingMethodError:
                    value as IneligibleShippingMethodError,
              ),
            _ => root,
          },
        ),
      noActiveOrderErrorPointer =>
        ZorphyLens<SetOrderShippingMethodResult, Object?>(
          path: noActiveOrderErrorPointer,
          get: (root) => switch (root) {
            SetOrderShippingMethodResultNoActiveOrderError _node =>
              _node.noActiveOrderError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            SetOrderShippingMethodResultNoActiveOrderError _node =>
              _node.copyWith(noActiveOrderError: value as NoActiveOrderError),
            _ => root,
          },
        ),
      orderPointer => ZorphyLens<SetOrderShippingMethodResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          SetOrderShippingMethodResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SetOrderShippingMethodResultOrder _node => _node.copyWith(
            order: value as Order,
          ),
          _ => root,
        },
      ),
      orderModificationErrorPointer =>
        ZorphyLens<SetOrderShippingMethodResult, Object?>(
          path: orderModificationErrorPointer,
          get: (root) => switch (root) {
            SetOrderShippingMethodResultOrderModificationError _node =>
              _node.orderModificationError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            SetOrderShippingMethodResultOrderModificationError _node =>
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

final class SetOrderShippingMethodResultIneligibleShippingMethodError
    extends SetOrderShippingMethodResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted({
    required this.ineligibleShippingMethodError,
  });

  final IneligibleShippingMethodError ineligibleShippingMethodError;

  static const SetOrderShippingMethodResultIneligibleShippingMethodErrorLenses
  lenses = SetOrderShippingMethodResultIneligibleShippingMethodErrorLenses();

  static const ZorphyValueDescriptor<
    SetOrderShippingMethodResultIneligibleShippingMethodError
  >
  descriptor =
      _SetOrderShippingMethodResultIneligibleShippingMethodErrorDescriptor._();

  static const String ineligibleShippingMethodErrorPointer =
      '/ineligibleShippingMethodError';

  SetOrderShippingMethodResultIneligibleShippingMethodErrorCopyWith
  get copyWith =>
      _SetOrderShippingMethodResultIneligibleShippingMethodErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingMethodResultIneligibleShippingMethodError &&
        this.ineligibleShippingMethodError ==
            other.ineligibleShippingMethodError;
  }

  @override
  int get hashCode => Object.hashAll([ineligibleShippingMethodError]);

  @override
  String toString() =>
      'SetOrderShippingMethodResultIneligibleShippingMethodError(ineligibleShippingMethodError: ${ineligibleShippingMethodError})';

  static ZorphyBoundaryResult<
    SetOrderShippingMethodResultIneligibleShippingMethodError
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
      return BoundaryErr<
        SetOrderShippingMethodResultIneligibleShippingMethodError
      >(
        targetType: 'SetOrderShippingMethodResultIneligibleShippingMethodError',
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
        if (!<String>{'ineligibleShippingMethodError', 'kind'}.contains(key)) {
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
    final Object? raw_ineligibleShippingMethodError =
        rawMap['ineligibleShippingMethodError'];
    IneligibleShippingMethodError? _ineligibleShippingMethodError;
    final map_ineligibleShippingMethodError = _boundaryObject(
      raw_ineligibleShippingMethodError,
      ineligibleShippingMethodErrorPointer,
      violations,
    );
    if (map_ineligibleShippingMethodError != null) {
      IneligibleShippingMethodError.fromWire(
        map_ineligibleShippingMethodError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _ineligibleShippingMethodError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            ineligibleShippingMethodErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SetOrderShippingMethodResultIneligibleShippingMethodError
      >(
        targetType: 'SetOrderShippingMethodResultIneligibleShippingMethodError',
        violations: violations,
      );
    }
    return BoundaryOk<
      SetOrderShippingMethodResultIneligibleShippingMethodError
    >(
      SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted(
        ineligibleShippingMethodError: _ineligibleShippingMethodError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingMethodResultIneligibleShippingMethodError',
      );
    }
    final map = <String, Object?>{
      'kind':
          'set_order_shipping_method_result_ineligible_shipping_method_error',
    };
    map['ineligibleShippingMethodError'] = this.ineligibleShippingMethodError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<
    SetOrderShippingMethodResultIneligibleShippingMethodError
  >
  fromJson(Map<String, dynamic> json) {
    return SetOrderShippingMethodResultIneligibleShippingMethodError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingMethodResultIneligibleShippingMethodError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SetOrderShippingMethodResultIneligibleShippingMethodError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      ineligibleShippingMethodErrorPointer =>
        ZorphyLens<
          SetOrderShippingMethodResultIneligibleShippingMethodError,
          Object?
        >(
          path: ineligibleShippingMethodErrorPointer,
          get: (root) => root.ineligibleShippingMethodError,
          set: (root, value) => root.copyWith(
            ineligibleShippingMethodError:
                value as IneligibleShippingMethodError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SetOrderShippingMethodResultIneligibleShippingMethodErrorCopyWith {
  SetOrderShippingMethodResultIneligibleShippingMethodError call({
    IneligibleShippingMethodError? ineligibleShippingMethodError,
  });
}

final class _SetOrderShippingMethodResultIneligibleShippingMethodErrorCopyWith
    implements
        SetOrderShippingMethodResultIneligibleShippingMethodErrorCopyWith {
  const _SetOrderShippingMethodResultIneligibleShippingMethodErrorCopyWith(
    this._value,
  );

  final SetOrderShippingMethodResultIneligibleShippingMethodError _value;

  @override
  SetOrderShippingMethodResultIneligibleShippingMethodError call({
    Object? ineligibleShippingMethodError,
  }) {
    _value;
    return SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted(
      ineligibleShippingMethodError: ineligibleShippingMethodError == null
          ? _value.ineligibleShippingMethodError
          : ineligibleShippingMethodError as IneligibleShippingMethodError,
    );
  }
}

final class SetOrderShippingMethodResultNoActiveOrderError
    extends SetOrderShippingMethodResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderShippingMethodResultNoActiveOrderError.fromTrusted({
    required this.noActiveOrderError,
  });

  final NoActiveOrderError noActiveOrderError;

  static const SetOrderShippingMethodResultNoActiveOrderErrorLenses lenses =
      SetOrderShippingMethodResultNoActiveOrderErrorLenses();

  static const ZorphyValueDescriptor<
    SetOrderShippingMethodResultNoActiveOrderError
  >
  descriptor = _SetOrderShippingMethodResultNoActiveOrderErrorDescriptor._();

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  SetOrderShippingMethodResultNoActiveOrderErrorCopyWith get copyWith =>
      _SetOrderShippingMethodResultNoActiveOrderErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingMethodResultNoActiveOrderError &&
        this.noActiveOrderError == other.noActiveOrderError;
  }

  @override
  int get hashCode => Object.hashAll([noActiveOrderError]);

  @override
  String toString() =>
      'SetOrderShippingMethodResultNoActiveOrderError(noActiveOrderError: ${noActiveOrderError})';

  static ZorphyBoundaryResult<SetOrderShippingMethodResultNoActiveOrderError>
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
      return BoundaryErr<SetOrderShippingMethodResultNoActiveOrderError>(
        targetType: 'SetOrderShippingMethodResultNoActiveOrderError',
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
      return BoundaryErr<SetOrderShippingMethodResultNoActiveOrderError>(
        targetType: 'SetOrderShippingMethodResultNoActiveOrderError',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderShippingMethodResultNoActiveOrderError>(
      SetOrderShippingMethodResultNoActiveOrderError.fromTrusted(
        noActiveOrderError: _noActiveOrderError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingMethodResultNoActiveOrderError',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_order_shipping_method_result_no_active_order_error',
    };
    map['noActiveOrderError'] = this.noActiveOrderError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetOrderShippingMethodResultNoActiveOrderError>
  fromJson(Map<String, dynamic> json) {
    return SetOrderShippingMethodResultNoActiveOrderError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingMethodResultNoActiveOrderError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderShippingMethodResultNoActiveOrderError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      noActiveOrderErrorPointer =>
        ZorphyLens<SetOrderShippingMethodResultNoActiveOrderError, Object?>(
          path: noActiveOrderErrorPointer,
          get: (root) => root.noActiveOrderError,
          set: (root, value) =>
              root.copyWith(noActiveOrderError: value as NoActiveOrderError),
        ),
      _ => null,
    };
  }
}

abstract interface class SetOrderShippingMethodResultNoActiveOrderErrorCopyWith {
  SetOrderShippingMethodResultNoActiveOrderError call({
    NoActiveOrderError? noActiveOrderError,
  });
}

final class _SetOrderShippingMethodResultNoActiveOrderErrorCopyWith
    implements SetOrderShippingMethodResultNoActiveOrderErrorCopyWith {
  const _SetOrderShippingMethodResultNoActiveOrderErrorCopyWith(this._value);

  final SetOrderShippingMethodResultNoActiveOrderError _value;

  @override
  SetOrderShippingMethodResultNoActiveOrderError call({
    Object? noActiveOrderError,
  }) {
    _value;
    return SetOrderShippingMethodResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError == null
          ? _value.noActiveOrderError
          : noActiveOrderError as NoActiveOrderError,
    );
  }
}

final class SetOrderShippingMethodResultOrder
    extends SetOrderShippingMethodResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderShippingMethodResultOrder.fromTrusted({required this.order});

  final Order order;

  static const SetOrderShippingMethodResultOrderLenses lenses =
      SetOrderShippingMethodResultOrderLenses();

  static const ZorphyValueDescriptor<SetOrderShippingMethodResultOrder>
  descriptor = _SetOrderShippingMethodResultOrderDescriptor._();

  static const String orderPointer = '/order';

  SetOrderShippingMethodResultOrderCopyWith get copyWith =>
      _SetOrderShippingMethodResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingMethodResultOrder &&
        this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'SetOrderShippingMethodResultOrder(order: ${order})';

  static ZorphyBoundaryResult<SetOrderShippingMethodResultOrder> fromWire(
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
      return BoundaryErr<SetOrderShippingMethodResultOrder>(
        targetType: 'SetOrderShippingMethodResultOrder',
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
      return BoundaryErr<SetOrderShippingMethodResultOrder>(
        targetType: 'SetOrderShippingMethodResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderShippingMethodResultOrder>(
      SetOrderShippingMethodResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingMethodResultOrder',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_order_shipping_method_result_order',
    };
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SetOrderShippingMethodResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetOrderShippingMethodResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingMethodResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetOrderShippingMethodResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<SetOrderShippingMethodResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class SetOrderShippingMethodResultOrderCopyWith {
  SetOrderShippingMethodResultOrder call({Order? order});
}

final class _SetOrderShippingMethodResultOrderCopyWith
    implements SetOrderShippingMethodResultOrderCopyWith {
  const _SetOrderShippingMethodResultOrderCopyWith(this._value);

  final SetOrderShippingMethodResultOrder _value;

  @override
  SetOrderShippingMethodResultOrder call({Object? order}) {
    _value;
    return SetOrderShippingMethodResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

final class SetOrderShippingMethodResultOrderModificationError
    extends SetOrderShippingMethodResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetOrderShippingMethodResultOrderModificationError.fromTrusted({
    required this.orderModificationError,
  });

  final OrderModificationError orderModificationError;

  static const SetOrderShippingMethodResultOrderModificationErrorLenses lenses =
      SetOrderShippingMethodResultOrderModificationErrorLenses();

  static const ZorphyValueDescriptor<
    SetOrderShippingMethodResultOrderModificationError
  >
  descriptor =
      _SetOrderShippingMethodResultOrderModificationErrorDescriptor._();

  static const String orderModificationErrorPointer = '/orderModificationError';

  SetOrderShippingMethodResultOrderModificationErrorCopyWith get copyWith =>
      _SetOrderShippingMethodResultOrderModificationErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetOrderShippingMethodResultOrderModificationError &&
        this.orderModificationError == other.orderModificationError;
  }

  @override
  int get hashCode => Object.hashAll([orderModificationError]);

  @override
  String toString() =>
      'SetOrderShippingMethodResultOrderModificationError(orderModificationError: ${orderModificationError})';

  static ZorphyBoundaryResult<
    SetOrderShippingMethodResultOrderModificationError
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
      return BoundaryErr<SetOrderShippingMethodResultOrderModificationError>(
        targetType: 'SetOrderShippingMethodResultOrderModificationError',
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
      return BoundaryErr<SetOrderShippingMethodResultOrderModificationError>(
        targetType: 'SetOrderShippingMethodResultOrderModificationError',
        violations: violations,
      );
    }
    return BoundaryOk<SetOrderShippingMethodResultOrderModificationError>(
      SetOrderShippingMethodResultOrderModificationError.fromTrusted(
        orderModificationError: _orderModificationError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetOrderShippingMethodResultOrderModificationError',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_order_shipping_method_result_order_modification_error',
    };
    map['orderModificationError'] = this.orderModificationError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    SetOrderShippingMethodResultOrderModificationError
  >
  fromJson(Map<String, dynamic> json) {
    return SetOrderShippingMethodResultOrderModificationError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetOrderShippingMethodResultOrderModificationError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SetOrderShippingMethodResultOrderModificationError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      orderModificationErrorPointer =>
        ZorphyLens<SetOrderShippingMethodResultOrderModificationError, Object?>(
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

abstract interface class SetOrderShippingMethodResultOrderModificationErrorCopyWith {
  SetOrderShippingMethodResultOrderModificationError call({
    OrderModificationError? orderModificationError,
  });
}

final class _SetOrderShippingMethodResultOrderModificationErrorCopyWith
    implements SetOrderShippingMethodResultOrderModificationErrorCopyWith {
  const _SetOrderShippingMethodResultOrderModificationErrorCopyWith(
    this._value,
  );

  final SetOrderShippingMethodResultOrderModificationError _value;

  @override
  SetOrderShippingMethodResultOrderModificationError call({
    Object? orderModificationError,
  }) {
    _value;
    return SetOrderShippingMethodResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError == null
          ? _value.orderModificationError
          : orderModificationError as OrderModificationError,
    );
  }
}

class SetOrderShippingMethodResultMockData {
  SetOrderShippingMethodResultMockData._();

  static SetOrderShippingMethodResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 4) {
      0 =>
        SetOrderShippingMethodResultIneligibleShippingMethodErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      1 => SetOrderShippingMethodResultNoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => SetOrderShippingMethodResultOrderMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => SetOrderShippingMethodResultOrderModificationErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static SetOrderShippingMethodResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingMethodResult> list({int count = 10}) {
    return List<SetOrderShippingMethodResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingMethodResultWireFixtures {
  SetOrderShippingMethodResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingMethodResultMockData.single(seed: seed).toWire();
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
      Map<String, Object?>.of(base)..remove('ineligibleShippingMethodError'),
    );
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('noActiveOrderError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('order'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('orderModificationError'));
    return maps;
  }
}

class SetOrderShippingMethodResultIneligibleShippingMethodErrorMockData {
  SetOrderShippingMethodResultIneligibleShippingMethodErrorMockData._();

  static SetOrderShippingMethodResultIneligibleShippingMethodError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetOrderShippingMethodResultIneligibleShippingMethodErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted(
      ineligibleShippingMethodError:
          IneligibleShippingMethodErrorMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static SetOrderShippingMethodResultIneligibleShippingMethodError?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingMethodResultIneligibleShippingMethodError> list({
    int count = 10,
  }) {
    return List<
      SetOrderShippingMethodResultIneligibleShippingMethodError
    >.generate(count, (index) => single(seed: index));
  }
}

class SetOrderShippingMethodResultIneligibleShippingMethodErrorWireFixtures {
  SetOrderShippingMethodResultIneligibleShippingMethodErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingMethodResultIneligibleShippingMethodErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('ineligibleShippingMethodError'),
    );
    return maps;
  }
}

class SetOrderShippingMethodResultNoActiveOrderErrorMockData {
  SetOrderShippingMethodResultNoActiveOrderErrorMockData._();

  static SetOrderShippingMethodResultNoActiveOrderError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetOrderShippingMethodResultNoActiveOrderErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetOrderShippingMethodResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: NoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static SetOrderShippingMethodResultNoActiveOrderError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingMethodResultNoActiveOrderError> list({
    int count = 10,
  }) {
    return List<SetOrderShippingMethodResultNoActiveOrderError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingMethodResultNoActiveOrderErrorWireFixtures {
  SetOrderShippingMethodResultNoActiveOrderErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingMethodResultNoActiveOrderErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('noActiveOrderError'));
    return maps;
  }
}

class SetOrderShippingMethodResultOrderMockData {
  SetOrderShippingMethodResultOrderMockData._();

  static SetOrderShippingMethodResultOrder single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetOrderShippingMethodResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetOrderShippingMethodResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SetOrderShippingMethodResultOrder? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingMethodResultOrder> list({int count = 10}) {
    return List<SetOrderShippingMethodResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingMethodResultOrderWireFixtures {
  SetOrderShippingMethodResultOrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingMethodResultOrderMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('order'));
    return maps;
  }
}

class SetOrderShippingMethodResultOrderModificationErrorMockData {
  SetOrderShippingMethodResultOrderModificationErrorMockData._();

  static SetOrderShippingMethodResultOrderModificationError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetOrderShippingMethodResultOrderModificationErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetOrderShippingMethodResultOrderModificationError.fromTrusted(
      orderModificationError: OrderModificationErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static SetOrderShippingMethodResultOrderModificationError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetOrderShippingMethodResultOrderModificationError> list({
    int count = 10,
  }) {
    return List<SetOrderShippingMethodResultOrderModificationError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetOrderShippingMethodResultOrderModificationErrorWireFixtures {
  SetOrderShippingMethodResultOrderModificationErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetOrderShippingMethodResultOrderModificationErrorMockData.single(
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

/// Typed lenses over [SetOrderShippingMethodResultIneligibleShippingMethodError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingMethodResultIneligibleShippingMethodError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingMethodResultIneligibleShippingMethodErrorLenses {
  const SetOrderShippingMethodResultIneligibleShippingMethodErrorLenses();

  ZorphyLens<
    SetOrderShippingMethodResultIneligibleShippingMethodError,
    IneligibleShippingMethodError
  >
  get ineligibleShippingMethodError =>
      const ZorphyLens<
        SetOrderShippingMethodResultIneligibleShippingMethodError,
        IneligibleShippingMethodError
      >(
        path: SetOrderShippingMethodResultIneligibleShippingMethodError
            .ineligibleShippingMethodErrorPointer,
        get: _getIneligibleShippingMethodError,
        set: _setIneligibleShippingMethodError,
      );

  static IneligibleShippingMethodError _getIneligibleShippingMethodError(
    SetOrderShippingMethodResultIneligibleShippingMethodError root,
  ) => root.ineligibleShippingMethodError;

  static SetOrderShippingMethodResultIneligibleShippingMethodError
  _setIneligibleShippingMethodError(
    SetOrderShippingMethodResultIneligibleShippingMethodError root,
    IneligibleShippingMethodError value,
  ) => root.copyWith(ineligibleShippingMethodError: value);
}

/// Typed lenses over [SetOrderShippingMethodResultNoActiveOrderError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingMethodResultNoActiveOrderError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingMethodResultNoActiveOrderErrorLenses {
  const SetOrderShippingMethodResultNoActiveOrderErrorLenses();

  ZorphyLens<SetOrderShippingMethodResultNoActiveOrderError, NoActiveOrderError>
  get noActiveOrderError =>
      const ZorphyLens<
        SetOrderShippingMethodResultNoActiveOrderError,
        NoActiveOrderError
      >(
        path: SetOrderShippingMethodResultNoActiveOrderError
            .noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static NoActiveOrderError _getNoActiveOrderError(
    SetOrderShippingMethodResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static SetOrderShippingMethodResultNoActiveOrderError _setNoActiveOrderError(
    SetOrderShippingMethodResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed lenses over [SetOrderShippingMethodResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingMethodResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingMethodResultOrderLenses {
  const SetOrderShippingMethodResultOrderLenses();

  ZorphyLens<SetOrderShippingMethodResultOrder, Order> get order =>
      const ZorphyLens<SetOrderShippingMethodResultOrder, Order>(
        path: SetOrderShippingMethodResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(SetOrderShippingMethodResultOrder root) => root.order;

  static SetOrderShippingMethodResultOrder _setOrder(
    SetOrderShippingMethodResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed lenses over [SetOrderShippingMethodResultOrderModificationError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetOrderShippingMethodResultOrderModificationError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetOrderShippingMethodResultOrderModificationErrorLenses {
  const SetOrderShippingMethodResultOrderModificationErrorLenses();

  ZorphyLens<
    SetOrderShippingMethodResultOrderModificationError,
    OrderModificationError
  >
  get orderModificationError =>
      const ZorphyLens<
        SetOrderShippingMethodResultOrderModificationError,
        OrderModificationError
      >(
        path: SetOrderShippingMethodResultOrderModificationError
            .orderModificationErrorPointer,
        get: _getOrderModificationError,
        set: _setOrderModificationError,
      );

  static OrderModificationError _getOrderModificationError(
    SetOrderShippingMethodResultOrderModificationError root,
  ) => root.orderModificationError;

  static SetOrderShippingMethodResultOrderModificationError
  _setOrderModificationError(
    SetOrderShippingMethodResultOrderModificationError root,
    OrderModificationError value,
  ) => root.copyWith(orderModificationError: value);
}

/// Typed field descriptors over [SetOrderShippingMethodResultIneligibleShippingMethodError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingMethodResultIneligibleShippingMethodErrorFields.all`.
abstract final class SetOrderShippingMethodResultIneligibleShippingMethodErrorFields {
  static const ZorphyField<
    SetOrderShippingMethodResultIneligibleShippingMethodError,
    IneligibleShippingMethodError
  >
  ineligibleShippingMethodError =
      ZorphyField<
        SetOrderShippingMethodResultIneligibleShippingMethodError,
        IneligibleShippingMethodError
      >(
        name: 'ineligibleShippingMethodError',
        jsonKey: 'ineligibleShippingMethodError',
        pointer: SetOrderShippingMethodResultIneligibleShippingMethodError
            .ineligibleShippingMethodErrorPointer,
        get: _getIneligibleShippingMethodError,
        set: _setIneligibleShippingMethodError,
      );

  static final List<
    ZorphyField<
      SetOrderShippingMethodResultIneligibleShippingMethodError,
      Object?
    >
  >
  all = List.unmodifiable([ineligibleShippingMethodError.asObject]);

  static IneligibleShippingMethodError _getIneligibleShippingMethodError(
    SetOrderShippingMethodResultIneligibleShippingMethodError root,
  ) => root.ineligibleShippingMethodError;

  static SetOrderShippingMethodResultIneligibleShippingMethodError
  _setIneligibleShippingMethodError(
    SetOrderShippingMethodResultIneligibleShippingMethodError root,
    IneligibleShippingMethodError value,
  ) => root.copyWith(ineligibleShippingMethodError: value);
}

/// Typed field descriptors over [SetOrderShippingMethodResultNoActiveOrderError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingMethodResultNoActiveOrderErrorFields.all`.
abstract final class SetOrderShippingMethodResultNoActiveOrderErrorFields {
  static const ZorphyField<
    SetOrderShippingMethodResultNoActiveOrderError,
    NoActiveOrderError
  >
  noActiveOrderError =
      ZorphyField<
        SetOrderShippingMethodResultNoActiveOrderError,
        NoActiveOrderError
      >(
        name: 'noActiveOrderError',
        jsonKey: 'noActiveOrderError',
        pointer: SetOrderShippingMethodResultNoActiveOrderError
            .noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static final List<
    ZorphyField<SetOrderShippingMethodResultNoActiveOrderError, Object?>
  >
  all = List.unmodifiable([noActiveOrderError.asObject]);

  static NoActiveOrderError _getNoActiveOrderError(
    SetOrderShippingMethodResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static SetOrderShippingMethodResultNoActiveOrderError _setNoActiveOrderError(
    SetOrderShippingMethodResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed field descriptors over [SetOrderShippingMethodResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingMethodResultOrderFields.all`.
abstract final class SetOrderShippingMethodResultOrderFields {
  static const ZorphyField<SetOrderShippingMethodResultOrder, Order> order =
      ZorphyField<SetOrderShippingMethodResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: SetOrderShippingMethodResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<SetOrderShippingMethodResultOrder, Object?>>
  all = List.unmodifiable([order.asObject]);

  static Order _getOrder(SetOrderShippingMethodResultOrder root) => root.order;

  static SetOrderShippingMethodResultOrder _setOrder(
    SetOrderShippingMethodResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [SetOrderShippingMethodResultOrderModificationError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetOrderShippingMethodResultOrderModificationErrorFields.all`.
abstract final class SetOrderShippingMethodResultOrderModificationErrorFields {
  static const ZorphyField<
    SetOrderShippingMethodResultOrderModificationError,
    OrderModificationError
  >
  orderModificationError =
      ZorphyField<
        SetOrderShippingMethodResultOrderModificationError,
        OrderModificationError
      >(
        name: 'orderModificationError',
        jsonKey: 'orderModificationError',
        pointer: SetOrderShippingMethodResultOrderModificationError
            .orderModificationErrorPointer,
        get: _getOrderModificationError,
        set: _setOrderModificationError,
      );

  static final List<
    ZorphyField<SetOrderShippingMethodResultOrderModificationError, Object?>
  >
  all = List.unmodifiable([orderModificationError.asObject]);

  static OrderModificationError _getOrderModificationError(
    SetOrderShippingMethodResultOrderModificationError root,
  ) => root.orderModificationError;

  static SetOrderShippingMethodResultOrderModificationError
  _setOrderModificationError(
    SetOrderShippingMethodResultOrderModificationError root,
    OrderModificationError value,
  ) => root.copyWith(orderModificationError: value);
}

/// The reflection-free value descriptor for [SetOrderShippingMethodResultIneligibleShippingMethodError] (arrrrny/zorphy#1167).
final class _SetOrderShippingMethodResultIneligibleShippingMethodErrorDescriptor
    implements
        ZorphyValueDescriptor<
          SetOrderShippingMethodResultIneligibleShippingMethodError
        > {
  const _SetOrderShippingMethodResultIneligibleShippingMethodErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SetOrderShippingMethodResultIneligibleShippingMethodError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SetOrderShippingMethodResultIneligibleShippingMethodError,
      Object?
    >(
      'ineligibleShippingMethodError',
      (entity) => entity.ineligibleShippingMethodError,
      (entity, value) => entity.copyWith(
        ineligibleShippingMethodError: value as IneligibleShippingMethodError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderShippingMethodResultIneligibleShippingMethodError
        .ineligibleShippingMethodErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingMethodResultIneligibleShippingMethodError
        .ineligibleShippingMethodErrorPointer,
  ];

  String get typeName {
    return 'SetOrderShippingMethodResultIneligibleShippingMethodError';
  }

  List<
    ZorphyDescriptorField<
      SetOrderShippingMethodResultIneligibleShippingMethodError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SetOrderShippingMethodResultIneligibleShippingMethodError,
        Object?
      >(
        'ineligibleShippingMethodError',
        (entity) => entity.ineligibleShippingMethodError,
        (entity, value) => entity.copyWith(
          ineligibleShippingMethodError: value as IneligibleShippingMethodError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SetOrderShippingMethodResultIneligibleShippingMethodError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    SetOrderShippingMethodResultIneligibleShippingMethodError
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingMethodResultIneligibleShippingMethodError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SetOrderShippingMethodResultIneligibleShippingMethodError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SetOrderShippingMethodResultIneligibleShippingMethodError,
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

/// The reflection-free value descriptor for [SetOrderShippingMethodResultNoActiveOrderError] (arrrrny/zorphy#1167).
final class _SetOrderShippingMethodResultNoActiveOrderErrorDescriptor
    implements
        ZorphyValueDescriptor<SetOrderShippingMethodResultNoActiveOrderError> {
  const _SetOrderShippingMethodResultNoActiveOrderErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SetOrderShippingMethodResultNoActiveOrderError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SetOrderShippingMethodResultNoActiveOrderError,
      Object?
    >(
      'noActiveOrderError',
      (entity) => entity.noActiveOrderError,
      (entity, value) =>
          entity.copyWith(noActiveOrderError: value as NoActiveOrderError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderShippingMethodResultNoActiveOrderError.noActiveOrderErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingMethodResultNoActiveOrderError.noActiveOrderErrorPointer,
  ];

  String get typeName {
    return 'SetOrderShippingMethodResultNoActiveOrderError';
  }

  List<
    ZorphyDescriptorField<
      SetOrderShippingMethodResultNoActiveOrderError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SetOrderShippingMethodResultNoActiveOrderError,
        Object?
      >(
        'noActiveOrderError',
        (entity) => entity.noActiveOrderError,
        (entity, value) =>
            entity.copyWith(noActiveOrderError: value as NoActiveOrderError),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SetOrderShippingMethodResultNoActiveOrderError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingMethodResultNoActiveOrderError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingMethodResultNoActiveOrderError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SetOrderShippingMethodResultNoActiveOrderError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SetOrderShippingMethodResultNoActiveOrderError,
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

/// The reflection-free value descriptor for [SetOrderShippingMethodResultOrder] (arrrrny/zorphy#1167).
final class _SetOrderShippingMethodResultOrderDescriptor
    implements ZorphyValueDescriptor<SetOrderShippingMethodResultOrder> {
  const _SetOrderShippingMethodResultOrderDescriptor._();

  static final List<
    ZorphyDescriptorField<SetOrderShippingMethodResultOrder, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetOrderShippingMethodResultOrder, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetOrderShippingMethodResultOrder.orderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingMethodResultOrder.orderPointer,
  ];

  String get typeName {
    return 'SetOrderShippingMethodResultOrder';
  }

  List<ZorphyDescriptorField<SetOrderShippingMethodResultOrder, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SetOrderShippingMethodResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(SetOrderShippingMethodResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingMethodResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingMethodResultOrder.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderShippingMethodResultOrder, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderShippingMethodResultOrder, Object?>?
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

/// The reflection-free value descriptor for [SetOrderShippingMethodResultOrderModificationError] (arrrrny/zorphy#1167).
final class _SetOrderShippingMethodResultOrderModificationErrorDescriptor
    implements
        ZorphyValueDescriptor<
          SetOrderShippingMethodResultOrderModificationError
        > {
  const _SetOrderShippingMethodResultOrderModificationErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SetOrderShippingMethodResultOrderModificationError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SetOrderShippingMethodResultOrderModificationError,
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
    SetOrderShippingMethodResultOrderModificationError
        .orderModificationErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetOrderShippingMethodResultOrderModificationError
        .orderModificationErrorPointer,
  ];

  String get typeName {
    return 'SetOrderShippingMethodResultOrderModificationError';
  }

  List<
    ZorphyDescriptorField<
      SetOrderShippingMethodResultOrderModificationError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SetOrderShippingMethodResultOrderModificationError,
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
    SetOrderShippingMethodResultOrderModificationError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingMethodResultOrderModificationError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingMethodResultOrderModificationError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SetOrderShippingMethodResultOrderModificationError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SetOrderShippingMethodResultOrderModificationError,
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

/// The reflection-free value descriptor for [SetOrderShippingMethodResult] (arrrrny/zorphy#1167).
final class _SetOrderShippingMethodResultDescriptor
    implements ZorphyValueDescriptor<SetOrderShippingMethodResult> {
  const _SetOrderShippingMethodResultDescriptor._();

  static final List<
    ZorphyDescriptorField<SetOrderShippingMethodResult, Object?>
  >
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'SetOrderShippingMethodResult';
  }

  List<ZorphyDescriptorField<SetOrderShippingMethodResult, Object?>>
  get fields {
    return [];
  }

  Map<String, Object?> toWire(SetOrderShippingMethodResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetOrderShippingMethodResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetOrderShippingMethodResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetOrderShippingMethodResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetOrderShippingMethodResult, Object?>?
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

extension SetOrderShippingMethodResultWhenE on SetOrderShippingMethodResult {
  T when<T>({
    required T Function(
      SetOrderShippingMethodResultIneligibleShippingMethodError,
    )
    setOrderShippingMethodResultIneligibleShippingMethodError,
    required T Function(SetOrderShippingMethodResultNoActiveOrderError)
    setOrderShippingMethodResultNoActiveOrderError,
    required T Function(SetOrderShippingMethodResultOrder)
    setOrderShippingMethodResultOrder,
    required T Function(SetOrderShippingMethodResultOrderModificationError)
    setOrderShippingMethodResultOrderModificationError,
  }) {
    return switch (this) {
      SetOrderShippingMethodResultIneligibleShippingMethodError value =>
        setOrderShippingMethodResultIneligibleShippingMethodError(value),
      SetOrderShippingMethodResultNoActiveOrderError value =>
        setOrderShippingMethodResultNoActiveOrderError(value),
      SetOrderShippingMethodResultOrder value =>
        setOrderShippingMethodResultOrder(value),
      SetOrderShippingMethodResultOrderModificationError value =>
        setOrderShippingMethodResultOrderModificationError(value),
    };
  }

  T maybeWhen<T>({
    T Function(SetOrderShippingMethodResultIneligibleShippingMethodError)?
    setOrderShippingMethodResultIneligibleShippingMethodError,
    T Function(SetOrderShippingMethodResultNoActiveOrderError)?
    setOrderShippingMethodResultNoActiveOrderError,
    T Function(SetOrderShippingMethodResultOrder)?
    setOrderShippingMethodResultOrder,
    T Function(SetOrderShippingMethodResultOrderModificationError)?
    setOrderShippingMethodResultOrderModificationError,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is SetOrderShippingMethodResultIneligibleShippingMethodError) {
      final callback =
          setOrderShippingMethodResultIneligibleShippingMethodError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SetOrderShippingMethodResultNoActiveOrderError) {
      final callback = setOrderShippingMethodResultNoActiveOrderError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SetOrderShippingMethodResultOrder) {
      final callback = setOrderShippingMethodResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SetOrderShippingMethodResultOrderModificationError) {
      final callback = setOrderShippingMethodResultOrderModificationError;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension SetOrderShippingMethodResultIneligibleShippingMethodErrorMorphing
    on SetOrderShippingMethodResultIneligibleShippingMethodError {
  SetOrderShippingMethodResultNoActiveOrderError
  changeToSetOrderShippingMethodResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return SetOrderShippingMethodResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  SetOrderShippingMethodResultOrder changeToSetOrderShippingMethodResultOrder({
    required Order order,
  }) {
    return SetOrderShippingMethodResultOrder.fromTrusted(order: order);
  }

  SetOrderShippingMethodResultOrderModificationError
  changeToSetOrderShippingMethodResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return SetOrderShippingMethodResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension SetOrderShippingMethodResultNoActiveOrderErrorMorphing
    on SetOrderShippingMethodResultNoActiveOrderError {
  SetOrderShippingMethodResultIneligibleShippingMethodError
  changeToSetOrderShippingMethodResultIneligibleShippingMethodError({
    required IneligibleShippingMethodError ineligibleShippingMethodError,
  }) {
    return SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted(
      ineligibleShippingMethodError: ineligibleShippingMethodError,
    );
  }

  SetOrderShippingMethodResultOrder changeToSetOrderShippingMethodResultOrder({
    required Order order,
  }) {
    return SetOrderShippingMethodResultOrder.fromTrusted(order: order);
  }

  SetOrderShippingMethodResultOrderModificationError
  changeToSetOrderShippingMethodResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return SetOrderShippingMethodResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension SetOrderShippingMethodResultOrderMorphing
    on SetOrderShippingMethodResultOrder {
  SetOrderShippingMethodResultIneligibleShippingMethodError
  changeToSetOrderShippingMethodResultIneligibleShippingMethodError({
    required IneligibleShippingMethodError ineligibleShippingMethodError,
  }) {
    return SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted(
      ineligibleShippingMethodError: ineligibleShippingMethodError,
    );
  }

  SetOrderShippingMethodResultNoActiveOrderError
  changeToSetOrderShippingMethodResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return SetOrderShippingMethodResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  SetOrderShippingMethodResultOrderModificationError
  changeToSetOrderShippingMethodResultOrderModificationError({
    required OrderModificationError orderModificationError,
  }) {
    return SetOrderShippingMethodResultOrderModificationError.fromTrusted(
      orderModificationError: orderModificationError,
    );
  }
}

extension SetOrderShippingMethodResultOrderModificationErrorMorphing
    on SetOrderShippingMethodResultOrderModificationError {
  SetOrderShippingMethodResultIneligibleShippingMethodError
  changeToSetOrderShippingMethodResultIneligibleShippingMethodError({
    required IneligibleShippingMethodError ineligibleShippingMethodError,
  }) {
    return SetOrderShippingMethodResultIneligibleShippingMethodError.fromTrusted(
      ineligibleShippingMethodError: ineligibleShippingMethodError,
    );
  }

  SetOrderShippingMethodResultNoActiveOrderError
  changeToSetOrderShippingMethodResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return SetOrderShippingMethodResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  SetOrderShippingMethodResultOrder changeToSetOrderShippingMethodResultOrder({
    required Order order,
  }) {
    return SetOrderShippingMethodResultOrder.fromTrusted(order: order);
  }
}

final class SetOrderShippingMethodResultWireCodecs {
  SetOrderShippingMethodResultWireCodecs._();

  static final ZorphyWireCodecTable<SetOrderShippingMethodResult>
  table = ZorphyWireCodecTable<SetOrderShippingMethodResult>(<
    ZorphyWireCodecEntry<SetOrderShippingMethodResult>
  >[
    ZorphyWireCodecEntry<SetOrderShippingMethodResult>(
      typeName:
          'set_order_shipping_method_result_ineligible_shipping_method_error',
      matches: (Object? value) =>
          value is SetOrderShippingMethodResultIneligibleShippingMethodError,
      encode: (SetOrderShippingMethodResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetOrderShippingMethodResultIneligibleShippingMethodError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetOrderShippingMethodResultIneligibleShippingMethodError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<SetOrderShippingMethodResult>(
      typeName: 'set_order_shipping_method_result_no_active_order_error',
      matches: (Object? value) =>
          value is SetOrderShippingMethodResultNoActiveOrderError,
      encode: (SetOrderShippingMethodResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetOrderShippingMethodResultNoActiveOrderError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetOrderShippingMethodResultNoActiveOrderError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<SetOrderShippingMethodResult>(
      typeName: 'set_order_shipping_method_result_order',
      matches: (Object? value) => value is SetOrderShippingMethodResultOrder,
      encode: (SetOrderShippingMethodResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetOrderShippingMethodResultOrder.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetOrderShippingMethodResultOrder.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<SetOrderShippingMethodResult>(
      typeName: 'set_order_shipping_method_result_order_modification_error',
      matches: (Object? value) =>
          value is SetOrderShippingMethodResultOrderModificationError,
      encode: (SetOrderShippingMethodResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetOrderShippingMethodResultOrderModificationError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetOrderShippingMethodResultOrderModificationError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
