// dart format width=80
part of 'payment.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Payment
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Payment.fromTrusted({
    required this.amount,
    required this.createdAt,
    this.errorMessage,
    required this.id,
    this.metadata,
    required this.method,
    required List<Refund> refunds,
    required this.state,
    this.transactionId,
    required this.updatedAt,
  }) : refunds = List<Refund>.unmodifiable(refunds);

  final ZfaMoney amount;

  final DateTime createdAt;

  final String? errorMessage;

  final String id;

  final Object? metadata;

  final String method;

  final List<Refund> refunds;

  final String state;

  final String? transactionId;

  final DateTime updatedAt;

  static const PaymentLenses lenses = PaymentLenses();

  static const ZorphySingleKeyDescriptor<Payment> descriptor =
      _PaymentDescriptor._();

  static const String amountPointer = '/amount';

  static const String createdAtPointer = '/createdAt';

  static const String errorMessagePointer = '/errorMessage';

  static const String idPointer = '/id';

  static const String metadataPointer = '/metadata';

  static const String methodPointer = '/method';

  static const String refundsPointer = '/refunds';

  static const String statePointer = '/state';

  static const String transactionIdPointer = '/transactionId';

  static const String updatedAtPointer = '/updatedAt';

  PaymentCopyWith get copyWith => _PaymentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Payment &&
        this.amount == other.amount &&
        this.createdAt == other.createdAt &&
        this.errorMessage == other.errorMessage &&
        this.id == other.id &&
        this.metadata == other.metadata &&
        this.method == other.method &&
        ZorphyCollections.equals(this.refunds, other.refunds) &&
        this.state == other.state &&
        this.transactionId == other.transactionId &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    amount,
    createdAt,
    errorMessage,
    id,
    metadata,
    method,
    ZorphyCollections.hash(refunds),
    state,
    transactionId,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Payment(amount: ${amount}, createdAt: ${createdAt}, errorMessage: ${errorMessage}, id: ${id}, metadata: ${metadata}, method: ${method}, refunds: ${refunds}, state: ${state}, transactionId: ${transactionId}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Payment> fromWire(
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
      return BoundaryErr<Payment>(
        targetType: 'Payment',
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
          'amount',
          'createdAt',
          'errorMessage',
          'id',
          'metadata',
          'method',
          'refunds',
          'state',
          'transactionId',
          'updatedAt',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_errorMessage = rawMap['errorMessage'];
    String? _errorMessage;
    if (raw_errorMessage != null) {
      _errorMessage = _boundaryAs<String>(
        raw_errorMessage,
        errorMessagePointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_metadata = rawMap['metadata'];
    Object? _metadata;
    if (raw_metadata != null) {
      _metadata = _boundaryAs<Object>(
        raw_metadata,
        metadataPointer,
        violations,
      );
    }
    final Object? raw_method = rawMap['method'];
    final String? _method = _boundaryAs<String>(
      raw_method,
      methodPointer,
      violations,
    );
    final Object? raw_refunds = rawMap['refunds'];
    List<Refund>? _refunds;
    final list_refunds = _boundaryList(raw_refunds, refundsPointer, violations);
    if (list_refunds != null) {
      final decoded_refunds = <Refund>[];
      for (var i = 0; i < list_refunds.length; i++) {
        final path_refunds = refundsPointer + '[$i]';
        final element_refunds = _boundaryObject(
          list_refunds[i],
          path_refunds,
          violations,
        );
        if (element_refunds != null) {
          Refund.fromWire(
            element_refunds,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_refunds.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_refunds),
            ),
          );
        }
      }
      _refunds = decoded_refunds;
    }
    final Object? raw_state = rawMap['state'];
    final String? _state = _boundaryAs<String>(
      raw_state,
      statePointer,
      violations,
    );
    final Object? raw_transactionId = rawMap['transactionId'];
    String? _transactionId;
    if (raw_transactionId != null) {
      _transactionId = _boundaryAs<String>(
        raw_transactionId,
        transactionIdPointer,
        violations,
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Payment>(
        targetType: 'Payment',
        violations: violations,
      );
    }
    return BoundaryOk<Payment>(
      Payment.fromTrusted(
        amount: _amount!,
        createdAt: _createdAt!,
        errorMessage: _errorMessage,
        id: _id!,
        metadata: _metadata,
        method: _method!,
        refunds: _refunds!,
        state: _state!,
        transactionId: _transactionId,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Payment',
      );
    }
    final map = <String, Object?>{};
    map['amount'] = this.amount.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['createdAt'] = this.createdAt.toIso8601String();
    final _errorMessage = this.errorMessage;
    if (_errorMessage != null) {
      map['errorMessage'] = _errorMessage;
    }
    map['id'] = this.id;
    final _metadata = this.metadata;
    if (_metadata != null) {
      map['metadata'] = _metadata;
    }
    map['method'] = this.method;
    map['refunds'] = this.refunds
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['state'] = this.state;
    final _transactionId = this.transactionId;
    if (_transactionId != null) {
      map['transactionId'] = _transactionId;
    }
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Payment> fromJson(Map<String, dynamic> json) {
    return Payment.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Payment].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Payment, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      amountPointer => ZorphyLens<Payment, Object?>(
        path: amountPointer,
        get: (root) => root.amount,
        set: (root, value) => root.copyWith(amount: value as ZfaMoney),
      ),
      createdAtPointer => ZorphyLens<Payment, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      errorMessagePointer => ZorphyLens<Payment, Object?>(
        path: errorMessagePointer,
        get: (root) => root.errorMessage,
        set: (root, value) => root.copyWith(errorMessage: value as String?),
      ),
      idPointer => ZorphyLens<Payment, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      metadataPointer => ZorphyLens<Payment, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) => root.copyWith(metadata: value),
      ),
      methodPointer => ZorphyLens<Payment, Object?>(
        path: methodPointer,
        get: (root) => root.method,
        set: (root, value) => root.copyWith(method: value as String),
      ),
      refundsPointer => ZorphyLens<Payment, Object?>(
        path: refundsPointer,
        get: (root) => root.refunds,
        set: (root, value) => root.copyWith(refunds: value as List<Refund>),
      ),
      statePointer => ZorphyLens<Payment, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as String),
      ),
      transactionIdPointer => ZorphyLens<Payment, Object?>(
        path: transactionIdPointer,
        get: (root) => root.transactionId,
        set: (root, value) => root.copyWith(transactionId: value as String?),
      ),
      updatedAtPointer => ZorphyLens<Payment, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentCopyWith {
  Payment call({
    ZfaMoney? amount,
    DateTime? createdAt,
    Object? errorMessage = _sentinel,
    String? id,
    Object? metadata = _sentinel,
    String? method,
    List<Refund>? refunds,
    String? state,
    Object? transactionId = _sentinel,
    DateTime? updatedAt,
  });
}

