// dart format width=80
part of 'surcharge.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Surcharge
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Surcharge.fromTrusted({
    required this.createdAt,
    required this.description,
    required this.id,
    required this.price,
    required this.priceWithTax,
    this.sku,
    required List<TaxLine> taxLines,
    required this.taxRate,
    required this.updatedAt,
  }) : taxLines = List<TaxLine>.unmodifiable(taxLines);

  final DateTime createdAt;

  final String description;

  final String id;

  final ZfaMoney price;

  final ZfaMoney priceWithTax;

  final String? sku;

  final List<TaxLine> taxLines;

  final double taxRate;

  final DateTime updatedAt;

  static const SurchargeLenses lenses = SurchargeLenses();

  static const ZorphySingleKeyDescriptor<Surcharge> descriptor =
      _SurchargeDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String skuPointer = '/sku';

  static const String taxLinesPointer = '/taxLines';

  static const String taxRatePointer = '/taxRate';

  static const String updatedAtPointer = '/updatedAt';

  SurchargeCopyWith get copyWith => _SurchargeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Surcharge &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax &&
        this.sku == other.sku &&
        ZorphyCollections.equals(this.taxLines, other.taxLines) &&
        this.taxRate == other.taxRate &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    description,
    id,
    price,
    priceWithTax,
    sku,
    ZorphyCollections.hash(taxLines),
    taxRate,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Surcharge(createdAt: ${createdAt}, description: ${description}, id: ${id}, price: ${price}, priceWithTax: ${priceWithTax}, sku: ${sku}, taxLines: ${taxLines}, taxRate: ${taxRate}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Surcharge> fromWire(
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
      return BoundaryErr<Surcharge>(
        targetType: 'Surcharge',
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
          'description',
          'id',
          'price',
          'priceWithTax',
          'sku',
          'taxLines',
          'taxRate',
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
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_price = rawMap['price'];
    ZfaMoney? _price;
    final map_price = _boundaryObject(raw_price, pricePointer, violations);
    if (map_price != null) {
      ZfaMoney.fromWire(
        map_price,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _price = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, pricePointer)),
      );
    }
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    ZfaMoney? _priceWithTax;
    final map_priceWithTax = _boundaryObject(
      raw_priceWithTax,
      priceWithTaxPointer,
      violations,
    );
    if (map_priceWithTax != null) {
      ZfaMoney.fromWire(
        map_priceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _priceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, priceWithTaxPointer),
        ),
      );
    }
    final Object? raw_sku = rawMap['sku'];
    String? _sku;
    if (raw_sku != null) {
      _sku = _boundaryAs<String>(raw_sku, skuPointer, violations);
    }
    final Object? raw_taxLines = rawMap['taxLines'];
    List<TaxLine>? _taxLines;
    final list_taxLines = _boundaryList(
      raw_taxLines,
      taxLinesPointer,
      violations,
    );
    if (list_taxLines != null) {
      final decoded_taxLines = <TaxLine>[];
      for (var i = 0; i < list_taxLines.length; i++) {
        final path_taxLines = taxLinesPointer + '[$i]';
        final element_taxLines = _boundaryObject(
          list_taxLines[i],
          path_taxLines,
          violations,
        );
        if (element_taxLines != null) {
          TaxLine.fromWire(
            element_taxLines,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_taxLines.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_taxLines),
            ),
          );
        }
      }
      _taxLines = decoded_taxLines;
    }
    final Object? raw_taxRate = rawMap['taxRate'];
    final double? _taxRate = _boundaryDouble(
      raw_taxRate,
      taxRatePointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Surcharge>(
        targetType: 'Surcharge',
        violations: violations,
      );
    }
    return BoundaryOk<Surcharge>(
      Surcharge.fromTrusted(
        createdAt: _createdAt!,
        description: _description!,
        id: _id!,
        price: _price!,
        priceWithTax: _priceWithTax!,
        sku: _sku,
        taxLines: _taxLines!,
        taxRate: _taxRate!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Surcharge',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['description'] = this.description;
    map['id'] = this.id;
    map['price'] = this.price.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['priceWithTax'] = this.priceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    final _sku = this.sku;
    if (_sku != null) {
      map['sku'] = _sku;
    }
    map['taxLines'] = this.taxLines
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['taxRate'] = this.taxRate;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Surcharge> fromJson(Map<String, dynamic> json) {
    return Surcharge.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Surcharge].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Surcharge, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<Surcharge, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      descriptionPointer => ZorphyLens<Surcharge, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      idPointer => ZorphyLens<Surcharge, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      pricePointer => ZorphyLens<Surcharge, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as ZfaMoney),
      ),
      priceWithTaxPointer => ZorphyLens<Surcharge, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) => root.copyWith(priceWithTax: value as ZfaMoney),
      ),
      skuPointer => ZorphyLens<Surcharge, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String?),
      ),
      taxLinesPointer => ZorphyLens<Surcharge, Object?>(
        path: taxLinesPointer,
        get: (root) => root.taxLines,
        set: (root, value) => root.copyWith(taxLines: value as List<TaxLine>),
      ),
      taxRatePointer => ZorphyLens<Surcharge, Object?>(
        path: taxRatePointer,
        get: (root) => root.taxRate,
        set: (root, value) => root.copyWith(taxRate: value as double),
      ),
      updatedAtPointer => ZorphyLens<Surcharge, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class SurchargeCopyWith {
  Surcharge call({
    DateTime? createdAt,
    String? description,
    String? id,
    ZfaMoney? price,
    ZfaMoney? priceWithTax,
    Object? sku = _sentinel,
    List<TaxLine>? taxLines,
    double? taxRate,
    DateTime? updatedAt,
  });
}

