// dart format width=80
part of 'update_customer_email_address_result.dart';

// ignore_for_file: type=lint
sealed class UpdateCustomerEmailAddressResult
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        UpdateCustomerEmailAddressResultGraphqlWire {
  const UpdateCustomerEmailAddressResult();

  static const ZorphyValueDescriptor<UpdateCustomerEmailAddressResult>
  descriptor = _UpdateCustomerEmailAddressResultDescriptor._();

  static const String identifierChangeTokenExpiredErrorPointer =
      '/identifierChangeTokenExpiredError';

  static const String identifierChangeTokenInvalidErrorPointer =
      '/identifierChangeTokenInvalidError';

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  static const String successPointer = '/success';

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'update_customer_email_address_result_identifier_change_token_expired_error':
          return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerEmailAddressResult>>(
            (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_customer_email_address_result_identifier_change_token_invalid_error':
          return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerEmailAddressResult>>(
            (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_customer_email_address_result_native_auth_strategy_error':
          return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerEmailAddressResult>>(
            (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'update_customer_email_address_result_success':
          return UpdateCustomerEmailAddressResultSuccess.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UpdateCustomerEmailAddressResult>>(
            (value) => BoundaryOk<UpdateCustomerEmailAddressResult>(value),
            (error) => BoundaryErr<UpdateCustomerEmailAddressResult>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<UpdateCustomerEmailAddressResult>(
      targetType: 'UpdateCustomerEmailAddressResult',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: update_customer_email_address_result_identifier_change_token_expired_error, update_customer_email_address_result_identifier_change_token_invalid_error, update_customer_email_address_result_native_auth_strategy_error, update_customer_email_address_result_success)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<UpdateCustomerEmailAddressResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerEmailAddressResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerEmailAddressResult, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      identifierChangeTokenExpiredErrorPointer =>
        ZorphyLens<UpdateCustomerEmailAddressResult, Object?>(
          path: identifierChangeTokenExpiredErrorPointer,
          get: (root) => switch (root) {
            UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
            _node =>
              _node.identifierChangeTokenExpiredError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
            _node =>
              _node.copyWith(
                identifierChangeTokenExpiredError:
                    value as IdentifierChangeTokenExpiredError,
              ),
            _ => root,
          },
        ),
      identifierChangeTokenInvalidErrorPointer =>
        ZorphyLens<UpdateCustomerEmailAddressResult, Object?>(
          path: identifierChangeTokenInvalidErrorPointer,
          get: (root) => switch (root) {
            UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
            _node =>
              _node.identifierChangeTokenInvalidError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
            _node =>
              _node.copyWith(
                identifierChangeTokenInvalidError:
                    value as IdentifierChangeTokenInvalidError,
              ),
            _ => root,
          },
        ),
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<UpdateCustomerEmailAddressResult, Object?>(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => switch (root) {
            UpdateCustomerEmailAddressResultNativeAuthStrategyError _node =>
              _node.nativeAuthStrategyError,
            _ => null,
          },
          set: (root, value) => switch (root) {
            UpdateCustomerEmailAddressResultNativeAuthStrategyError _node =>
              _node.copyWith(
                nativeAuthStrategyError: value as NativeAuthStrategyError,
              ),
            _ => root,
          },
        ),
      successPointer => ZorphyLens<UpdateCustomerEmailAddressResult, Object?>(
        path: successPointer,
        get: (root) => switch (root) {
          UpdateCustomerEmailAddressResultSuccess _node => _node.success,
          _ => null,
        },
        set: (root, value) => switch (root) {
          UpdateCustomerEmailAddressResultSuccess _node => _node.copyWith(
            success: value as Success,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
    extends UpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted({
    required this.identifierChangeTokenExpiredError,
  });

  final IdentifierChangeTokenExpiredError identifierChangeTokenExpiredError;

  static const UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorLenses
  lenses =
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  >
  descriptor =
      _UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorDescriptor._();

  static const String identifierChangeTokenExpiredErrorPointer =
      '/identifierChangeTokenExpiredError';

  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorCopyWith
  get copyWith =>
      _UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError &&
        this.identifierChangeTokenExpiredError ==
            other.identifierChangeTokenExpiredError;
  }

  @override
  int get hashCode => Object.hashAll([identifierChangeTokenExpiredError]);

  @override
  String toString() =>
      'UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError(identifierChangeTokenExpiredError: ${identifierChangeTokenExpiredError})';

  static ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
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
        UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
      >(
        targetType:
            'UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError',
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
          'identifierChangeTokenExpiredError',
          'kind',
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
    final Object? raw_identifierChangeTokenExpiredError =
        rawMap['identifierChangeTokenExpiredError'];
    IdentifierChangeTokenExpiredError? _identifierChangeTokenExpiredError;
    final map_identifierChangeTokenExpiredError = _boundaryObject(
      raw_identifierChangeTokenExpiredError,
      identifierChangeTokenExpiredErrorPointer,
      violations,
    );
    if (map_identifierChangeTokenExpiredError != null) {
      IdentifierChangeTokenExpiredError.fromWire(
        map_identifierChangeTokenExpiredError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _identifierChangeTokenExpiredError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            identifierChangeTokenExpiredErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
      >(
        targetType:
            'UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError',
        violations: violations,
      );
    }
    return BoundaryOk<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
    >(
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted(
        identifierChangeTokenExpiredError: _identifierChangeTokenExpiredError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_email_address_result_identifier_change_token_expired_error',
    };
    map['identifierChangeTokenExpiredError'] = this
        .identifierChangeTokenExpiredError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      identifierChangeTokenExpiredErrorPointer =>
        ZorphyLens<
          UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
          Object?
        >(
          path: identifierChangeTokenExpiredErrorPointer,
          get: (root) => root.identifierChangeTokenExpiredError,
          set: (root, value) => root.copyWith(
            identifierChangeTokenExpiredError:
                value as IdentifierChangeTokenExpiredError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorCopyWith {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError call({
    IdentifierChangeTokenExpiredError? identifierChangeTokenExpiredError,
  });
}

final class _UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorCopyWith
    implements
        UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorCopyWith {
  const _UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorCopyWith(
    this._value,
  );

  final UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  _value;

  @override
  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError call({
    Object? identifierChangeTokenExpiredError,
  }) {
    _value;
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted(
      identifierChangeTokenExpiredError:
          identifierChangeTokenExpiredError == null
          ? _value.identifierChangeTokenExpiredError
          : identifierChangeTokenExpiredError
                as IdentifierChangeTokenExpiredError,
    );
  }
}

final class UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
    extends UpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted({
    required this.identifierChangeTokenInvalidError,
  });

  final IdentifierChangeTokenInvalidError identifierChangeTokenInvalidError;

  static const UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorLenses
  lenses =
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  >
  descriptor =
      _UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorDescriptor._();

  static const String identifierChangeTokenInvalidErrorPointer =
      '/identifierChangeTokenInvalidError';

  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorCopyWith
  get copyWith =>
      _UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError &&
        this.identifierChangeTokenInvalidError ==
            other.identifierChangeTokenInvalidError;
  }

  @override
  int get hashCode => Object.hashAll([identifierChangeTokenInvalidError]);

  @override
  String toString() =>
      'UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError(identifierChangeTokenInvalidError: ${identifierChangeTokenInvalidError})';

  static ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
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
        UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
      >(
        targetType:
            'UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError',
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
          'identifierChangeTokenInvalidError',
          'kind',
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
    final Object? raw_identifierChangeTokenInvalidError =
        rawMap['identifierChangeTokenInvalidError'];
    IdentifierChangeTokenInvalidError? _identifierChangeTokenInvalidError;
    final map_identifierChangeTokenInvalidError = _boundaryObject(
      raw_identifierChangeTokenInvalidError,
      identifierChangeTokenInvalidErrorPointer,
      violations,
    );
    if (map_identifierChangeTokenInvalidError != null) {
      IdentifierChangeTokenInvalidError.fromWire(
        map_identifierChangeTokenInvalidError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _identifierChangeTokenInvalidError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            identifierChangeTokenInvalidErrorPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
      >(
        targetType:
            'UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError',
        violations: violations,
      );
    }
    return BoundaryOk<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
    >(
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted(
        identifierChangeTokenInvalidError: _identifierChangeTokenInvalidError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_email_address_result_identifier_change_token_invalid_error',
    };
    map['identifierChangeTokenInvalidError'] = this
        .identifierChangeTokenInvalidError
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      identifierChangeTokenInvalidErrorPointer =>
        ZorphyLens<
          UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
          Object?
        >(
          path: identifierChangeTokenInvalidErrorPointer,
          get: (root) => root.identifierChangeTokenInvalidError,
          set: (root, value) => root.copyWith(
            identifierChangeTokenInvalidError:
                value as IdentifierChangeTokenInvalidError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorCopyWith {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError call({
    IdentifierChangeTokenInvalidError? identifierChangeTokenInvalidError,
  });
}

final class _UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorCopyWith
    implements
        UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorCopyWith {
  const _UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorCopyWith(
    this._value,
  );

  final UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  _value;

  @override
  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError call({
    Object? identifierChangeTokenInvalidError,
  }) {
    _value;
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted(
      identifierChangeTokenInvalidError:
          identifierChangeTokenInvalidError == null
          ? _value.identifierChangeTokenInvalidError
          : identifierChangeTokenInvalidError
                as IdentifierChangeTokenInvalidError,
    );
  }
}

final class UpdateCustomerEmailAddressResultNativeAuthStrategyError
    extends UpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted({
    required this.nativeAuthStrategyError,
  });

  final NativeAuthStrategyError nativeAuthStrategyError;

  static const UpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses
  lenses = UpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses();

  static const ZorphyValueDescriptor<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError
  >
  descriptor =
      _UpdateCustomerEmailAddressResultNativeAuthStrategyErrorDescriptor._();

  static const String nativeAuthStrategyErrorPointer =
      '/nativeAuthStrategyError';

  UpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith
  get copyWith =>
      _UpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerEmailAddressResultNativeAuthStrategyError &&
        this.nativeAuthStrategyError == other.nativeAuthStrategyError;
  }

  @override
  int get hashCode => Object.hashAll([nativeAuthStrategyError]);

  @override
  String toString() =>
      'UpdateCustomerEmailAddressResultNativeAuthStrategyError(nativeAuthStrategyError: ${nativeAuthStrategyError})';

  static ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError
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
        UpdateCustomerEmailAddressResultNativeAuthStrategyError
      >(
        targetType: 'UpdateCustomerEmailAddressResultNativeAuthStrategyError',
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
        if (!<String>{'nativeAuthStrategyError', 'kind'}.contains(key)) {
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
    final Object? raw_nativeAuthStrategyError =
        rawMap['nativeAuthStrategyError'];
    NativeAuthStrategyError? _nativeAuthStrategyError;
    final map_nativeAuthStrategyError = _boundaryObject(
      raw_nativeAuthStrategyError,
      nativeAuthStrategyErrorPointer,
      violations,
    );
    if (map_nativeAuthStrategyError != null) {
      NativeAuthStrategyError.fromWire(
        map_nativeAuthStrategyError,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _nativeAuthStrategyError = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, nativeAuthStrategyErrorPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        UpdateCustomerEmailAddressResultNativeAuthStrategyError
      >(
        targetType: 'UpdateCustomerEmailAddressResultNativeAuthStrategyError',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerEmailAddressResultNativeAuthStrategyError>(
      UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
        nativeAuthStrategyError: _nativeAuthStrategyError!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressResultNativeAuthStrategyError',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_email_address_result_native_auth_strategy_error',
    };
    map['nativeAuthStrategyError'] = this.nativeAuthStrategyError.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressResultNativeAuthStrategyError].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      nativeAuthStrategyErrorPointer =>
        ZorphyLens<
          UpdateCustomerEmailAddressResultNativeAuthStrategyError,
          Object?
        >(
          path: nativeAuthStrategyErrorPointer,
          get: (root) => root.nativeAuthStrategyError,
          set: (root, value) => root.copyWith(
            nativeAuthStrategyError: value as NativeAuthStrategyError,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith {
  UpdateCustomerEmailAddressResultNativeAuthStrategyError call({
    NativeAuthStrategyError? nativeAuthStrategyError,
  });
}

final class _UpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith
    implements UpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith {
  const _UpdateCustomerEmailAddressResultNativeAuthStrategyErrorCopyWith(
    this._value,
  );

  final UpdateCustomerEmailAddressResultNativeAuthStrategyError _value;

  @override
  UpdateCustomerEmailAddressResultNativeAuthStrategyError call({
    Object? nativeAuthStrategyError,
  }) {
    _value;
    return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError == null
          ? _value.nativeAuthStrategyError
          : nativeAuthStrategyError as NativeAuthStrategyError,
    );
  }
}

final class UpdateCustomerEmailAddressResultSuccess
    extends UpdateCustomerEmailAddressResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateCustomerEmailAddressResultSuccess.fromTrusted({
    required this.success,
  });

  final Success success;

  static const UpdateCustomerEmailAddressResultSuccessLenses lenses =
      UpdateCustomerEmailAddressResultSuccessLenses();

  static const ZorphyValueDescriptor<UpdateCustomerEmailAddressResultSuccess>
  descriptor = _UpdateCustomerEmailAddressResultSuccessDescriptor._();

  static const String successPointer = '/success';

  UpdateCustomerEmailAddressResultSuccessCopyWith get copyWith =>
      _UpdateCustomerEmailAddressResultSuccessCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateCustomerEmailAddressResultSuccess &&
        this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() =>
      'UpdateCustomerEmailAddressResultSuccess(success: ${success})';

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressResultSuccess> fromWire(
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
      return BoundaryErr<UpdateCustomerEmailAddressResultSuccess>(
        targetType: 'UpdateCustomerEmailAddressResultSuccess',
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
        if (!<String>{'success', 'kind'}.contains(key)) {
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
    final Object? raw_success = rawMap['success'];
    Success? _success;
    final map_success = _boundaryObject(
      raw_success,
      successPointer,
      violations,
    );
    if (map_success != null) {
      Success.fromWire(
        map_success,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _success = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, successPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateCustomerEmailAddressResultSuccess>(
        targetType: 'UpdateCustomerEmailAddressResultSuccess',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateCustomerEmailAddressResultSuccess>(
      UpdateCustomerEmailAddressResultSuccess.fromTrusted(success: _success!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateCustomerEmailAddressResultSuccess',
      );
    }
    final map = <String, Object?>{
      'kind': 'update_customer_email_address_result_success',
    };
    map['success'] = this.success.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<UpdateCustomerEmailAddressResultSuccess> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateCustomerEmailAddressResultSuccess.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateCustomerEmailAddressResultSuccess].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateCustomerEmailAddressResultSuccess, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      successPointer =>
        ZorphyLens<UpdateCustomerEmailAddressResultSuccess, Object?>(
          path: successPointer,
          get: (root) => root.success,
          set: (root, value) => root.copyWith(success: value as Success),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateCustomerEmailAddressResultSuccessCopyWith {
  UpdateCustomerEmailAddressResultSuccess call({Success? success});
}

final class _UpdateCustomerEmailAddressResultSuccessCopyWith
    implements UpdateCustomerEmailAddressResultSuccessCopyWith {
  const _UpdateCustomerEmailAddressResultSuccessCopyWith(this._value);

  final UpdateCustomerEmailAddressResultSuccess _value;

  @override
  UpdateCustomerEmailAddressResultSuccess call({Object? success}) {
    _value;
    return UpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success == null ? _value.success : success as Success,
    );
  }
}

class UpdateCustomerEmailAddressResultMockData {
  UpdateCustomerEmailAddressResultMockData._();

  static UpdateCustomerEmailAddressResult single({
    int seed = 0,
    int depth = 0,
  }) {
    return switch (seed % 4) {
      0 =>
        UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      1 =>
        UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      2 =>
        UpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData.single(
          seed: seed,
          depth: depth,
        ),
      3 => UpdateCustomerEmailAddressResultSuccessMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static UpdateCustomerEmailAddressResult? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressResult> list({int count = 10}) {
    return List<UpdateCustomerEmailAddressResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerEmailAddressResultWireFixtures {
  UpdateCustomerEmailAddressResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerEmailAddressResultMockData.single(seed: seed).toWire();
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
      Map<String, Object?>.of(base)
        ..remove('identifierChangeTokenExpiredError'),
    );
    final base1 = validMap(seed: 1);
    maps.add(
      Map<String, Object?>.of(base1)
        ..remove('identifierChangeTokenInvalidError'),
    );
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('nativeAuthStrategyError'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('success'));
    return maps;
  }
}

class UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorMockData {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorMockData._();

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted(
      identifierChangeTokenExpiredError:
          IdentifierChangeTokenExpiredErrorMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError>
  list({int count = 10}) {
    return List<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
    >.generate(count, (index) => single(seed: index));
  }
}

class UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorWireFixtures {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)
        ..remove('identifierChangeTokenExpiredError'),
    );
    return maps;
  }
}

class UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorMockData {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorMockData._();

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted(
      identifierChangeTokenInvalidError:
          IdentifierChangeTokenInvalidErrorMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError>
  list({int count = 10}) {
    return List<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
    >.generate(count, (index) => single(seed: index));
  }
}

class UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorWireFixtures {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)
        ..remove('identifierChangeTokenInvalidError'),
    );
    return maps;
  }
}

class UpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData {
  UpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData._();

  static UpdateCustomerEmailAddressResultNativeAuthStrategyError single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: NativeAuthStrategyErrorMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateCustomerEmailAddressResultNativeAuthStrategyError? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressResultNativeAuthStrategyError> list({
    int count = 10,
  }) {
    return List<
      UpdateCustomerEmailAddressResultNativeAuthStrategyError
    >.generate(count, (index) => single(seed: index));
  }
}

class UpdateCustomerEmailAddressResultNativeAuthStrategyErrorWireFixtures {
  UpdateCustomerEmailAddressResultNativeAuthStrategyErrorWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerEmailAddressResultNativeAuthStrategyErrorMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('nativeAuthStrategyError'));
    return maps;
  }
}

class UpdateCustomerEmailAddressResultSuccessMockData {
  UpdateCustomerEmailAddressResultSuccessMockData._();

  static UpdateCustomerEmailAddressResultSuccess single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateCustomerEmailAddressResultSuccessMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: SuccessMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static UpdateCustomerEmailAddressResultSuccess? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateCustomerEmailAddressResultSuccess> list({int count = 10}) {
    return List<UpdateCustomerEmailAddressResultSuccess>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateCustomerEmailAddressResultSuccessWireFixtures {
  UpdateCustomerEmailAddressResultSuccessWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateCustomerEmailAddressResultSuccessMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('success'));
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

/// Typed lenses over [UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorLenses {
  const UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorLenses();

  ZorphyLens<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    IdentifierChangeTokenExpiredError
  >
  get identifierChangeTokenExpiredError =>
      const ZorphyLens<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
        IdentifierChangeTokenExpiredError
      >(
        path: UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
            .identifierChangeTokenExpiredErrorPointer,
        get: _getIdentifierChangeTokenExpiredError,
        set: _setIdentifierChangeTokenExpiredError,
      );

  static IdentifierChangeTokenExpiredError
  _getIdentifierChangeTokenExpiredError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError root,
  ) => root.identifierChangeTokenExpiredError;

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  _setIdentifierChangeTokenExpiredError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError root,
    IdentifierChangeTokenExpiredError value,
  ) => root.copyWith(identifierChangeTokenExpiredError: value);
}

/// Typed lenses over [UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorLenses {
  const UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorLenses();

  ZorphyLens<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    IdentifierChangeTokenInvalidError
  >
  get identifierChangeTokenInvalidError =>
      const ZorphyLens<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
        IdentifierChangeTokenInvalidError
      >(
        path: UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
            .identifierChangeTokenInvalidErrorPointer,
        get: _getIdentifierChangeTokenInvalidError,
        set: _setIdentifierChangeTokenInvalidError,
      );

  static IdentifierChangeTokenInvalidError
  _getIdentifierChangeTokenInvalidError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError root,
  ) => root.identifierChangeTokenInvalidError;

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  _setIdentifierChangeTokenInvalidError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError root,
    IdentifierChangeTokenInvalidError value,
  ) => root.copyWith(identifierChangeTokenInvalidError: value);
}

/// Typed lenses over [UpdateCustomerEmailAddressResultNativeAuthStrategyError] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressResultNativeAuthStrategyError.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses {
  const UpdateCustomerEmailAddressResultNativeAuthStrategyErrorLenses();

  ZorphyLens<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  get nativeAuthStrategyError =>
      const ZorphyLens<
        UpdateCustomerEmailAddressResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        path: UpdateCustomerEmailAddressResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    UpdateCustomerEmailAddressResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static UpdateCustomerEmailAddressResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    UpdateCustomerEmailAddressResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed lenses over [UpdateCustomerEmailAddressResultSuccess] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateCustomerEmailAddressResultSuccess.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateCustomerEmailAddressResultSuccessLenses {
  const UpdateCustomerEmailAddressResultSuccessLenses();

  ZorphyLens<UpdateCustomerEmailAddressResultSuccess, Success> get success =>
      const ZorphyLens<UpdateCustomerEmailAddressResultSuccess, Success>(
        path: UpdateCustomerEmailAddressResultSuccess.successPointer,
        get: _getSuccess,
        set: _setSuccess,
      );

  static Success _getSuccess(UpdateCustomerEmailAddressResultSuccess root) =>
      root.success;

  static UpdateCustomerEmailAddressResultSuccess _setSuccess(
    UpdateCustomerEmailAddressResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorFields.all`.
abstract final class UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorFields {
  static const ZorphyField<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    IdentifierChangeTokenExpiredError
  >
  identifierChangeTokenExpiredError =
      ZorphyField<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
        IdentifierChangeTokenExpiredError
      >(
        name: 'identifierChangeTokenExpiredError',
        jsonKey: 'identifierChangeTokenExpiredError',
        pointer:
            UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
                .identifierChangeTokenExpiredErrorPointer,
        get: _getIdentifierChangeTokenExpiredError,
        set: _setIdentifierChangeTokenExpiredError,
      );

  static final List<
    ZorphyField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
      Object?
    >
  >
  all = List.unmodifiable([identifierChangeTokenExpiredError.asObject]);

  static IdentifierChangeTokenExpiredError
  _getIdentifierChangeTokenExpiredError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError root,
  ) => root.identifierChangeTokenExpiredError;

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  _setIdentifierChangeTokenExpiredError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError root,
    IdentifierChangeTokenExpiredError value,
  ) => root.copyWith(identifierChangeTokenExpiredError: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorFields.all`.
abstract final class UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorFields {
  static const ZorphyField<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    IdentifierChangeTokenInvalidError
  >
  identifierChangeTokenInvalidError =
      ZorphyField<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
        IdentifierChangeTokenInvalidError
      >(
        name: 'identifierChangeTokenInvalidError',
        jsonKey: 'identifierChangeTokenInvalidError',
        pointer:
            UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
                .identifierChangeTokenInvalidErrorPointer,
        get: _getIdentifierChangeTokenInvalidError,
        set: _setIdentifierChangeTokenInvalidError,
      );

  static final List<
    ZorphyField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
      Object?
    >
  >
  all = List.unmodifiable([identifierChangeTokenInvalidError.asObject]);

  static IdentifierChangeTokenInvalidError
  _getIdentifierChangeTokenInvalidError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError root,
  ) => root.identifierChangeTokenInvalidError;

  static UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  _setIdentifierChangeTokenInvalidError(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError root,
    IdentifierChangeTokenInvalidError value,
  ) => root.copyWith(identifierChangeTokenInvalidError: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressResultNativeAuthStrategyError] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressResultNativeAuthStrategyErrorFields.all`.
abstract final class UpdateCustomerEmailAddressResultNativeAuthStrategyErrorFields {
  static const ZorphyField<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError,
    NativeAuthStrategyError
  >
  nativeAuthStrategyError =
      ZorphyField<
        UpdateCustomerEmailAddressResultNativeAuthStrategyError,
        NativeAuthStrategyError
      >(
        name: 'nativeAuthStrategyError',
        jsonKey: 'nativeAuthStrategyError',
        pointer: UpdateCustomerEmailAddressResultNativeAuthStrategyError
            .nativeAuthStrategyErrorPointer,
        get: _getNativeAuthStrategyError,
        set: _setNativeAuthStrategyError,
      );

  static final List<
    ZorphyField<
      UpdateCustomerEmailAddressResultNativeAuthStrategyError,
      Object?
    >
  >
  all = List.unmodifiable([nativeAuthStrategyError.asObject]);

  static NativeAuthStrategyError _getNativeAuthStrategyError(
    UpdateCustomerEmailAddressResultNativeAuthStrategyError root,
  ) => root.nativeAuthStrategyError;

  static UpdateCustomerEmailAddressResultNativeAuthStrategyError
  _setNativeAuthStrategyError(
    UpdateCustomerEmailAddressResultNativeAuthStrategyError root,
    NativeAuthStrategyError value,
  ) => root.copyWith(nativeAuthStrategyError: value);
}

/// Typed field descriptors over [UpdateCustomerEmailAddressResultSuccess] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateCustomerEmailAddressResultSuccessFields.all`.
abstract final class UpdateCustomerEmailAddressResultSuccessFields {
  static const ZorphyField<UpdateCustomerEmailAddressResultSuccess, Success>
  success = ZorphyField<UpdateCustomerEmailAddressResultSuccess, Success>(
    name: 'success',
    jsonKey: 'success',
    pointer: UpdateCustomerEmailAddressResultSuccess.successPointer,
    get: _getSuccess,
    set: _setSuccess,
  );

  static final List<
    ZorphyField<UpdateCustomerEmailAddressResultSuccess, Object?>
  >
  all = List.unmodifiable([success.asObject]);

  static Success _getSuccess(UpdateCustomerEmailAddressResultSuccess root) =>
      root.success;

  static UpdateCustomerEmailAddressResultSuccess _setSuccess(
    UpdateCustomerEmailAddressResultSuccess root,
    Success value,
  ) => root.copyWith(success: value);
}

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
        > {
  const _UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
      Object?
    >(
      'identifierChangeTokenExpiredError',
      (entity) => entity.identifierChangeTokenExpiredError,
      (entity, value) => entity.copyWith(
        identifierChangeTokenExpiredError:
            value as IdentifierChangeTokenExpiredError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
        .identifierChangeTokenExpiredErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
        .identifierChangeTokenExpiredErrorPointer,
  ];

  String get typeName {
    return 'UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
        Object?
      >(
        'identifierChangeTokenExpiredError',
        (entity) => entity.identifierChangeTokenExpiredError,
        (entity, value) => entity.copyWith(
          identifierChangeTokenExpiredError:
              value as IdentifierChangeTokenExpiredError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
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

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
        > {
  const _UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
      Object?
    >(
      'identifierChangeTokenInvalidError',
      (entity) => entity.identifierChangeTokenInvalidError,
      (entity, value) => entity.copyWith(
        identifierChangeTokenInvalidError:
            value as IdentifierChangeTokenInvalidError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
        .identifierChangeTokenInvalidErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
        .identifierChangeTokenInvalidErrorPointer,
  ];

  String get typeName {
    return 'UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
        Object?
      >(
        'identifierChangeTokenInvalidError',
        (entity) => entity.identifierChangeTokenInvalidError,
        (entity, value) => entity.copyWith(
          identifierChangeTokenInvalidError:
              value as IdentifierChangeTokenInvalidError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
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

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressResultNativeAuthStrategyError] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressResultNativeAuthStrategyErrorDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateCustomerEmailAddressResultNativeAuthStrategyError
        > {
  const _UpdateCustomerEmailAddressResultNativeAuthStrategyErrorDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultNativeAuthStrategyError,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultNativeAuthStrategyError,
      Object?
    >(
      'nativeAuthStrategyError',
      (entity) => entity.nativeAuthStrategyError,
      (entity, value) => entity.copyWith(
        nativeAuthStrategyError: value as NativeAuthStrategyError,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerEmailAddressResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerEmailAddressResultNativeAuthStrategyError
        .nativeAuthStrategyErrorPointer,
  ];

  String get typeName {
    return 'UpdateCustomerEmailAddressResultNativeAuthStrategyError';
  }

  List<
    ZorphyDescriptorField<
      UpdateCustomerEmailAddressResultNativeAuthStrategyError,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateCustomerEmailAddressResultNativeAuthStrategyError,
        Object?
      >(
        'nativeAuthStrategyError',
        (entity) => entity.nativeAuthStrategyError,
        (entity, value) => entity.copyWith(
          nativeAuthStrategyError: value as NativeAuthStrategyError,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateCustomerEmailAddressResultNativeAuthStrategyError entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerEmailAddressResultNativeAuthStrategyError>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerEmailAddressResultNativeAuthStrategyError,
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

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressResultSuccess] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressResultSuccessDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerEmailAddressResultSuccess> {
  const _UpdateCustomerEmailAddressResultSuccessDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerEmailAddressResultSuccess, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateCustomerEmailAddressResultSuccess, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as Success),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateCustomerEmailAddressResultSuccess.successPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateCustomerEmailAddressResultSuccess.successPointer,
  ];

  String get typeName {
    return 'UpdateCustomerEmailAddressResultSuccess';
  }

  List<ZorphyDescriptorField<UpdateCustomerEmailAddressResultSuccess, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateCustomerEmailAddressResultSuccess, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as Success),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateCustomerEmailAddressResultSuccess entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerEmailAddressResultSuccess> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressResultSuccess.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerEmailAddressResultSuccess, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateCustomerEmailAddressResultSuccess,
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

/// The reflection-free value descriptor for [UpdateCustomerEmailAddressResult] (arrrrny/zorphy#1167).
final class _UpdateCustomerEmailAddressResultDescriptor
    implements ZorphyValueDescriptor<UpdateCustomerEmailAddressResult> {
  const _UpdateCustomerEmailAddressResultDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateCustomerEmailAddressResult, Object?>
  >
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'UpdateCustomerEmailAddressResult';
  }

  List<ZorphyDescriptorField<UpdateCustomerEmailAddressResult, Object?>>
  get fields {
    return [];
  }

  Map<String, Object?> toWire(UpdateCustomerEmailAddressResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateCustomerEmailAddressResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateCustomerEmailAddressResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateCustomerEmailAddressResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateCustomerEmailAddressResult, Object?>?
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

extension UpdateCustomerEmailAddressResultWhenE
    on UpdateCustomerEmailAddressResult {
  T when<T>({
    required T Function(
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    )
    updateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    required T Function(
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    )
    updateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    required T Function(UpdateCustomerEmailAddressResultNativeAuthStrategyError)
    updateCustomerEmailAddressResultNativeAuthStrategyError,
    required T Function(UpdateCustomerEmailAddressResultSuccess)
    updateCustomerEmailAddressResultSuccess,
  }) {
    return switch (this) {
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError value =>
        updateCustomerEmailAddressResultIdentifierChangeTokenExpiredError(
          value,
        ),
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError value =>
        updateCustomerEmailAddressResultIdentifierChangeTokenInvalidError(
          value,
        ),
      UpdateCustomerEmailAddressResultNativeAuthStrategyError value =>
        updateCustomerEmailAddressResultNativeAuthStrategyError(value),
      UpdateCustomerEmailAddressResultSuccess value =>
        updateCustomerEmailAddressResultSuccess(value),
    };
  }

  T maybeWhen<T>({
    T Function(
      UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    )?
    updateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
    T Function(
      UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    )?
    updateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
    T Function(UpdateCustomerEmailAddressResultNativeAuthStrategyError)?
    updateCustomerEmailAddressResultNativeAuthStrategyError,
    T Function(UpdateCustomerEmailAddressResultSuccess)?
    updateCustomerEmailAddressResultSuccess,
    required T Function() orElse,
  }) {
    final self = this;
    if (self
        is UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError) {
      final callback =
          updateCustomerEmailAddressResultIdentifierChangeTokenExpiredError;
      return callback == null ? orElse() : callback(self);
    }
    if (self
        is UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError) {
      final callback =
          updateCustomerEmailAddressResultIdentifierChangeTokenInvalidError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateCustomerEmailAddressResultNativeAuthStrategyError) {
      final callback = updateCustomerEmailAddressResultNativeAuthStrategyError;
      return callback == null ? orElse() : callback(self);
    }
    if (self is UpdateCustomerEmailAddressResultSuccess) {
      final callback = updateCustomerEmailAddressResultSuccess;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredErrorMorphing
    on UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  changeToUpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError({
    required IdentifierChangeTokenInvalidError
    identifierChangeTokenInvalidError,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted(
      identifierChangeTokenInvalidError: identifierChangeTokenInvalidError,
    );
  }

  UpdateCustomerEmailAddressResultNativeAuthStrategyError
  changeToUpdateCustomerEmailAddressResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  UpdateCustomerEmailAddressResultSuccess
  changeToUpdateCustomerEmailAddressResultSuccess({required Success success}) {
    return UpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success,
    );
  }
}

extension UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidErrorMorphing
    on UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  changeToUpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError({
    required IdentifierChangeTokenExpiredError
    identifierChangeTokenExpiredError,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted(
      identifierChangeTokenExpiredError: identifierChangeTokenExpiredError,
    );
  }

  UpdateCustomerEmailAddressResultNativeAuthStrategyError
  changeToUpdateCustomerEmailAddressResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }

  UpdateCustomerEmailAddressResultSuccess
  changeToUpdateCustomerEmailAddressResultSuccess({required Success success}) {
    return UpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success,
    );
  }
}

extension UpdateCustomerEmailAddressResultNativeAuthStrategyErrorMorphing
    on UpdateCustomerEmailAddressResultNativeAuthStrategyError {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  changeToUpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError({
    required IdentifierChangeTokenExpiredError
    identifierChangeTokenExpiredError,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted(
      identifierChangeTokenExpiredError: identifierChangeTokenExpiredError,
    );
  }

  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  changeToUpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError({
    required IdentifierChangeTokenInvalidError
    identifierChangeTokenInvalidError,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted(
      identifierChangeTokenInvalidError: identifierChangeTokenInvalidError,
    );
  }

  UpdateCustomerEmailAddressResultSuccess
  changeToUpdateCustomerEmailAddressResultSuccess({required Success success}) {
    return UpdateCustomerEmailAddressResultSuccess.fromTrusted(
      success: success,
    );
  }
}

extension UpdateCustomerEmailAddressResultSuccessMorphing
    on UpdateCustomerEmailAddressResultSuccess {
  UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError
  changeToUpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError({
    required IdentifierChangeTokenExpiredError
    identifierChangeTokenExpiredError,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromTrusted(
      identifierChangeTokenExpiredError: identifierChangeTokenExpiredError,
    );
  }

  UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError
  changeToUpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError({
    required IdentifierChangeTokenInvalidError
    identifierChangeTokenInvalidError,
  }) {
    return UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromTrusted(
      identifierChangeTokenInvalidError: identifierChangeTokenInvalidError,
    );
  }

  UpdateCustomerEmailAddressResultNativeAuthStrategyError
  changeToUpdateCustomerEmailAddressResultNativeAuthStrategyError({
    required NativeAuthStrategyError nativeAuthStrategyError,
  }) {
    return UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromTrusted(
      nativeAuthStrategyError: nativeAuthStrategyError,
    );
  }
}

final class UpdateCustomerEmailAddressResultWireCodecs {
  UpdateCustomerEmailAddressResultWireCodecs._();

  static final ZorphyWireCodecTable<UpdateCustomerEmailAddressResult>
  table = ZorphyWireCodecTable<UpdateCustomerEmailAddressResult>(<
    ZorphyWireCodecEntry<UpdateCustomerEmailAddressResult>
  >[
    ZorphyWireCodecEntry<UpdateCustomerEmailAddressResult>(
      typeName: 'update_customer_email_address_result_identifier_change_token_expired_error',
      matches: (Object? value) =>
          value
              is UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError,
      encode: (UpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerEmailAddressResultIdentifierChangeTokenExpiredError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateCustomerEmailAddressResult>(
      typeName: 'update_customer_email_address_result_identifier_change_token_invalid_error',
      matches: (Object? value) =>
          value
              is UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError,
      encode: (UpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromWire(
            wire,
          ).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerEmailAddressResultIdentifierChangeTokenInvalidError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateCustomerEmailAddressResult>(
      typeName:
          'update_customer_email_address_result_native_auth_strategy_error',
      matches: (Object? value) =>
          value is UpdateCustomerEmailAddressResultNativeAuthStrategyError,
      encode: (UpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerEmailAddressResultNativeAuthStrategyError.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<UpdateCustomerEmailAddressResult>(
      typeName: 'update_customer_email_address_result_success',
      matches: (Object? value) =>
          value is UpdateCustomerEmailAddressResultSuccess,
      encode: (UpdateCustomerEmailAddressResult value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          UpdateCustomerEmailAddressResultSuccess.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              UpdateCustomerEmailAddressResultSuccess.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
