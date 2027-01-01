// dart format width=80
part of 'shipping_method_quote.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ShippingMethodQuote
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const ShippingMethodQuote.fromTrusted({
    required this.code,
    this.customFields,
    required this.description,
    required this.id,
    this.metadata,
    required this.name,
    required this.price,
    required this.priceWithTax,
  });

  final String code;

  final Object? customFields;

  final String description;

  final String id;

  final Object? metadata;

  final String name;

  final double price;

  final double priceWithTax;

  static const ShippingMethodQuoteLenses lenses = ShippingMethodQuoteLenses();

  static const ZorphySingleKeyDescriptor<ShippingMethodQuote> descriptor =
      _ShippingMethodQuoteDescriptor._();

  static const String codePointer = '/code';

  static const String customFieldsPointer = '/customFields';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String metadataPointer = '/metadata';

  static const String namePointer = '/name';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  ShippingMethodQuoteCopyWith get copyWith =>
      _ShippingMethodQuoteCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShippingMethodQuote &&
        this.code == other.code &&
        this.customFields == other.customFields &&
        this.description == other.description &&
        this.id == other.id &&
        this.metadata == other.metadata &&
        this.name == other.name &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax;
  }

  @override
  int get hashCode => Object.hashAll([
    code,
    customFields,
    description,
    id,
    metadata,
    name,
    price,
    priceWithTax,
  ]);

  @override
  String toString() =>
      'ShippingMethodQuote(code: ${code}, customFields: ${customFields}, description: ${description}, id: ${id}, metadata: ${metadata}, name: ${name}, price: ${price}, priceWithTax: ${priceWithTax})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ShippingMethodQuote> fromWire(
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
      return BoundaryErr<ShippingMethodQuote>(
        targetType: 'ShippingMethodQuote',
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
          'id',
          'metadata',
          'name',
          'price',
          'priceWithTax',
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_price = rawMap['price'];
    final double? _price = _boundaryDouble(raw_price, pricePointer, violations);
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    final double? _priceWithTax = _boundaryDouble(
      raw_priceWithTax,
      priceWithTaxPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ShippingMethodQuote>(
        targetType: 'ShippingMethodQuote',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingMethodQuote>(
      ShippingMethodQuote.fromTrusted(
        code: _code!,
        customFields: _customFields,
        description: _description!,
        id: _id!,
        metadata: _metadata,
        name: _name!,
        price: _price!,
        priceWithTax: _priceWithTax!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ShippingMethodQuote',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['description'] = this.description;
    map['id'] = this.id;
    final _metadata = this.metadata;
    if (_metadata != null) {
      map['metadata'] = _metadata;
    }
    map['name'] = this.name;
    map['price'] = this.price;
    map['priceWithTax'] = this.priceWithTax;
    return map;
  }

  static ZorphyBoundaryResult<ShippingMethodQuote> fromJson(
    Map<String, dynamic> json,
  ) {
    return ShippingMethodQuote.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ShippingMethodQuote].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ShippingMethodQuote, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      customFieldsPointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      descriptionPointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      idPointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      metadataPointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) => root.copyWith(metadata: value),
      ),
      namePointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      pricePointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as double),
      ),
      priceWithTaxPointer => ZorphyLens<ShippingMethodQuote, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) => root.copyWith(priceWithTax: value as double),
      ),
      _ => null,
    };
  }
}

abstract interface class ShippingMethodQuoteCopyWith {
  ShippingMethodQuote call({
    String? code,
    Object? customFields = _sentinel,
    String? description,
    String? id,
    Object? metadata = _sentinel,
    String? name,
    double? price,
    double? priceWithTax,
  });
}

