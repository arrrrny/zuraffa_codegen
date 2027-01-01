// dart format width=80
part of 'fulfillment.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Fulfillment
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Fulfillment.fromTrusted({
    required this.createdAt,
    this.customFields,
    required this.id,
    required List<FulfillmentLine> lines,
    required this.method,
    required this.state,
    this.trackingCode,
    required this.updatedAt,
  }) : lines = List<FulfillmentLine>.unmodifiable(lines);

  final DateTime createdAt;

  final Object? customFields;

  final String id;

  final List<FulfillmentLine> lines;

  final String method;

  final String state;

  final String? trackingCode;

  final DateTime updatedAt;

  static const FulfillmentLenses lenses = FulfillmentLenses();

  static const ZorphySingleKeyDescriptor<Fulfillment> descriptor =
      _FulfillmentDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String idPointer = '/id';

  static const String linesPointer = '/lines';

  static const String methodPointer = '/method';

  static const String statePointer = '/state';

  static const String trackingCodePointer = '/trackingCode';

  static const String updatedAtPointer = '/updatedAt';

  FulfillmentCopyWith get copyWith => _FulfillmentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Fulfillment &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.id == other.id &&
        ZorphyCollections.equals(this.lines, other.lines) &&
        this.method == other.method &&
        this.state == other.state &&
        this.trackingCode == other.trackingCode &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    customFields,
    id,
    ZorphyCollections.hash(lines),
    method,
    state,
    trackingCode,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Fulfillment(createdAt: ${createdAt}, customFields: ${customFields}, id: ${id}, lines: ${lines}, method: ${method}, state: ${state}, trackingCode: ${trackingCode}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Fulfillment> fromWire(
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
      return BoundaryErr<Fulfillment>(
        targetType: 'Fulfillment',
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
          'createdAt',
          'customFields',
          'id',
          'lines',
          'method',
          'state',
          'trackingCode',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_lines = rawMap['lines'];
    List<FulfillmentLine>? _lines;
    final list_lines = _boundaryList(raw_lines, linesPointer, violations);
    if (list_lines != null) {
      final decoded_lines = <FulfillmentLine>[];
      for (var i = 0; i < list_lines.length; i++) {
        final path_lines = linesPointer + '[$i]';
        final element_lines = _boundaryObject(
          list_lines[i],
          path_lines,
          violations,
        );
        if (element_lines != null) {
          FulfillmentLine.fromWire(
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
    final Object? raw_method = rawMap['method'];
    final String? _method = _boundaryAs<String>(
      raw_method,
      methodPointer,
      violations,
    );
    final Object? raw_state = rawMap['state'];
    final String? _state = _boundaryAs<String>(
      raw_state,
      statePointer,
      violations,
    );
    final Object? raw_trackingCode = rawMap['trackingCode'];
    String? _trackingCode;
    if (raw_trackingCode != null) {
      _trackingCode = _boundaryAs<String>(
        raw_trackingCode,
        trackingCodePointer,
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
      return BoundaryErr<Fulfillment>(
        targetType: 'Fulfillment',
        violations: violations,
      );
    }
    return BoundaryOk<Fulfillment>(
      Fulfillment.fromTrusted(
        createdAt: _createdAt!,
        customFields: _customFields,
        id: _id!,
        lines: _lines!,
        method: _method!,
        state: _state!,
        trackingCode: _trackingCode,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Fulfillment',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['id'] = this.id;
    map['lines'] = this.lines
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['method'] = this.method;
    map['state'] = this.state;
    final _trackingCode = this.trackingCode;
    if (_trackingCode != null) {
      map['trackingCode'] = _trackingCode;
    }
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Fulfillment> fromJson(Map<String, dynamic> json) {
    return Fulfillment.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Fulfillment].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Fulfillment, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<Fulfillment, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Fulfillment, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      idPointer => ZorphyLens<Fulfillment, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      linesPointer => ZorphyLens<Fulfillment, Object?>(
        path: linesPointer,
        get: (root) => root.lines,
        set: (root, value) =>
            root.copyWith(lines: value as List<FulfillmentLine>),
      ),
      methodPointer => ZorphyLens<Fulfillment, Object?>(
        path: methodPointer,
        get: (root) => root.method,
        set: (root, value) => root.copyWith(method: value as String),
      ),
      statePointer => ZorphyLens<Fulfillment, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as String),
      ),
      trackingCodePointer => ZorphyLens<Fulfillment, Object?>(
        path: trackingCodePointer,
        get: (root) => root.trackingCode,
        set: (root, value) => root.copyWith(trackingCode: value as String?),
      ),
      updatedAtPointer => ZorphyLens<Fulfillment, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class FulfillmentCopyWith {
  Fulfillment call({
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? id,
    List<FulfillmentLine>? lines,
    String? method,
    String? state,
    Object? trackingCode = _sentinel,
    DateTime? updatedAt,
  });
}

final class _FulfillmentCopyWith implements FulfillmentCopyWith {
  const _FulfillmentCopyWith(this._value);

  final Fulfillment _value;

  @override
  Fulfillment call({
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? id,
    Object? lines,
    Object? method,
    Object? state,
    Object? trackingCode = _sentinel,
    Object? updatedAt,
  }) {
    _value;
    return Fulfillment.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      id: id == null ? _value.id : id as String,
      lines: lines == null ? _value.lines : lines as List<FulfillmentLine>,
      method: method == null ? _value.method : method as String,
      state: state == null ? _value.state : state as String,
      trackingCode: _zorphyCopyWithIdentical(trackingCode, _sentinel)
          ? _value.trackingCode
          : trackingCode as String?,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class FulfillmentPatch implements ZorphyPatch<Fulfillment> {
  FulfillmentPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<List<FulfillmentLine>> lines = const PatchValue.unchanged(),
    PatchValue<String> method = const PatchValue.unchanged(),
    PatchValue<String> state = const PatchValue.unchanged(),
    PatchValue<String?> trackingCode = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       customFields = customFields,
       id = id,
       lines = lines,
       method = method,
       state = state,
       trackingCode = trackingCode,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> id;

  final PatchValue<List<FulfillmentLine>> lines;

  final PatchValue<String> method;

  final PatchValue<String> state;

  final PatchValue<String?> trackingCode;

  final PatchValue<DateTime> updatedAt;

  FulfillmentPatch withCreatedAt(DateTime value) {
    return FulfillmentPatch(
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      id: this.id,
      lines: this.lines,
      method: this.method,
      state: this.state,
      trackingCode: this.trackingCode,
      updatedAt: this.updatedAt,
    );
  }

  FulfillmentPatch withCustomFields(Object? value) {
    return FulfillmentPatch(
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      id: this.id,
      lines: this.lines,
      method: this.method,
      state: this.state,
      trackingCode: this.trackingCode,
      updatedAt: this.updatedAt,
    );
  }

  FulfillmentPatch withId(String value) {
    return FulfillmentPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: PatchValue.set(value),
      lines: this.lines,
      method: this.method,
      state: this.state,
      trackingCode: this.trackingCode,
      updatedAt: this.updatedAt,
    );
  }

  FulfillmentPatch withLines(List<FulfillmentLine> value) {
    return FulfillmentPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      lines: PatchValue.set(value),
      method: this.method,
      state: this.state,
      trackingCode: this.trackingCode,
      updatedAt: this.updatedAt,
    );
  }

  FulfillmentPatch withMethod(String value) {
    return FulfillmentPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      lines: this.lines,
      method: PatchValue.set(value),
      state: this.state,
      trackingCode: this.trackingCode,
      updatedAt: this.updatedAt,
    );
  }

  FulfillmentPatch withState(String value) {
    return FulfillmentPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      lines: this.lines,
      method: this.method,
      state: PatchValue.set(value),
      trackingCode: this.trackingCode,
      updatedAt: this.updatedAt,
    );
  }

  FulfillmentPatch withTrackingCode(String? value) {
    return FulfillmentPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      lines: this.lines,
      method: this.method,
      state: this.state,
      trackingCode: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  FulfillmentPatch withUpdatedAt(DateTime value) {
    return FulfillmentPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      lines: this.lines,
      method: this.method,
      state: this.state,
      trackingCode: this.trackingCode,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        customFields.isUnchanged &&
        id.isUnchanged &&
        lines.isUnchanged &&
        method.isUnchanged &&
        state.isUnchanged &&
        trackingCode.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.createdAtPointer
            : '${Fulfillment.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.customFieldsPointer
            : '${Fulfillment.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.idPointer
            : '${Fulfillment.idPointer}$pointer',
      );
    }
    for (final pointer in this.lines.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.linesPointer
            : '${Fulfillment.linesPointer}$pointer',
      );
    }
    for (final pointer in this.method.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.methodPointer
            : '${Fulfillment.methodPointer}$pointer',
      );
    }
    for (final pointer in this.state.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.statePointer
            : '${Fulfillment.statePointer}$pointer',
      );
    }
    for (final pointer in this.trackingCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.trackingCodePointer
            : '${Fulfillment.trackingCodePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Fulfillment.updatedAtPointer
            : '${Fulfillment.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Fulfillment apply(covariant Fulfillment target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      lines: this.lines.isUnchanged ? target.lines : this.lines.valueOrNull,
      method: this.method.isUnchanged ? target.method : this.method.valueOrNull,
      state: this.state.isUnchanged ? target.state : this.state.valueOrNull,
      trackingCode: this.trackingCode.isUnchanged
          ? target.trackingCode
          : this.trackingCode.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  FulfillmentPatch compose(ZorphyPatch<Fulfillment> next) {
    if (next.isEmpty) return this;
    if (next is! FulfillmentPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'FulfillmentPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return FulfillmentPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      id: next.id.isUnchanged ? this.id : next.id,
      lines: next.lines.isUnchanged ? this.lines : next.lines,
      method: next.method.isUnchanged ? this.method : next.method,
      state: next.state.isUnchanged ? this.state : next.state,
      trackingCode: next.trackingCode.isUnchanged
          ? this.trackingCode
          : next.trackingCode,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  FulfillmentPatch invert(Fulfillment before) {
    return FulfillmentPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      lines: this.lines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.lines),
      method: this.method.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.method),
      state: this.state.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.state),
      trackingCode: this.trackingCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.trackingCode),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.lines.isSet)
      wire['lines'] = this.lines.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.method.isSet) wire['method'] = this.method.valueOrNull;
    if (this.state.isSet) wire['state'] = this.state.valueOrNull;
    if (this.trackingCode.isSet)
      wire['trackingCode'] = this.trackingCode.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Fulfillment',
      'patchKind': 'Fulfillment',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static FulfillmentPatch diff(Fulfillment previous, Fulfillment next) {
    if (identical(previous, next)) return FulfillmentPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_lines = !zorphyCollectionEquals(previous.lines, next.lines)
        ? PatchValue<List<FulfillmentLine>>.set(next.lines)
        : const PatchValue<List<FulfillmentLine>>.unchanged();
    final patch_method = previous.method != next.method
        ? PatchValue<String>.set(next.method)
        : const PatchValue<String>.unchanged();
    final patch_state = previous.state != next.state
        ? PatchValue<String>.set(next.state)
        : const PatchValue<String>.unchanged();
    final patch_trackingCode = previous.trackingCode != next.trackingCode
        ? PatchValue<String?>.set(next.trackingCode)
        : const PatchValue<String?>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return FulfillmentPatch(
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      id: patch_id,
      lines: patch_lines,
      method: patch_method,
      state: patch_state,
      trackingCode: patch_trackingCode,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<FulfillmentPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<Object?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/customFields',
          violations,
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Object?>.set(customFieldsDecoded);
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
    PatchValue<List<FulfillmentLine>>? linesValue;
    if (ops != null && ops.containsKey('lines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['lines'],
        '$prefix/lines',
        violations,
      );
      linesValue = (() {
        final linesDecoded = ZorphyPatchWire.listValue<FulfillmentLine>(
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
                : FulfillmentLine.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<FulfillmentLine?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return linesDecoded == null
            ? null
            : PatchValue<List<FulfillmentLine>>.set(linesDecoded);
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
    PatchValue<String?>? trackingCodeValue;
    if (ops != null && ops.containsKey('trackingCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['trackingCode'],
        '$prefix/trackingCode',
        violations,
      );
      trackingCodeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final trackingCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/trackingCode',
          violations,
        );
        return trackingCodeDecoded == null
            ? null
            : PatchValue<String?>.set(trackingCodeDecoded);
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
      return BoundaryErr<FulfillmentPatch>(
        targetType: 'FulfillmentPatch',
        violations: violations,
      );
    }
    return BoundaryOk<FulfillmentPatch>(
      FulfillmentPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        lines:
            linesValue ?? const PatchValue<List<FulfillmentLine>>.unchanged(),
        method: methodValue ?? const PatchValue<String>.unchanged(),
        state: stateValue ?? const PatchValue<String>.unchanged(),
        trackingCode:
            trackingCodeValue ?? const PatchValue<String?>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class FulfillmentMockData {
  FulfillmentMockData._();

  static Fulfillment single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FulfillmentMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Fulfillment.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      lines: [
        ?FulfillmentLineMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      method: 'method-${seed}',
      state: 'state-${seed}',
      trackingCode: 'trackingcode-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Fulfillment? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Fulfillment> list({int count = 10}) {
    return List<Fulfillment>.generate(count, (index) => single(seed: index));
  }

  static FulfillmentPatch samplePatch() {
    var patch = FulfillmentPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withMethod('method-${0}');
    patch = patch.withState('state-${0}');
    patch = patch.withTrackingCode('trackingcode-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class FulfillmentWireFixtures {
  FulfillmentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FulfillmentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('lines'));
    maps.add(Map<String, Object?>.of(base)..['lines'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('method'));
    maps.add(Map<String, Object?>.of(base)..['method'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('state'));
    maps.add(Map<String, Object?>.of(base)..['state'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['trackingCode'] = 12345);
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

/// Typed lenses over [Fulfillment] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Fulfillment.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FulfillmentLenses {
  const FulfillmentLenses();

  ZorphyLens<Fulfillment, DateTime> get createdAt =>
      const ZorphyLens<Fulfillment, DateTime>(
        path: Fulfillment.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Fulfillment root) => root.createdAt;

  static Fulfillment _setCreatedAt(Fulfillment root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Fulfillment, Object?> get customFields =>
      const ZorphyLens<Fulfillment, Object?>(
        path: Fulfillment.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Fulfillment root) => root.customFields;

  static Fulfillment _setCustomFields(Fulfillment root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Fulfillment, String> get id =>
      const ZorphyLens<Fulfillment, String>(
        path: Fulfillment.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(Fulfillment root) => root.id;

  static Fulfillment _setId(Fulfillment root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<Fulfillment, List<FulfillmentLine>> get lines =>
      const ZorphyLens<Fulfillment, List<FulfillmentLine>>(
        path: Fulfillment.linesPointer,
        get: _getLines,
        set: _setLines,
      );

  static List<FulfillmentLine> _getLines(Fulfillment root) => root.lines;

  static Fulfillment _setLines(Fulfillment root, List<FulfillmentLine> value) =>
      root.copyWith(lines: value);

  ZorphyLens<Fulfillment, String> get method =>
      const ZorphyLens<Fulfillment, String>(
        path: Fulfillment.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static String _getMethod(Fulfillment root) => root.method;

  static Fulfillment _setMethod(Fulfillment root, String value) =>
      root.copyWith(method: value);

  ZorphyLens<Fulfillment, String> get state =>
      const ZorphyLens<Fulfillment, String>(
        path: Fulfillment.statePointer,
        get: _getState,
        set: _setState,
      );

  static String _getState(Fulfillment root) => root.state;

  static Fulfillment _setState(Fulfillment root, String value) =>
      root.copyWith(state: value);

  ZorphyLens<Fulfillment, String?> get trackingCode =>
      const ZorphyLens<Fulfillment, String?>(
        path: Fulfillment.trackingCodePointer,
        get: _getTrackingCode,
        set: _setTrackingCode,
      );

  static String? _getTrackingCode(Fulfillment root) => root.trackingCode;

  static Fulfillment _setTrackingCode(Fulfillment root, String? value) =>
      root.copyWith(trackingCode: value);

  ZorphyLens<Fulfillment, DateTime> get updatedAt =>
      const ZorphyLens<Fulfillment, DateTime>(
        path: Fulfillment.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Fulfillment root) => root.updatedAt;

  static Fulfillment _setUpdatedAt(Fulfillment root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Fulfillment] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FulfillmentFields.all`.
abstract final class FulfillmentFields {
  static const ZorphyField<Fulfillment, DateTime> createdAt =
      ZorphyField<Fulfillment, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Fulfillment.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Fulfillment, Object?> customFields =
      ZorphyField<Fulfillment, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Fulfillment.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Fulfillment, String> id =
      ZorphyField<Fulfillment, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: Fulfillment.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<Fulfillment, List<FulfillmentLine>> lines =
      ZorphyField<Fulfillment, List<FulfillmentLine>>(
        name: 'lines',
        jsonKey: 'lines',
        pointer: Fulfillment.linesPointer,
        get: _getLines,
        set: _setLines,
      );

  static const ZorphyField<Fulfillment, String> method =
      ZorphyField<Fulfillment, String>(
        name: 'method',
        jsonKey: 'method',
        pointer: Fulfillment.methodPointer,
        get: _getMethod,
        set: _setMethod,
      );

  static const ZorphyField<Fulfillment, String> state =
      ZorphyField<Fulfillment, String>(
        name: 'state',
        jsonKey: 'state',
        pointer: Fulfillment.statePointer,
        get: _getState,
        set: _setState,
      );

  static const ZorphyField<Fulfillment, String?> trackingCode =
      ZorphyField<Fulfillment, String?>(
        name: 'trackingCode',
        jsonKey: 'trackingCode',
        pointer: Fulfillment.trackingCodePointer,
        get: _getTrackingCode,
        set: _setTrackingCode,
      );

  static const ZorphyField<Fulfillment, DateTime> updatedAt =
      ZorphyField<Fulfillment, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Fulfillment.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Fulfillment, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    customFields.asObject,
    id.asObject,
    lines.asObject,
    method.asObject,
    state.asObject,
    trackingCode.asObject,
    updatedAt.asObject,
  ]);

  static DateTime _getCreatedAt(Fulfillment root) => root.createdAt;

  static Fulfillment _setCreatedAt(Fulfillment root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Fulfillment root) => root.customFields;

  static Fulfillment _setCustomFields(Fulfillment root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getId(Fulfillment root) => root.id;

  static Fulfillment _setId(Fulfillment root, String value) =>
      root.copyWith(id: value);

  static List<FulfillmentLine> _getLines(Fulfillment root) => root.lines;

  static Fulfillment _setLines(Fulfillment root, List<FulfillmentLine> value) =>
      root.copyWith(lines: value);

  static String _getMethod(Fulfillment root) => root.method;

  static Fulfillment _setMethod(Fulfillment root, String value) =>
      root.copyWith(method: value);

  static String _getState(Fulfillment root) => root.state;

  static Fulfillment _setState(Fulfillment root, String value) =>
      root.copyWith(state: value);

  static String? _getTrackingCode(Fulfillment root) => root.trackingCode;

  static Fulfillment _setTrackingCode(Fulfillment root, String? value) =>
      root.copyWith(trackingCode: value);

  static DateTime _getUpdatedAt(Fulfillment root) => root.updatedAt;

  static Fulfillment _setUpdatedAt(Fulfillment root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Fulfillment] (issue #251).
final class _FulfillmentDescriptor
    implements
        ZorphySingleKeyDescriptor<Fulfillment>,
        ZorphyPatchWireDecodable<Fulfillment>,
        ZorphyKeyMapDigestible<Fulfillment>,
        ZorphySingleKeyDigestible<Fulfillment> {
  const _FulfillmentDescriptor._();

  static final List<ZorphyDescriptorField<Fulfillment, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'lines',
      (entity) => entity.lines,
      (entity, value) => entity.copyWith(lines: value as List<FulfillmentLine>),
    )),
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'method',
      (entity) => entity.method,
      (entity, value) => entity.copyWith(method: value as String),
    )),
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'state',
      (entity) => entity.state,
      (entity, value) => entity.copyWith(state: value as String),
    )),
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'trackingCode',
      (entity) => entity.trackingCode,
      (entity, value) => entity.copyWith(trackingCode: value as String?),
    )),
    (ZorphyDescriptorField<Fulfillment, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Fulfillment.createdAtPointer,
    Fulfillment.customFieldsPointer,
    Fulfillment.idPointer,
    Fulfillment.linesPointer,
    Fulfillment.methodPointer,
    Fulfillment.statePointer,
    Fulfillment.trackingCodePointer,
    Fulfillment.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Fulfillment.createdAtPointer,
    Fulfillment.customFieldsPointer,
    Fulfillment.idPointer,
    Fulfillment.linesPointer,
    Fulfillment.methodPointer,
    Fulfillment.statePointer,
    Fulfillment.trackingCodePointer,
    Fulfillment.updatedAtPointer,
  ];

  String get typeName {
    return 'Fulfillment';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Fulfillment, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Fulfillment, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Fulfillment, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Fulfillment entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Fulfillment entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Fulfillment',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Fulfillment entity) {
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

  Object? keyComponent(Fulfillment entity, String field) {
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
          path: Fulfillment.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Fulfillment',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Fulfillment, Object?>> get fields {
    return [
      ZorphyDescriptorField<Fulfillment, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Fulfillment, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Fulfillment, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Fulfillment, Object?>(
        'lines',
        (entity) => entity.lines,
        (entity, value) =>
            entity.copyWith(lines: value as List<FulfillmentLine>),
      ),
      ZorphyDescriptorField<Fulfillment, Object?>(
        'method',
        (entity) => entity.method,
        (entity, value) => entity.copyWith(method: value as String),
      ),
      ZorphyDescriptorField<Fulfillment, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as String),
      ),
      ZorphyDescriptorField<Fulfillment, Object?>(
        'trackingCode',
        (entity) => entity.trackingCode,
        (entity, value) => entity.copyWith(trackingCode: value as String?),
      ),
      ZorphyDescriptorField<Fulfillment, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Fulfillment>> get indexes {
    return const <ZorphyIndex<Fulfillment>>[];
  }

  ZorphyPatch<Fulfillment> diff(Fulfillment previous, Fulfillment next) {
    return FulfillmentPatch.diff(previous, next);
  }

  Fulfillment applyPatch(Fulfillment entity, ZorphyPatch<Fulfillment> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Fulfillment entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Fulfillment> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Fulfillment.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Fulfillment>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return FulfillmentPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Fulfillment>>>(
          (value) => BoundaryOk<ZorphyPatch<Fulfillment>>(value),
          (error) => BoundaryErr<ZorphyPatch<Fulfillment>>(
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

  Object principalKeyOf(Fulfillment entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Fulfillment, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Fulfillment> a,
    ZorphyPatch<Fulfillment> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Fulfillment> composePatches(
    ZorphyPatch<Fulfillment> base,
    ZorphyPatch<Fulfillment> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Fulfillment, Object?>? _descriptorByPointer(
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
