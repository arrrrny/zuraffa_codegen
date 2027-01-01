// dart format width=80
part of 'set_customer_for_order_result.dart';

// ignore_for_file: type=lint
sealed class SetCustomerForOrderResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        SetCustomerForOrderResultGraphqlWire {
  const SetCustomerForOrderResult();

  static const ZorphyValueDescriptor<SetCustomerForOrderResult> descriptor =
      _SetCustomerForOrderResultDescriptor._();

  static const String alreadyLoggedInErrorPointer = '/alreadyLoggedInError';

  static const String emailAddressConflictErrorPointer =
      '/emailAddressConflictError';

  static const String guestCheckoutErrorPointer = '/guestCheckoutError';

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  static const String orderPointer = '/order';

  static ZorphyBoundaryResult<SetCustomerForOrderResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'set_customer_for_order_result_already_logged_in_error':
          return SetCustomerForOrderResultAlreadyLoggedInError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetCustomerForOrderResult>>(
            (value) => BoundaryOk<SetCustomerForOrderResult>(value),
            (error) => BoundaryErr<SetCustomerForOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'set_customer_for_order_result_email_address_conflict_error':
          return SetCustomerForOrderResultEmailAddressConflictError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetCustomerForOrderResult>>(
            (value) => BoundaryOk<SetCustomerForOrderResult>(value),
            (error) => BoundaryErr<SetCustomerForOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'set_customer_for_order_result_guest_checkout_error':
          return SetCustomerForOrderResultGuestCheckoutError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetCustomerForOrderResult>>(
            (value) => BoundaryOk<SetCustomerForOrderResult>(value),
            (error) => BoundaryErr<SetCustomerForOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'set_customer_for_order_result_no_active_order_error':
          return SetCustomerForOrderResultNoActiveOrderError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetCustomerForOrderResult>>(
            (value) => BoundaryOk<SetCustomerForOrderResult>(value),
            (error) => BoundaryErr<SetCustomerForOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'set_customer_for_order_result_order':
          return SetCustomerForOrderResultOrder.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SetCustomerForOrderResult>>(
            (value) => BoundaryOk<SetCustomerForOrderResult>(value),
            (error) => BoundaryErr<SetCustomerForOrderResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<SetCustomerForOrderResult>(
      targetType: 'SetCustomerForOrderResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: set_customer_for_order_result_already_logged_in_error, set_customer_for_order_result_email_address_conflict_error, set_customer_for_order_result_guest_checkout_error, set_customer_for_order_result_no_active_order_error, set_customer_for_order_result_order)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<SetCustomerForOrderResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetCustomerForOrderResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetCustomerForOrderResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      alreadyLoggedInErrorPointer =>
        ZorphyLens<SetCustomerForOrderResult, Object?>(
          path: alreadyLoggedInErrorPointer,
          get: (root) => switch (root) {
            SetCustomerForOrderResultAlreadyLoggedInError _node =>
              _node.alreadyLoggedInError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            SetCustomerForOrderResultAlreadyLoggedInError _node =>
              _node.copyWith(
                alreadyLoggedInError: value as AlreadyLoggedInError,
              ),
            _ => root,
          },
        ),
      emailAddressConflictErrorPointer =>
        ZorphyLens<SetCustomerForOrderResult, Object?>(
          path: emailAddressConflictErrorPointer,
          get: (root) => switch (root) {
            SetCustomerForOrderResultEmailAddressConflictError _node =>
              _node.emailAddressConflictError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            SetCustomerForOrderResultEmailAddressConflictError _node =>
              _node.copyWith(
                emailAddressConflictError: value as EmailAddressConflictError,
              ),
            _ => root,
          },
        ),
      guestCheckoutErrorPointer =>
        ZorphyLens<SetCustomerForOrderResult, Object?>(
          path: guestCheckoutErrorPointer,
          get: (root) => switch (root) {
            SetCustomerForOrderResultGuestCheckoutError _node =>
              _node.guestCheckoutError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            SetCustomerForOrderResultGuestCheckoutError _node => _node.copyWith(
              guestCheckoutError: value as GuestCheckoutError,
            ),
            _ => root,
          },
        ),
      noActiveOrderErrorPointer =>
        ZorphyLens<SetCustomerForOrderResult, Object?>(
          path: noActiveOrderErrorPointer,
          get: (root) => switch (root) {
            SetCustomerForOrderResultNoActiveOrderError _node =>
              _node.noActiveOrderError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            SetCustomerForOrderResultNoActiveOrderError _node => _node.copyWith(
              noActiveOrderError: value as NoActiveOrderError,
            ),
            _ => root,
          },
        ),
      orderPointer => ZorphyLens<SetCustomerForOrderResult, Object?>(
        path: orderPointer,
        get: (root) => switch (root) {
          SetCustomerForOrderResultOrder _node => _node.order,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SetCustomerForOrderResultOrder _node => _node.copyWith(
            order: value as Order,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class SetCustomerForOrderResultAlreadyLoggedInError
    extends SetCustomerForOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted({
    required this.alreadyLoggedInError,
  });

  final AlreadyLoggedInError alreadyLoggedInError;

  static const SetCustomerForOrderResultAlreadyLoggedInErrorLenses lenses =
      SetCustomerForOrderResultAlreadyLoggedInErrorLenses();

  static const ZorphyValueDescriptor<
    SetCustomerForOrderResultAlreadyLoggedInError
  >
  descriptor = _SetCustomerForOrderResultAlreadyLoggedInErrorDescriptor._();

  static const String alreadyLoggedInErrorPointer = '/alreadyLoggedInError';

  SetCustomerForOrderResultAlreadyLoggedInErrorCopyWith get copyWith =>
      _SetCustomerForOrderResultAlreadyLoggedInErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetCustomerForOrderResultAlreadyLoggedInError &&
        this.alreadyLoggedInError == other.alreadyLoggedInError;
  }

  @override
  int get hashCode => Object.hashAll([alreadyLoggedInError]);

  @override
  String toString() =>
      'SetCustomerForOrderResultAlreadyLoggedInError(alreadyLoggedInError: ${alreadyLoggedInError})';

  static ZorphyBoundaryResult<SetCustomerForOrderResultAlreadyLoggedInError>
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
      return BoundaryErr<SetCustomerForOrderResultAlreadyLoggedInError>(
        targetType: 'SetCustomerForOrderResultAlreadyLoggedInError',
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
        if (!<String>{'alreadyLoggedInError', 'kind'}.contains(key)) {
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
    final Object? raw_alreadyLoggedInError = rawMap['alreadyLoggedInError'];
    AlreadyLoggedInError? _alreadyLoggedInError;
    final map_alreadyLoggedInError = _boundaryObject(
      raw_alreadyLoggedInError,
      alreadyLoggedInErrorPointer,
      violations,
    );
    if (map_alreadyLoggedInError != null) {
      AlreadyLoggedInError.fromWire(
        map_alreadyLoggedInError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _alreadyLoggedInError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, alreadyLoggedInErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetCustomerForOrderResultAlreadyLoggedInError>(
        targetType: 'SetCustomerForOrderResultAlreadyLoggedInError',
        violations: violations,
      );
    }
    return BoundaryOk<SetCustomerForOrderResultAlreadyLoggedInError>(
      SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
        alreadyLoggedInError: _alreadyLoggedInError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetCustomerForOrderResultAlreadyLoggedInError',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_customer_for_order_result_already_logged_in_error',
    };
    map['alreadyLoggedInError'] = this.alreadyLoggedInError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetCustomerForOrderResultAlreadyLoggedInError>
  fromJson(Map<String, dynamic> json) {
    return SetCustomerForOrderResultAlreadyLoggedInError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderResultAlreadyLoggedInError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetCustomerForOrderResultAlreadyLoggedInError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      alreadyLoggedInErrorPointer =>
        ZorphyLens<SetCustomerForOrderResultAlreadyLoggedInError, Object?>(
          path: alreadyLoggedInErrorPointer,
          get: (root) => root.alreadyLoggedInError,
          set: (root, value) => root.copyWith(
            alreadyLoggedInError: value as AlreadyLoggedInError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SetCustomerForOrderResultAlreadyLoggedInErrorCopyWith {
  SetCustomerForOrderResultAlreadyLoggedInError call({
    AlreadyLoggedInError? alreadyLoggedInError,
  });
}

final class _SetCustomerForOrderResultAlreadyLoggedInErrorCopyWith
    implements SetCustomerForOrderResultAlreadyLoggedInErrorCopyWith {
  const _SetCustomerForOrderResultAlreadyLoggedInErrorCopyWith(this._value);

  final SetCustomerForOrderResultAlreadyLoggedInError _value;

  @override
  SetCustomerForOrderResultAlreadyLoggedInError call({
    Object? alreadyLoggedInError,
  }) {
    _value;
    return SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
      alreadyLoggedInError: alreadyLoggedInError == null
          ? _value.alreadyLoggedInError
          : alreadyLoggedInError as AlreadyLoggedInError,
    );
  }
}

final class SetCustomerForOrderResultEmailAddressConflictError
    extends SetCustomerForOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetCustomerForOrderResultEmailAddressConflictError.fromTrusted({
    required this.emailAddressConflictError,
  });

  final EmailAddressConflictError emailAddressConflictError;

  static const SetCustomerForOrderResultEmailAddressConflictErrorLenses lenses =
      SetCustomerForOrderResultEmailAddressConflictErrorLenses();

  static const ZorphyValueDescriptor<
    SetCustomerForOrderResultEmailAddressConflictError
  >
  descriptor =
      _SetCustomerForOrderResultEmailAddressConflictErrorDescriptor._();

  static const String emailAddressConflictErrorPointer =
      '/emailAddressConflictError';

  SetCustomerForOrderResultEmailAddressConflictErrorCopyWith get copyWith =>
      _SetCustomerForOrderResultEmailAddressConflictErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetCustomerForOrderResultEmailAddressConflictError &&
        this.emailAddressConflictError == other.emailAddressConflictError;
  }

  @override
  int get hashCode => Object.hashAll([emailAddressConflictError]);

  @override
  String toString() =>
      'SetCustomerForOrderResultEmailAddressConflictError(emailAddressConflictError: ${emailAddressConflictError})';

  static ZorphyBoundaryResult<
    SetCustomerForOrderResultEmailAddressConflictError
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
      return BoundaryErr<SetCustomerForOrderResultEmailAddressConflictError>(
        targetType: 'SetCustomerForOrderResultEmailAddressConflictError',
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
        if (!<String>{'emailAddressConflictError', 'kind'}.contains(key)) {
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
    final Object? raw_emailAddressConflictError =
        rawMap['emailAddressConflictError'];
    EmailAddressConflictError? _emailAddressConflictError;
    final map_emailAddressConflictError = _boundaryObject(
      raw_emailAddressConflictError,
      emailAddressConflictErrorPointer,
      violations,
    );
    if (map_emailAddressConflictError != null) {
      EmailAddressConflictError.fromWire(
        map_emailAddressConflictError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _emailAddressConflictError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, emailAddressConflictErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetCustomerForOrderResultEmailAddressConflictError>(
        targetType: 'SetCustomerForOrderResultEmailAddressConflictError',
        violations: violations,
      );
    }
    return BoundaryOk<SetCustomerForOrderResultEmailAddressConflictError>(
      SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
        emailAddressConflictError: _emailAddressConflictError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetCustomerForOrderResultEmailAddressConflictError',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_customer_for_order_result_email_address_conflict_error',
    };
    map['emailAddressConflictError'] = this.emailAddressConflictError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    SetCustomerForOrderResultEmailAddressConflictError
  >
  fromJson(Map<String, dynamic> json) {
    return SetCustomerForOrderResultEmailAddressConflictError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderResultEmailAddressConflictError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SetCustomerForOrderResultEmailAddressConflictError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      emailAddressConflictErrorPointer =>
        ZorphyLens<SetCustomerForOrderResultEmailAddressConflictError, Object?>(
          path: emailAddressConflictErrorPointer,
          get: (root) => root.emailAddressConflictError,
          set: (root, value) => root.copyWith(
            emailAddressConflictError: value as EmailAddressConflictError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SetCustomerForOrderResultEmailAddressConflictErrorCopyWith {
  SetCustomerForOrderResultEmailAddressConflictError call({
    EmailAddressConflictError? emailAddressConflictError,
  });
}

final class _SetCustomerForOrderResultEmailAddressConflictErrorCopyWith
    implements SetCustomerForOrderResultEmailAddressConflictErrorCopyWith {
  const _SetCustomerForOrderResultEmailAddressConflictErrorCopyWith(
    this._value,
  );

  final SetCustomerForOrderResultEmailAddressConflictError _value;

  @override
  SetCustomerForOrderResultEmailAddressConflictError call({
    Object? emailAddressConflictError,
  }) {
    _value;
    return SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError == null
          ? _value.emailAddressConflictError
          : emailAddressConflictError as EmailAddressConflictError,
    );
  }
}

final class SetCustomerForOrderResultGuestCheckoutError
    extends SetCustomerForOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetCustomerForOrderResultGuestCheckoutError.fromTrusted({
    required this.guestCheckoutError,
  });

  final GuestCheckoutError guestCheckoutError;

  static const SetCustomerForOrderResultGuestCheckoutErrorLenses lenses =
      SetCustomerForOrderResultGuestCheckoutErrorLenses();

  static const ZorphyValueDescriptor<
    SetCustomerForOrderResultGuestCheckoutError
  >
  descriptor = _SetCustomerForOrderResultGuestCheckoutErrorDescriptor._();

  static const String guestCheckoutErrorPointer = '/guestCheckoutError';

  SetCustomerForOrderResultGuestCheckoutErrorCopyWith get copyWith =>
      _SetCustomerForOrderResultGuestCheckoutErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetCustomerForOrderResultGuestCheckoutError &&
        this.guestCheckoutError == other.guestCheckoutError;
  }

  @override
  int get hashCode => Object.hashAll([guestCheckoutError]);

  @override
  String toString() =>
      'SetCustomerForOrderResultGuestCheckoutError(guestCheckoutError: ${guestCheckoutError})';

  static ZorphyBoundaryResult<SetCustomerForOrderResultGuestCheckoutError>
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
      return BoundaryErr<SetCustomerForOrderResultGuestCheckoutError>(
        targetType: 'SetCustomerForOrderResultGuestCheckoutError',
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
        if (!<String>{'guestCheckoutError', 'kind'}.contains(key)) {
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
    final Object? raw_guestCheckoutError = rawMap['guestCheckoutError'];
    GuestCheckoutError? _guestCheckoutError;
    final map_guestCheckoutError = _boundaryObject(
      raw_guestCheckoutError,
      guestCheckoutErrorPointer,
      violations,
    );
    if (map_guestCheckoutError != null) {
      GuestCheckoutError.fromWire(
        map_guestCheckoutError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _guestCheckoutError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, guestCheckoutErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SetCustomerForOrderResultGuestCheckoutError>(
        targetType: 'SetCustomerForOrderResultGuestCheckoutError',
        violations: violations,
      );
    }
    return BoundaryOk<SetCustomerForOrderResultGuestCheckoutError>(
      SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
        guestCheckoutError: _guestCheckoutError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetCustomerForOrderResultGuestCheckoutError',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_customer_for_order_result_guest_checkout_error',
    };
    map['guestCheckoutError'] = this.guestCheckoutError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetCustomerForOrderResultGuestCheckoutError>
  fromJson(Map<String, dynamic> json) {
    return SetCustomerForOrderResultGuestCheckoutError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderResultGuestCheckoutError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetCustomerForOrderResultGuestCheckoutError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      guestCheckoutErrorPointer =>
        ZorphyLens<SetCustomerForOrderResultGuestCheckoutError, Object?>(
          path: guestCheckoutErrorPointer,
          get: (root) => root.guestCheckoutError,
          set: (root, value) =>
              root.copyWith(guestCheckoutError: value as GuestCheckoutError),
        ),
      _ => null,
    };
  }
}

abstract interface class SetCustomerForOrderResultGuestCheckoutErrorCopyWith {
  SetCustomerForOrderResultGuestCheckoutError call({
    GuestCheckoutError? guestCheckoutError,
  });
}

final class _SetCustomerForOrderResultGuestCheckoutErrorCopyWith
    implements SetCustomerForOrderResultGuestCheckoutErrorCopyWith {
  const _SetCustomerForOrderResultGuestCheckoutErrorCopyWith(this._value);

  final SetCustomerForOrderResultGuestCheckoutError _value;

  @override
  SetCustomerForOrderResultGuestCheckoutError call({
    Object? guestCheckoutError,
  }) {
    _value;
    return SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
      guestCheckoutError: guestCheckoutError == null
          ? _value.guestCheckoutError
          : guestCheckoutError as GuestCheckoutError,
    );
  }
}

final class SetCustomerForOrderResultNoActiveOrderError
    extends SetCustomerForOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetCustomerForOrderResultNoActiveOrderError.fromTrusted({
    required this.noActiveOrderError,
  });

  final NoActiveOrderError noActiveOrderError;

  static const SetCustomerForOrderResultNoActiveOrderErrorLenses lenses =
      SetCustomerForOrderResultNoActiveOrderErrorLenses();

  static const ZorphyValueDescriptor<
    SetCustomerForOrderResultNoActiveOrderError
  >
  descriptor = _SetCustomerForOrderResultNoActiveOrderErrorDescriptor._();

  static const String noActiveOrderErrorPointer = '/noActiveOrderError';

  SetCustomerForOrderResultNoActiveOrderErrorCopyWith get copyWith =>
      _SetCustomerForOrderResultNoActiveOrderErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetCustomerForOrderResultNoActiveOrderError &&
        this.noActiveOrderError == other.noActiveOrderError;
  }

  @override
  int get hashCode => Object.hashAll([noActiveOrderError]);

  @override
  String toString() =>
      'SetCustomerForOrderResultNoActiveOrderError(noActiveOrderError: ${noActiveOrderError})';

  static ZorphyBoundaryResult<SetCustomerForOrderResultNoActiveOrderError>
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
      return BoundaryErr<SetCustomerForOrderResultNoActiveOrderError>(
        targetType: 'SetCustomerForOrderResultNoActiveOrderError',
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
      return BoundaryErr<SetCustomerForOrderResultNoActiveOrderError>(
        targetType: 'SetCustomerForOrderResultNoActiveOrderError',
        violations: violations,
      );
    }
    return BoundaryOk<SetCustomerForOrderResultNoActiveOrderError>(
      SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
        noActiveOrderError: _noActiveOrderError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetCustomerForOrderResultNoActiveOrderError',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_customer_for_order_result_no_active_order_error',
    };
    map['noActiveOrderError'] = this.noActiveOrderError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SetCustomerForOrderResultNoActiveOrderError>
  fromJson(Map<String, dynamic> json) {
    return SetCustomerForOrderResultNoActiveOrderError.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderResultNoActiveOrderError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetCustomerForOrderResultNoActiveOrderError, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      noActiveOrderErrorPointer =>
        ZorphyLens<SetCustomerForOrderResultNoActiveOrderError, Object?>(
          path: noActiveOrderErrorPointer,
          get: (root) => root.noActiveOrderError,
          set: (root, value) =>
              root.copyWith(noActiveOrderError: value as NoActiveOrderError),
        ),
      _ => null,
    };
  }
}

abstract interface class SetCustomerForOrderResultNoActiveOrderErrorCopyWith {
  SetCustomerForOrderResultNoActiveOrderError call({
    NoActiveOrderError? noActiveOrderError,
  });
}

final class _SetCustomerForOrderResultNoActiveOrderErrorCopyWith
    implements SetCustomerForOrderResultNoActiveOrderErrorCopyWith {
  const _SetCustomerForOrderResultNoActiveOrderErrorCopyWith(this._value);

  final SetCustomerForOrderResultNoActiveOrderError _value;

  @override
  SetCustomerForOrderResultNoActiveOrderError call({
    Object? noActiveOrderError,
  }) {
    _value;
    return SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError == null
          ? _value.noActiveOrderError
          : noActiveOrderError as NoActiveOrderError,
    );
  }
}

final class SetCustomerForOrderResultOrder extends SetCustomerForOrderResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SetCustomerForOrderResultOrder.fromTrusted({required this.order});

  final Order order;

  static const SetCustomerForOrderResultOrderLenses lenses =
      SetCustomerForOrderResultOrderLenses();

  static const ZorphyValueDescriptor<SetCustomerForOrderResultOrder>
  descriptor = _SetCustomerForOrderResultOrderDescriptor._();

  static const String orderPointer = '/order';

  SetCustomerForOrderResultOrderCopyWith get copyWith =>
      _SetCustomerForOrderResultOrderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SetCustomerForOrderResultOrder && this.order == other.order;
  }

  @override
  int get hashCode => Object.hashAll([order]);

  @override
  String toString() => 'SetCustomerForOrderResultOrder(order: ${order})';

  static ZorphyBoundaryResult<SetCustomerForOrderResultOrder> fromWire(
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
      return BoundaryErr<SetCustomerForOrderResultOrder>(
        targetType: 'SetCustomerForOrderResultOrder',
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
      return BoundaryErr<SetCustomerForOrderResultOrder>(
        targetType: 'SetCustomerForOrderResultOrder',
        violations: violations,
      );
    }
    return BoundaryOk<SetCustomerForOrderResultOrder>(
      SetCustomerForOrderResultOrder.fromTrusted(order: _order!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SetCustomerForOrderResultOrder',
      );
    }
    final map = <String, Object?>{
      'kind': 'set_customer_for_order_result_order',
    };
    map['order'] = this.order.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SetCustomerForOrderResultOrder> fromJson(
    Map<String, dynamic> json,
  ) {
    return SetCustomerForOrderResultOrder.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SetCustomerForOrderResultOrder].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SetCustomerForOrderResultOrder, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      orderPointer => ZorphyLens<SetCustomerForOrderResultOrder, Object?>(
        path: orderPointer,
        get: (root) => root.order,
        set: (root, value) => root.copyWith(order: value as Order),
      ),
      _ => null,
    };
  }
}

abstract interface class SetCustomerForOrderResultOrderCopyWith {
  SetCustomerForOrderResultOrder call({Order? order});
}

final class _SetCustomerForOrderResultOrderCopyWith
    implements SetCustomerForOrderResultOrderCopyWith {
  const _SetCustomerForOrderResultOrderCopyWith(this._value);

  final SetCustomerForOrderResultOrder _value;

  @override
  SetCustomerForOrderResultOrder call({Object? order}) {
    _value;
    return SetCustomerForOrderResultOrder.fromTrusted(
      order: order == null ? _value.order : order as Order,
    );
  }
}

class SetCustomerForOrderResultMockData {
  SetCustomerForOrderResultMockData._();

  static SetCustomerForOrderResult single({int seed = 0, int depth = 0}) {
    return switch (seed % 5) {
      0 => SetCustomerForOrderResultAlreadyLoggedInErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => SetCustomerForOrderResultEmailAddressConflictErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => SetCustomerForOrderResultGuestCheckoutErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => SetCustomerForOrderResultNoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth,
      ),
      4 => SetCustomerForOrderResultOrderMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static SetCustomerForOrderResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderResult> list({int count = 10}) {
    return List<SetCustomerForOrderResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderResultWireFixtures {
  SetCustomerForOrderResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderResultMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('alreadyLoggedInError'));
    final base1 = validMap(seed: 1);
    maps.add(
      Map<String, Object?>.of(base1)..remove('emailAddressConflictError'),
    );
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('guestCheckoutError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('noActiveOrderError'));
    final base4 = validMap(seed: 4);
    maps.add(Map<String, Object?>.of(base4)..remove('order'));
    return maps;
  }
}

class SetCustomerForOrderResultAlreadyLoggedInErrorMockData {
  SetCustomerForOrderResultAlreadyLoggedInErrorMockData._();

  static SetCustomerForOrderResultAlreadyLoggedInError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetCustomerForOrderResultAlreadyLoggedInErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
      alreadyLoggedInError: AlreadyLoggedInErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static SetCustomerForOrderResultAlreadyLoggedInError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderResultAlreadyLoggedInError> list({
    int count = 10,
  }) {
    return List<SetCustomerForOrderResultAlreadyLoggedInError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderResultAlreadyLoggedInErrorWireFixtures {
  SetCustomerForOrderResultAlreadyLoggedInErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderResultAlreadyLoggedInErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('alreadyLoggedInError'));
    return maps;
  }
}

class SetCustomerForOrderResultEmailAddressConflictErrorMockData {
  SetCustomerForOrderResultEmailAddressConflictErrorMockData._();

  static SetCustomerForOrderResultEmailAddressConflictError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetCustomerForOrderResultEmailAddressConflictErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: EmailAddressConflictErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static SetCustomerForOrderResultEmailAddressConflictError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderResultEmailAddressConflictError> list({
    int count = 10,
  }) {
    return List<SetCustomerForOrderResultEmailAddressConflictError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderResultEmailAddressConflictErrorWireFixtures {
  SetCustomerForOrderResultEmailAddressConflictErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderResultEmailAddressConflictErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('emailAddressConflictError'),
    );
    return maps;
  }
}

class SetCustomerForOrderResultGuestCheckoutErrorMockData {
  SetCustomerForOrderResultGuestCheckoutErrorMockData._();

  static SetCustomerForOrderResultGuestCheckoutError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetCustomerForOrderResultGuestCheckoutErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
      guestCheckoutError: GuestCheckoutErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static SetCustomerForOrderResultGuestCheckoutError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderResultGuestCheckoutError> list({
    int count = 10,
  }) {
    return List<SetCustomerForOrderResultGuestCheckoutError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderResultGuestCheckoutErrorWireFixtures {
  SetCustomerForOrderResultGuestCheckoutErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderResultGuestCheckoutErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('guestCheckoutError'));
    return maps;
  }
}

class SetCustomerForOrderResultNoActiveOrderErrorMockData {
  SetCustomerForOrderResultNoActiveOrderErrorMockData._();

  static SetCustomerForOrderResultNoActiveOrderError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetCustomerForOrderResultNoActiveOrderErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: NoActiveOrderErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static SetCustomerForOrderResultNoActiveOrderError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderResultNoActiveOrderError> list({
    int count = 10,
  }) {
    return List<SetCustomerForOrderResultNoActiveOrderError>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderResultNoActiveOrderErrorWireFixtures {
  SetCustomerForOrderResultNoActiveOrderErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderResultNoActiveOrderErrorMockData.single(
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

class SetCustomerForOrderResultOrderMockData {
  SetCustomerForOrderResultOrderMockData._();

  static SetCustomerForOrderResultOrder single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SetCustomerForOrderResultOrderMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SetCustomerForOrderResultOrder.fromTrusted(
      order: OrderMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SetCustomerForOrderResultOrder? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SetCustomerForOrderResultOrder> list({int count = 10}) {
    return List<SetCustomerForOrderResultOrder>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SetCustomerForOrderResultOrderWireFixtures {
  SetCustomerForOrderResultOrderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SetCustomerForOrderResultOrderMockData.single(seed: seed).toWire();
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

/// Typed lenses over [SetCustomerForOrderResultAlreadyLoggedInError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetCustomerForOrderResultAlreadyLoggedInError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetCustomerForOrderResultAlreadyLoggedInErrorLenses {
  const SetCustomerForOrderResultAlreadyLoggedInErrorLenses();

  ZorphyLens<
    SetCustomerForOrderResultAlreadyLoggedInError,
    AlreadyLoggedInError
  >
  get alreadyLoggedInError =>
      const ZorphyLens<
        SetCustomerForOrderResultAlreadyLoggedInError,
        AlreadyLoggedInError
      >(
        path: SetCustomerForOrderResultAlreadyLoggedInError
            .alreadyLoggedInErrorPointer,
        get: _getAlreadyLoggedInError,
        set: _setAlreadyLoggedInError,
      );

  static AlreadyLoggedInError _getAlreadyLoggedInError(
    SetCustomerForOrderResultAlreadyLoggedInError root,
  ) => root.alreadyLoggedInError;

  static SetCustomerForOrderResultAlreadyLoggedInError _setAlreadyLoggedInError(
    SetCustomerForOrderResultAlreadyLoggedInError root,
    AlreadyLoggedInError value,
  ) => root.copyWith(alreadyLoggedInError: value);
}

/// Typed lenses over [SetCustomerForOrderResultEmailAddressConflictError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetCustomerForOrderResultEmailAddressConflictError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetCustomerForOrderResultEmailAddressConflictErrorLenses {
  const SetCustomerForOrderResultEmailAddressConflictErrorLenses();

  ZorphyLens<
    SetCustomerForOrderResultEmailAddressConflictError,
    EmailAddressConflictError
  >
  get emailAddressConflictError =>
      const ZorphyLens<
        SetCustomerForOrderResultEmailAddressConflictError,
        EmailAddressConflictError
      >(
        path: SetCustomerForOrderResultEmailAddressConflictError
            .emailAddressConflictErrorPointer,
        get: _getEmailAddressConflictError,
        set: _setEmailAddressConflictError,
      );

  static EmailAddressConflictError _getEmailAddressConflictError(
    SetCustomerForOrderResultEmailAddressConflictError root,
  ) => root.emailAddressConflictError;

  static SetCustomerForOrderResultEmailAddressConflictError
  _setEmailAddressConflictError(
    SetCustomerForOrderResultEmailAddressConflictError root,
    EmailAddressConflictError value,
  ) => root.copyWith(emailAddressConflictError: value);
}

/// Typed lenses over [SetCustomerForOrderResultGuestCheckoutError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetCustomerForOrderResultGuestCheckoutError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetCustomerForOrderResultGuestCheckoutErrorLenses {
  const SetCustomerForOrderResultGuestCheckoutErrorLenses();

  ZorphyLens<SetCustomerForOrderResultGuestCheckoutError, GuestCheckoutError>
  get guestCheckoutError =>
      const ZorphyLens<
        SetCustomerForOrderResultGuestCheckoutError,
        GuestCheckoutError
      >(
        path: SetCustomerForOrderResultGuestCheckoutError
            .guestCheckoutErrorPointer,
        get: _getGuestCheckoutError,
        set: _setGuestCheckoutError,
      );

  static GuestCheckoutError _getGuestCheckoutError(
    SetCustomerForOrderResultGuestCheckoutError root,
  ) => root.guestCheckoutError;

  static SetCustomerForOrderResultGuestCheckoutError _setGuestCheckoutError(
    SetCustomerForOrderResultGuestCheckoutError root,
    GuestCheckoutError value,
  ) => root.copyWith(guestCheckoutError: value);
}

/// Typed lenses over [SetCustomerForOrderResultNoActiveOrderError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetCustomerForOrderResultNoActiveOrderError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetCustomerForOrderResultNoActiveOrderErrorLenses {
  const SetCustomerForOrderResultNoActiveOrderErrorLenses();

  ZorphyLens<SetCustomerForOrderResultNoActiveOrderError, NoActiveOrderError>
  get noActiveOrderError =>
      const ZorphyLens<
        SetCustomerForOrderResultNoActiveOrderError,
        NoActiveOrderError
      >(
        path: SetCustomerForOrderResultNoActiveOrderError
            .noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static NoActiveOrderError _getNoActiveOrderError(
    SetCustomerForOrderResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static SetCustomerForOrderResultNoActiveOrderError _setNoActiveOrderError(
    SetCustomerForOrderResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed lenses over [SetCustomerForOrderResultOrder] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SetCustomerForOrderResultOrder.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SetCustomerForOrderResultOrderLenses {
  const SetCustomerForOrderResultOrderLenses();

  ZorphyLens<SetCustomerForOrderResultOrder, Order> get order =>
      const ZorphyLens<SetCustomerForOrderResultOrder, Order>(
        path: SetCustomerForOrderResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static Order _getOrder(SetCustomerForOrderResultOrder root) => root.order;

  static SetCustomerForOrderResultOrder _setOrder(
    SetCustomerForOrderResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// Typed field descriptors over [SetCustomerForOrderResultAlreadyLoggedInError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetCustomerForOrderResultAlreadyLoggedInErrorFields.all`.
abstract final class SetCustomerForOrderResultAlreadyLoggedInErrorFields {
  static const ZorphyField<
    SetCustomerForOrderResultAlreadyLoggedInError,
    AlreadyLoggedInError
  >
  alreadyLoggedInError =
      ZorphyField<
        SetCustomerForOrderResultAlreadyLoggedInError,
        AlreadyLoggedInError
      >(
        name: 'alreadyLoggedInError',
        jsonKey: 'alreadyLoggedInError',
        pointer: SetCustomerForOrderResultAlreadyLoggedInError
            .alreadyLoggedInErrorPointer,
        get: _getAlreadyLoggedInError,
        set: _setAlreadyLoggedInError,
      );

  static final List<
    ZorphyField<SetCustomerForOrderResultAlreadyLoggedInError, Object?>
  >
  all = List.unmodifiable([alreadyLoggedInError.asObject]);

  static AlreadyLoggedInError _getAlreadyLoggedInError(
    SetCustomerForOrderResultAlreadyLoggedInError root,
  ) => root.alreadyLoggedInError;

  static SetCustomerForOrderResultAlreadyLoggedInError _setAlreadyLoggedInError(
    SetCustomerForOrderResultAlreadyLoggedInError root,
    AlreadyLoggedInError value,
  ) => root.copyWith(alreadyLoggedInError: value);
}

/// Typed field descriptors over [SetCustomerForOrderResultEmailAddressConflictError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetCustomerForOrderResultEmailAddressConflictErrorFields.all`.
abstract final class SetCustomerForOrderResultEmailAddressConflictErrorFields {
  static const ZorphyField<
    SetCustomerForOrderResultEmailAddressConflictError,
    EmailAddressConflictError
  >
  emailAddressConflictError =
      ZorphyField<
        SetCustomerForOrderResultEmailAddressConflictError,
        EmailAddressConflictError
      >(
        name: 'emailAddressConflictError',
        jsonKey: 'emailAddressConflictError',
        pointer: SetCustomerForOrderResultEmailAddressConflictError
            .emailAddressConflictErrorPointer,
        get: _getEmailAddressConflictError,
        set: _setEmailAddressConflictError,
      );

  static final List<
    ZorphyField<SetCustomerForOrderResultEmailAddressConflictError, Object?>
  >
  all = List.unmodifiable([emailAddressConflictError.asObject]);

  static EmailAddressConflictError _getEmailAddressConflictError(
    SetCustomerForOrderResultEmailAddressConflictError root,
  ) => root.emailAddressConflictError;

  static SetCustomerForOrderResultEmailAddressConflictError
  _setEmailAddressConflictError(
    SetCustomerForOrderResultEmailAddressConflictError root,
    EmailAddressConflictError value,
  ) => root.copyWith(emailAddressConflictError: value);
}

/// Typed field descriptors over [SetCustomerForOrderResultGuestCheckoutError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetCustomerForOrderResultGuestCheckoutErrorFields.all`.
abstract final class SetCustomerForOrderResultGuestCheckoutErrorFields {
  static const ZorphyField<
    SetCustomerForOrderResultGuestCheckoutError,
    GuestCheckoutError
  >
  guestCheckoutError =
      ZorphyField<
        SetCustomerForOrderResultGuestCheckoutError,
        GuestCheckoutError
      >(
        name: 'guestCheckoutError',
        jsonKey: 'guestCheckoutError',
        pointer: SetCustomerForOrderResultGuestCheckoutError
            .guestCheckoutErrorPointer,
        get: _getGuestCheckoutError,
        set: _setGuestCheckoutError,
      );

  static final List<
    ZorphyField<SetCustomerForOrderResultGuestCheckoutError, Object?>
  >
  all = List.unmodifiable([guestCheckoutError.asObject]);

  static GuestCheckoutError _getGuestCheckoutError(
    SetCustomerForOrderResultGuestCheckoutError root,
  ) => root.guestCheckoutError;

  static SetCustomerForOrderResultGuestCheckoutError _setGuestCheckoutError(
    SetCustomerForOrderResultGuestCheckoutError root,
    GuestCheckoutError value,
  ) => root.copyWith(guestCheckoutError: value);
}

/// Typed field descriptors over [SetCustomerForOrderResultNoActiveOrderError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetCustomerForOrderResultNoActiveOrderErrorFields.all`.
abstract final class SetCustomerForOrderResultNoActiveOrderErrorFields {
  static const ZorphyField<
    SetCustomerForOrderResultNoActiveOrderError,
    NoActiveOrderError
  >
  noActiveOrderError =
      ZorphyField<
        SetCustomerForOrderResultNoActiveOrderError,
        NoActiveOrderError
      >(
        name: 'noActiveOrderError',
        jsonKey: 'noActiveOrderError',
        pointer: SetCustomerForOrderResultNoActiveOrderError
            .noActiveOrderErrorPointer,
        get: _getNoActiveOrderError,
        set: _setNoActiveOrderError,
      );

  static final List<
    ZorphyField<SetCustomerForOrderResultNoActiveOrderError, Object?>
  >
  all = List.unmodifiable([noActiveOrderError.asObject]);

  static NoActiveOrderError _getNoActiveOrderError(
    SetCustomerForOrderResultNoActiveOrderError root,
  ) => root.noActiveOrderError;

  static SetCustomerForOrderResultNoActiveOrderError _setNoActiveOrderError(
    SetCustomerForOrderResultNoActiveOrderError root,
    NoActiveOrderError value,
  ) => root.copyWith(noActiveOrderError: value);
}

/// Typed field descriptors over [SetCustomerForOrderResultOrder] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SetCustomerForOrderResultOrderFields.all`.
abstract final class SetCustomerForOrderResultOrderFields {
  static const ZorphyField<SetCustomerForOrderResultOrder, Order> order =
      ZorphyField<SetCustomerForOrderResultOrder, Order>(
        name: 'order',
        jsonKey: 'order',
        pointer: SetCustomerForOrderResultOrder.orderPointer,
        get: _getOrder,
        set: _setOrder,
      );

  static final List<ZorphyField<SetCustomerForOrderResultOrder, Object?>> all =
      List.unmodifiable([order.asObject]);

  static Order _getOrder(SetCustomerForOrderResultOrder root) => root.order;

  static SetCustomerForOrderResultOrder _setOrder(
    SetCustomerForOrderResultOrder root,
    Order value,
  ) => root.copyWith(order: value);
}

/// The reflection-free value descriptor for [SetCustomerForOrderResultAlreadyLoggedInError] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderResultAlreadyLoggedInErrorDescriptor
    implements
        ZorphyValueDescriptor<SetCustomerForOrderResultAlreadyLoggedInError> {
  const _SetCustomerForOrderResultAlreadyLoggedInErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SetCustomerForOrderResultAlreadyLoggedInError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SetCustomerForOrderResultAlreadyLoggedInError,
      Object?
    >(
      'alreadyLoggedInError',
      (entity) => entity.alreadyLoggedInError,
      (entity, value) =>
          entity.copyWith(alreadyLoggedInError: value as AlreadyLoggedInError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetCustomerForOrderResultAlreadyLoggedInError.alreadyLoggedInErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetCustomerForOrderResultAlreadyLoggedInError.alreadyLoggedInErrorPointer,
  ];

  String get typeName {
    return 'SetCustomerForOrderResultAlreadyLoggedInError';
  }

  List<
    ZorphyDescriptorField<
      SetCustomerForOrderResultAlreadyLoggedInError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SetCustomerForOrderResultAlreadyLoggedInError,
        Object?
      >(
        'alreadyLoggedInError',
        (entity) => entity.alreadyLoggedInError,
        (entity, value) => entity.copyWith(
          alreadyLoggedInError: value as AlreadyLoggedInError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SetCustomerForOrderResultAlreadyLoggedInError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderResultAlreadyLoggedInError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderResultAlreadyLoggedInError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<SetCustomerForOrderResultAlreadyLoggedInError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SetCustomerForOrderResultAlreadyLoggedInError,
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

/// The reflection-free value descriptor for [SetCustomerForOrderResultEmailAddressConflictError] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderResultEmailAddressConflictErrorDescriptor
    implements
        ZorphyValueDescriptor<
          SetCustomerForOrderResultEmailAddressConflictError
        > {
  const _SetCustomerForOrderResultEmailAddressConflictErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SetCustomerForOrderResultEmailAddressConflictError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SetCustomerForOrderResultEmailAddressConflictError,
      Object?
    >(
      'emailAddressConflictError',
      (entity) => entity.emailAddressConflictError,
      (entity, value) => entity.copyWith(
        emailAddressConflictError: value as EmailAddressConflictError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetCustomerForOrderResultEmailAddressConflictError
        .emailAddressConflictErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetCustomerForOrderResultEmailAddressConflictError
        .emailAddressConflictErrorPointer,
  ];

  String get typeName {
    return 'SetCustomerForOrderResultEmailAddressConflictError';
  }

  List<
    ZorphyDescriptorField<
      SetCustomerForOrderResultEmailAddressConflictError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SetCustomerForOrderResultEmailAddressConflictError,
        Object?
      >(
        'emailAddressConflictError',
        (entity) => entity.emailAddressConflictError,
        (entity, value) => entity.copyWith(
          emailAddressConflictError: value as EmailAddressConflictError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SetCustomerForOrderResultEmailAddressConflictError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderResultEmailAddressConflictError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderResultEmailAddressConflictError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SetCustomerForOrderResultEmailAddressConflictError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SetCustomerForOrderResultEmailAddressConflictError,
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

/// The reflection-free value descriptor for [SetCustomerForOrderResultGuestCheckoutError] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderResultGuestCheckoutErrorDescriptor
    implements
        ZorphyValueDescriptor<SetCustomerForOrderResultGuestCheckoutError> {
  const _SetCustomerForOrderResultGuestCheckoutErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<SetCustomerForOrderResultGuestCheckoutError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SetCustomerForOrderResultGuestCheckoutError,
      Object?
    >(
      'guestCheckoutError',
      (entity) => entity.guestCheckoutError,
      (entity, value) =>
          entity.copyWith(guestCheckoutError: value as GuestCheckoutError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetCustomerForOrderResultGuestCheckoutError.guestCheckoutErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetCustomerForOrderResultGuestCheckoutError.guestCheckoutErrorPointer,
  ];

  String get typeName {
    return 'SetCustomerForOrderResultGuestCheckoutError';
  }

  List<
    ZorphyDescriptorField<SetCustomerForOrderResultGuestCheckoutError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SetCustomerForOrderResultGuestCheckoutError,
        Object?
      >(
        'guestCheckoutError',
        (entity) => entity.guestCheckoutError,
        (entity, value) =>
            entity.copyWith(guestCheckoutError: value as GuestCheckoutError),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SetCustomerForOrderResultGuestCheckoutError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderResultGuestCheckoutError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderResultGuestCheckoutError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<SetCustomerForOrderResultGuestCheckoutError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SetCustomerForOrderResultGuestCheckoutError,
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

/// The reflection-free value descriptor for [SetCustomerForOrderResultNoActiveOrderError] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderResultNoActiveOrderErrorDescriptor
    implements
        ZorphyValueDescriptor<SetCustomerForOrderResultNoActiveOrderError> {
  const _SetCustomerForOrderResultNoActiveOrderErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<SetCustomerForOrderResultNoActiveOrderError, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SetCustomerForOrderResultNoActiveOrderError,
      Object?
    >(
      'noActiveOrderError',
      (entity) => entity.noActiveOrderError,
      (entity, value) =>
          entity.copyWith(noActiveOrderError: value as NoActiveOrderError),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetCustomerForOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetCustomerForOrderResultNoActiveOrderError.noActiveOrderErrorPointer,
  ];

  String get typeName {
    return 'SetCustomerForOrderResultNoActiveOrderError';
  }

  List<
    ZorphyDescriptorField<SetCustomerForOrderResultNoActiveOrderError, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SetCustomerForOrderResultNoActiveOrderError,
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
    SetCustomerForOrderResultNoActiveOrderError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderResultNoActiveOrderError> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderResultNoActiveOrderError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<SetCustomerForOrderResultNoActiveOrderError, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SetCustomerForOrderResultNoActiveOrderError,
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

/// The reflection-free value descriptor for [SetCustomerForOrderResultOrder] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderResultOrderDescriptor
    implements ZorphyValueDescriptor<SetCustomerForOrderResultOrder> {
  const _SetCustomerForOrderResultOrderDescriptor._();

  static final List<
    ZorphyDescriptorField<SetCustomerForOrderResultOrder, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SetCustomerForOrderResultOrder, Object?>(
      'order',
      (entity) => entity.order,
      (entity, value) => entity.copyWith(order: value as Order),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SetCustomerForOrderResultOrder.orderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SetCustomerForOrderResultOrder.orderPointer,
  ];

  String get typeName {
    return 'SetCustomerForOrderResultOrder';
  }

  List<ZorphyDescriptorField<SetCustomerForOrderResultOrder, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SetCustomerForOrderResultOrder, Object?>(
        'order',
        (entity) => entity.order,
        (entity, value) => entity.copyWith(order: value as Order),
      ),
    ];
  }

  Map<String, Object?> toWire(SetCustomerForOrderResultOrder entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderResultOrder> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderResultOrder.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetCustomerForOrderResultOrder, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetCustomerForOrderResultOrder, Object?>?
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

/// The reflection-free value descriptor for [SetCustomerForOrderResult] (arrrrny/zorphy#1167).
final class _SetCustomerForOrderResultDescriptor
    implements ZorphyValueDescriptor<SetCustomerForOrderResult> {
  const _SetCustomerForOrderResultDescriptor._();

  static final List<ZorphyDescriptorField<SetCustomerForOrderResult, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'SetCustomerForOrderResult';
  }

  List<ZorphyDescriptorField<SetCustomerForOrderResult, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(SetCustomerForOrderResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SetCustomerForOrderResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SetCustomerForOrderResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SetCustomerForOrderResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SetCustomerForOrderResult, Object?>?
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

extension SetCustomerForOrderResultWhenE on SetCustomerForOrderResult {
  T when<T>({
    required T Function(SetCustomerForOrderResultAlreadyLoggedInError)
    setCustomerForOrderResultAlreadyLoggedInError,
    required T Function(SetCustomerForOrderResultEmailAddressConflictError)
    setCustomerForOrderResultEmailAddressConflictError,
    required T Function(SetCustomerForOrderResultGuestCheckoutError)
    setCustomerForOrderResultGuestCheckoutError,
    required T Function(SetCustomerForOrderResultNoActiveOrderError)
    setCustomerForOrderResultNoActiveOrderError,
    required T Function(SetCustomerForOrderResultOrder)
    setCustomerForOrderResultOrder,
  }) {
    return switch (this) {
      SetCustomerForOrderResultAlreadyLoggedInError value =>
        setCustomerForOrderResultAlreadyLoggedInError(value),
      SetCustomerForOrderResultEmailAddressConflictError value =>
        setCustomerForOrderResultEmailAddressConflictError(value),
      SetCustomerForOrderResultGuestCheckoutError value =>
        setCustomerForOrderResultGuestCheckoutError(value),
      SetCustomerForOrderResultNoActiveOrderError value =>
        setCustomerForOrderResultNoActiveOrderError(value),
      SetCustomerForOrderResultOrder value => setCustomerForOrderResultOrder(
        value,
      ),
    };
  }

  T maybeWhen<T>({
    T Function(SetCustomerForOrderResultAlreadyLoggedInError)?
    setCustomerForOrderResultAlreadyLoggedInError,
    T Function(SetCustomerForOrderResultEmailAddressConflictError)?
    setCustomerForOrderResultEmailAddressConflictError,
    T Function(SetCustomerForOrderResultGuestCheckoutError)?
    setCustomerForOrderResultGuestCheckoutError,
    T Function(SetCustomerForOrderResultNoActiveOrderError)?
    setCustomerForOrderResultNoActiveOrderError,
    T Function(SetCustomerForOrderResultOrder)? setCustomerForOrderResultOrder,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is SetCustomerForOrderResultAlreadyLoggedInError) {
      final callback = setCustomerForOrderResultAlreadyLoggedInError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SetCustomerForOrderResultEmailAddressConflictError) {
      final callback = setCustomerForOrderResultEmailAddressConflictError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SetCustomerForOrderResultGuestCheckoutError) {
      final callback = setCustomerForOrderResultGuestCheckoutError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SetCustomerForOrderResultNoActiveOrderError) {
      final callback = setCustomerForOrderResultNoActiveOrderError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SetCustomerForOrderResultOrder) {
      final callback = setCustomerForOrderResultOrder;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension SetCustomerForOrderResultAlreadyLoggedInErrorMorphing
    on SetCustomerForOrderResultAlreadyLoggedInError {
  SetCustomerForOrderResultEmailAddressConflictError
  changeToSetCustomerForOrderResultEmailAddressConflictError({
    required EmailAddressConflictError emailAddressConflictError,
  }) {
    return SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError,
    );
  }

  SetCustomerForOrderResultGuestCheckoutError
  changeToSetCustomerForOrderResultGuestCheckoutError({
    required GuestCheckoutError guestCheckoutError,
  }) {
    return SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
      guestCheckoutError: guestCheckoutError,
    );
  }

  SetCustomerForOrderResultNoActiveOrderError
  changeToSetCustomerForOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  SetCustomerForOrderResultOrder changeToSetCustomerForOrderResultOrder({
    required Order order,
  }) {
    return SetCustomerForOrderResultOrder.fromTrusted(order: order);
  }
}

extension SetCustomerForOrderResultEmailAddressConflictErrorMorphing
    on SetCustomerForOrderResultEmailAddressConflictError {
  SetCustomerForOrderResultAlreadyLoggedInError
  changeToSetCustomerForOrderResultAlreadyLoggedInError({
    required AlreadyLoggedInError alreadyLoggedInError,
  }) {
    return SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
      alreadyLoggedInError: alreadyLoggedInError,
    );
  }

  SetCustomerForOrderResultGuestCheckoutError
  changeToSetCustomerForOrderResultGuestCheckoutError({
    required GuestCheckoutError guestCheckoutError,
  }) {
    return SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
      guestCheckoutError: guestCheckoutError,
    );
  }

  SetCustomerForOrderResultNoActiveOrderError
  changeToSetCustomerForOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  SetCustomerForOrderResultOrder changeToSetCustomerForOrderResultOrder({
    required Order order,
  }) {
    return SetCustomerForOrderResultOrder.fromTrusted(order: order);
  }
}

extension SetCustomerForOrderResultGuestCheckoutErrorMorphing
    on SetCustomerForOrderResultGuestCheckoutError {
  SetCustomerForOrderResultAlreadyLoggedInError
  changeToSetCustomerForOrderResultAlreadyLoggedInError({
    required AlreadyLoggedInError alreadyLoggedInError,
  }) {
    return SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
      alreadyLoggedInError: alreadyLoggedInError,
    );
  }

  SetCustomerForOrderResultEmailAddressConflictError
  changeToSetCustomerForOrderResultEmailAddressConflictError({
    required EmailAddressConflictError emailAddressConflictError,
  }) {
    return SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError,
    );
  }

  SetCustomerForOrderResultNoActiveOrderError
  changeToSetCustomerForOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }

  SetCustomerForOrderResultOrder changeToSetCustomerForOrderResultOrder({
    required Order order,
  }) {
    return SetCustomerForOrderResultOrder.fromTrusted(order: order);
  }
}

extension SetCustomerForOrderResultNoActiveOrderErrorMorphing
    on SetCustomerForOrderResultNoActiveOrderError {
  SetCustomerForOrderResultAlreadyLoggedInError
  changeToSetCustomerForOrderResultAlreadyLoggedInError({
    required AlreadyLoggedInError alreadyLoggedInError,
  }) {
    return SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
      alreadyLoggedInError: alreadyLoggedInError,
    );
  }

  SetCustomerForOrderResultEmailAddressConflictError
  changeToSetCustomerForOrderResultEmailAddressConflictError({
    required EmailAddressConflictError emailAddressConflictError,
  }) {
    return SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError,
    );
  }

  SetCustomerForOrderResultGuestCheckoutError
  changeToSetCustomerForOrderResultGuestCheckoutError({
    required GuestCheckoutError guestCheckoutError,
  }) {
    return SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
      guestCheckoutError: guestCheckoutError,
    );
  }

  SetCustomerForOrderResultOrder changeToSetCustomerForOrderResultOrder({
    required Order order,
  }) {
    return SetCustomerForOrderResultOrder.fromTrusted(order: order);
  }
}

extension SetCustomerForOrderResultOrderMorphing
    on SetCustomerForOrderResultOrder {
  SetCustomerForOrderResultAlreadyLoggedInError
  changeToSetCustomerForOrderResultAlreadyLoggedInError({
    required AlreadyLoggedInError alreadyLoggedInError,
  }) {
    return SetCustomerForOrderResultAlreadyLoggedInError.fromTrusted(
      alreadyLoggedInError: alreadyLoggedInError,
    );
  }

  SetCustomerForOrderResultEmailAddressConflictError
  changeToSetCustomerForOrderResultEmailAddressConflictError({
    required EmailAddressConflictError emailAddressConflictError,
  }) {
    return SetCustomerForOrderResultEmailAddressConflictError.fromTrusted(
      emailAddressConflictError: emailAddressConflictError,
    );
  }

  SetCustomerForOrderResultGuestCheckoutError
  changeToSetCustomerForOrderResultGuestCheckoutError({
    required GuestCheckoutError guestCheckoutError,
  }) {
    return SetCustomerForOrderResultGuestCheckoutError.fromTrusted(
      guestCheckoutError: guestCheckoutError,
    );
  }

  SetCustomerForOrderResultNoActiveOrderError
  changeToSetCustomerForOrderResultNoActiveOrderError({
    required NoActiveOrderError noActiveOrderError,
  }) {
    return SetCustomerForOrderResultNoActiveOrderError.fromTrusted(
      noActiveOrderError: noActiveOrderError,
    );
  }
}

final class SetCustomerForOrderResultWireCodecs {
  SetCustomerForOrderResultWireCodecs._();

  static final ZorphyWireCodecTable<SetCustomerForOrderResult>
  table = ZorphyWireCodecTable<SetCustomerForOrderResult>(<
    ZorphyWireCodecEntry<SetCustomerForOrderResult>
  >[
    ZorphyWireCodecEntry<SetCustomerForOrderResult>(
      typeName: 'set_customer_for_order_result_already_logged_in_error',
      matches: (Object? value) =>
          value is SetCustomerForOrderResultAlreadyLoggedInError,
      encode: (SetCustomerForOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetCustomerForOrderResultAlreadyLoggedInError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetCustomerForOrderResultAlreadyLoggedInError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<SetCustomerForOrderResult>(
      typeName: 'set_customer_for_order_result_email_address_conflict_error',
      matches: (Object? value) =>
          value is SetCustomerForOrderResultEmailAddressConflictError,
      encode: (SetCustomerForOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetCustomerForOrderResultEmailAddressConflictError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetCustomerForOrderResultEmailAddressConflictError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<SetCustomerForOrderResult>(
      typeName: 'set_customer_for_order_result_guest_checkout_error',
      matches: (Object? value) =>
          value is SetCustomerForOrderResultGuestCheckoutError,
      encode: (SetCustomerForOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetCustomerForOrderResultGuestCheckoutError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetCustomerForOrderResultGuestCheckoutError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<SetCustomerForOrderResult>(
      typeName: 'set_customer_for_order_result_no_active_order_error',
      matches: (Object? value) =>
          value is SetCustomerForOrderResultNoActiveOrderError,
      encode: (SetCustomerForOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetCustomerForOrderResultNoActiveOrderError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetCustomerForOrderResultNoActiveOrderError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<SetCustomerForOrderResult>(
      typeName: 'set_customer_for_order_result_order',
      matches: (Object? value) => value is SetCustomerForOrderResultOrder,
      encode: (SetCustomerForOrderResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          SetCustomerForOrderResultOrder.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              SetCustomerForOrderResultOrder.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
