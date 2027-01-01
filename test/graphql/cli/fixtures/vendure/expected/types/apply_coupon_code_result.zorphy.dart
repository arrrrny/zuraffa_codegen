// dart format width=80
part of 'apply_coupon_code_result.dart';

// ignore_for_file: type=lint
sealed class ApplyCouponCodeResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        ApplyCouponCodeResultGraphqlWire {
  const ApplyCouponCodeResult();

  static const ZorphyValueDescriptor<ApplyCouponCodeResult> descriptor =
      _ApplyCouponCodeResultDescriptor._();

  static const String couponCodeExpiredErrorPointer = '/couponCodeExpiredError';

  static const String couponCodeInvalidErrorPointer = '/couponCodeInvalidError';

  static const String couponCodeLimitErrorPointer = '/couponCodeLimitError';

  static const String orderPointer = '/order';

  static ZorphyBoundaryResult<ApplyCouponCodeResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'apply_coupon_code_result_coupon_code_expired_error':
          return ApplyCouponCodeResultCouponCodeExpiredError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ApplyCouponCodeResult>>(
            (value) => BoundaryOk<ApplyCouponCodeResult>(value),
            (error) => BoundaryErr<ApplyCouponCodeResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'apply_coupon_code_result_coupon_code_invalid_error':
          return ApplyCouponCodeResultCouponCodeInvalidError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ApplyCouponCodeResult>>(
            (value) => BoundaryOk<ApplyCouponCodeResult>(value),
            (error) => BoundaryErr<ApplyCouponCodeResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'apply_coupon_code_result_coupon_code_limit_error':
          return ApplyCouponCodeResultCouponCodeLimitError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ApplyCouponCodeResult>>(
            (value) => BoundaryOk<ApplyCouponCodeResult>(value),
            (error) => BoundaryErr<ApplyCouponCodeResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'apply_coupon_code_result_order':
          return ApplyCouponCodeResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ApplyCouponCodeResult>>(
            (value) => BoundaryOk<ApplyCouponCodeResult>(value),
            (error) => BoundaryErr<ApplyCouponCodeResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<ApplyCouponCodeResult>(
      targetType: 'ApplyCouponCodeResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: apply_coupon_code_result_coupon_code_expired_error, apply_coupon_code_result_coupon_code_invalid_error, apply_coupon_code_result_coupon_code_limit_error, apply_coupon_code_result_order)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<ApplyCouponCodeResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return ApplyCouponCodeResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyCouponCodeResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyCouponCodeResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      couponCodeExpiredErrorPointer =>
        ZorphyLens<ApplyCouponCodeResult, Object?>(
          path: couponCodeExpiredErrorPointer,
          get: (root) => switch (root) {
            ApplyCouponCodeResultCouponCodeExpiredError _node =>
              _node.couponCodeExpiredError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            ApplyCouponCodeResultCouponCodeExpiredError _node => _node.copyWith(
              couponCodeExpiredError: value as CouponCodeExpiredError,
            ),
            _ => root,
          },
        ),
      couponCodeInvalidErrorPointer =>
        ZorphyLens<ApplyCouponCodeResult, Object?>(
          path: couponCodeInvalidErrorPointer,
          get: (root) => switch (root) {
            ApplyCouponCodeResultCouponCodeInvalidError _node =>
              _node.couponCodeInvalidError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            ApplyCouponCodeResultCouponCodeInvalidError _node => _node.copyWith(
              couponCodeInvalidError: value as CouponCodeInvalidError,
            ),
            _ => root,
          },
        ),
      couponCodeLimitErrorPointer => ZorphyLens<ApplyCouponCodeResult, Object?>(
        path: couponCodeLimitErrorPointer,
        get: (root) => switch (root) {
          ApplyCouponCodeResultCouponCodeLimitError _node =>
            _node.couponCodeLimitError,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ApplyCouponCodeResultCouponCodeLimitError _node => _node.copyWith(
            couponCodeLimitError: value as CouponCodeLimitError,
          ),
          _ => root,
        },
      ),
      orderPointer => ZorphyLens<ApplyCouponCodeResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          ApplyCouponCodeResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ApplyCouponCodeResultOrder _node => _node.copyWith(
            order: value as Order,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class ApplyCouponCodeResultCouponCodeExpiredError
    extends ApplyCouponCodeResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted({
    required this.couponCodeExpiredError,
  });

  final CouponCodeExpiredError couponCodeExpiredError;

  static const ApplyCouponCodeResultCouponCodeExpiredErrorLenses lenses =
      ApplyCouponCodeResultCouponCodeExpiredErrorLenses();

  static const ZorphyValueDescriptor<
    ApplyCouponCodeResultCouponCodeExpiredError
  >
  descriptor = _ApplyCouponCodeResultCouponCodeExpiredErrorDescriptor._();

  static const String couponCodeExpiredErrorPointer = '/couponCodeExpiredError';

  ApplyCouponCodeResultCouponCodeExpiredErrorCopyWith get copyWith =>
      _ApplyCouponCodeResultCouponCodeExpiredErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApplyCouponCodeResultCouponCodeExpiredError &&
        this.couponCodeExpiredError == other.couponCodeExpiredError;
  }

  @override
  int get hashCode => Object.hashAll([couponCodeExpiredError]);

  @override
  String toString() =>
      'ApplyCouponCodeResultCouponCodeExpiredError(couponCodeExpiredError: ${couponCodeExpiredError})';

  static ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeExpiredError>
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
      return BoundaryErr<ApplyCouponCodeResultCouponCodeExpiredError>(
        targetType: 'ApplyCouponCodeResultCouponCodeExpiredError',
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
        if (!<String>{'couponCodeExpiredError', 'kind'}.contains(key)) {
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
    final Object? raw_couponCodeExpiredError = rawMap['couponCodeExpiredError'];
    CouponCodeExpiredError? _couponCodeExpiredError;
    final map_couponCodeExpiredError = _boundaryObject(
      raw_couponCodeExpiredError,
      couponCodeExpiredErrorPointer,
      violations,
    );
    if (map_couponCodeExpiredError != null) {
      CouponCodeExpiredError.fromWire(
        map_couponCodeExpiredError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _couponCodeExpiredError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, couponCodeExpiredErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ApplyCouponCodeResultCouponCodeExpiredError>(
        targetType: 'ApplyCouponCodeResultCouponCodeExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<ApplyCouponCodeResultCouponCodeExpiredError>(
      ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted(
        couponCodeExpiredError: _couponCodeExpiredError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ApplyCouponCodeResultCouponCodeExpiredError',
      );
    }
    final map = <String, Object?>{
      'kind': 'apply_coupon_code_result_coupon_code_expired_error',
    };
    map['couponCodeExpiredError'] = this.couponCodeExpiredError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeExpiredError>
  fromJson(Map<String, dynamic> json) {
    return ApplyCouponCodeResultCouponCodeExpiredError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyCouponCodeResultCouponCodeExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyCouponCodeResultCouponCodeExpiredError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      couponCodeExpiredErrorPointer =>
        ZorphyLens<ApplyCouponCodeResultCouponCodeExpiredError, Object?>(
          path: couponCodeExpiredErrorPointer,
          get: (root) => root.couponCodeExpiredError,
          set: (root, value) => root.copyWith(
            couponCodeExpiredError: value as CouponCodeExpiredError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class ApplyCouponCodeResultCouponCodeExpiredErrorCopyWith {
  ApplyCouponCodeResultCouponCodeExpiredError call({
    CouponCodeExpiredError? couponCodeExpiredError,
  });
}

final class _ApplyCouponCodeResultCouponCodeExpiredErrorCopyWith
    implements ApplyCouponCodeResultCouponCodeExpiredErrorCopyWith {
  const _ApplyCouponCodeResultCouponCodeExpiredErrorCopyWith(this._value);

  final ApplyCouponCodeResultCouponCodeExpiredError _value;

  @override
  ApplyCouponCodeResultCouponCodeExpiredError call({
    Object? couponCodeExpiredError,
  }) {
    _value;
    return ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted(
      couponCodeExpiredError: couponCodeExpiredError == null
          ? _value.couponCodeExpiredError
          : couponCodeExpiredError as CouponCodeExpiredError,
    );
  }
}

final class ApplyCouponCodeResultCouponCodeInvalidError
    extends ApplyCouponCodeResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted({
    required this.couponCodeInvalidError,
  });

  final CouponCodeInvalidError couponCodeInvalidError;

  static const ApplyCouponCodeResultCouponCodeInvalidErrorLenses lenses =
      ApplyCouponCodeResultCouponCodeInvalidErrorLenses();

  static const ZorphyValueDescriptor<
    ApplyCouponCodeResultCouponCodeInvalidError
  >
  descriptor = _ApplyCouponCodeResultCouponCodeInvalidErrorDescriptor._();

  static const String couponCodeInvalidErrorPointer = '/couponCodeInvalidError';

  ApplyCouponCodeResultCouponCodeInvalidErrorCopyWith get copyWith =>
      _ApplyCouponCodeResultCouponCodeInvalidErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApplyCouponCodeResultCouponCodeInvalidError &&
        this.couponCodeInvalidError == other.couponCodeInvalidError;
  }

  @override
  int get hashCode => Object.hashAll([couponCodeInvalidError]);

  @override
  String toString() =>
      'ApplyCouponCodeResultCouponCodeInvalidError(couponCodeInvalidError: ${couponCodeInvalidError})';

  static ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeInvalidError>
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
      return BoundaryErr<ApplyCouponCodeResultCouponCodeInvalidError>(
        targetType: 'ApplyCouponCodeResultCouponCodeInvalidError',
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
        if (!<String>{'couponCodeInvalidError', 'kind'}.contains(key)) {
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
    final Object? raw_couponCodeInvalidError = rawMap['couponCodeInvalidError'];
    CouponCodeInvalidError? _couponCodeInvalidError;
    final map_couponCodeInvalidError = _boundaryObject(
      raw_couponCodeInvalidError,
      couponCodeInvalidErrorPointer,
      violations,
    );
    if (map_couponCodeInvalidError != null) {
      CouponCodeInvalidError.fromWire(
        map_couponCodeInvalidError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _couponCodeInvalidError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, couponCodeInvalidErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ApplyCouponCodeResultCouponCodeInvalidError>(
        targetType: 'ApplyCouponCodeResultCouponCodeInvalidError',
        violations: violations,
      );
    }
    return BoundaryOk<ApplyCouponCodeResultCouponCodeInvalidError>(
      ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted(
        couponCodeInvalidError: _couponCodeInvalidError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ApplyCouponCodeResultCouponCodeInvalidError',
      );
    }
    final map = <String, Object?>{
      'kind': 'apply_coupon_code_result_coupon_code_invalid_error',
    };
    map['couponCodeInvalidError'] = this.couponCodeInvalidError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeInvalidError>
  fromJson(Map<String, dynamic> json) {
    return ApplyCouponCodeResultCouponCodeInvalidError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyCouponCodeResultCouponCodeInvalidError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyCouponCodeResultCouponCodeInvalidError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      couponCodeInvalidErrorPointer =>
        ZorphyLens<ApplyCouponCodeResultCouponCodeInvalidError, Object?>(
          path: couponCodeInvalidErrorPointer,
          get: (root) => root.couponCodeInvalidError,
          set: (root, value) => root.copyWith(
            couponCodeInvalidError: value as CouponCodeInvalidError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class ApplyCouponCodeResultCouponCodeInvalidErrorCopyWith {
  ApplyCouponCodeResultCouponCodeInvalidError call({
    CouponCodeInvalidError? couponCodeInvalidError,
  });
}

final class _ApplyCouponCodeResultCouponCodeInvalidErrorCopyWith
    implements ApplyCouponCodeResultCouponCodeInvalidErrorCopyWith {
  const _ApplyCouponCodeResultCouponCodeInvalidErrorCopyWith(this._value);

  final ApplyCouponCodeResultCouponCodeInvalidError _value;

  @override
  ApplyCouponCodeResultCouponCodeInvalidError call({
    Object? couponCodeInvalidError,
  }) {
    _value;
    return ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted(
      couponCodeInvalidError: couponCodeInvalidError == null
          ? _value.couponCodeInvalidError
          : couponCodeInvalidError as CouponCodeInvalidError,
    );
  }
}

final class ApplyCouponCodeResultCouponCodeLimitError
    extends ApplyCouponCodeResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ApplyCouponCodeResultCouponCodeLimitError.fromTrusted({
    required this.couponCodeLimitError,
  });

  final CouponCodeLimitError couponCodeLimitError;

  static const ApplyCouponCodeResultCouponCodeLimitErrorLenses lenses =
      ApplyCouponCodeResultCouponCodeLimitErrorLenses();

  static const ZorphyValueDescriptor<ApplyCouponCodeResultCouponCodeLimitError>
  descriptor = _ApplyCouponCodeResultCouponCodeLimitErrorDescriptor._();

  static const String couponCodeLimitErrorPointer = '/couponCodeLimitError';

  ApplyCouponCodeResultCouponCodeLimitErrorCopyWith get copyWith =>
      _ApplyCouponCodeResultCouponCodeLimitErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApplyCouponCodeResultCouponCodeLimitError &&
        this.couponCodeLimitError == other.couponCodeLimitError;
  }

  @override
  int get hashCode => Object.hashAll([couponCodeLimitError]);

  @override
  String toString() =>
      'ApplyCouponCodeResultCouponCodeLimitError(couponCodeLimitError: ${couponCodeLimitError})';

  static ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeLimitError>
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
      return BoundaryErr<ApplyCouponCodeResultCouponCodeLimitError>(
        targetType: 'ApplyCouponCodeResultCouponCodeLimitError',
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
        if (!<String>{'couponCodeLimitError', 'kind'}.contains(key)) {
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
    final Object? raw_couponCodeLimitError = rawMap['couponCodeLimitError'];
    CouponCodeLimitError? _couponCodeLimitError;
    final map_couponCodeLimitError = _boundaryObject(
      raw_couponCodeLimitError,
      couponCodeLimitErrorPointer,
      violations,
    );
    if (map_couponCodeLimitError != null) {
      CouponCodeLimitError.fromWire(
        map_couponCodeLimitError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _couponCodeLimitError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, couponCodeLimitErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ApplyCouponCodeResultCouponCodeLimitError>(
        targetType: 'ApplyCouponCodeResultCouponCodeLimitError',
        violations: violations,
      );
    }
    return BoundaryOk<ApplyCouponCodeResultCouponCodeLimitError>(
      ApplyCouponCodeResultCouponCodeLimitError.fromTrusted(
        couponCodeLimitError: _couponCodeLimitError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ApplyCouponCodeResultCouponCodeLimitError',
      );
    }
    final map = <String, Object?>{
      'kind': 'apply_coupon_code_result_coupon_code_limit_error',
    };
    map['couponCodeLimitError'] = this.couponCodeLimitError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeLimitError>
  fromJson(Map<String, dynamic> json) {
    return ApplyCouponCodeResultCouponCodeLimitError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyCouponCodeResultCouponCodeLimitError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyCouponCodeResultCouponCodeLimitError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      couponCodeLimitErrorPointer =>
        ZorphyLens<ApplyCouponCodeResultCouponCodeLimitError, Object?>(
          path: couponCodeLimitErrorPointer,
          get: (root) => root.couponCodeLimitError,
          set: (root, value) => root.copyWith(
            couponCodeLimitError: value as CouponCodeLimitError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class ApplyCouponCodeResultCouponCodeLimitErrorCopyWith {
  ApplyCouponCodeResultCouponCodeLimitError call({
    CouponCodeLimitError? couponCodeLimitError,
  });
}

final class _ApplyCouponCodeResultCouponCodeLimitErrorCopyWith
    implements ApplyCouponCodeResultCouponCodeLimitErrorCopyWith {
  const _ApplyCouponCodeResultCouponCodeLimitErrorCopyWith(this._value);

  final ApplyCouponCodeResultCouponCodeLimitError _value;

  @override
  ApplyCouponCodeResultCouponCodeLimitError call({
    Object? couponCodeLimitError,
  }) {
    _value;
    return ApplyCouponCodeResultCouponCodeLimitError.fromTrusted(
      couponCodeLimitError: couponCodeLimitError == null
          ? _value.couponCodeLimitError
          : couponCodeLimitError as CouponCodeLimitError,
    );
  }
}

final class ApplyCouponCodeResultOrder extends ApplyCouponCodeResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ApplyCouponCodeResultOrder.fromTrusted({required this.order});

  final Order order;

  static const ApplyCouponCodeResultOrderLenses lenses =
      ApplyCouponCodeResultOrderLenses();

  static const ZorphyValueDescriptor<ApplyCouponCodeResultOrder> descriptor =
      _ApplyCouponCodeResultOrderDescriptor._();

  static const String orderPointer = '/order';

  ApplyCouponCodeResultOrderCopyWith get copyWith =>
      _ApplyCouponCodeResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApplyCouponCodeResultOrder && this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'ApplyCouponCodeResultOrder(order: ${order})';

  static ZorphyBoundaryResult<ApplyCouponCodeResultOrder> fromWire(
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
      return BoundaryErr<ApplyCouponCodeResultOrder>(
        targetType: 'ApplyCouponCodeResultOrder',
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
      return BoundaryErr<ApplyCouponCodeResultOrder>(
        targetType: 'ApplyCouponCodeResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<ApplyCouponCodeResultOrder>(
      ApplyCouponCodeResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ApplyCouponCodeResultOrder',
      );
    }
    final map = <String, Object?>{'kind': 'apply_coupon_code_result_order'};
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<ApplyCouponCodeResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return ApplyCouponCodeResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ApplyCouponCodeResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ApplyCouponCodeResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<ApplyCouponCodeResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class ApplyCouponCodeResultOrderCopyWith {
  ApplyCouponCodeResultOrder call({Order? order});
}

final class _ApplyCouponCodeResultOrderCopyWith
    implements ApplyCouponCodeResultOrderCopyWith {
  const _ApplyCouponCodeResultOrderCopyWith(this._value);

  final ApplyCouponCodeResultOrder _value;

  @override
  ApplyCouponCodeResultOrder call({Object? order}) {
    _value;
    return ApplyCouponCodeResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

class ApplyCouponCodeResultMockData {
  ApplyCouponCodeResultMockData._();

  static ApplyCouponCodeResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 4) {
      0 => ApplyCouponCodeResultCouponCodeExpiredErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => ApplyCouponCodeResultCouponCodeInvalidErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => ApplyCouponCodeResultCouponCodeLimitErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => ApplyCouponCodeResultOrderMockData.single(seed: seed, depth: depth),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static ApplyCouponCodeResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyCouponCodeResult> list({int count = 10}) {
    return List<ApplyCouponCodeResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ApplyCouponCodeResultWireFixtures {
  ApplyCouponCodeResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ApplyCouponCodeResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('couponCodeExpiredError'));
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('couponCodeInvalidError'));
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('couponCodeLimitError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('order'));
    return maps;
  }
}

class ApplyCouponCodeResultCouponCodeExpiredErrorMockData {
  ApplyCouponCodeResultCouponCodeExpiredErrorMockData._();

  static ApplyCouponCodeResultCouponCodeExpiredError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ApplyCouponCodeResultCouponCodeExpiredErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted(
      couponCodeExpiredError: CouponCodeExpiredErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ApplyCouponCodeResultCouponCodeExpiredError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyCouponCodeResultCouponCodeExpiredError> list({
    int count = 10,
  }) {
    return List<ApplyCouponCodeResultCouponCodeExpiredError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ApplyCouponCodeResultCouponCodeExpiredErrorWireFixtures {
  ApplyCouponCodeResultCouponCodeExpiredErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ApplyCouponCodeResultCouponCodeExpiredErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('couponCodeExpiredError'));
    return maps;
  }
}

class ApplyCouponCodeResultCouponCodeInvalidErrorMockData {
  ApplyCouponCodeResultCouponCodeInvalidErrorMockData._();

  static ApplyCouponCodeResultCouponCodeInvalidError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ApplyCouponCodeResultCouponCodeInvalidErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted(
      couponCodeInvalidError: CouponCodeInvalidErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ApplyCouponCodeResultCouponCodeInvalidError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyCouponCodeResultCouponCodeInvalidError> list({
    int count = 10,
  }) {
    return List<ApplyCouponCodeResultCouponCodeInvalidError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ApplyCouponCodeResultCouponCodeInvalidErrorWireFixtures {
  ApplyCouponCodeResultCouponCodeInvalidErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ApplyCouponCodeResultCouponCodeInvalidErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('couponCodeInvalidError'));
    return maps;
  }
}

class ApplyCouponCodeResultCouponCodeLimitErrorMockData {
  ApplyCouponCodeResultCouponCodeLimitErrorMockData._();

  static ApplyCouponCodeResultCouponCodeLimitError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'ApplyCouponCodeResultCouponCodeLimitErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ApplyCouponCodeResultCouponCodeLimitError.fromTrusted(
      couponCodeLimitError: CouponCodeLimitErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ApplyCouponCodeResultCouponCodeLimitError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyCouponCodeResultCouponCodeLimitError> list({
    int count = 10,
  }) {
    return List<ApplyCouponCodeResultCouponCodeLimitError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ApplyCouponCodeResultCouponCodeLimitErrorWireFixtures {
  ApplyCouponCodeResultCouponCodeLimitErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ApplyCouponCodeResultCouponCodeLimitErrorMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('couponCodeLimitError'));
    return maps;
  }
}

class ApplyCouponCodeResultOrderMockData {
  ApplyCouponCodeResultOrderMockData._();

  static ApplyCouponCodeResultOrder single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ApplyCouponCodeResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ApplyCouponCodeResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static ApplyCouponCodeResultOrder? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ApplyCouponCodeResultOrder> list({int count = 10}) {
    return List<ApplyCouponCodeResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ApplyCouponCodeResultOrderWireFixtures {
  ApplyCouponCodeResultOrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ApplyCouponCodeResultOrderMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('order'));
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

/// Typed lenses over [ApplyCouponCodeResultCouponCodeExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ApplyCouponCodeResultCouponCodeExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ApplyCouponCodeResultCouponCodeExpiredErrorLenses {
  const ApplyCouponCodeResultCouponCodeExpiredErrorLenses();

  ZorphyLens<
    ApplyCouponCodeResultCouponCodeExpiredError,
    CouponCodeExpiredError
  >
  get couponCodeExpiredError =>
      const ZorphyLens<
        ApplyCouponCodeResultCouponCodeExpiredError,
        CouponCodeExpiredError
      >(
        path: ApplyCouponCodeResultCouponCodeExpiredError
            .couponCodeExpiredErrorPointer,
        get: _getCouponCodeExpiredError,
        set: _setCouponCodeExpiredError,
      );

  static CouponCodeExpiredError _getCouponCodeExpiredError(
    ApplyCouponCodeResultCouponCodeExpiredError root,
  ) => root.couponCodeExpiredError;

  static ApplyCouponCodeResultCouponCodeExpiredError _setCouponCodeExpiredError(
    ApplyCouponCodeResultCouponCodeExpiredError root,
    CouponCodeExpiredError value,
  ) => root.copyWith(couponCodeExpiredError: value);
}

/// Typed lenses over [ApplyCouponCodeResultCouponCodeInvalidError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ApplyCouponCodeResultCouponCodeInvalidError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ApplyCouponCodeResultCouponCodeInvalidErrorLenses {
  const ApplyCouponCodeResultCouponCodeInvalidErrorLenses();

  ZorphyLens<
    ApplyCouponCodeResultCouponCodeInvalidError,
    CouponCodeInvalidError
  >
  get couponCodeInvalidError =>
      const ZorphyLens<
        ApplyCouponCodeResultCouponCodeInvalidError,
        CouponCodeInvalidError
      >(
        path: ApplyCouponCodeResultCouponCodeInvalidError
            .couponCodeInvalidErrorPointer,
        get: _getCouponCodeInvalidError,
        set: _setCouponCodeInvalidError,
      );

  static CouponCodeInvalidError _getCouponCodeInvalidError(
    ApplyCouponCodeResultCouponCodeInvalidError root,
  ) => root.couponCodeInvalidError;

  static ApplyCouponCodeResultCouponCodeInvalidError _setCouponCodeInvalidError(
    ApplyCouponCodeResultCouponCodeInvalidError root,
    CouponCodeInvalidError value,
  ) => root.copyWith(couponCodeInvalidError: value);
}

/// Typed lenses over [ApplyCouponCodeResultCouponCodeLimitError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ApplyCouponCodeResultCouponCodeLimitError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ApplyCouponCodeResultCouponCodeLimitErrorLenses {
  const ApplyCouponCodeResultCouponCodeLimitErrorLenses();

  ZorphyLens<ApplyCouponCodeResultCouponCodeLimitError, CouponCodeLimitError>
  get couponCodeLimitError =>
      const ZorphyLens<
        ApplyCouponCodeResultCouponCodeLimitError,
        CouponCodeLimitError
      >(
        path: ApplyCouponCodeResultCouponCodeLimitError
            .couponCodeLimitErrorPointer,
        get: _getCouponCodeLimitError,
        set: _setCouponCodeLimitError,
      );

  static CouponCodeLimitError _getCouponCodeLimitError(
    ApplyCouponCodeResultCouponCodeLimitError root,
  ) => root.couponCodeLimitError;

  static ApplyCouponCodeResultCouponCodeLimitError _setCouponCodeLimitError(
    ApplyCouponCodeResultCouponCodeLimitError root,
    CouponCodeLimitError value,
  ) => root.copyWith(couponCodeLimitError: value);
}

/// Typed lenses over [ApplyCouponCodeResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ApplyCouponCodeResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ApplyCouponCodeResultOrderLenses {
  const ApplyCouponCodeResultOrderLenses();

  ZorphyLens<ApplyCouponCodeResultOrder, Order> get order =>
      const ZorphyLens<ApplyCouponCodeResultOrder, Order>(
        path: ApplyCouponCodeResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(ApplyCouponCodeResultOrder root) => root.order;

  static ApplyCouponCodeResultOrder _setOrder(
    ApplyCouponCodeResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [ApplyCouponCodeResultCouponCodeExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ApplyCouponCodeResultCouponCodeExpiredErrorFields.all`.
abstract final class ApplyCouponCodeResultCouponCodeExpiredErrorFields {
  static const ZorphyField<
    ApplyCouponCodeResultCouponCodeExpiredError,
    CouponCodeExpiredError
  >
  couponCodeExpiredError =
      ZorphyField<
        ApplyCouponCodeResultCouponCodeExpiredError,
        CouponCodeExpiredError
      >(
        name: 'couponCodeExpiredError',
        jsonKey: 'couponCodeExpiredError',
        pointer: ApplyCouponCodeResultCouponCodeExpiredError
            .couponCodeExpiredErrorPointer,
        get: _getCouponCodeExpiredError,
        set: _setCouponCodeExpiredError,
      );

  static final List<
    ZorphyField<ApplyCouponCodeResultCouponCodeExpiredError, Object?>
  >
  all = List.unmodifiable([couponCodeExpiredError.asObject]);

  static CouponCodeExpiredError _getCouponCodeExpiredError(
    ApplyCouponCodeResultCouponCodeExpiredError root,
  ) => root.couponCodeExpiredError;

  static ApplyCouponCodeResultCouponCodeExpiredError _setCouponCodeExpiredError(
    ApplyCouponCodeResultCouponCodeExpiredError root,
    CouponCodeExpiredError value,
  ) => root.copyWith(couponCodeExpiredError: value);
}

/// Typed field descriptors over [ApplyCouponCodeResultCouponCodeInvalidError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ApplyCouponCodeResultCouponCodeInvalidErrorFields.all`.
abstract final class ApplyCouponCodeResultCouponCodeInvalidErrorFields {
  static const ZorphyField<
    ApplyCouponCodeResultCouponCodeInvalidError,
    CouponCodeInvalidError
  >
  couponCodeInvalidError =
      ZorphyField<
        ApplyCouponCodeResultCouponCodeInvalidError,
        CouponCodeInvalidError
      >(
        name: 'couponCodeInvalidError',
        jsonKey: 'couponCodeInvalidError',
        pointer: ApplyCouponCodeResultCouponCodeInvalidError
            .couponCodeInvalidErrorPointer,
        get: _getCouponCodeInvalidError,
        set: _setCouponCodeInvalidError,
      );

  static final List<
    ZorphyField<ApplyCouponCodeResultCouponCodeInvalidError, Object?>
  >
  all = List.unmodifiable([couponCodeInvalidError.asObject]);

  static CouponCodeInvalidError _getCouponCodeInvalidError(
    ApplyCouponCodeResultCouponCodeInvalidError root,
  ) => root.couponCodeInvalidError;

  static ApplyCouponCodeResultCouponCodeInvalidError _setCouponCodeInvalidError(
    ApplyCouponCodeResultCouponCodeInvalidError root,
    CouponCodeInvalidError value,
  ) => root.copyWith(couponCodeInvalidError: value);
}

/// Typed field descriptors over [ApplyCouponCodeResultCouponCodeLimitError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ApplyCouponCodeResultCouponCodeLimitErrorFields.all`.
abstract final class ApplyCouponCodeResultCouponCodeLimitErrorFields {
  static const ZorphyField<
    ApplyCouponCodeResultCouponCodeLimitError,
    CouponCodeLimitError
  >
  couponCodeLimitError =
      ZorphyField<
        ApplyCouponCodeResultCouponCodeLimitError,
        CouponCodeLimitError
      >(
        name: 'couponCodeLimitError',
        jsonKey: 'couponCodeLimitError',
        pointer: ApplyCouponCodeResultCouponCodeLimitError
            .couponCodeLimitErrorPointer,
        get: _getCouponCodeLimitError,
        set: _setCouponCodeLimitError,
      );

  static final List<
    ZorphyField<ApplyCouponCodeResultCouponCodeLimitError, Object?>
  >
  all = List.unmodifiable([couponCodeLimitError.asObject]);

  static CouponCodeLimitError _getCouponCodeLimitError(
    ApplyCouponCodeResultCouponCodeLimitError root,
  ) => root.couponCodeLimitError;

  static ApplyCouponCodeResultCouponCodeLimitError _setCouponCodeLimitError(
    ApplyCouponCodeResultCouponCodeLimitError root,
    CouponCodeLimitError value,
  ) => root.copyWith(couponCodeLimitError: value);
}

/// Typed field descriptors over [ApplyCouponCodeResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ApplyCouponCodeResultOrderFields.all`.
abstract final class ApplyCouponCodeResultOrderFields {
  static const ZorphyField<ApplyCouponCodeResultOrder, Order> order =
      ZorphyField<ApplyCouponCodeResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: ApplyCouponCodeResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<ApplyCouponCodeResultOrder, Object?>> all =
      List.unmodifiable([order.asObject]);

  static Order _getOrder(ApplyCouponCodeResultOrder root) => root.order;

  static ApplyCouponCodeResultOrder _setOrder(
    ApplyCouponCodeResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// The reflection-free value descriptor for [ApplyCouponCodeResultCouponCodeExpiredError] (arrrrny/zorphy#1167).
final class _ApplyCouponCodeResultCouponCodeExpiredErrorDescriptor
    implements
        ZorphyValueDescriptor<ApplyCouponCodeResultCouponCodeExpiredError> {
  const _ApplyCouponCodeResultCouponCodeExpiredErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeExpiredError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      ApplyCouponCodeResultCouponCodeExpiredError,
      Object?
    >(
      'couponCodeExpiredError',
      (entity) => entity.couponCodeExpiredError,
      (entity, value) => entity.copyWith(
        couponCodeExpiredError: value as CouponCodeExpiredError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ApplyCouponCodeResultCouponCodeExpiredError.couponCodeExpiredErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ApplyCouponCodeResultCouponCodeExpiredError.couponCodeExpiredErrorPointer,
  ];

  String get typeName {
    return 'ApplyCouponCodeResultCouponCodeExpiredError';
  }

  List<
    ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeExpiredError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        ApplyCouponCodeResultCouponCodeExpiredError,
        Object?
      >(
        'couponCodeExpiredError',
        (entity) => entity.couponCodeExpiredError,
        (entity, value) => entity.copyWith(
          couponCodeExpiredError: value as CouponCodeExpiredError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    ApplyCouponCodeResultCouponCodeExpiredError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeExpiredError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ApplyCouponCodeResultCouponCodeExpiredError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeExpiredError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    ApplyCouponCodeResultCouponCodeExpiredError,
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

/// The reflection-free value descriptor for [ApplyCouponCodeResultCouponCodeInvalidError] (arrrrny/zorphy#1167).
final class _ApplyCouponCodeResultCouponCodeInvalidErrorDescriptor
    implements
        ZorphyValueDescriptor<ApplyCouponCodeResultCouponCodeInvalidError> {
  const _ApplyCouponCodeResultCouponCodeInvalidErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeInvalidError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      ApplyCouponCodeResultCouponCodeInvalidError,
      Object?
    >(
      'couponCodeInvalidError',
      (entity) => entity.couponCodeInvalidError,
      (entity, value) => entity.copyWith(
        couponCodeInvalidError: value as CouponCodeInvalidError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ApplyCouponCodeResultCouponCodeInvalidError.couponCodeInvalidErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ApplyCouponCodeResultCouponCodeInvalidError.couponCodeInvalidErrorPointer,
  ];

  String get typeName {
    return 'ApplyCouponCodeResultCouponCodeInvalidError';
  }

  List<
    ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeInvalidError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        ApplyCouponCodeResultCouponCodeInvalidError,
        Object?
      >(
        'couponCodeInvalidError',
        (entity) => entity.couponCodeInvalidError,
        (entity, value) => entity.copyWith(
          couponCodeInvalidError: value as CouponCodeInvalidError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    ApplyCouponCodeResultCouponCodeInvalidError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeInvalidError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ApplyCouponCodeResultCouponCodeInvalidError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeInvalidError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    ApplyCouponCodeResultCouponCodeInvalidError,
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

/// The reflection-free value descriptor for [ApplyCouponCodeResultCouponCodeLimitError] (arrrrny/zorphy#1167).
final class _ApplyCouponCodeResultCouponCodeLimitErrorDescriptor
    implements
        ZorphyValueDescriptor<ApplyCouponCodeResultCouponCodeLimitError> {
  const _ApplyCouponCodeResultCouponCodeLimitErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeLimitError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeLimitError, Object?>(
      'couponCodeLimitError',
      (entity) => entity.couponCodeLimitError,
      (entity, value) =>
          entity.copyWith(couponCodeLimitError: value as CouponCodeLimitError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ApplyCouponCodeResultCouponCodeLimitError.couponCodeLimitErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ApplyCouponCodeResultCouponCodeLimitError.couponCodeLimitErrorPointer,
  ];

  String get typeName {
    return 'ApplyCouponCodeResultCouponCodeLimitError';
  }

  List<
    ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeLimitError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeLimitError, Object?>(
        'couponCodeLimitError',
        (entity) => entity.couponCodeLimitError,
        (entity, value) => entity.copyWith(
          couponCodeLimitError: value as CouponCodeLimitError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    ApplyCouponCodeResultCouponCodeLimitError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ApplyCouponCodeResultCouponCodeLimitError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ApplyCouponCodeResultCouponCodeLimitError.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ApplyCouponCodeResultCouponCodeLimitError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    ApplyCouponCodeResultCouponCodeLimitError,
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

/// The reflection-free value descriptor for [ApplyCouponCodeResultOrder] (arrrrny/zorphy#1167).
final class _ApplyCouponCodeResultOrderDescriptor
    implements ZorphyValueDescriptor<ApplyCouponCodeResultOrder> {
  const _ApplyCouponCodeResultOrderDescriptor._();

  static final List<ZorphyDescriptorField<ApplyCouponCodeResultOrder, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ApplyCouponCodeResultOrder, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ApplyCouponCodeResultOrder.orderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ApplyCouponCodeResultOrder.orderPointer,
  ];

  String get typeName {
    return 'ApplyCouponCodeResultOrder';
  }

  List<ZorphyDescriptorField<ApplyCouponCodeResultOrder, Object?>> get fields {
    return [
      ZorphyDescriptorField<ApplyCouponCodeResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(ApplyCouponCodeResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ApplyCouponCodeResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ApplyCouponCodeResultOrder.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ApplyCouponCodeResultOrder, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ApplyCouponCodeResultOrder, Object?>?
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

/// The reflection-free value descriptor for [ApplyCouponCodeResult] (arrrrny/zorphy#1167).
final class _ApplyCouponCodeResultDescriptor
    implements ZorphyValueDescriptor<ApplyCouponCodeResult> {
  const _ApplyCouponCodeResultDescriptor._();

  static final List<ZorphyDescriptorField<ApplyCouponCodeResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'ApplyCouponCodeResult';
  }

  List<ZorphyDescriptorField<ApplyCouponCodeResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(ApplyCouponCodeResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ApplyCouponCodeResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ApplyCouponCodeResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ApplyCouponCodeResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ApplyCouponCodeResult, Object?>?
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

extension ApplyCouponCodeResultWhenE on ApplyCouponCodeResult {
  T when<T>({
    required T Function(ApplyCouponCodeResultCouponCodeExpiredError)
    applyCouponCodeResultCouponCodeExpiredError,
    required T Function(ApplyCouponCodeResultCouponCodeInvalidError)
    applyCouponCodeResultCouponCodeInvalidError,
    required T Function(ApplyCouponCodeResultCouponCodeLimitError)
    applyCouponCodeResultCouponCodeLimitError,
    required T Function(ApplyCouponCodeResultOrder) applyCouponCodeResultOrder,
  }) {
    return switch (this) {
      ApplyCouponCodeResultCouponCodeExpiredError value =>
        applyCouponCodeResultCouponCodeExpiredError(value),
      ApplyCouponCodeResultCouponCodeInvalidError value =>
        applyCouponCodeResultCouponCodeInvalidError(value),
      ApplyCouponCodeResultCouponCodeLimitError value =>
        applyCouponCodeResultCouponCodeLimitError(value),
      ApplyCouponCodeResultOrder value => applyCouponCodeResultOrder(value),
    };
  }

  T maybeWhen<T>({
    T Function(ApplyCouponCodeResultCouponCodeExpiredError)?
    applyCouponCodeResultCouponCodeExpiredError,
    T Function(ApplyCouponCodeResultCouponCodeInvalidError)?
    applyCouponCodeResultCouponCodeInvalidError,
    T Function(ApplyCouponCodeResultCouponCodeLimitError)?
    applyCouponCodeResultCouponCodeLimitError,
    T Function(ApplyCouponCodeResultOrder)? applyCouponCodeResultOrder,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is ApplyCouponCodeResultCouponCodeExpiredError) {
      final callback = applyCouponCodeResultCouponCodeExpiredError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ApplyCouponCodeResultCouponCodeInvalidError) {
      final callback = applyCouponCodeResultCouponCodeInvalidError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ApplyCouponCodeResultCouponCodeLimitError) {
      final callback = applyCouponCodeResultCouponCodeLimitError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ApplyCouponCodeResultOrder) {
      final callback = applyCouponCodeResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension ApplyCouponCodeResultCouponCodeExpiredErrorMorphing
    on ApplyCouponCodeResultCouponCodeExpiredError {
  ApplyCouponCodeResultCouponCodeInvalidError
  changeToApplyCouponCodeResultCouponCodeInvalidError({
    required CouponCodeInvalidError couponCodeInvalidError,
  }) {
    return ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted(
      couponCodeInvalidError: couponCodeInvalidError,
    );
  }

  ApplyCouponCodeResultCouponCodeLimitError
  changeToApplyCouponCodeResultCouponCodeLimitError({
    required CouponCodeLimitError couponCodeLimitError,
  }) {
    return ApplyCouponCodeResultCouponCodeLimitError.fromTrusted(
      couponCodeLimitError: couponCodeLimitError,
    );
  }

  ApplyCouponCodeResultOrder changeToApplyCouponCodeResultOrder({
    required Order order,
  }) {
    return ApplyCouponCodeResultOrder.fromTrusted(order: order);
  }
}

extension ApplyCouponCodeResultCouponCodeInvalidErrorMorphing
    on ApplyCouponCodeResultCouponCodeInvalidError {
  ApplyCouponCodeResultCouponCodeExpiredError
  changeToApplyCouponCodeResultCouponCodeExpiredError({
    required CouponCodeExpiredError couponCodeExpiredError,
  }) {
    return ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted(
      couponCodeExpiredError: couponCodeExpiredError,
    );
  }

  ApplyCouponCodeResultCouponCodeLimitError
  changeToApplyCouponCodeResultCouponCodeLimitError({
    required CouponCodeLimitError couponCodeLimitError,
  }) {
    return ApplyCouponCodeResultCouponCodeLimitError.fromTrusted(
      couponCodeLimitError: couponCodeLimitError,
    );
  }

  ApplyCouponCodeResultOrder changeToApplyCouponCodeResultOrder({
    required Order order,
  }) {
    return ApplyCouponCodeResultOrder.fromTrusted(order: order);
  }
}

extension ApplyCouponCodeResultCouponCodeLimitErrorMorphing
    on ApplyCouponCodeResultCouponCodeLimitError {
  ApplyCouponCodeResultCouponCodeExpiredError
  changeToApplyCouponCodeResultCouponCodeExpiredError({
    required CouponCodeExpiredError couponCodeExpiredError,
  }) {
    return ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted(
      couponCodeExpiredError: couponCodeExpiredError,
    );
  }

  ApplyCouponCodeResultCouponCodeInvalidError
  changeToApplyCouponCodeResultCouponCodeInvalidError({
    required CouponCodeInvalidError couponCodeInvalidError,
  }) {
    return ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted(
      couponCodeInvalidError: couponCodeInvalidError,
    );
  }

  ApplyCouponCodeResultOrder changeToApplyCouponCodeResultOrder({
    required Order order,
  }) {
    return ApplyCouponCodeResultOrder.fromTrusted(order: order);
  }
}

extension ApplyCouponCodeResultOrderMorphing on ApplyCouponCodeResultOrder {
  ApplyCouponCodeResultCouponCodeExpiredError
  changeToApplyCouponCodeResultCouponCodeExpiredError({
    required CouponCodeExpiredError couponCodeExpiredError,
  }) {
    return ApplyCouponCodeResultCouponCodeExpiredError.fromTrusted(
      couponCodeExpiredError: couponCodeExpiredError,
    );
  }

  ApplyCouponCodeResultCouponCodeInvalidError
  changeToApplyCouponCodeResultCouponCodeInvalidError({
    required CouponCodeInvalidError couponCodeInvalidError,
  }) {
    return ApplyCouponCodeResultCouponCodeInvalidError.fromTrusted(
      couponCodeInvalidError: couponCodeInvalidError,
    );
  }

  ApplyCouponCodeResultCouponCodeLimitError
  changeToApplyCouponCodeResultCouponCodeLimitError({
    required CouponCodeLimitError couponCodeLimitError,
  }) {
    return ApplyCouponCodeResultCouponCodeLimitError.fromTrusted(
      couponCodeLimitError: couponCodeLimitError,
    );
  }
}

final class ApplyCouponCodeResultWireCodecs {
  ApplyCouponCodeResultWireCodecs._();

  static final ZorphyWireCodecTable<ApplyCouponCodeResult>
  table = ZorphyWireCodecTable<ApplyCouponCodeResult>(<
    ZorphyWireCodecEntry<ApplyCouponCodeResult>
  >[
    ZorphyWireCodecEntry<ApplyCouponCodeResult>(
      typeName: 'apply_coupon_code_result_coupon_code_expired_error',
      matches: (Object? value) =>
          value is ApplyCouponCodeResultCouponCodeExpiredError,
      encode: (ApplyCouponCodeResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ApplyCouponCodeResultCouponCodeExpiredError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ApplyCouponCodeResultCouponCodeExpiredError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ApplyCouponCodeResult>(
      typeName: 'apply_coupon_code_result_coupon_code_invalid_error',
      matches: (Object? value) =>
          value is ApplyCouponCodeResultCouponCodeInvalidError,
      encode: (ApplyCouponCodeResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ApplyCouponCodeResultCouponCodeInvalidError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ApplyCouponCodeResultCouponCodeInvalidError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ApplyCouponCodeResult>(
      typeName: 'apply_coupon_code_result_coupon_code_limit_error',
      matches: (Object? value) =>
          value is ApplyCouponCodeResultCouponCodeLimitError,
      encode: (ApplyCouponCodeResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ApplyCouponCodeResultCouponCodeLimitError.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ApplyCouponCodeResultCouponCodeLimitError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<ApplyCouponCodeResult>(
      typeName: 'apply_coupon_code_result_order',
      matches: (Object? value) => value is ApplyCouponCodeResultOrder,
      encode: (ApplyCouponCodeResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          ApplyCouponCodeResultOrder.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              ApplyCouponCodeResultOrder.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
