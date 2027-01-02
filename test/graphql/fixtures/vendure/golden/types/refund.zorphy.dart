// dart format width=80
part of 'refund.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Refund
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Refund.fromTrusted({
    required this.adjustment,
    required this.createdAt,
    required this.id,
    required this.items,
    required List<RefundLine> lines,
    this.metadata,
    this.method,
    required this.paymentId,
    this.reason,
    required this.shipping,
    required this.state,
    required this.total,
    this.transactionId,
    required this.updatedAt,
  }) : lines = List<RefundLine>.unmodifiable(lines);

  final ZfaMoney adjustment;

  final DateTime createdAt;

  final String id;

  final ZfaMoney items;

  final List<RefundLine> lines;

  final Object? metadata;

  final String? method;

  final String paymentId;

  final String? reason;

  final ZfaMoney shipping;

  final String state;

  final ZfaMoney total;

  final String? transactionId;

  final DateTime updatedAt;

  static const RefundLenses lenses = RefundLenses();

  static const ZorphySingleKeyDescriptor<Refund> descriptor =
      _RefundDescriptor._();

  static const String adjustmentPointer = '/adjustment';

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String itemsPointer = '/items';

  static const String linesPointer = '/lines';

  static const String metadataPointer = '/metadata';

  static const String methodPointer = '/method';

  static const String paymentIdPointer = '/paymentId';

  static const String reasonPointer = '/reason';

  static const String shippingPointer = '/shipping';

  static const String statePointer = '/state';

  static const String totalPointer = '/total';

  static const String transactionIdPointer = '/transactionId';

  static const String updatedAtPointer = '/updatedAt';

  RefundCopyWith get copyWith => _RefundCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Refund &&
        this.adjustment == other.adjustment &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.items == other.items &&
        ZorphyCollections.equals(this.lines, other.lines) &&
        this.metadata == other.metadata &&
        this.method == other.method &&
        this.paymentId == other.paymentId &&
        this.reason == other.reason &&
        this.shipping == other.shipping &&
        this.state == other.state &&
        this.total == other.total &&
        this.transactionId == other.transactionId &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    adjustment,
    createdAt,
    id,
    items,
    ZorphyCollections.hash(lines),
    metadata,
    method,
    paymentId,
    reason,
    shipping,
    state,
    total,
    transactionId,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Refund(adjustment: ${adjustment}, createdAt: ${createdAt}, id: ${id}, items: ${items}, lines: ${lines}, metadata: ${metadata}, method: ${method}, paymentId: ${paymentId}, reason: ${reason}, shipping: ${shipping}, state: ${state}, total: ${total}, transactionId: ${transactionId}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Refund> fromWire(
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
      return BoundaryErr<Refund>(
        targetType: 'Refund',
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
          'adjustment',
          'createdAt',
          'id',
          'items',
          'lines',
          'metadata',
          'method',
          'paymentId',
          'reason',
          'shipping',
          'state',
          'total',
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
    final Object? raw_adjustment = rawMap['adjustment'];
    ZfaMoney? _adjustment;
    final map_adjustment = _boundaryObject(
      raw_adjustment,
      adjustmentPointer,
      violations,
    );
    if (map_adjustment != null) {
      ZfaMoney.fromWire(
        map_adjustment,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _adjustment = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, adjustmentPointer),
        ),
      );
    }
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_items = rawMap['items'];
    ZfaMoney? _items;
    final map_items = _boundaryObject(raw_items, itemsPointer, violations);
    if (map_items != null) {
      ZfaMoney.fromWire(
        map_items,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _items = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, itemsPointer)),
      );
    }
    final Object? raw_lines = rawMap['lines'];
    List<RefundLine>? _lines;
    final list_lines = _boundaryList(raw_lines, linesPointer, violations);
    if (list_lines != null) {
      final decoded_lines = <RefundLine>[];
      for (var i = 0; i < list_lines.length; i++) {
        final path_lines = linesPointer + '[$i]';
        final element_lines = _boundaryObject(
          list_lines[i],
          path_lines,
          violations,
        );
        if (element_lines != null) {
          RefundLine.fromWire(
            element_lines,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_lines.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_lines),
            ),
          );
        }
      }
      _lines = decoded_lines;
    }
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
    String? _method;
    if (raw_method != null) {
      _method = _boundaryAs<String>(raw_method, methodPointer, violations);
    }
    final Object? raw_paymentId = rawMap['paymentId'];
    final String? _paymentId = _boundaryAs<String>(
      raw_paymentId,
      paymentIdPointer,
      violations,
    );
    final Object? raw_reason = rawMap['reason'];
    String? _reason;
    if (raw_reason != null) {
      _reason = _boundaryAs<String>(raw_reason, reasonPointer, violations);
    }
    final Object? raw_shipping = rawMap['shipping'];
    ZfaMoney? _shipping;
    final map_shipping = _boundaryObject(
      raw_shipping,
      shippingPointer,
      violations,
    );
    if (map_shipping != null) {
      ZfaMoney.fromWire(
        map_shipping,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _shipping = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, shippingPointer),
        ),
      );
    }
    final Object? raw_state = rawMap['state'];
    final String? _state = _boundaryAs<String>(
      raw_state,
      statePointer,
      violations,
    );
    final Object? raw_total = rawMap['total'];
    ZfaMoney? _total;
    final map_total = _boundaryObject(raw_total, totalPointer, violations);
    if (map_total != null) {
      ZfaMoney.fromWire(
        map_total,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _total = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, totalPointer)),
      );
    }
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
      return BoundaryErr<Refund>(targetType: 'Refund', violations: violations);
    }
    return BoundaryOk<Refund>(
      Refund.fromTrusted(
        adjustment: _adjustment!,
        createdAt: _createdAt!,
        id: _id!,
        items: _items!,
        lines: _lines!,
        metadata: _metadata,
        method: _method,
        paymentId: _paymentId!,
        reason: _reason,
        shipping: _shipping!,
        state: _state!,
        total: _total!,
        transactionId: _transactionId,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Refund',
      );
    }
    final map = <String, Object?>{};
    map['adjustment'] = this.adjustment.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['createdAt'] = this.createdAt.toIso8601String();
    map['id'] = this.id;
    map['items'] = this.items.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['lines'] = this.lines
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _metadata = this.metadata;
    if (_metadata != null) {
      map['metadata'] = _metadata;
    }
    final _method = this.method;
    if (_method != null) {
      map['method'] = _method;
    }
    map['paymentId'] = this.paymentId;
    final _reason = this.reason;
    if (_reason != null) {
      map['reason'] = _reason;
    }
    map['shipping'] = this.shipping.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['state'] = this.state;
    map['total'] = this.total.toWire(depth: depth + 1, maxDepth: maxDepth);
    final _transactionId = this.transactionId;
    if (_transactionId != null) {
      map['transactionId'] = _transactionId;
    }
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Refund> fromJson(Map<String, dynamic> json) {
    return Refund.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Refund].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Refund, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      adjustmentPointer => ZorphyLens<Refund, Object?>(
        path: adjustmentPointer,
        get: (root) => root.adjustment,
        set: (root, value) => root.copyWith(adjustment: value as ZfaMoney),
      ),
      createdAtPointer => ZorphyLens<Refund, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      idPointer => ZorphyLens<Refund, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      itemsPointer => ZorphyLens<Refund, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as ZfaMoney),
      ),
      linesPointer => ZorphyLens<Refund, Object?>(
        path: linesPointer,
        get: (root) => root.lines,
        set: (root, value) => root.copyWith(lines: value as List<RefundLine>),
      ),
      metadataPointer => ZorphyLens<Refund, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) => root.copyWith(metadata: value),
      ),
      methodPointer => ZorphyLens<Refund, Object?>(
        path: methodPointer,
        get: (root) => root.method,
        set: (root, value) => root.copyWith(method: value as String?),
      ),
      paymentIdPointer => ZorphyLens<Refund, Object?>(
        path: paymentIdPointer,
        get: (root) => root.paymentId,
        set: (root, value) => root.copyWith(paymentId: value as String),
      ),
      reasonPointer => ZorphyLens<Refund, Object?>(
        path: reasonPointer,
        get: (root) => root.reason,
        set: (root, value) => root.copyWith(reason: value as String?),
      ),
      shippingPointer => ZorphyLens<Refund, Object?>(
        path: shippingPointer,
        get: (root) => root.shipping,
        set: (root, value) => root.copyWith(shipping: value as ZfaMoney),
      ),
      statePointer => ZorphyLens<Refund, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as String),
      ),
      totalPointer => ZorphyLens<Refund, Object?>(
        path: totalPointer,
        get: (root) => root.total,
        set: (root, value) => root.copyWith(total: value as ZfaMoney),
      ),
      transactionIdPointer => ZorphyLens<Refund, Object?>(
        path: transactionIdPointer,
        get: (root) => root.transactionId,
        set: (root, value) => root.copyWith(transactionId: value as String?),
      ),
      updatedAtPointer => ZorphyLens<Refund, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class RefundCopyWith {
  Refund call({
    ZfaMoney? adjustment,
    DateTime? createdAt,
    String? id,
    ZfaMoney? items,
    List<RefundLine>? lines,
    Object? metadata = _sentinel,
    Object? method = _sentinel,
    String? paymentId,
    Object? reason = _sentinel,
    ZfaMoney? shipping,
    String? state,
    ZfaMoney? total,
    Object? transactionId = _sentinel,
    DateTime? updatedAt,
  });
}

