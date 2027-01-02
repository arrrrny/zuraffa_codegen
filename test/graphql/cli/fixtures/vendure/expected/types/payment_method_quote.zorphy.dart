// dart format width=80
part of 'payment_method_quote.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class PaymentMethodQuote
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const PaymentMethodQuote.fromTrusted({
    required this.code,
    this.customFields,
    required this.description,
    this.eligibilityMessage,
    required this.id,
    required this.isEligible,
    required this.name,
  });

  final String code;

  final Object? customFields;

  final String description;

  final String? eligibilityMessage;

  final String id;

  final bool isEligible;

  final String name;

  static const PaymentMethodQuoteLenses lenses = PaymentMethodQuoteLenses();

  static const ZorphySingleKeyDescriptor<PaymentMethodQuote> descriptor =
      _PaymentMethodQuoteDescriptor._();

  static const String codePointer = '/code';

  static const String customFieldsPointer = '/customFields';

  static const String descriptionPointer = '/description';

  static const String eligibilityMessagePointer = '/eligibilityMessage';

  static const String idPointer = '/id';

  static const String isEligiblePointer = '/isEligible';

  static const String namePointer = '/name';

  PaymentMethodQuoteCopyWith get copyWith => _PaymentMethodQuoteCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentMethodQuote &&
        this.code == other.code &&
        this.customFields == other.customFields &&
        this.description == other.description &&
        this.eligibilityMessage == other.eligibilityMessage &&
        this.id == other.id &&
        this.isEligible == other.isEligible &&
        this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    customFields,
    description,
    eligibilityMessage,
    id,
    isEligible,
    name,
  ]);

  @override
  String toString() =>
      'PaymentMethodQuote(code: ${code}, customFields: ${customFields}, description: ${description}, eligibilityMessage: ${eligibilityMessage}, id: ${id}, isEligible: ${isEligible}, name: ${name})';

  String get principalKey => id;

  static ZorphyBoundaryResult<PaymentMethodQuote> fromWire(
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
      return BoundaryErr<PaymentMethodQuote>(
        targetType: 'PaymentMethodQuote',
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
          'code',
          'customFields',
          'description',
          'eligibilityMessage',
          'id',
          'isEligible',
          'name',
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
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
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_eligibilityMessage = rawMap['eligibilityMessage'];
    String? _eligibilityMessage;
    if (raw_eligibilityMessage != null) {
      _eligibilityMessage = _boundaryAs<String>(
        raw_eligibilityMessage,
        eligibilityMessagePointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_isEligible = rawMap['isEligible'];
    final bool? _isEligible = _boundaryAs<bool>(
      raw_isEligible,
      isEligiblePointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<PaymentMethodQuote>(
        targetType: 'PaymentMethodQuote',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentMethodQuote>(
      PaymentMethodQuote.fromTrusted(
        code: _code!,
        customFields: _customFields,
        description: _description!,
        eligibilityMessage: _eligibilityMessage,
        id: _id!,
        isEligible: _isEligible!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaymentMethodQuote',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['description'] = this.description;
    final _eligibilityMessage = this.eligibilityMessage;
    if (_eligibilityMessage != null) {
      map['eligibilityMessage'] = _eligibilityMessage;
    }
    map['id'] = this.id;
    map['isEligible'] = this.isEligible;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<PaymentMethodQuote> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentMethodQuote.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaymentMethodQuote].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaymentMethodQuote, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<PaymentMethodQuote, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      customFieldsPointer => ZorphyLens<PaymentMethodQuote, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      descriptionPointer => ZorphyLens<PaymentMethodQuote, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      eligibilityMessagePointer => ZorphyLens<PaymentMethodQuote, Object?>(
        path: eligibilityMessagePointer,
        get: (root) => root.eligibilityMessage,
        set: (root, value) =>
            root.copyWith(eligibilityMessage: value as String?),
      ),
      idPointer => ZorphyLens<PaymentMethodQuote, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      isEligiblePointer => ZorphyLens<PaymentMethodQuote, Object?>(
        path: isEligiblePointer,
        get: (root) => root.isEligible,
        set: (root, value) => root.copyWith(isEligible: value as bool),
      ),
      namePointer => ZorphyLens<PaymentMethodQuote, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class PaymentMethodQuoteCopyWith {
  PaymentMethodQuote call({
    String? code,
    Object? customFields = _sentinel,
    String? description,
    Object? eligibilityMessage = _sentinel,
    String? id,
    bool? isEligible,
    String? name,
  });
}

final class _PaymentMethodQuoteCopyWith implements PaymentMethodQuoteCopyWith {
  const _PaymentMethodQuoteCopyWith(this._value);

  final PaymentMethodQuote _value;

  @override
  PaymentMethodQuote call({
    Object? code,
    Object? customFields = _sentinel,
    Object? description,
    Object? eligibilityMessage = _sentinel,
    Object? id,
    Object? isEligible,
    Object? name,
  }) {
    _value;
    return PaymentMethodQuote.fromTrusted(
      code: code == null ? _value.code : code as String,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      description: description == null
          ? _value.description
          : description as String,
      eligibilityMessage:
          _zorphyCopyWithIdentical(eligibilityMessage, _sentinel)
          ? _value.eligibilityMessage
          : eligibilityMessage as String?,
      id: id == null ? _value.id : id as String,
      isEligible: isEligible == null ? _value.isEligible : isEligible as bool,
      name: name == null ? _value.name : name as String,
    );
  }
}

final class PaymentMethodQuotePatch implements ZorphyPatch<PaymentMethodQuote> {
  PaymentMethodQuotePatch({
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<String?> eligibilityMessage = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<bool> isEligible = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
  }) : code = code,
       customFields = customFields,
       description = description,
       eligibilityMessage = eligibilityMessage,
       id = id,
       isEligible = isEligible,
       name = name;

  final PatchValue<String> code;

  final PatchValue<Object?> customFields;

  final PatchValue<String> description;

  final PatchValue<String?> eligibilityMessage;

  final PatchValue<String> id;

  final PatchValue<bool> isEligible;

  final PatchValue<String> name;

  PaymentMethodQuotePatch withCode(String value) {
    return PaymentMethodQuotePatch(
      code: PatchValue.set(value),
      customFields: this.customFields,
      description: this.description,
      eligibilityMessage: this.eligibilityMessage,
      id: this.id,
      isEligible: this.isEligible,
      name: this.name,
    );
  }

  PaymentMethodQuotePatch withCustomFields(Object? value) {
    return PaymentMethodQuotePatch(
      code: this.code,
      customFields: PatchValue.set(value),
      description: this.description,
      eligibilityMessage: this.eligibilityMessage,
      id: this.id,
      isEligible: this.isEligible,
      name: this.name,
    );
  }

  PaymentMethodQuotePatch withDescription(String value) {
    return PaymentMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: PatchValue.set(value),
      eligibilityMessage: this.eligibilityMessage,
      id: this.id,
      isEligible: this.isEligible,
      name: this.name,
    );
  }

  PaymentMethodQuotePatch withEligibilityMessage(String? value) {
    return PaymentMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      eligibilityMessage: PatchValue.set(value),
      id: this.id,
      isEligible: this.isEligible,
      name: this.name,
    );
  }

  PaymentMethodQuotePatch withId(String value) {
    return PaymentMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      eligibilityMessage: this.eligibilityMessage,
      id: PatchValue.set(value),
      isEligible: this.isEligible,
      name: this.name,
    );
  }

  PaymentMethodQuotePatch withIsEligible(bool value) {
    return PaymentMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      eligibilityMessage: this.eligibilityMessage,
      id: this.id,
      isEligible: PatchValue.set(value),
      name: this.name,
    );
  }

  PaymentMethodQuotePatch withName(String value) {
    return PaymentMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      eligibilityMessage: this.eligibilityMessage,
      id: this.id,
      isEligible: this.isEligible,
      name: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return code.isUnchanged &&
        customFields.isUnchanged &&
        description.isUnchanged &&
        eligibilityMessage.isUnchanged &&
        id.isUnchanged &&
        isEligible.isUnchanged &&
        name.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodQuote.codePointer
            : '${PaymentMethodQuote.codePointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodQuote.customFieldsPointer
            : '${PaymentMethodQuote.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodQuote.descriptionPointer
            : '${PaymentMethodQuote.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.eligibilityMessage.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodQuote.eligibilityMessagePointer
            : '${PaymentMethodQuote.eligibilityMessagePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodQuote.idPointer
            : '${PaymentMethodQuote.idPointer}$pointer',
      );
    }
    for (final pointer in this.isEligible.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodQuote.isEligiblePointer
            : '${PaymentMethodQuote.isEligiblePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? PaymentMethodQuote.namePointer
            : '${PaymentMethodQuote.namePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  PaymentMethodQuote apply(covariant PaymentMethodQuote target) {
    if (isEmpty) return target;
    return target.copyWith(
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
      eligibilityMessage: this.eligibilityMessage.isUnchanged
          ? target.eligibilityMessage
          : this.eligibilityMessage.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      isEligible: this.isEligible.isUnchanged
          ? target.isEligible
          : this.isEligible.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
    );
  }

  @override
  PaymentMethodQuotePatch compose(ZorphyPatch<PaymentMethodQuote> next) {
    if (next.isEmpty) return this;
    if (next is! PaymentMethodQuotePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'PaymentMethodQuotePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return PaymentMethodQuotePatch(
      code: next.code.isUnchanged ? this.code : next.code,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      eligibilityMessage: next.eligibilityMessage.isUnchanged
          ? this.eligibilityMessage
          : next.eligibilityMessage,
      id: next.id.isUnchanged ? this.id : next.id,
      isEligible: next.isEligible.isUnchanged
          ? this.isEligible
          : next.isEligible,
      name: next.name.isUnchanged ? this.name : next.name,
    );
  }

  @override
  PaymentMethodQuotePatch invert(PaymentMethodQuote before) {
    return PaymentMethodQuotePatch(
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
      eligibilityMessage: this.eligibilityMessage.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.eligibilityMessage),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      isEligible: this.isEligible.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isEligible),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.eligibilityMessage.isSet)
      wire['eligibilityMessage'] = this.eligibilityMessage.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.isEligible.isSet) wire['isEligible'] = this.isEligible.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'PaymentMethodQuote',
      'patchKind': 'PaymentMethodQuote',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static PaymentMethodQuotePatch diff(
    PaymentMethodQuote previous,
    PaymentMethodQuote next,
  ) {
    if (identical(previous, next)) return PaymentMethodQuotePatch();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
    final patch_eligibilityMessage =
        previous.eligibilityMessage != next.eligibilityMessage
        ? PatchValue<String?>.set(next.eligibilityMessage)
        : const PatchValue<String?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_isEligible = previous.isEligible != next.isEligible
        ? PatchValue<bool>.set(next.isEligible)
        : const PatchValue<bool>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    return PaymentMethodQuotePatch(
      code: patch_code,
      customFields: patch_customFields,
      description: patch_description,
      eligibilityMessage: patch_eligibilityMessage,
      id: patch_id,
      isEligible: patch_isEligible,
      name: patch_name,
    );
  }

  static ZorphyBoundaryResult<PaymentMethodQuotePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? codeValue;
    if (ops != null && ops.containsKey('code')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['code'],
        '$prefix/code',
        violations,
      );
      codeValue = (() {
        final codeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/code',
          violations,
        );
        return codeDecoded == null ? null : PatchValue<String>.set(codeDecoded);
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
    PatchValue<String>? descriptionValue;
    if (ops != null && ops.containsKey('description')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['description'],
        '$prefix/description',
        violations,
      );
      descriptionValue = (() {
        final descriptionDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/description',
          violations,
        );
        return descriptionDecoded == null
            ? null
            : PatchValue<String>.set(descriptionDecoded);
      })();
    }
    PatchValue<String?>? eligibilityMessageValue;
    if (ops != null && ops.containsKey('eligibilityMessage')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['eligibilityMessage'],
        '$prefix/eligibilityMessage',
        violations,
      );
      eligibilityMessageValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final eligibilityMessageDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/eligibilityMessage',
          violations,
        );
        return eligibilityMessageDecoded == null
            ? null
            : PatchValue<String?>.set(eligibilityMessageDecoded);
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
    PatchValue<bool>? isEligibleValue;
    if (ops != null && ops.containsKey('isEligible')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isEligible'],
        '$prefix/isEligible',
        violations,
      );
      isEligibleValue = (() {
        final isEligibleDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isEligible',
          violations,
        );
        return isEligibleDecoded == null
            ? null
            : PatchValue<bool>.set(isEligibleDecoded);
      })();
    }
    PatchValue<String>? nameValue;
    if (ops != null && ops.containsKey('name')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['name'],
        '$prefix/name',
        violations,
      );
      nameValue = (() {
        final nameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/name',
          violations,
        );
        return nameDecoded == null ? null : PatchValue<String>.set(nameDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PaymentMethodQuotePatch>(
        targetType: 'PaymentMethodQuotePatch',
        violations: violations,
      );
    }
    return BoundaryOk<PaymentMethodQuotePatch>(
      PaymentMethodQuotePatch(
        code: codeValue ?? const PatchValue<String>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        eligibilityMessage:
            eligibilityMessageValue ?? const PatchValue<String?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        isEligible: isEligibleValue ?? const PatchValue<bool>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class PaymentMethodQuoteMockData {
  PaymentMethodQuoteMockData._();

  static PaymentMethodQuote single({int seed = 0, int depth = 0}) {
    return PaymentMethodQuote.fromTrusted(
      code: 'code-${seed}',
      description: 'description-${seed}',
      eligibilityMessage: 'eligibilitymessage-${seed}',
      id: 'id-${seed}',
      isEligible: (seed + 577) % 2 == 0,
      name: 'name-${seed}',
    );
  }

  static PaymentMethodQuote? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaymentMethodQuote> list({int count = 10}) {
    return List<PaymentMethodQuote>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static PaymentMethodQuotePatch samplePatch() {
    var patch = PaymentMethodQuotePatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withDescription('description-${0}');
    patch = patch.withEligibilityMessage('eligibilitymessage-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withIsEligible((0 + 577) % 2 == 0);
    patch = patch.withName('name-${0}');
    return patch;
  }
}

class PaymentMethodQuoteWireFixtures {
  PaymentMethodQuoteWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PaymentMethodQuoteMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['eligibilityMessage'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('isEligible'));
    maps.add(Map<String, Object?>.of(base)..['isEligible'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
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

/// Typed lenses over [PaymentMethodQuote] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaymentMethodQuote.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaymentMethodQuoteLenses {
  const PaymentMethodQuoteLenses();

  ZorphyLens<PaymentMethodQuote, String> get code =>
      const ZorphyLens<PaymentMethodQuote, String>(
        path: PaymentMethodQuote.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(PaymentMethodQuote root) => root.code;

  static PaymentMethodQuote _setCode(PaymentMethodQuote root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<PaymentMethodQuote, Object?> get customFields =>
      const ZorphyLens<PaymentMethodQuote, Object?>(
        path: PaymentMethodQuote.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(PaymentMethodQuote root) => root.customFields;

  static PaymentMethodQuote _setCustomFields(
    PaymentMethodQuote root,
    Object? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<PaymentMethodQuote, String> get description =>
      const ZorphyLens<PaymentMethodQuote, String>(
        path: PaymentMethodQuote.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(PaymentMethodQuote root) => root.description;

  static PaymentMethodQuote _setDescription(
    PaymentMethodQuote root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<PaymentMethodQuote, String?> get eligibilityMessage =>
      const ZorphyLens<PaymentMethodQuote, String?>(
        path: PaymentMethodQuote.eligibilityMessagePointer,
        get: _getEligibilityMessage,
        set: _setEligibilityMessage,
      );

  static String? _getEligibilityMessage(PaymentMethodQuote root) =>
      root.eligibilityMessage;

  static PaymentMethodQuote _setEligibilityMessage(
    PaymentMethodQuote root,
    String? value,
  ) => root.copyWith(eligibilityMessage: value);

  ZorphyLens<PaymentMethodQuote, String> get id =>
      const ZorphyLens<PaymentMethodQuote, String>(
        path: PaymentMethodQuote.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(PaymentMethodQuote root) => root.id;

  static PaymentMethodQuote _setId(PaymentMethodQuote root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<PaymentMethodQuote, bool> get isEligible =>
      const ZorphyLens<PaymentMethodQuote, bool>(
        path: PaymentMethodQuote.isEligiblePointer,
        get: _getIsEligible,
        set: _setIsEligible,
      );

  static bool _getIsEligible(PaymentMethodQuote root) => root.isEligible;

  static PaymentMethodQuote _setIsEligible(
    PaymentMethodQuote root,
    bool value,
  ) => root.copyWith(isEligible: value);

  ZorphyLens<PaymentMethodQuote, String> get name =>
      const ZorphyLens<PaymentMethodQuote, String>(
        path: PaymentMethodQuote.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(PaymentMethodQuote root) => root.name;

  static PaymentMethodQuote _setName(PaymentMethodQuote root, String value) =>
      root.copyWith(name: value);
}

/// Typed field descriptors over [PaymentMethodQuote] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaymentMethodQuoteFields.all`.
abstract final class PaymentMethodQuoteFields {
  static const ZorphyField<PaymentMethodQuote, String> code =
      ZorphyField<PaymentMethodQuote, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: PaymentMethodQuote.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<PaymentMethodQuote, Object?> customFields =
      ZorphyField<PaymentMethodQuote, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: PaymentMethodQuote.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<PaymentMethodQuote, String> description =
      ZorphyField<PaymentMethodQuote, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: PaymentMethodQuote.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<PaymentMethodQuote, String?> eligibilityMessage =
      ZorphyField<PaymentMethodQuote, String?>(
        name: 'eligibilityMessage',
        jsonKey: 'eligibilityMessage',
        pointer: PaymentMethodQuote.eligibilityMessagePointer,
        get: _getEligibilityMessage,
        set: _setEligibilityMessage,
      );

  static const ZorphyField<PaymentMethodQuote, String> id =
      ZorphyField<PaymentMethodQuote, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: PaymentMethodQuote.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<PaymentMethodQuote, bool> isEligible =
      ZorphyField<PaymentMethodQuote, bool>(
        name: 'isEligible',
        jsonKey: 'isEligible',
        pointer: PaymentMethodQuote.isEligiblePointer,
        get: _getIsEligible,
        set: _setIsEligible,
      );

  static const ZorphyField<PaymentMethodQuote, String> name =
      ZorphyField<PaymentMethodQuote, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: PaymentMethodQuote.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<PaymentMethodQuote, Object?>> all =
      List.unmodifiable([
        code.asObject,
        customFields.asObject,
        description.asObject,
        eligibilityMessage.asObject,
        id.asObject,
        isEligible.asObject,
        name.asObject,
      ]);

  static String _getCode(PaymentMethodQuote root) => root.code;

  static PaymentMethodQuote _setCode(PaymentMethodQuote root, String value) =>
      root.copyWith(code: value);

  static Object? _getCustomFields(PaymentMethodQuote root) => root.customFields;

  static PaymentMethodQuote _setCustomFields(
    PaymentMethodQuote root,
    Object? value,
  ) => root.copyWith(customFields: value);

  static String _getDescription(PaymentMethodQuote root) => root.description;

  static PaymentMethodQuote _setDescription(
    PaymentMethodQuote root,
    String value,
  ) => root.copyWith(description: value);

  static String? _getEligibilityMessage(PaymentMethodQuote root) =>
      root.eligibilityMessage;

  static PaymentMethodQuote _setEligibilityMessage(
    PaymentMethodQuote root,
    String? value,
  ) => root.copyWith(eligibilityMessage: value);

  static String _getId(PaymentMethodQuote root) => root.id;

  static PaymentMethodQuote _setId(PaymentMethodQuote root, String value) =>
      root.copyWith(id: value);

  static bool _getIsEligible(PaymentMethodQuote root) => root.isEligible;

  static PaymentMethodQuote _setIsEligible(
    PaymentMethodQuote root,
    bool value,
  ) => root.copyWith(isEligible: value);

  static String _getName(PaymentMethodQuote root) => root.name;

  static PaymentMethodQuote _setName(PaymentMethodQuote root, String value) =>
      root.copyWith(name: value);
}

/// The reflection-free descriptor for [PaymentMethodQuote] (issue #251).
final class _PaymentMethodQuoteDescriptor
    implements
        ZorphySingleKeyDescriptor<PaymentMethodQuote>,
        ZorphyPatchWireDecodable<PaymentMethodQuote>,
        ZorphyKeyMapDigestible<PaymentMethodQuote>,
        ZorphySingleKeyDigestible<PaymentMethodQuote> {
  const _PaymentMethodQuoteDescriptor._();

  static final List<ZorphyDescriptorField<PaymentMethodQuote, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PaymentMethodQuote, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethodQuote, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<PaymentMethodQuote, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethodQuote, Object?>(
      'eligibilityMessage',
      (entity) => entity.eligibilityMessage,
      (entity, value) => entity.copyWith(eligibilityMessage: value as String?),
    )),
    (ZorphyDescriptorField<PaymentMethodQuote, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<PaymentMethodQuote, Object?>(
      'isEligible',
      (entity) => entity.isEligible,
      (entity, value) => entity.copyWith(isEligible: value as bool),
    )),
    (ZorphyDescriptorField<PaymentMethodQuote, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PaymentMethodQuote.codePointer,
    PaymentMethodQuote.customFieldsPointer,
    PaymentMethodQuote.descriptionPointer,
    PaymentMethodQuote.eligibilityMessagePointer,
    PaymentMethodQuote.idPointer,
    PaymentMethodQuote.isEligiblePointer,
    PaymentMethodQuote.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PaymentMethodQuote.codePointer,
    PaymentMethodQuote.customFieldsPointer,
    PaymentMethodQuote.descriptionPointer,
    PaymentMethodQuote.eligibilityMessagePointer,
    PaymentMethodQuote.idPointer,
    PaymentMethodQuote.isEligiblePointer,
    PaymentMethodQuote.namePointer,
  ];

  String get typeName {
    return 'PaymentMethodQuote';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<PaymentMethodQuote, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<PaymentMethodQuote, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(PaymentMethodQuote entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(PaymentMethodQuote entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'PaymentMethodQuote',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(PaymentMethodQuote entity) {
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

  Object? keyComponent(PaymentMethodQuote entity, String field) {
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
          path: PaymentMethodQuote.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'PaymentMethodQuote',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<PaymentMethodQuote, Object?>> get fields {
    return [
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'eligibilityMessage',
        (entity) => entity.eligibilityMessage,
        (entity, value) =>
            entity.copyWith(eligibilityMessage: value as String?),
      ),
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'isEligible',
        (entity) => entity.isEligible,
        (entity, value) => entity.copyWith(isEligible: value as bool),
      ),
      ZorphyDescriptorField<PaymentMethodQuote, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  List<ZorphyIndex<PaymentMethodQuote>> get indexes {
    return const <ZorphyIndex<PaymentMethodQuote>>[];
  }

  ZorphyPatch<PaymentMethodQuote> diff(
    PaymentMethodQuote previous,
    PaymentMethodQuote next,
  ) {
    return PaymentMethodQuotePatch.diff(previous, next);
  }

  PaymentMethodQuote applyPatch(
    PaymentMethodQuote entity,
    ZorphyPatch<PaymentMethodQuote> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(PaymentMethodQuote entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PaymentMethodQuote> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PaymentMethodQuote.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<PaymentMethodQuote>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return PaymentMethodQuotePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<PaymentMethodQuote>>>(
          (value) => BoundaryOk<ZorphyPatch<PaymentMethodQuote>>(value),
          (error) => BoundaryErr<ZorphyPatch<PaymentMethodQuote>>(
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

  Object principalKeyOf(PaymentMethodQuote entity) {
    return entity.id;
  }

  ZorphyDescriptorField<PaymentMethodQuote, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<PaymentMethodQuote> a,
    ZorphyPatch<PaymentMethodQuote> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<PaymentMethodQuote> composePatches(
    ZorphyPatch<PaymentMethodQuote> base,
    ZorphyPatch<PaymentMethodQuote> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<PaymentMethodQuote, Object?>?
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