final class _PaymentCopyWith implements PaymentCopyWith {
  const _PaymentCopyWith(this._value);

  final Payment _value;

  @override
  Payment call({
    Object? amount,
    Object? createdAt,
    Object? errorMessage = _sentinel,
    Object? id,
    Object? metadata = _sentinel,
    Object? method,
    Object? refunds,
    Object? state,
    Object? transactionId = _sentinel,
    Object? updatedAt,
  }) {
    _value;
    return Payment.fromTrusted(
      amount: amount == null ? _value.amount : amount as ZfaMoney,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      errorMessage: _zorphyCopyWithIdentical(errorMessage, _sentinel)
          ? _value.errorMessage
          : errorMessage as String?,
      id: id == null ? _value.id : id as String,
      metadata: _zorphyCopyWithIdentical(metadata, _sentinel)
          ? _value.metadata
          : metadata,
      method: method == null ? _value.method : method as String,
      refunds: refunds == null ? _value.refunds : refunds as List<Refund>,
      state: state == null ? _value.state : state as String,
      transactionId: _zorphyCopyWithIdentical(transactionId, _sentinel)
          ? _value.transactionId
          : transactionId as String?,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class PaymentPatch implements ZorphyPatch<Payment> {
  PaymentPatch({
    PatchValue<ZfaMoney> amount = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String?> errorMessage = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<Object?> metadata = const PatchValue.unchanged(),
    PatchValue<String> method = const PatchValue.unchanged(),
    PatchValue<List<Refund>> refunds = const PatchValue.unchanged(),
    PatchValue<String> state = const PatchValue.unchanged(),
    PatchValue<String?> transactionId = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : amount = amount,
       createdAt = createdAt,
       errorMessage = errorMessage,
       id = id,
       metadata = metadata,
       method = method,
       refunds = refunds,
       state = state,
       transactionId = transactionId,
       updatedAt = updatedAt;

  final PatchValue<ZfaMoney> amount;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String?> errorMessage;

  final PatchValue<String> id;

  final PatchValue<Object?> metadata;

  final PatchValue<String> method;

  final PatchValue<List<Refund>> refunds;

  final PatchValue<String> state;

  final PatchValue<String?> transactionId;

  final PatchValue<DateTime> updatedAt;

  PaymentPatch withAmount(ZfaMoney value) {
    return PaymentPatch(
      amount: PatchValue.set(value),
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: this.metadata,
      method: this.method,
      refunds: this.refunds,
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withCreatedAt(DateTime value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: PatchValue.set(value),
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: this.metadata,
      method: this.method,
      refunds: this.refunds,
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withErrorMessage(String? value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: PatchValue.set(value),
      id: this.id,
      metadata: this.metadata,
      method: this.method,
      refunds: this.refunds,
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withId(String value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: PatchValue.set(value),
      metadata: this.metadata,
      method: this.method,
      refunds: this.refunds,
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withMetadata(Object? value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: PatchValue.set(value),
      method: this.method,
      refunds: this.refunds,
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withMethod(String value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: this.metadata,
      method: PatchValue.set(value),
      refunds: this.refunds,
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withRefunds(List<Refund> value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: this.metadata,
      method: this.method,
      refunds: PatchValue.set(value),
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withState(String value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: this.metadata,
      method: this.method,
      refunds: this.refunds,
      state: PatchValue.set(value),
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withTransactionId(String? value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: this.metadata,
      method: this.method,
      refunds: this.refunds,
      state: this.state,
      transactionId: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  PaymentPatch withUpdatedAt(DateTime value) {
    return PaymentPatch(
      amount: this.amount,
      createdAt: this.createdAt,
      errorMessage: this.errorMessage,
      id: this.id,
      metadata: this.metadata,
      method: this.method,
      refunds: this.refunds,
      state: this.state,
      transactionId: this.transactionId,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return amount.isUnchanged &&
        createdAt.isUnchanged &&
        errorMessage.isUnchanged &&
        id.isUnchanged &&
        metadata.isUnchanged &&
        method.isUnchanged &&
        refunds.isUnchanged &&
        state.isUnchanged &&
        transactionId.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.amount.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.amountPointer
            : '${Payment.amountPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.createdAtPointer
            : '${Payment.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.errorMessage.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.errorMessagePointer
            : '${Payment.errorMessagePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Payment.idPointer : '${Payment.idPointer}$pointer',
      );
    }
    for (final pointer in this.metadata.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.metadataPointer
            : '${Payment.metadataPointer}$pointer',
      );
    }
    for (final pointer in this.method.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.methodPointer
            : '${Payment.methodPointer}$pointer',
      );
    }
    for (final pointer in this.refunds.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.refundsPointer
            : '${Payment.refundsPointer}$pointer',
      );
    }
    for (final pointer in this.state.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.statePointer
            : '${Payment.statePointer}$pointer',
      );
    }
    for (final pointer in this.transactionId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.transactionIdPointer
            : '${Payment.transactionIdPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Payment.updatedAtPointer
            : '${Payment.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Payment apply(covariant Payment target) {
    if (isEmpty) return target;
    return target.copyWith(
      amount: this.amount.isUnchanged ? target.amount : this.amount.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      errorMessage: this.errorMessage.isUnchanged
          ? target.errorMessage
          : this.errorMessage.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      metadata: this.metadata.isUnchanged
          ? target.metadata
          : this.metadata.valueOrNull,
      method: this.method.isUnchanged ? target.method : this.method.valueOrNull,
      refunds: this.refunds.isUnchanged
          ? target.refunds
          : this.refunds.valueOrNull,
      state: this.state.isUnchanged ? target.state : this.state.valueOrNull,
      transactionId: this.transactionId.isUnchanged
          ? target.transactionId
          : this.transactionId.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  PaymentPatch compose(ZorphyPatch<Payment> next) {
    if (next.isEmpty) return this;
    if (next is! PaymentPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'PaymentPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return PaymentPatch(
      amount: next.amount.isUnchanged ? this.amount : next.amount,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      errorMessage: next.errorMessage.isUnchanged
          ? this.errorMessage
          : next.errorMessage,
      id: next.id.isUnchanged ? this.id : next.id,
      metadata: next.metadata.isUnchanged ? this.metadata : next.metadata,
      method: next.method.isUnchanged ? this.method : next.method,
      refunds: next.refunds.isUnchanged ? this.refunds : next.refunds,
      state: next.state.isUnchanged ? this.state : next.state,
      transactionId: next.transactionId.isUnchanged
          ? this.transactionId
          : next.transactionId,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  PaymentPatch invert(Payment before) {
    return PaymentPatch(
      amount: this.amount.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.amount),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      errorMessage: this.errorMessage.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.errorMessage),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      metadata: this.metadata.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.metadata),
      method: this.method.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.method),
      refunds: this.refunds.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.refunds),
      state: this.state.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.state),
      transactionId: this.transactionId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.transactionId),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.amount.isSet) wire['amount'] = this.amount.valueOrNull?.toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.errorMessage.isSet)
      wire['errorMessage'] = this.errorMessage.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.metadata.isSet) wire['metadata'] = this.metadata.valueOrNull;
    if (this.method.isSet) wire['method'] = this.method.valueOrNull;
    if (this.refunds.isSet)
      wire['refunds'] = this.refunds.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.state.isSet) wire['state'] = this.state.valueOrNull;
    if (this.transactionId.isSet)
      wire['transactionId'] = this.transactionId.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Payment',
      'patchKind': 'Payment',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static PaymentPatch diff(Payment previous, Payment next) {
    if (identical(previous, next)) return PaymentPatch();
    final patch_amount = previous.amount != next.amount
        ? PatchValue<ZfaMoney>.set(next.amount)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_errorMessage = previous.errorMessage != next.errorMessage
        ? PatchValue<String?>.set(next.errorMessage)
        : const PatchValue<String?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_metadata = previous.metadata != next.metadata
        ? PatchValue<Object?>.set(next.metadata)
        : const PatchValue<Object?>.unchanged();
    final patch_method = previous.method != next.method
        ? PatchValue<String>.set(next.method)
        : const PatchValue<String>.unchanged();
    final patch_refunds =
        !zorphyCollectionEquals(previous.refunds, next.refunds)
        ? PatchValue<List<Refund>>.set(next.refunds)
        : const PatchValue<List<Refund>>.unchanged();
    final patch_state = previous.state != next.state
        ? PatchValue<String>.set(next.state)
        : const PatchValue<String>.unchanged();
    final patch_transactionId = previous.transactionId != next.transactionId
        ? PatchValue<String?>.set(next.transactionId)
        : const PatchValue<String?>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return PaymentPatch(
      amount: patch_amount,
      createdAt: patch_createdAt,
      errorMessage: patch_errorMessage,
      id: patch_id,
      metadata: patch_metadata,
      method: patch_method,
      refunds: patch_refunds,
      state: patch_state,
      transactionId: patch_transactionId,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<PaymentPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<ZfaMoney>? amountValue;
    if (ops != null && ops.containsKey('amount')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['amount'],
        '$prefix/amount',
        violations,
      );
      amountValue = (() {
        final amountDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/amount',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ZfaMoney?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/amount'),
                  );
                  return null;
                });
        })();
        return amountDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(amountDecoded);
      })();
    }
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<String?>? errorMessageValue;
    if (ops != null && ops.containsKey('errorMessage')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['errorMessage'],
        '$prefix/errorMessage',
        violations,
      );
      errorMessageValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final errorMessageDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/errorMessage',
          violations,
        );
        return errorMessageDecoded == null
            ? null
            : PatchValue<String?>.set(errorMessageDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<Object?>? metadataValue;
    if (ops != null && ops.containsKey('metadata')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['metadata'],
        '$prefix/metadata',
        violations,
      );
      metadataValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final metadataDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/metadata',
          violations,
        );
        return metadataDecoded == null
            ? null
            : PatchValue<Object?>.set(metadataDecoded);
      })();
    }
    PatchValue<String>? methodValue;
    if (ops != null && ops.containsKey('method')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['method'],
        '$prefix/method',
        violations,
      );
      methodValue = (() {
        final methodDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/method',
          violations,
        );
        return methodDecoded == null
            ? null
            : PatchValue<String>.set(methodDecoded);
      })();
    }
    PatchValue<List<Refund>>? refundsValue;
    if (ops != null && ops.containsKey('refunds')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['refunds'],
        '$prefix/refunds',
        violations,
      );
      refundsValue = (() {
        final refundsDecoded = ZorphyPatchWire.listValue<Refund>(
          rawValue,
          '$prefix/refunds',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Refund.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Refund?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return refundsDecoded == null
            ? null
            : PatchValue<List<Refund>>.set(refundsDecoded);
      })();
    }
    PatchValue<String>? stateValue;
    if (ops != null && ops.containsKey('state')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['state'],
        '$prefix/state',
        violations,
      );
      stateValue = (() {
        final stateDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/state',
          violations,
        );
        return stateDecoded == null
            ? null
            : PatchValue<String>.set(stateDecoded);
      })();
    }
    PatchValue<String?>? transactionIdValue;
    if (ops != null && ops.containsKey('transactionId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['transactionId'],
        '$prefix/transactionId',
        violations,
      );
      transactionIdValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final transactionIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/transactionId',
          violations,
        );
        return transactionIdDecoded == null
            ? null
            : PatchValue<String?>.set(transactionIdDecoded);
      })();
    }
    PatchValue<DateTime>? updatedAtValue;
    if (ops != null && ops.containsKey('updatedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['updatedAt'],
        '$prefix/updatedAt',
        violations,
      );
      updatedAtValue = (() {
        final updatedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/updatedAt',
          violations,
        );
        return updatedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(updatedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PaymentPatch>(
        targetType: 'PaymentPatch',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentPatch>(
      PaymentPatch(
        amount: amountValue ?? const PatchValue<ZfaMoney>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        errorMessage:
            errorMessageValue ?? const PatchValue<String?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        metadata: metadataValue ?? const PatchValue<Object?>.unchanged(),
        method: methodValue ?? const PatchValue<String>.unchanged(),
        refunds: refundsValue ?? const PatchValue<List<Refund>>.unchanged(),
        state: stateValue ?? const PatchValue<String>.unchanged(),
        transactionId:
            transactionIdValue ?? const PatchValue<String?>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class PaymentMockData {
  PaymentMockData._();

  static Payment single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'PaymentMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Payment.fromTrusted(
      amount: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      errorMessage: 'errormessage-${seed}',
      id: 'id-${seed}',
      method: 'method-${seed}',
      refunds: [?RefundMockData.maybeSingle(seed: seed, depth: depth + 1)],
      state: 'state-${seed}',
      transactionId: 'transactionid-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Payment? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Payment> list({int count = 10}) {
    return List<Payment>.generate(count, (index) => single(seed: index));
  }

  static PaymentPatch samplePatch() {
    var patch = PaymentPatch();
    patch = patch.withAmount(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withErrorMessage('errormessage-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withMethod('method-${0}');
    patch = patch.withState('state-${0}');
    patch = patch.withTransactionId('transactionid-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class PaymentWireFixtures {
  PaymentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PaymentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('amount'));
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['errorMessage'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('method'));
    maps.add(Map<String, Object?>.of(base)..['method'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('refunds'));
    maps.add(Map<String, Object?>.of(base)..['refunds'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('state'));
    maps.add(Map<String, Object?>.of(base)..['state'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['transactionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [Payment] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Payment.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentLenses {
  const PaymentLenses();

  ZorphyLens<Payment, ZfaMoney> get amount =>
      const ZorphyLens<Payment, ZfaMoney>(
        path: Payment.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static ZfaMoney _getAmount(Payment root) => root.amount;

  static Payment _setAmount(Payment root, ZfaMoney value) =>
      root.copyWith(amount: value);

  ZorphyLens<Payment, DateTime> get createdAt =>
      const ZorphyLens<Payment, DateTime>(
        path: Payment.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Payment root) => root.createdAt;

  static Payment _setCreatedAt(Payment root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Payment, String?> get errorMessage =>
      const ZorphyLens<Payment, String?>(
        path: Payment.errorMessagePointer,
        get: _getErrorMessage,
        set: _setErrorMessage,
      );

  static String? _getErrorMessage(Payment root) => root.errorMessage;

  static Payment _setErrorMessage(Payment root, String? value) =>
      root.copyWith(errorMessage: value);

  ZorphyLens<Payment, String> get id => const ZorphyLens<Payment, String>(
    path: Payment.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Payment root) => root.id;

  static Payment _setId(Payment root, String value) => root.copyWith(id: value);

  ZorphyLens<Payment, Object?> get metadata =>
      const ZorphyLens<Payment, Object?>(
        path: Payment.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Object? _getMetadata(Payment root) => root.metadata;

  static Payment _setMetadata(Payment root, Object? value) =>
      root.copyWith(metadata: value);

  ZorphyLens<Payment, String> get method => const ZorphyLens<Payment, String>(
    path: Payment.methodPointer,
    get: _getMethod,
    set: _setMethod,
  );

  static String _getMethod(Payment root) => root.method;

  static Payment _setMethod(Payment root, String value) =>
      root.copyWith(method: value);

  ZorphyLens<Payment, List<Refund>> get refunds =>
      const ZorphyLens<Payment, List<Refund>>(
        path: Payment.refundsPointer,
        get: _getRefunds,
        set: _setRefunds,
      );

  static List<Refund> _getRefunds(Payment root) => root.refunds;

  static Payment _setRefunds(Payment root, List<Refund> value) =>
      root.copyWith(refunds: value);

  ZorphyLens<Payment, String> get state => const ZorphyLens<Payment, String>(
    path: Payment.statePointer,
    get: _getState,
    set: _setState,
  );

  static String _getState(Payment root) => root.state;

  static Payment _setState(Payment root, String value) =>
      root.copyWith(state: value);

  ZorphyLens<Payment, String?> get transactionId =>
      const ZorphyLens<Payment, String?>(
        path: Payment.transactionIdPointer,
        get: _getTransactionId,
        set: _setTransactionId,
      );

  static String? _getTransactionId(Payment root) => root.transactionId;

  static Payment _setTransactionId(Payment root, String? value) =>
      root.copyWith(transactionId: value);

  ZorphyLens<Payment, DateTime> get updatedAt =>
      const ZorphyLens<Payment, DateTime>(
        path: Payment.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Payment root) => root.updatedAt;

  static Payment _setUpdatedAt(Payment root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Payment] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentFields.all`.
abstract final class PaymentFields {
  static const ZorphyField<Payment, ZfaMoney> amount =
      ZorphyField<Payment, ZfaMoney>(
        name: 'amount',
        jsonKey: 'amount',
        pointer: Payment.amountPointer,
        get: _getAmount,
        set: _setAmount,
      );

  static const ZorphyField<Payment, DateTime> createdAt =
      ZorphyField<Payment, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Payment.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Payment, String?> errorMessage =
      ZorphyField<Payment, String?>(
        name: 'errorMessage',
        jsonKey: 'errorMessage',
        pointer: Payment.errorMessagePointer,
        get: _getErrorMessage,
        set: _setErrorMessage,
      );

  static const ZorphyField<Payment, String> id = ZorphyField<Payment, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Payment.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Payment, Object?> metadata =
      ZorphyField<Payment, Object?>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: Payment.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<Payment, String> method =
      ZorphyField<Payment, String>(
        name: 'method',
        jsonKey: 'method',
        pointer: Payment.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static const ZorphyField<Payment, List<Refund>> refunds =
      ZorphyField<Payment, List<Refund>>(
        name: 'refunds',
        jsonKey: 'refunds',
        pointer: Payment.refundsPointer,
        get: _getRefunds,
        set: _setRefunds,
      );

  static const ZorphyField<Payment, String> state =
      ZorphyField<Payment, String>(
        name: 'state',
        jsonKey: 'state',
        pointer: Payment.statePointer,
        get: _getState,
        set: _setState,
      );

  static const ZorphyField<Payment, String?> transactionId =
      ZorphyField<Payment, String?>(
        name: 'transactionId',
        jsonKey: 'transactionId',
        pointer: Payment.transactionIdPointer,
        get: _getTransactionId,
        set: _setTransactionId,
      );

  static const ZorphyField<Payment, DateTime> updatedAt =
      ZorphyField<Payment, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Payment.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Payment, Object?>> all = List.unmodifiable([
    amount.asObject,
    createdAt.asObject,
    errorMessage.asObject,
    id.asObject,
    metadata.asObject,
    method.asObject,
    refunds.asObject,
    state.asObject,
    transactionId.asObject,
    updatedAt.asObject,
  ]);

  static ZfaMoney _getAmount(Payment root) => root.amount;

  static Payment _setAmount(Payment root, ZfaMoney value) =>
      root.copyWith(amount: value);

  static DateTime _getCreatedAt(Payment root) => root.createdAt;

  static Payment _setCreatedAt(Payment root, DateTime value) =>
      root.copyWith(createdAt: value);

  static String? _getErrorMessage(Payment root) => root.errorMessage;

  static Payment _setErrorMessage(Payment root, String? value) =>
      root.copyWith(errorMessage: value);

  static String _getId(Payment root) => root.id;

  static Payment _setId(Payment root, String value) => root.copyWith(id: value);

  static Object? _getMetadata(Payment root) => root.metadata;

  static Payment _setMetadata(Payment root, Object? value) =>
      root.copyWith(metadata: value);

  static String _getMethod(Payment root) => root.method;

  static Payment _setMethod(Payment root, String value) =>
      root.copyWith(method: value);

  static List<Refund> _getRefunds(Payment root) => root.refunds;

  static Payment _setRefunds(Payment root, List<Refund> value) =>
      root.copyWith(refunds: value);

  static String _getState(Payment root) => root.state;

  static Payment _setState(Payment root, String value) =>
      root.copyWith(state: value);

  static String? _getTransactionId(Payment root) => root.transactionId;

  static Payment _setTransactionId(Payment root, String? value) =>
      root.copyWith(transactionId: value);

  static DateTime _getUpdatedAt(Payment root) => root.updatedAt;

  static Payment _setUpdatedAt(Payment root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Payment] (issue #251).
final class _PaymentDescriptor
    implements
        ZorphySingleKeyDescriptor<Payment>,
        ZorphyPatchWireDecodable<Payment>,
        ZorphyKeyMapDigestible<Payment>,
        ZorphySingleKeyDigestible<Payment> {
  const _PaymentDescriptor._();

  static final List<ZorphyDescriptorField<Payment, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Payment, Object?>(
      'amount',
      (entity) => entity.amount,
      (entity, value) => entity.copyWith(amount: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'errorMessage',
      (entity) => entity.errorMessage,
      (entity, value) => entity.copyWith(errorMessage: value as String?),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'metadata',
      (entity) => entity.metadata,
      (entity, value) => entity.copyWith(metadata: value),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'method',
      (entity) => entity.method,
      (entity, value) => entity.copyWith(method: value as String),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'refunds',
      (entity) => entity.refunds,
      (entity, value) => entity.copyWith(refunds: value as List<Refund>),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'state',
      (entity) => entity.state,
      (entity, value) => entity.copyWith(state: value as String),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'transactionId',
      (entity) => entity.transactionId,
      (entity, value) => entity.copyWith(transactionId: value as String?),
    )),
    (ZorphyDescriptorField<Payment, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Payment.amountPointer,
    Payment.createdAtPointer,
    Payment.errorMessagePointer,
    Payment.idPointer,
    Payment.metadataPointer,
    Payment.methodPointer,
    Payment.refundsPointer,
    Payment.statePointer,
    Payment.transactionIdPointer,
    Payment.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Payment.amountPointer,
    Payment.createdAtPointer,
    Payment.errorMessagePointer,
    Payment.idPointer,
    Payment.metadataPointer,
    Payment.methodPointer,
    Payment.refundsPointer,
    Payment.statePointer,
    Payment.transactionIdPointer,
    Payment.updatedAtPointer,
  ];

  String get typeName {
    return 'Payment';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Payment, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Payment, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Payment, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Payment entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Payment entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Payment',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Payment entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(Payment entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Payment.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Payment',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Payment, Object?>> get fields {
    return [
      ZorphyDescriptorField<Payment, Object?>(
        'amount',
        (entity) => entity.amount,
        (entity, value) => entity.copyWith(amount: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'errorMessage',
        (entity) => entity.errorMessage,
        (entity, value) => entity.copyWith(errorMessage: value as String?),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'method',
        (entity) => entity.method,
        (entity, value) => entity.copyWith(method: value as String),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'refunds',
        (entity) => entity.refunds,
        (entity, value) => entity.copyWith(refunds: value as List<Refund>),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as String),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'transactionId',
        (entity) => entity.transactionId,
        (entity, value) => entity.copyWith(transactionId: value as String?),
      ),
      ZorphyDescriptorField<Payment, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Payment>> get indexes {
    return const <ZorphyIndex<Payment>>[];
  }

  ZorphyPatch<Payment> diff(Payment previous, Payment next) {
    return PaymentPatch.diff(previous, next);
  }

  Payment applyPatch(Payment entity, ZorphyPatch<Payment> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Payment entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Payment> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Payment.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Payment>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return PaymentPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Payment>>>(
          (value) => BoundaryOk<ZorphyPatch<Payment>>(value),
          (error) => BoundaryErr<ZorphyPatch<Payment>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Payment entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Payment, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Payment> a, ZorphyPatch<Payment> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Payment> composePatches(
    ZorphyPatch<Payment> base,
    ZorphyPatch<Payment> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Payment, Object?>? _descriptorByPointer(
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