final class _ShippingMethodQuoteCopyWith
    implements ShippingMethodQuoteCopyWith {
  const _ShippingMethodQuoteCopyWith(this._value);

  final ShippingMethodQuote _value;

  @override
  ShippingMethodQuote call({
    Object? code,
    Object? customFields = _sentinel,
    Object? description,
    Object? id,
    Object? metadata = _sentinel,
    Object? name,
    Object? price,
    Object? priceWithTax,
  }) {
    _value;
    return ShippingMethodQuote.fromTrusted(
      code: code == null ? _value.code : code as String,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      description: description == null
          ? _value.description
          : description as String,
      id: id == null ? _value.id : id as String,
      metadata: _zorphyCopyWithIdentical(metadata, _sentinel)
          ? _value.metadata
          : metadata,
      name: name == null ? _value.name : name as String,
      price: price == null ? _value.price : price as double,
      priceWithTax: priceWithTax == null
          ? _value.priceWithTax
          : priceWithTax as double,
    );
  }
}

final class ShippingMethodQuotePatch
    implements ZorphyPatch<ShippingMethodQuote> {
  ShippingMethodQuotePatch({
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<Object?> metadata = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<double> price = const PatchValue.unchanged(),
    PatchValue<double> priceWithTax = const PatchValue.unchanged(),
  }) : code = code,
       customFields = customFields,
       description = description,
       id = id,
       metadata = metadata,
       name = name,
       price = price,
       priceWithTax = priceWithTax;

  final PatchValue<String> code;

  final PatchValue<Object?> customFields;

  final PatchValue<String> description;

  final PatchValue<String> id;

  final PatchValue<Object?> metadata;

  final PatchValue<String> name;

  final PatchValue<double> price;

  final PatchValue<double> priceWithTax;

  ShippingMethodQuotePatch withCode(String value) {
    return ShippingMethodQuotePatch(
      code: PatchValue.set(value),
      customFields: this.customFields,
      description: this.description,
      id: this.id,
      metadata: this.metadata,
      name: this.name,
      price: this.price,
      priceWithTax: this.priceWithTax,
    );
  }

  ShippingMethodQuotePatch withCustomFields(Object? value) {
    return ShippingMethodQuotePatch(
      code: this.code,
      customFields: PatchValue.set(value),
      description: this.description,
      id: this.id,
      metadata: this.metadata,
      name: this.name,
      price: this.price,
      priceWithTax: this.priceWithTax,
    );
  }

  ShippingMethodQuotePatch withDescription(String value) {
    return ShippingMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: PatchValue.set(value),
      id: this.id,
      metadata: this.metadata,
      name: this.name,
      price: this.price,
      priceWithTax: this.priceWithTax,
    );
  }

  ShippingMethodQuotePatch withId(String value) {
    return ShippingMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      id: PatchValue.set(value),
      metadata: this.metadata,
      name: this.name,
      price: this.price,
      priceWithTax: this.priceWithTax,
    );
  }

  ShippingMethodQuotePatch withMetadata(Object? value) {
    return ShippingMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      id: this.id,
      metadata: PatchValue.set(value),
      name: this.name,
      price: this.price,
      priceWithTax: this.priceWithTax,
    );
  }

  ShippingMethodQuotePatch withName(String value) {
    return ShippingMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      id: this.id,
      metadata: this.metadata,
      name: PatchValue.set(value),
      price: this.price,
      priceWithTax: this.priceWithTax,
    );
  }

  ShippingMethodQuotePatch withPrice(double value) {
    return ShippingMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      id: this.id,
      metadata: this.metadata,
      name: this.name,
      price: PatchValue.set(value),
      priceWithTax: this.priceWithTax,
    );
  }

  ShippingMethodQuotePatch withPriceWithTax(double value) {
    return ShippingMethodQuotePatch(
      code: this.code,
      customFields: this.customFields,
      description: this.description,
      id: this.id,
      metadata: this.metadata,
      name: this.name,
      price: this.price,
      priceWithTax: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return code.isUnchanged &&
        customFields.isUnchanged &&
        description.isUnchanged &&
        id.isUnchanged &&
        metadata.isUnchanged &&
        name.isUnchanged &&
        price.isUnchanged &&
        priceWithTax.isUnchanged;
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
            ? ShippingMethodQuote.codePointer
            : '${ShippingMethodQuote.codePointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodQuote.customFieldsPointer
            : '${ShippingMethodQuote.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodQuote.descriptionPointer
            : '${ShippingMethodQuote.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodQuote.idPointer
            : '${ShippingMethodQuote.idPointer}$pointer',
      );
    }
    for (final pointer in this.metadata.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodQuote.metadataPointer
            : '${ShippingMethodQuote.metadataPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodQuote.namePointer
            : '${ShippingMethodQuote.namePointer}$pointer',
      );
    }
    for (final pointer in this.price.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodQuote.pricePointer
            : '${ShippingMethodQuote.pricePointer}$pointer',
      );
    }
    for (final pointer in this.priceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ShippingMethodQuote.priceWithTaxPointer
            : '${ShippingMethodQuote.priceWithTaxPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ShippingMethodQuote apply(covariant ShippingMethodQuote target) {
    if (isEmpty) return target;
    return target.copyWith(
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      metadata: this.metadata.isUnchanged
          ? target.metadata
          : this.metadata.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      price: this.price.isUnchanged ? target.price : this.price.valueOrNull,
      priceWithTax: this.priceWithTax.isUnchanged
          ? target.priceWithTax
          : this.priceWithTax.valueOrNull,
    );
  }

  @override
  ShippingMethodQuotePatch compose(ZorphyPatch<ShippingMethodQuote> next) {
    if (next.isEmpty) return this;
    if (next is! ShippingMethodQuotePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ShippingMethodQuotePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ShippingMethodQuotePatch(
      code: next.code.isUnchanged ? this.code : next.code,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      id: next.id.isUnchanged ? this.id : next.id,
      metadata: next.metadata.isUnchanged ? this.metadata : next.metadata,
      name: next.name.isUnchanged ? this.name : next.name,
      price: next.price.isUnchanged ? this.price : next.price,
      priceWithTax: next.priceWithTax.isUnchanged
          ? this.priceWithTax
          : next.priceWithTax,
    );
  }

  @override
  ShippingMethodQuotePatch invert(ShippingMethodQuote before) {
    return ShippingMethodQuotePatch(
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      metadata: this.metadata.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.metadata),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      price: this.price.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.price),
      priceWithTax: this.priceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.priceWithTax),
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
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.metadata.isSet) wire['metadata'] = this.metadata.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.price.isSet) wire['price'] = this.price.valueOrNull;
    if (this.priceWithTax.isSet)
      wire['priceWithTax'] = this.priceWithTax.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ShippingMethodQuote',
      'patchKind': 'ShippingMethodQuote',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ShippingMethodQuotePatch diff(
    ShippingMethodQuote previous,
    ShippingMethodQuote next,
  ) {
    if (identical(previous, next)) return ShippingMethodQuotePatch();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_metadata = previous.metadata != next.metadata
        ? PatchValue<Object?>.set(next.metadata)
        : const PatchValue<Object?>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_price = previous.price != next.price
        ? PatchValue<double>.set(next.price)
        : const PatchValue<double>.unchanged();
    final patch_priceWithTax = previous.priceWithTax != next.priceWithTax
        ? PatchValue<double>.set(next.priceWithTax)
        : const PatchValue<double>.unchanged();
    return ShippingMethodQuotePatch(
      code: patch_code,
      customFields: patch_customFields,
      description: patch_description,
      id: patch_id,
      metadata: patch_metadata,
      name: patch_name,
      price: patch_price,
      priceWithTax: patch_priceWithTax,
    );
  }

  static ZorphyBoundaryResult<ShippingMethodQuotePatch> fromWire(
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
    PatchValue<double>? priceValue;
    if (ops != null && ops.containsKey('price')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['price'],
        '$prefix/price',
        violations,
      );
      priceValue = (() {
        final priceDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/price',
          violations,
        );
        return priceDecoded == null
            ? null
            : PatchValue<double>.set(priceDecoded);
      })();
    }
    PatchValue<double>? priceWithTaxValue;
    if (ops != null && ops.containsKey('priceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['priceWithTax'],
        '$prefix/priceWithTax',
        violations,
      );
      priceWithTaxValue = (() {
        final priceWithTaxDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/priceWithTax',
          violations,
        );
        return priceWithTaxDecoded == null
            ? null
            : PatchValue<double>.set(priceWithTaxDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ShippingMethodQuotePatch>(
        targetType: 'ShippingMethodQuotePatch',
        violations: violations,
      );
    }
    return BoundaryOk<ShippingMethodQuotePatch>(
      ShippingMethodQuotePatch(
        code: codeValue ?? const PatchValue<String>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        metadata: metadataValue ?? const PatchValue<Object?>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        price: priceValue ?? const PatchValue<double>.unchanged(),
        priceWithTax: priceWithTaxValue ?? const PatchValue<double>.unchanged(),
      ),
    );
  }
}