final class _SurchargeCopyWith implements SurchargeCopyWith {
  const _SurchargeCopyWith(this._value);

  final Surcharge _value;

  @override
  Surcharge call({
    Object? createdAt,
    Object? description,
    Object? id,
    Object? price,
    Object? priceWithTax,
    Object? sku = _sentinel,
    Object? taxLines,
    Object? taxRate,
    Object? updatedAt,
  }) {
    _value;
    return Surcharge.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      description: description == null
          ? _value.description
          : description as String,
      id: id == null ? _value.id : id as String,
      price: price == null ? _value.price : price as ZfaMoney,
      priceWithTax: priceWithTax == null
          ? _value.priceWithTax
          : priceWithTax as ZfaMoney,
      sku: _zorphyCopyWithIdentical(sku, _sentinel)
          ? _value.sku
          : sku as String?,
      taxLines: taxLines == null ? _value.taxLines : taxLines as List<TaxLine>,
      taxRate: taxRate == null ? _value.taxRate : taxRate as double,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class SurchargePatch implements ZorphyPatch<Surcharge> {
  SurchargePatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> price = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> priceWithTax = const PatchValue.unchanged(),
    PatchValue<String?> sku = const PatchValue.unchanged(),
    PatchValue<List<TaxLine>> taxLines = const PatchValue.unchanged(),
    PatchValue<double> taxRate = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       description = description,
       id = id,
       price = price,
       priceWithTax = priceWithTax,
       sku = sku,
       taxLines = taxLines,
       taxRate = taxRate,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> description;

  final PatchValue<String> id;

  final PatchValue<ZfaMoney> price;

  final PatchValue<ZfaMoney> priceWithTax;

  final PatchValue<String?> sku;

  final PatchValue<List<TaxLine>> taxLines;

  final PatchValue<double> taxRate;

  final PatchValue<DateTime> updatedAt;

  SurchargePatch withCreatedAt(DateTime value) {
    return SurchargePatch(
      createdAt: PatchValue.set(value),
      description: this.description,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      sku: this.sku,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withDescription(String value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: PatchValue.set(value),
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      sku: this.sku,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withId(String value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: this.description,
      id: PatchValue.set(value),
      price: this.price,
      priceWithTax: this.priceWithTax,
      sku: this.sku,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withPrice(ZfaMoney value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      price: PatchValue.set(value),
      priceWithTax: this.priceWithTax,
      sku: this.sku,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withPriceWithTax(ZfaMoney value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      price: this.price,
      priceWithTax: PatchValue.set(value),
      sku: this.sku,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withSku(String? value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      sku: PatchValue.set(value),
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withTaxLines(List<TaxLine> value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      sku: this.sku,
      taxLines: PatchValue.set(value),
      taxRate: this.taxRate,
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withTaxRate(double value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      sku: this.sku,
      taxLines: this.taxLines,
      taxRate: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  SurchargePatch withUpdatedAt(DateTime value) {
    return SurchargePatch(
      createdAt: this.createdAt,
      description: this.description,
      id: this.id,
      price: this.price,
      priceWithTax: this.priceWithTax,
      sku: this.sku,
      taxLines: this.taxLines,
      taxRate: this.taxRate,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        description.isUnchanged &&
        id.isUnchanged &&
        price.isUnchanged &&
        priceWithTax.isUnchanged &&
        sku.isUnchanged &&
        taxLines.isUnchanged &&
        taxRate.isUnchanged &&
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
            ? Surcharge.createdAtPointer
            : '${Surcharge.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.descriptionPointer
            : '${Surcharge.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.idPointer
            : '${Surcharge.idPointer}$pointer',
      );
    }
    for (final pointer in this.price.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.pricePointer
            : '${Surcharge.pricePointer}$pointer',
      );
    }
    for (final pointer in this.priceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.priceWithTaxPointer
            : '${Surcharge.priceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.sku.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.skuPointer
            : '${Surcharge.skuPointer}$pointer',
      );
    }
    for (final pointer in this.taxLines.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.taxLinesPointer
            : '${Surcharge.taxLinesPointer}$pointer',
      );
    }
    for (final pointer in this.taxRate.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.taxRatePointer
            : '${Surcharge.taxRatePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Surcharge.updatedAtPointer
            : '${Surcharge.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Surcharge apply(covariant Surcharge target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      price: this.price.isUnchanged ? target.price : this.price.valueOrNull,
      priceWithTax: this.priceWithTax.isUnchanged
          ? target.priceWithTax
          : this.priceWithTax.valueOrNull,
      sku: this.sku.isUnchanged ? target.sku : this.sku.valueOrNull,
      taxLines: this.taxLines.isUnchanged
          ? target.taxLines
          : this.taxLines.valueOrNull,
      taxRate: this.taxRate.isUnchanged
          ? target.taxRate
          : this.taxRate.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  SurchargePatch compose(ZorphyPatch<Surcharge> next) {
    if (next.isEmpty) return this;
    if (next is! SurchargePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'SurchargePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return SurchargePatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      id: next.id.isUnchanged ? this.id : next.id,
      price: next.price.isUnchanged ? this.price : next.price,
      priceWithTax: next.priceWithTax.isUnchanged
          ? this.priceWithTax
          : next.priceWithTax,
      sku: next.sku.isUnchanged ? this.sku : next.sku,
      taxLines: next.taxLines.isUnchanged ? this.taxLines : next.taxLines,
      taxRate: next.taxRate.isUnchanged ? this.taxRate : next.taxRate,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  SurchargePatch invert(Surcharge before) {
    return SurchargePatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      price: this.price.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.price),
      priceWithTax: this.priceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.priceWithTax),
      sku: this.sku.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sku),
      taxLines: this.taxLines.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.taxLines),
      taxRate: this.taxRate.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.taxRate),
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
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.price.isSet) wire['price'] = this.price.valueOrNull?.toWire();
    if (this.priceWithTax.isSet)
      wire['priceWithTax'] = this.priceWithTax.valueOrNull?.toWire();
    if (this.sku.isSet) wire['sku'] = this.sku.valueOrNull;
    if (this.taxLines.isSet)
      wire['taxLines'] = this.taxLines.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.taxRate.isSet) wire['taxRate'] = this.taxRate.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Surcharge',
      'patchKind': 'Surcharge',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static SurchargePatch diff(Surcharge previous, Surcharge next) {
    if (identical(previous, next)) return SurchargePatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_price = previous.price != next.price
        ? PatchValue<ZfaMoney>.set(next.price)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_priceWithTax = previous.priceWithTax != next.priceWithTax
        ? PatchValue<ZfaMoney>.set(next.priceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_sku = previous.sku != next.sku
        ? PatchValue<String?>.set(next.sku)
        : const PatchValue<String?>.unchanged();
    final patch_taxLines =
        !zorphyCollectionEquals(previous.taxLines, next.taxLines)
        ? PatchValue<List<TaxLine>>.set(next.taxLines)
        : const PatchValue<List<TaxLine>>.unchanged();
    final patch_taxRate = previous.taxRate != next.taxRate
        ? PatchValue<double>.set(next.taxRate)
        : const PatchValue<double>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return SurchargePatch(
      createdAt: patch_createdAt,
      description: patch_description,
      id: patch_id,
      price: patch_price,
      priceWithTax: patch_priceWithTax,
      sku: patch_sku,
      taxLines: patch_taxLines,
      taxRate: patch_taxRate,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<SurchargePatch> fromWire(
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
    PatchValue<ZfaMoney>? priceValue;
    if (ops != null && ops.containsKey('price')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['price'],
        '$prefix/price',
        violations,
      );
      priceValue = (() {
        final priceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/price',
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
                    ZorphyPatchWire.prefix(error.violations, '$prefix/price'),
                  );
                  return null;
                });
        })();
        return priceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(priceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? priceWithTaxValue;
    if (ops != null && ops.containsKey('priceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['priceWithTax'],
        '$prefix/priceWithTax',
        violations,
      );
      priceWithTaxValue = (() {
        final priceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/priceWithTax',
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
                      '$prefix/priceWithTax',
                    ),
                  );
                  return null;
                });
        })();
        return priceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(priceWithTaxDecoded);
      })();
    }
    PatchValue<String?>? skuValue;
    if (ops != null && ops.containsKey('sku')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sku'],
        '$prefix/sku',
        violations,
      );
      skuValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final skuDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sku',
          violations,
        );
        return skuDecoded == null ? null : PatchValue<String?>.set(skuDecoded);
      })();
    }
    PatchValue<List<TaxLine>>? taxLinesValue;
    if (ops != null && ops.containsKey('taxLines')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['taxLines'],
        '$prefix/taxLines',
        violations,
      );
      taxLinesValue = (() {
        final taxLinesDecoded = ZorphyPatchWire.listValue<TaxLine>(
          rawValue,
          '$prefix/taxLines',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : TaxLine.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<TaxLine?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return taxLinesDecoded == null
            ? null
            : PatchValue<List<TaxLine>>.set(taxLinesDecoded);
      })();
    }
    PatchValue<double>? taxRateValue;
    if (ops != null && ops.containsKey('taxRate')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['taxRate'],
        '$prefix/taxRate',
        violations,
      );
      taxRateValue = (() {
        final taxRateDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/taxRate',
          violations,
        );
        return taxRateDecoded == null
            ? null
            : PatchValue<double>.set(taxRateDecoded);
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
      return BoundaryErr<SurchargePatch>(
        targetType: 'SurchargePatch',
        violations: violations,
      );
    }
    return BoundaryOk<SurchargePatch>(
      SurchargePatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        price: priceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        priceWithTax:
            priceWithTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        sku: skuValue ?? const PatchValue<String?>.unchanged(),
        taxLines: taxLinesValue ?? const PatchValue<List<TaxLine>>.unchanged(),
        taxRate: taxRateValue ?? const PatchValue<double>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class SurchargeMockData {
  SurchargeMockData._();

  static Surcharge single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SurchargeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Surcharge.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      id: 'id-${seed}',
      price: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      priceWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      sku: 'sku-${seed}',
      taxLines: [?TaxLineMockData.maybeSingle(seed: seed, depth: depth + 1)],
      taxRate: (seed % 97 + 939).toDouble() + 0.5,
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Surcharge? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Surcharge> list({int count = 10}) {
    return List<Surcharge>.generate(count, (index) => single(seed: index));
  }

  static SurchargePatch samplePatch() {
    var patch = SurchargePatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withPrice(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withPriceWithTax(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withSku('sku-${0}');
    patch = patch.withTaxRate((0 % 97 + 939).toDouble() + 0.5);
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class SurchargeWireFixtures {
  SurchargeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SurchargeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..remove('priceWithTax'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('taxLines'));
    maps.add(Map<String, Object?>.of(base)..['taxLines'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('taxRate'));
    maps.add(Map<String, Object?>.of(base)..['taxRate'] = 'not-a-number');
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

/// Typed lenses over [Surcharge] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Surcharge.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SurchargeLenses {
  const SurchargeLenses();

  ZorphyLens<Surcharge, DateTime> get createdAt =>
      const ZorphyLens<Surcharge, DateTime>(
        path: Surcharge.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Surcharge root) => root.createdAt;

  static Surcharge _setCreatedAt(Surcharge root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Surcharge, String> get description =>
      const ZorphyLens<Surcharge, String>(
        path: Surcharge.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(Surcharge root) => root.description;

  static Surcharge _setDescription(Surcharge root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Surcharge, String> get id => const ZorphyLens<Surcharge, String>(
    path: Surcharge.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Surcharge root) => root.id;

  static Surcharge _setId(Surcharge root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<Surcharge, ZfaMoney> get price =>
      const ZorphyLens<Surcharge, ZfaMoney>(
        path: Surcharge.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static ZfaMoney _getPrice(Surcharge root) => root.price;

  static Surcharge _setPrice(Surcharge root, ZfaMoney value) =>
      root.copyWith(price: value);

  ZorphyLens<Surcharge, ZfaMoney> get priceWithTax =>
      const ZorphyLens<Surcharge, ZfaMoney>(
        path: Surcharge.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static ZfaMoney _getPriceWithTax(Surcharge root) => root.priceWithTax;

  static Surcharge _setPriceWithTax(Surcharge root, ZfaMoney value) =>
      root.copyWith(priceWithTax: value);

  ZorphyLens<Surcharge, String?> get sku =>
      const ZorphyLens<Surcharge, String?>(
        path: Surcharge.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String? _getSku(Surcharge root) => root.sku;

  static Surcharge _setSku(Surcharge root, String? value) =>
      root.copyWith(sku: value);

  ZorphyLens<Surcharge, List<TaxLine>> get taxLines =>
      const ZorphyLens<Surcharge, List<TaxLine>>(
        path: Surcharge.taxLinesPointer,
        get: _getTaxLines,
        set: _setTaxLines,
      );

  static List<TaxLine> _getTaxLines(Surcharge root) => root.taxLines;

  static Surcharge _setTaxLines(Surcharge root, List<TaxLine> value) =>
      root.copyWith(taxLines: value);

  ZorphyLens<Surcharge, double> get taxRate =>
      const ZorphyLens<Surcharge, double>(
        path: Surcharge.taxRatePointer,
        get: _getTaxRate,
        set: _setTaxRate,
      );

  static double _getTaxRate(Surcharge root) => root.taxRate;

  static Surcharge _setTaxRate(Surcharge root, double value) =>
      root.copyWith(taxRate: value);

  ZorphyLens<Surcharge, DateTime> get updatedAt =>
      const ZorphyLens<Surcharge, DateTime>(
        path: Surcharge.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Surcharge root) => root.updatedAt;

  static Surcharge _setUpdatedAt(Surcharge root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Surcharge] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SurchargeFields.all`.
abstract final class SurchargeFields {
  static const ZorphyField<Surcharge, DateTime> createdAt =
      ZorphyField<Surcharge, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Surcharge.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Surcharge, String> description =
      ZorphyField<Surcharge, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Surcharge.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Surcharge, String> id =
      ZorphyField<Surcharge, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: Surcharge.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<Surcharge, ZfaMoney> price =
      ZorphyField<Surcharge, ZfaMoney>(
        name: 'price',
        jsonKey: 'price',
        pointer: Surcharge.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<Surcharge, ZfaMoney> priceWithTax =
      ZorphyField<Surcharge, ZfaMoney>(
        name: 'priceWithTax',
        jsonKey: 'priceWithTax',
        pointer: Surcharge.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static const ZorphyField<Surcharge, String?> sku =
      ZorphyField<Surcharge, String?>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: Surcharge.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<Surcharge, List<TaxLine>> taxLines =
      ZorphyField<Surcharge, List<TaxLine>>(
        name: 'taxLines',
        jsonKey: 'taxLines',
        pointer: Surcharge.taxLinesPointer,
        get: _getTaxLines,
        set: _setTaxLines,
      );

  static const ZorphyField<Surcharge, double> taxRate =
      ZorphyField<Surcharge, double>(
        name: 'taxRate',
        jsonKey: 'taxRate',
        pointer: Surcharge.taxRatePointer,
        get: _getTaxRate,
        set: _setTaxRate,
      );

  static const ZorphyField<Surcharge, DateTime> updatedAt =
      ZorphyField<Surcharge, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Surcharge.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Surcharge, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    description.asObject,
    id.asObject,
    price.asObject,
    priceWithTax.asObject,
    sku.asObject,
    taxLines.asObject,
    taxRate.asObject,
    updatedAt.asObject,
  ]);

  static DateTime _getCreatedAt(Surcharge root) => root.createdAt;

  static Surcharge _setCreatedAt(Surcharge root, DateTime value) =>
      root.copyWith(createdAt: value);

  static String _getDescription(Surcharge root) => root.description;

  static Surcharge _setDescription(Surcharge root, String value) =>
      root.copyWith(description: value);

  static String _getId(Surcharge root) => root.id;

  static Surcharge _setId(Surcharge root, String value) =>
      root.copyWith(id: value);

  static ZfaMoney _getPrice(Surcharge root) => root.price;

  static Surcharge _setPrice(Surcharge root, ZfaMoney value) =>
      root.copyWith(price: value);

  static ZfaMoney _getPriceWithTax(Surcharge root) => root.priceWithTax;

  static Surcharge _setPriceWithTax(Surcharge root, ZfaMoney value) =>
      root.copyWith(priceWithTax: value);

  static String? _getSku(Surcharge root) => root.sku;

  static Surcharge _setSku(Surcharge root, String? value) =>
      root.copyWith(sku: value);

  static List<TaxLine> _getTaxLines(Surcharge root) => root.taxLines;

  static Surcharge _setTaxLines(Surcharge root, List<TaxLine> value) =>
      root.copyWith(taxLines: value);

  static double _getTaxRate(Surcharge root) => root.taxRate;

  static Surcharge _setTaxRate(Surcharge root, double value) =>
      root.copyWith(taxRate: value);

  static DateTime _getUpdatedAt(Surcharge root) => root.updatedAt;

  static Surcharge _setUpdatedAt(Surcharge root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Surcharge] (issue #251).
final class _SurchargeDescriptor
    implements
        ZorphySingleKeyDescriptor<Surcharge>,
        ZorphyPatchWireDecodable<Surcharge>,
        ZorphyKeyMapDigestible<Surcharge>,
        ZorphySingleKeyDigestible<Surcharge> {
  const _SurchargeDescriptor._();

  static final List<ZorphyDescriptorField<Surcharge, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Surcharge, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) => entity.copyWith(priceWithTax: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'sku',
      (entity) => entity.sku,
      (entity, value) => entity.copyWith(sku: value as String?),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'taxLines',
      (entity) => entity.taxLines,
      (entity, value) => entity.copyWith(taxLines: value as List<TaxLine>),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'taxRate',
      (entity) => entity.taxRate,
      (entity, value) => entity.copyWith(taxRate: value as double),
    )),
    (ZorphyDescriptorField<Surcharge, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Surcharge.createdAtPointer,
    Surcharge.descriptionPointer,
    Surcharge.idPointer,
    Surcharge.pricePointer,
    Surcharge.priceWithTaxPointer,
    Surcharge.skuPointer,
    Surcharge.taxLinesPointer,
    Surcharge.taxRatePointer,
    Surcharge.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Surcharge.createdAtPointer,
    Surcharge.descriptionPointer,
    Surcharge.idPointer,
    Surcharge.pricePointer,
    Surcharge.priceWithTaxPointer,
    Surcharge.skuPointer,
    Surcharge.taxLinesPointer,
    Surcharge.taxRatePointer,
    Surcharge.updatedAtPointer,
  ];

  String get typeName {
    return 'Surcharge';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Surcharge, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Surcharge, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Surcharge, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Surcharge entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Surcharge entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Surcharge',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Surcharge entity) {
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

  Object? keyComponent(Surcharge entity, String field) {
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
          path: Surcharge.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Surcharge',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Surcharge, Object?>> get fields {
    return [
      ZorphyDescriptorField<Surcharge, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) => entity.copyWith(priceWithTax: value as ZfaMoney),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String?),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'taxLines',
        (entity) => entity.taxLines,
        (entity, value) => entity.copyWith(taxLines: value as List<TaxLine>),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'taxRate',
        (entity) => entity.taxRate,
        (entity, value) => entity.copyWith(taxRate: value as double),
      ),
      ZorphyDescriptorField<Surcharge, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Surcharge>> get indexes {
    return const <ZorphyIndex<Surcharge>>[];
  }

  ZorphyPatch<Surcharge> diff(Surcharge previous, Surcharge next) {
    return SurchargePatch.diff(previous, next);
  }

  Surcharge applyPatch(Surcharge entity, ZorphyPatch<Surcharge> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Surcharge entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Surcharge> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Surcharge.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Surcharge>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return SurchargePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Surcharge>>>(
          (value) => BoundaryOk<ZorphyPatch<Surcharge>>(value),
          (error) => BoundaryErr<ZorphyPatch<Surcharge>>(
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

  Object principalKeyOf(Surcharge entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Surcharge, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Surcharge> a,
    ZorphyPatch<Surcharge> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Surcharge> composePatches(
    ZorphyPatch<Surcharge> base,
    ZorphyPatch<Surcharge> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Surcharge, Object?>? _descriptorByPointer(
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