final class _RefundCopyWith implements RefundCopyWith {
  const _RefundCopyWith(this._value);

  final Refund _value;

  @override
  Refund call({
    Object? adjustment,
    Object? createdAt,
    Object? id,
    Object? items,
    Object? lines,
    Object? metadata = _sentinel,
    Object? method = _sentinel,
    Object? paymentId,
    Object? reason = _sentinel,
    Object? shipping,
    Object? state,
    Object? total,
    Object? transactionId = _sentinel,
    Object? updatedAt,
  }) {
    _value;
    return Refund.fromTrusted(
      adjustment: adjustment == null
          ? _value.adjustment
          : adjustment as ZfaMoney,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      id: id == null ? _value.id : id as String,
      items: items == null ? _value.items : items as ZfaMoney,
      lines: lines == null ? _value.lines : lines as List<RefundLine>,
      metadata: _zorphyCopyWithIdentical(metadata, _sentinel)
          ? _value.metadata
          : metadata,
      method: _zorphyCopyWithIdentical(method, _sentinel)
          ? _value.method
          : method as String?,
      paymentId: paymentId == null ? _value.paymentId : paymentId as String,
      reason: _zorphyCopyWithIdentical(reason, _sentinel)
          ? _value.reason
          : reason as String?,
      shipping: shipping == null ? _value.shipping : shipping as ZfaMoney,
      state: state == null ? _value.state : state as String,
      total: total == null ? _value.total : total as ZfaMoney,
      transactionId: _zorphyCopyWithIdentical(transactionId, _sentinel)
          ? _value.transactionId
          : transactionId as String?,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class RefundPatch implements ZorphyPatch<Refund> {
  RefundPatch({
    PatchValue<ZfaMoney> adjustment = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> items = const PatchValue.unchanged(),
    PatchValue<List<RefundLine>> lines = const PatchValue.unchanged(),
    PatchValue<Object?> metadata = const PatchValue.unchanged(),
    PatchValue<String?> method = const PatchValue.unchanged(),
    PatchValue<String> paymentId = const PatchValue.unchanged(),
    PatchValue<String?> reason = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> shipping = const PatchValue.unchanged(),
    PatchValue<String> state = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> total = const PatchValue.unchanged(),
    PatchValue<String?> transactionId = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : adjustment = adjustment,
       createdAt = createdAt,
       id = id,
       items = items,
       lines = lines,
       metadata = metadata,
       method = method,
       paymentId = paymentId,
       reason = reason,
       shipping = shipping,
       state = state,
       total = total,
       transactionId = transactionId,
       updatedAt = updatedAt;

  final PatchValue<ZfaMoney> adjustment;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> id;

  final PatchValue<ZfaMoney> items;

  final PatchValue<List<RefundLine>> lines;

  final PatchValue<Object?> metadata;

  final PatchValue<String?> method;

  final PatchValue<String> paymentId;

  final PatchValue<String?> reason;

  final PatchValue<ZfaMoney> shipping;

  final PatchValue<String> state;

  final PatchValue<ZfaMoney> total;

  final PatchValue<String?> transactionId;

  final PatchValue<DateTime> updatedAt;

  RefundPatch withAdjustment(ZfaMoney value) {
    return RefundPatch(
      adjustment: PatchValue.set(value),
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withCreatedAt(DateTime value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: PatchValue.set(value),
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withId(String value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: PatchValue.set(value),
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withItems(ZfaMoney value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: PatchValue.set(value),
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withLines(List<RefundLine> value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: PatchValue.set(value),
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withMetadata(Object? value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: PatchValue.set(value),
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withMethod(String? value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: PatchValue.set(value),
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withPaymentId(String value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: PatchValue.set(value),
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withReason(String? value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: PatchValue.set(value),
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withShipping(ZfaMoney value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: PatchValue.set(value),
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withState(String value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: PatchValue.set(value),
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withTotal(ZfaMoney value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: PatchValue.set(value),
      transactionId: this.transactionId,
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withTransactionId(String? value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  RefundPatch withUpdatedAt(DateTime value) {
    return RefundPatch(
      adjustment: this.adjustment,
      createdAt: this.createdAt,
      id: this.id,
      items: this.items,
      lines: this.lines,
      metadata: this.metadata,
      method: this.method,
      paymentId: this.paymentId,
      reason: this.reason,
      shipping: this.shipping,
      state: this.state,
      total: this.total,
      transactionId: this.transactionId,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return adjustment.isUnchanged &&
        createdAt.isUnchanged &&
        id.isUnchanged &&
        items.isUnchanged &&
        lines.isUnchanged &&
        metadata.isUnchanged &&
        method.isUnchanged &&
        paymentId.isUnchanged &&
        reason.isUnchanged &&
        shipping.isUnchanged &&
        state.isUnchanged &&
        total.isUnchanged &&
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
    for (final pointer in this.adjustment.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.adjustmentPointer
            : '${Refund.adjustmentPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.createdAtPointer
            : '${Refund.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Refund.idPointer : '${Refund.idPointer}$pointer',
      );
    }
    for (final pointer in this.items.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.itemsPointer
            : '${Refund.itemsPointer}$pointer',
      );
    }
    for (final pointer in this.lines.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.linesPointer
            : '${Refund.linesPointer}$pointer',
      );
    }
    for (final pointer in this.metadata.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.metadataPointer
            : '${Refund.metadataPointer}$pointer',
      );
    }
    for (final pointer in this.method.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.methodPointer
            : '${Refund.methodPointer}$pointer',
      );
    }
    for (final pointer in this.paymentId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.paymentIdPointer
            : '${Refund.paymentIdPointer}$pointer',
      );
    }
    for (final pointer in this.reason.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.reasonPointer
            : '${Refund.reasonPointer}$pointer',
      );
    }
    for (final pointer in this.shipping.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.shippingPointer
            : '${Refund.shippingPointer}$pointer',
      );
    }
    for (final pointer in this.state.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.statePointer
            : '${Refund.statePointer}$pointer',
      );
    }
    for (final pointer in this.total.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.totalPointer
            : '${Refund.totalPointer}$pointer',
      );
    }
    for (final pointer in this.transactionId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.transactionIdPointer
            : '${Refund.transactionIdPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Refund.updatedAtPointer
            : '${Refund.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Refund apply(covariant Refund target) {
    if (isEmpty) return target;
    return target.copyWith(
      adjustment: this.adjustment.isUnchanged
          ? target.adjustment
          : this.adjustment.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      items: this.items.isUnchanged ? target.items : this.items.valueOrNull,
      lines: this.lines.isUnchanged ? target.lines : this.lines.valueOrNull,
      metadata: this.metadata.isUnchanged
          ? target.metadata
          : this.metadata.valueOrNull,
      method: this.method.isUnchanged ? target.method : this.method.valueOrNull,
      paymentId: this.paymentId.isUnchanged
          ? target.paymentId
          : this.paymentId.valueOrNull,
      reason: this.reason.isUnchanged ? target.reason : this.reason.valueOrNull,
      shipping: this.shipping.isUnchanged
          ? target.shipping
          : this.shipping.valueOrNull,
      state: this.state.isUnchanged ? target.state : this.state.valueOrNull,
      total: this.total.isUnchanged ? target.total : this.total.valueOrNull,
      transactionId: this.transactionId.isUnchanged
          ? target.transactionId
          : this.transactionId.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  RefundPatch compose(ZorphyPatch<Refund> next) {
    if (next.isEmpty) return this;
    if (next is! RefundPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'RefundPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return RefundPatch(
      adjustment: next.adjustment.isUnchanged
          ? this.adjustment
          : next.adjustment,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      id: next.id.isUnchanged ? this.id : next.id,
      items: next.items.isUnchanged ? this.items : next.items,
      lines: next.lines.isUnchanged ? this.lines : next.lines,
      metadata: next.metadata.isUnchanged ? this.metadata : next.metadata,
      method: next.method.isUnchanged ? this.method : next.method,
      paymentId: next.paymentId.isUnchanged ? this.paymentId : next.paymentId,
      reason: next.reason.isUnchanged ? this.reason : next.reason,
      shipping: next.shipping.isUnchanged ? this.shipping : next.shipping,
      state: next.state.isUnchanged ? this.state : next.state,
      total: next.total.isUnchanged ? this.total : next.total,
      transactionId: next.transactionId.isUnchanged
          ? this.transactionId
          : next.transactionId,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  RefundPatch invert(Refund before) {
    return RefundPatch(
      adjustment: this.adjustment.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.adjustment),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      items: this.items.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.items),
      lines: this.lines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lines),
      metadata: this.metadata.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.metadata),
      method: this.method.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.method),
      paymentId: this.paymentId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.paymentId),
      reason: this.reason.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.reason),
      shipping: this.shipping.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.shipping),
      state: this.state.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.state),
      total: this.total.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.total),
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
    if (this.adjustment.isSet)
      wire['adjustment'] = this.adjustment.valueOrNull?.toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.items.isSet) wire['items'] = this.items.valueOrNull?.toWire();
    if (this.lines.isSet)
      wire['lines'] = this.lines.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.metadata.isSet) wire['metadata'] = this.metadata.valueOrNull;
    if (this.method.isSet) wire['method'] = this.method.valueOrNull;
    if (this.paymentId.isSet) wire['paymentId'] = this.paymentId.valueOrNull;
    if (this.reason.isSet) wire['reason'] = this.reason.valueOrNull;
    if (this.shipping.isSet)
      wire['shipping'] = this.shipping.valueOrNull?.toWire();
    if (this.state.isSet) wire['state'] = this.state.valueOrNull;
    if (this.total.isSet) wire['total'] = this.total.valueOrNull?.toWire();
    if (this.transactionId.isSet)
      wire['transactionId'] = this.transactionId.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Refund',
      'patchKind': 'Refund',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static RefundPatch diff(Refund previous, Refund next) {
    if (identical(previous, next)) return RefundPatch();
    final patch_adjustment = previous.adjustment != next.adjustment
        ? PatchValue<ZfaMoney>.set(next.adjustment)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_items = previous.items != next.items
        ? PatchValue<ZfaMoney>.set(next.items)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_lines = !zorphyCollectionEquals(previous.lines, next.lines)
        ? PatchValue<List<RefundLine>>.set(next.lines)
        : const PatchValue<List<RefundLine>>.unchanged();
    final patch_metadata = previous.metadata != next.metadata
        ? PatchValue<Object?>.set(next.metadata)
        : const PatchValue<Object?>.unchanged();
    final patch_method = previous.method != next.method
        ? PatchValue<String?>.set(next.method)
        : const PatchValue<String?>.unchanged();
    final patch_paymentId = previous.paymentId != next.paymentId
        ? PatchValue<String>.set(next.paymentId)
        : const PatchValue<String>.unchanged();
    final patch_reason = previous.reason != next.reason
        ? PatchValue<String?>.set(next.reason)
        : const PatchValue<String?>.unchanged();
    final patch_shipping = previous.shipping != next.shipping
        ? PatchValue<ZfaMoney>.set(next.shipping)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_state = previous.state != next.state
        ? PatchValue<String>.set(next.state)
        : const PatchValue<String>.unchanged();
    final patch_total = previous.total != next.total
        ? PatchValue<ZfaMoney>.set(next.total)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_transactionId = previous.transactionId != next.transactionId
        ? PatchValue<String?>.set(next.transactionId)
        : const PatchValue<String?>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return RefundPatch(
      adjustment: patch_adjustment,
      createdAt: patch_createdAt,
      id: patch_id,
      items: patch_items,
      lines: patch_lines,
      metadata: patch_metadata,
      method: patch_method,
      paymentId: patch_paymentId,
      reason: patch_reason,
      shipping: patch_shipping,
      state: patch_state,
      total: patch_total,
      transactionId: patch_transactionId,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<RefundPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<ZfaMoney>? adjustmentValue;
    if (ops != null && ops.containsKey('adjustment')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['adjustment'],
        '$prefix/adjustment',
        violations,
      );
      adjustmentValue = (() {
        final adjustmentDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/adjustment',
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
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/adjustment',
                    ),
                  );
                  return null;
                });
        })();
        return adjustmentDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(adjustmentDecoded);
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
    PatchValue<ZfaMoney>? itemsValue;
    if (ops != null && ops.containsKey('items')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['items'],
        '$prefix/items',
        violations,
      );
      itemsValue = (() {
        final itemsDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/items',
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
                    ZorphyPatchWire.prefix(error.violations, '$prefix/items'),
                  );
                  return null;
                });
        })();
        return itemsDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(itemsDecoded);
      })();
    }
    PatchValue<List<RefundLine>>? linesValue;
    if (ops != null && ops.containsKey('lines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lines'],
        '$prefix/lines',
        violations,
      );
      linesValue = (() {
        final linesDecoded = ZorphyPatchWire.listValue<RefundLine>(
          rawValue,
          '$prefix/lines',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : RefundLine.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<RefundLine?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return linesDecoded == null
            ? null
            : PatchValue<List<RefundLine>>.set(linesDecoded);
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
    PatchValue<String?>? methodValue;
    if (ops != null && ops.containsKey('method')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['method'],
        '$prefix/method',
        violations,
      );
      methodValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final methodDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/method',
          violations,
        );
        return methodDecoded == null
            ? null
            : PatchValue<String?>.set(methodDecoded);
      })();
    }
    PatchValue<String>? paymentIdValue;
    if (ops != null && ops.containsKey('paymentId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['paymentId'],
        '$prefix/paymentId',
        violations,
      );
      paymentIdValue = (() {
        final paymentIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/paymentId',
          violations,
        );
        return paymentIdDecoded == null
            ? null
            : PatchValue<String>.set(paymentIdDecoded);
      })();
    }
    PatchValue<String?>? reasonValue;
    if (ops != null && ops.containsKey('reason')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['reason'],
        '$prefix/reason',
        violations,
      );
      reasonValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final reasonDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/reason',
          violations,
        );
        return reasonDecoded == null
            ? null
            : PatchValue<String?>.set(reasonDecoded);
      })();
    }
    PatchValue<ZfaMoney>? shippingValue;
    if (ops != null && ops.containsKey('shipping')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['shipping'],
        '$prefix/shipping',
        violations,
      );
      shippingValue = (() {
        final shippingDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/shipping',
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
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/shipping',
                    ),
                  );
                  return null;
                });
        })();
        return shippingDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(shippingDecoded);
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
    PatchValue<ZfaMoney>? totalValue;
    if (ops != null && ops.containsKey('total')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['total'],
        '$prefix/total',
        violations,
      );
      totalValue = (() {
        final totalDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/total',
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
                    ZorphyPatchWire.prefix(error.violations, '$prefix/total'),
                  );
                  return null;
                });
        })();
        return totalDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(totalDecoded);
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
      return BoundaryErr<RefundPatch>(
        targetType: 'RefundPatch',
        violations: violations,
      );
    }
    return BoundaryOk<RefundPatch>(
      RefundPatch(
        adjustment: adjustmentValue ?? const PatchValue<ZfaMoney>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        items: itemsValue ?? const PatchValue<ZfaMoney>.unchanged(),
        lines: linesValue ?? const PatchValue<List<RefundLine>>.unchanged(),
        metadata: metadataValue ?? const PatchValue<Object?>.unchanged(),
        method: methodValue ?? const PatchValue<String?>.unchanged(),
        paymentId: paymentIdValue ?? const PatchValue<String>.unchanged(),
        reason: reasonValue ?? const PatchValue<String?>.unchanged(),
        shipping: shippingValue ?? const PatchValue<ZfaMoney>.unchanged(),
        state: stateValue ?? const PatchValue<String>.unchanged(),
        total: totalValue ?? const PatchValue<ZfaMoney>.unchanged(),
        transactionId:
            transactionIdValue ?? const PatchValue<String?>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class RefundMockData {
  RefundMockData._();

  static Refund single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RefundMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Refund.fromTrusted(
      adjustment: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      items: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      lines: [?RefundLineMockData.maybeSingle(seed: seed, depth: depth + 1)],
      method: 'method-${seed}',
      paymentId: 'paymentid-${seed}',
      reason: 'reason-${seed}',
      shipping: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      state: 'state-${seed}',
      total: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      transactionId: 'transactionid-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Refund? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Refund> list({int count = 10}) {
    return List<Refund>.generate(count, (index) => single(seed: index));
  }

  static RefundPatch samplePatch() {
    var patch = RefundPatch();
    patch = patch.withAdjustment(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withItems(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withMethod('method-${0}');
    patch = patch.withPaymentId('paymentid-${0}');
    patch = patch.withReason('reason-${0}');
    patch = patch.withShipping(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withState('state-${0}');
    patch = patch.withTotal(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withTransactionId('transactionid-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class RefundWireFixtures {
  RefundWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RefundMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('adjustment'));
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('items'));
    maps.add(Map<String, Object?>.of(base)..remove('lines'));
    maps.add(Map<String, Object?>.of(base)..['lines'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['method'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('paymentId'));
    maps.add(Map<String, Object?>.of(base)..['paymentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['reason'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('shipping'));
    maps.add(Map<String, Object?>.of(base)..remove('state'));
    maps.add(Map<String, Object?>.of(base)..['state'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('total'));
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

/// Typed lenses over [Refund] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Refund.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RefundLenses {
  const RefundLenses();

  ZorphyLens<Refund, ZfaMoney> get adjustment =>
      const ZorphyLens<Refund, ZfaMoney>(
        path: Refund.adjustmentPointer,
        get: _getAdjustment,
        set: _setAdjustment,
      );

  static ZfaMoney _getAdjustment(Refund root) => root.adjustment;

  static Refund _setAdjustment(Refund root, ZfaMoney value) =>
      root.copyWith(adjustment: value);

  ZorphyLens<Refund, DateTime> get createdAt =>
      const ZorphyLens<Refund, DateTime>(
        path: Refund.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Refund root) => root.createdAt;

  static Refund _setCreatedAt(Refund root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Refund, String> get id => const ZorphyLens<Refund, String>(
    path: Refund.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Refund root) => root.id;

  static Refund _setId(Refund root, String value) => root.copyWith(id: value);

  ZorphyLens<Refund, ZfaMoney> get items => const ZorphyLens<Refund, ZfaMoney>(
    path: Refund.itemsPointer,
    get: _getItems,
    set: _setItems,
  );

  static ZfaMoney _getItems(Refund root) => root.items;

  static Refund _setItems(Refund root, ZfaMoney value) =>
      root.copyWith(items: value);

  ZorphyLens<Refund, List<RefundLine>> get lines =>
      const ZorphyLens<Refund, List<RefundLine>>(
        path: Refund.linesPointer,
        get: _getLines,
        set: _setLines,
      );

  static List<RefundLine> _getLines(Refund root) => root.lines;

  static Refund _setLines(Refund root, List<RefundLine> value) =>
      root.copyWith(lines: value);

  ZorphyLens<Refund, Object?> get metadata => const ZorphyLens<Refund, Object?>(
    path: Refund.metadataPointer,
    get: _getMetadata,
    set: _setMetadata,
  );

  static Object? _getMetadata(Refund root) => root.metadata;

  static Refund _setMetadata(Refund root, Object? value) =>
      root.copyWith(metadata: value);

  ZorphyLens<Refund, String?> get method => const ZorphyLens<Refund, String?>(
    path: Refund.methodPointer,
    get: _getMethod,
    set: _setMethod,
  );

  static String? _getMethod(Refund root) => root.method;

  static Refund _setMethod(Refund root, String? value) =>
      root.copyWith(method: value);

  ZorphyLens<Refund, String> get paymentId => const ZorphyLens<Refund, String>(
    path: Refund.paymentIdPointer,
    get: _getPaymentId,
    set: _setPaymentId,
  );

  static String _getPaymentId(Refund root) => root.paymentId;

  static Refund _setPaymentId(Refund root, String value) =>
      root.copyWith(paymentId: value);

  ZorphyLens<Refund, String?> get reason => const ZorphyLens<Refund, String?>(
    path: Refund.reasonPointer,
    get: _getReason,
    set: _setReason,
  );

  static String? _getReason(Refund root) => root.reason;

  static Refund _setReason(Refund root, String? value) =>
      root.copyWith(reason: value);

  ZorphyLens<Refund, ZfaMoney> get shipping =>
      const ZorphyLens<Refund, ZfaMoney>(
        path: Refund.shippingPointer,
        get: _getShipping,
        set: _setShipping,
      );

  static ZfaMoney _getShipping(Refund root) => root.shipping;

  static Refund _setShipping(Refund root, ZfaMoney value) =>
      root.copyWith(shipping: value);

  ZorphyLens<Refund, String> get state => const ZorphyLens<Refund, String>(
    path: Refund.statePointer,
    get: _getState,
    set: _setState,
  );

  static String _getState(Refund root) => root.state;

  static Refund _setState(Refund root, String value) =>
      root.copyWith(state: value);

  ZorphyLens<Refund, ZfaMoney> get total => const ZorphyLens<Refund, ZfaMoney>(
    path: Refund.totalPointer,
    get: _getTotal,
    set: _setTotal,
  );

  static ZfaMoney _getTotal(Refund root) => root.total;

  static Refund _setTotal(Refund root, ZfaMoney value) =>
      root.copyWith(total: value);

  ZorphyLens<Refund, String?> get transactionId =>
      const ZorphyLens<Refund, String?>(
        path: Refund.transactionIdPointer,
        get: _getTransactionId,
        set: _setTransactionId,
      );

  static String? _getTransactionId(Refund root) => root.transactionId;

  static Refund _setTransactionId(Refund root, String? value) =>
      root.copyWith(transactionId: value);

  ZorphyLens<Refund, DateTime> get updatedAt =>
      const ZorphyLens<Refund, DateTime>(
        path: Refund.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Refund root) => root.updatedAt;

  static Refund _setUpdatedAt(Refund root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Refund] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RefundFields.all`.
abstract final class RefundFields {
  static const ZorphyField<Refund, ZfaMoney> adjustment =
      ZorphyField<Refund, ZfaMoney>(
        name: 'adjustment',
        jsonKey: 'adjustment',
        pointer: Refund.adjustmentPointer,
        get: _getAdjustment,
        set: _setAdjustment,
      );

  static const ZorphyField<Refund, DateTime> createdAt =
      ZorphyField<Refund, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Refund.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Refund, String> id = ZorphyField<Refund, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Refund.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Refund, ZfaMoney> items =
      ZorphyField<Refund, ZfaMoney>(
        name: 'items',
        jsonKey: 'items',
        pointer: Refund.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<Refund, List<RefundLine>> lines =
      ZorphyField<Refund, List<RefundLine>>(
        name: 'lines',
        jsonKey: 'lines',
        pointer: Refund.linesPointer,
        get: _getLines,
        set: _setLines,
      );

  static const ZorphyField<Refund, Object?> metadata =
      ZorphyField<Refund, Object?>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: Refund.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<Refund, String?> method =
      ZorphyField<Refund, String?>(
        name: 'method',
        jsonKey: 'method',
        pointer: Refund.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static const ZorphyField<Refund, String> paymentId =
      ZorphyField<Refund, String>(
        name: 'paymentId',
        jsonKey: 'paymentId',
        pointer: Refund.paymentIdPointer,
        get: _getPaymentId,
        set: _setPaymentId,
      );

  static const ZorphyField<Refund, String?> reason =
      ZorphyField<Refund, String?>(
        name: 'reason',
        jsonKey: 'reason',
        pointer: Refund.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static const ZorphyField<Refund, ZfaMoney> shipping =
      ZorphyField<Refund, ZfaMoney>(
        name: 'shipping',
        jsonKey: 'shipping',
        pointer: Refund.shippingPointer,
        get: _getShipping,
        set: _setShipping,
      );

  static const ZorphyField<Refund, String> state = ZorphyField<Refund, String>(
    name: 'state',
    jsonKey: 'state',
    pointer: Refund.statePointer,
    get: _getState,
    set: _setState,
  );

  static const ZorphyField<Refund, ZfaMoney> total =
      ZorphyField<Refund, ZfaMoney>(
        name: 'total',
        jsonKey: 'total',
        pointer: Refund.totalPointer,
        get: _getTotal,
        set: _setTotal,
      );

  static const ZorphyField<Refund, String?> transactionId =
      ZorphyField<Refund, String?>(
        name: 'transactionId',
        jsonKey: 'transactionId',
        pointer: Refund.transactionIdPointer,
        get: _getTransactionId,
        set: _setTransactionId,
      );

  static const ZorphyField<Refund, DateTime> updatedAt =
      ZorphyField<Refund, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Refund.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Refund, Object?>> all = List.unmodifiable([
    adjustment.asObject,
    createdAt.asObject,
    id.asObject,
    items.asObject,
    lines.asObject,
    metadata.asObject,
    method.asObject,
    paymentId.asObject,
    reason.asObject,
    shipping.asObject,
    state.asObject,
    total.asObject,
    transactionId.asObject,
    updatedAt.asObject,
  ]);

  static ZfaMoney _getAdjustment(Refund root) => root.adjustment;

  static Refund _setAdjustment(Refund root, ZfaMoney value) =>
      root.copyWith(adjustment: value);

  static DateTime _getCreatedAt(Refund root) => root.createdAt;

  static Refund _setCreatedAt(Refund root, DateTime value) =>
      root.copyWith(createdAt: value);

  static String _getId(Refund root) => root.id;

  static Refund _setId(Refund root, String value) => root.copyWith(id: value);

  static ZfaMoney _getItems(Refund root) => root.items;

  static Refund _setItems(Refund root, ZfaMoney value) =>
      root.copyWith(items: value);

  static List<RefundLine> _getLines(Refund root) => root.lines;

  static Refund _setLines(Refund root, List<RefundLine> value) =>
      root.copyWith(lines: value);

  static Object? _getMetadata(Refund root) => root.metadata;

  static Refund _setMetadata(Refund root, Object? value) =>
      root.copyWith(metadata: value);

  static String? _getMethod(Refund root) => root.method;

  static Refund _setMethod(Refund root, String? value) =>
      root.copyWith(method: value);

  static String _getPaymentId(Refund root) => root.paymentId;

  static Refund _setPaymentId(Refund root, String value) =>
      root.copyWith(paymentId: value);

  static String? _getReason(Refund root) => root.reason;

  static Refund _setReason(Refund root, String? value) =>
      root.copyWith(reason: value);

  static ZfaMoney _getShipping(Refund root) => root.shipping;

  static Refund _setShipping(Refund root, ZfaMoney value) =>
      root.copyWith(shipping: value);

  static String _getState(Refund root) => root.state;

  static Refund _setState(Refund root, String value) =>
      root.copyWith(state: value);

  static ZfaMoney _getTotal(Refund root) => root.total;

  static Refund _setTotal(Refund root, ZfaMoney value) =>
      root.copyWith(total: value);

  static String? _getTransactionId(Refund root) => root.transactionId;

  static Refund _setTransactionId(Refund root, String? value) =>
      root.copyWith(transactionId: value);

  static DateTime _getUpdatedAt(Refund root) => root.updatedAt;

  static Refund _setUpdatedAt(Refund root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Refund] (issue #251).
final class _RefundDescriptor
    implements
        ZorphySingleKeyDescriptor<Refund>,
        ZorphyPatchWireDecodable<Refund>,
        ZorphyKeyMapDigestible<Refund>,
        ZorphySingleKeyDigestible<Refund> {
  const _RefundDescriptor._();

  static final List<ZorphyDescriptorField<Refund, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Refund, Object?>(
      'adjustment',
      (entity) => entity.adjustment,
      (entity, value) => entity.copyWith(adjustment: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'lines',
      (entity) => entity.lines,
      (entity, value) => entity.copyWith(lines: value as List<RefundLine>),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'metadata',
      (entity) => entity.metadata,
      (entity, value) => entity.copyWith(metadata: value),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'method',
      (entity) => entity.method,
      (entity, value) => entity.copyWith(method: value as String?),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'paymentId',
      (entity) => entity.paymentId,
      (entity, value) => entity.copyWith(paymentId: value as String),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'reason',
      (entity) => entity.reason,
      (entity, value) => entity.copyWith(reason: value as String?),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'shipping',
      (entity) => entity.shipping,
      (entity, value) => entity.copyWith(shipping: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'state',
      (entity) => entity.state,
      (entity, value) => entity.copyWith(state: value as String),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'total',
      (entity) => entity.total,
      (entity, value) => entity.copyWith(total: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'transactionId',
      (entity) => entity.transactionId,
      (entity, value) => entity.copyWith(transactionId: value as String?),
    )),
    (ZorphyDescriptorField<Refund, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Refund.adjustmentPointer,
    Refund.createdAtPointer,
    Refund.idPointer,
    Refund.itemsPointer,
    Refund.linesPointer,
    Refund.metadataPointer,
    Refund.methodPointer,
    Refund.paymentIdPointer,
    Refund.reasonPointer,
    Refund.shippingPointer,
    Refund.statePointer,
    Refund.totalPointer,
    Refund.transactionIdPointer,
    Refund.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Refund.adjustmentPointer,
    Refund.createdAtPointer,
    Refund.idPointer,
    Refund.itemsPointer,
    Refund.linesPointer,
    Refund.metadataPointer,
    Refund.methodPointer,
    Refund.paymentIdPointer,
    Refund.reasonPointer,
    Refund.shippingPointer,
    Refund.statePointer,
    Refund.totalPointer,
    Refund.transactionIdPointer,
    Refund.updatedAtPointer,
  ];

  String get typeName {
    return 'Refund';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Refund, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Refund, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Refund, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Refund entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Refund entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Refund',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Refund entity) {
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

  Object? keyComponent(Refund entity, String field) {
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
          path: Refund.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Refund',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Refund, Object?>> get fields {
    return [
      ZorphyDescriptorField<Refund, Object?>(
        'adjustment',
        (entity) => entity.adjustment,
        (entity, value) => entity.copyWith(adjustment: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'lines',
        (entity) => entity.lines,
        (entity, value) => entity.copyWith(lines: value as List<RefundLine>),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'method',
        (entity) => entity.method,
        (entity, value) => entity.copyWith(method: value as String?),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'paymentId',
        (entity) => entity.paymentId,
        (entity, value) => entity.copyWith(paymentId: value as String),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'reason',
        (entity) => entity.reason,
        (entity, value) => entity.copyWith(reason: value as String?),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'shipping',
        (entity) => entity.shipping,
        (entity, value) => entity.copyWith(shipping: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as String),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'total',
        (entity) => entity.total,
        (entity, value) => entity.copyWith(total: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'transactionId',
        (entity) => entity.transactionId,
        (entity, value) => entity.copyWith(transactionId: value as String?),
      ),
      ZorphyDescriptorField<Refund, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Refund>> get indexes {
    return const <ZorphyIndex<Refund>>[];
  }

  ZorphyPatch<Refund> diff(Refund previous, Refund next) {
    return RefundPatch.diff(previous, next);
  }

  Refund applyPatch(Refund entity, ZorphyPatch<Refund> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Refund entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Refund> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Refund.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Refund>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return RefundPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Refund>>>(
          (value) => BoundaryOk<ZorphyPatch<Refund>>(value),
          (error) => BoundaryErr<ZorphyPatch<Refund>>(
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

  Object principalKeyOf(Refund entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Refund, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Refund> a, ZorphyPatch<Refund> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Refund> composePatches(
    ZorphyPatch<Refund> base,
    ZorphyPatch<Refund> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Refund, Object?>? _descriptorByPointer(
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