class ShippingMethodQuoteMockData {
  ShippingMethodQuoteMockData._();

  static ShippingMethodQuote single({int seed = 0, int depth = 0}) {
    return ShippingMethodQuote.fromTrusted(
      code: 'code-${seed}',
      description: 'description-${seed}',
      id: 'id-${seed}',
      name: 'name-${seed}',
      price: (seed % 97 + 601).toDouble() + 0.5,
      priceWithTax: (seed % 97 + 364).toDouble() + 0.5,
    );
  }

  static ShippingMethodQuote? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ShippingMethodQuote> list({int count = 10}) {
    return List<ShippingMethodQuote>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static ShippingMethodQuotePatch samplePatch() {
    var patch = ShippingMethodQuotePatch();
    patch = patch.withCode('code-${0}');
    patch = patch.withDescription('description-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withPrice((0 % 97 + 601).toDouble() + 0.5);
    patch = patch.withPriceWithTax((0 % 97 + 364).toDouble() + 0.5);
    return patch;
  }
}

class ShippingMethodQuoteWireFixtures {
  ShippingMethodQuoteWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ShippingMethodQuoteMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..['price'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('priceWithTax'));
    maps.add(Map<String, Object?>.of(base)..['priceWithTax'] = 'not-a-number');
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ShippingMethodQuote] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ShippingMethodQuote.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ShippingMethodQuoteLenses {
  const ShippingMethodQuoteLenses();

  ZorphyLens<ShippingMethodQuote, String> get code =>
      const ZorphyLens<ShippingMethodQuote, String>(
        path: ShippingMethodQuote.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ShippingMethodQuote root) => root.code;

  static ShippingMethodQuote _setCode(ShippingMethodQuote root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<ShippingMethodQuote, Object?> get customFields =>
      const ZorphyLens<ShippingMethodQuote, Object?>(
        path: ShippingMethodQuote.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(ShippingMethodQuote root) =>
      root.customFields;

  static ShippingMethodQuote _setCustomFields(
    ShippingMethodQuote root,
    Object? value,
  ) => root.copyWith(customFields: value);

  ZorphyLens<ShippingMethodQuote, String> get description =>
      const ZorphyLens<ShippingMethodQuote, String>(
        path: ShippingMethodQuote.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(ShippingMethodQuote root) => root.description;

  static ShippingMethodQuote _setDescription(
    ShippingMethodQuote root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<ShippingMethodQuote, String> get id =>
      const ZorphyLens<ShippingMethodQuote, String>(
        path: ShippingMethodQuote.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ShippingMethodQuote root) => root.id;

  static ShippingMethodQuote _setId(ShippingMethodQuote root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ShippingMethodQuote, Object?> get metadata =>
      const ZorphyLens<ShippingMethodQuote, Object?>(
        path: ShippingMethodQuote.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Object? _getMetadata(ShippingMethodQuote root) => root.metadata;

  static ShippingMethodQuote _setMetadata(
    ShippingMethodQuote root,
    Object? value,
  ) => root.copyWith(metadata: value);

  ZorphyLens<ShippingMethodQuote, String> get name =>
      const ZorphyLens<ShippingMethodQuote, String>(
        path: ShippingMethodQuote.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ShippingMethodQuote root) => root.name;

  static ShippingMethodQuote _setName(ShippingMethodQuote root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ShippingMethodQuote, double> get price =>
      const ZorphyLens<ShippingMethodQuote, double>(
        path: ShippingMethodQuote.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static double _getPrice(ShippingMethodQuote root) => root.price;

  static ShippingMethodQuote _setPrice(
    ShippingMethodQuote root,
    double value,
  ) => root.copyWith(price: value);

  ZorphyLens<ShippingMethodQuote, double> get priceWithTax =>
      const ZorphyLens<ShippingMethodQuote, double>(
        path: ShippingMethodQuote.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static double _getPriceWithTax(ShippingMethodQuote root) => root.priceWithTax;

  static ShippingMethodQuote _setPriceWithTax(
    ShippingMethodQuote root,
    double value,
  ) => root.copyWith(priceWithTax: value);
}

/// Typed field descriptors over [ShippingMethodQuote] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ShippingMethodQuoteFields.all`.
abstract final class ShippingMethodQuoteFields {
  static const ZorphyField<ShippingMethodQuote, String> code =
      ZorphyField<ShippingMethodQuote, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ShippingMethodQuote.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ShippingMethodQuote, Object?> customFields =
      ZorphyField<ShippingMethodQuote, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: ShippingMethodQuote.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<ShippingMethodQuote, String> description =
      ZorphyField<ShippingMethodQuote, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: ShippingMethodQuote.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ShippingMethodQuote, String> id =
      ZorphyField<ShippingMethodQuote, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ShippingMethodQuote.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ShippingMethodQuote, Object?> metadata =
      ZorphyField<ShippingMethodQuote, Object?>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: ShippingMethodQuote.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<ShippingMethodQuote, String> name =
      ZorphyField<ShippingMethodQuote, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ShippingMethodQuote.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ShippingMethodQuote, double> price =
      ZorphyField<ShippingMethodQuote, double>(
        name: 'price',
        jsonKey: 'price',
        pointer: ShippingMethodQuote.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<ShippingMethodQuote, double> priceWithTax =
      ZorphyField<ShippingMethodQuote, double>(
        name: 'priceWithTax',
        jsonKey: 'priceWithTax',
        pointer: ShippingMethodQuote.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static final List<ZorphyField<ShippingMethodQuote, Object?>> all =
      List.unmodifiable([
        code.asObject,
        customFields.asObject,
        description.asObject,
        id.asObject,
        metadata.asObject,
        name.asObject,
        price.asObject,
        priceWithTax.asObject,
      ]);

  static String _getCode(ShippingMethodQuote root) => root.code;

  static ShippingMethodQuote _setCode(ShippingMethodQuote root, String value) =>
      root.copyWith(code: value);

  static Object? _getCustomFields(ShippingMethodQuote root) =>
      root.customFields;

  static ShippingMethodQuote _setCustomFields(
    ShippingMethodQuote root,
    Object? value,
  ) => root.copyWith(customFields: value);

  static String _getDescription(ShippingMethodQuote root) => root.description;

  static ShippingMethodQuote _setDescription(
    ShippingMethodQuote root,
    String value,
  ) => root.copyWith(description: value);

  static String _getId(ShippingMethodQuote root) => root.id;

  static ShippingMethodQuote _setId(ShippingMethodQuote root, String value) =>
      root.copyWith(id: value);

  static Object? _getMetadata(ShippingMethodQuote root) => root.metadata;

  static ShippingMethodQuote _setMetadata(
    ShippingMethodQuote root,
    Object? value,
  ) => root.copyWith(metadata: value);

  static String _getName(ShippingMethodQuote root) => root.name;

  static ShippingMethodQuote _setName(ShippingMethodQuote root, String value) =>
      root.copyWith(name: value);

  static double _getPrice(ShippingMethodQuote root) => root.price;

  static ShippingMethodQuote _setPrice(
    ShippingMethodQuote root,
    double value,
  ) => root.copyWith(price: value);

  static double _getPriceWithTax(ShippingMethodQuote root) => root.priceWithTax;

  static ShippingMethodQuote _setPriceWithTax(
    ShippingMethodQuote root,
    double value,
  ) => root.copyWith(priceWithTax: value);
}

/// The reflection-free descriptor for [ShippingMethodQuote] (issue #251).
final class _ShippingMethodQuoteDescriptor
    implements
        ZorphySingleKeyDescriptor<ShippingMethodQuote>,
        ZorphyPatchWireDecodable<ShippingMethodQuote>,
        ZorphyKeyMapDigestible<ShippingMethodQuote>,
        ZorphySingleKeyDigestible<ShippingMethodQuote> {
  const _ShippingMethodQuoteDescriptor._();

  static final List<ZorphyDescriptorField<ShippingMethodQuote, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'metadata',
      (entity) => entity.metadata,
      (entity, value) => entity.copyWith(metadata: value),
    )),
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as double),
    )),
    (ZorphyDescriptorField<ShippingMethodQuote, Object?>(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) => entity.copyWith(priceWithTax: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ShippingMethodQuote.codePointer,
    ShippingMethodQuote.customFieldsPointer,
    ShippingMethodQuote.descriptionPointer,
    ShippingMethodQuote.idPointer,
    ShippingMethodQuote.metadataPointer,
    ShippingMethodQuote.namePointer,
    ShippingMethodQuote.pricePointer,
    ShippingMethodQuote.priceWithTaxPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ShippingMethodQuote.codePointer,
    ShippingMethodQuote.customFieldsPointer,
    ShippingMethodQuote.descriptionPointer,
    ShippingMethodQuote.idPointer,
    ShippingMethodQuote.metadataPointer,
    ShippingMethodQuote.namePointer,
    ShippingMethodQuote.pricePointer,
    ShippingMethodQuote.priceWithTaxPointer,
  ];

  String get typeName {
    return 'ShippingMethodQuote';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ShippingMethodQuote, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ShippingMethodQuote, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ShippingMethodQuote entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ShippingMethodQuote entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ShippingMethodQuote',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ShippingMethodQuote entity) {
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

  Object? keyComponent(ShippingMethodQuote entity, String field) {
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
          path: ShippingMethodQuote.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ShippingMethodQuote',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ShippingMethodQuote, Object?>> get fields {
    return [
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value),
      ),
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as double),
      ),
      ZorphyDescriptorField<ShippingMethodQuote, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) => entity.copyWith(priceWithTax: value as double),
      ),
    ];
  }

  List<ZorphyIndex<ShippingMethodQuote>> get indexes {
    return const <ZorphyIndex<ShippingMethodQuote>>[];
  }

  ZorphyPatch<ShippingMethodQuote> diff(
    ShippingMethodQuote previous,
    ShippingMethodQuote next,
  ) {
    return ShippingMethodQuotePatch.diff(previous, next);
  }

  ShippingMethodQuote applyPatch(
    ShippingMethodQuote entity,
    ZorphyPatch<ShippingMethodQuote> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ShippingMethodQuote entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ShippingMethodQuote> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ShippingMethodQuote.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ShippingMethodQuote>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ShippingMethodQuotePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ShippingMethodQuote>>>(
          (value) => BoundaryOk<ZorphyPatch<ShippingMethodQuote>>(value),
          (error) => BoundaryErr<ZorphyPatch<ShippingMethodQuote>>(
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

  Object principalKeyOf(ShippingMethodQuote entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ShippingMethodQuote, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ShippingMethodQuote> a,
    ZorphyPatch<ShippingMethodQuote> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ShippingMethodQuote> composePatches(
    ZorphyPatch<ShippingMethodQuote> base,
    ZorphyPatch<ShippingMethodQuote> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ShippingMethodQuote, Object?>?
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
