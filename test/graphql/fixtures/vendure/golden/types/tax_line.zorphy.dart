// dart format width=80
part of 'tax_line.dart';

// ignore_for_file: type=lint
final class TaxLine implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const TaxLine.fromTrusted({required this.description, required this.taxRate});

  final String description;

  final double taxRate;

  static const TaxLineLenses lenses = TaxLineLenses();

  static const ZorphyValueDescriptor<TaxLine> descriptor =
      _TaxLineDescriptor._();

  static const String descriptionPointer = '/description';

  static const String taxRatePointer = '/taxRate';

  TaxLineCopyWith get copyWith => _TaxLineCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaxLine &&
        this.description == other.description &&
        this.taxRate == other.taxRate;
  }

  @override
  int get hashCode => Object.hashAll([description, taxRate]);

  @override
  String toString() =>
      'TaxLine(description: ${description}, taxRate: ${taxRate})';

  static ZorphyBoundaryResult<TaxLine> fromWire(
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
      return BoundaryErr<TaxLine>(
        targetType: 'TaxLine',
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
        if (!<String>{'description', 'taxRate'}.contains(key)) {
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
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_taxRate = rawMap['taxRate'];
    final double? _taxRate = _boundaryDouble(
      raw_taxRate,
      taxRatePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<TaxLine>(
        targetType: 'TaxLine',
        violations: violations,
      );
    }
    return BoundaryOk<TaxLine>(
      TaxLine.fromTrusted(description: _description!, taxRate: _taxRate!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TaxLine',
      );
    }
    final map = <String, Object?>{};
    map['description'] = this.description;
    map['taxRate'] = this.taxRate;
    return map;
  }

  static ZorphyBoundaryResult<TaxLine> fromJson(Map<String, dynamic> json) {
    return TaxLine.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TaxLine].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TaxLine, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      descriptionPointer => ZorphyLens<TaxLine, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      taxRatePointer => ZorphyLens<TaxLine, Object?>(
        path: taxRatePointer,
        get: (root) => root.taxRate,
        set: (root, value) => root.copyWith(taxRate: value as double),
      ),
      _ => null,
    };
  }
}

abstract interface class TaxLineCopyWith {
  TaxLine call({String? description, double? taxRate});
}

final class _TaxLineCopyWith implements TaxLineCopyWith {
  const _TaxLineCopyWith(this._value);

  final TaxLine _value;

  @override
  TaxLine call({Object? description, Object? taxRate}) {
    _value;
    return TaxLine.fromTrusted(
      description: description == null
          ? _value.description
          : description as String,
      taxRate: taxRate == null ? _value.taxRate : taxRate as double,
    );
  }
}

class TaxLineMockData {
  TaxLineMockData._();

  static TaxLine single({int seed = 0, int depth = 0}) {
    return TaxLine.fromTrusted(
      description: 'description-${seed}',
      taxRate: (seed % 97 + 939).toDouble() + 0.5,
    );
  }

  static TaxLine? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TaxLine> list({int count = 10}) {
    return List<TaxLine>.generate(count, (index) => single(seed: index));
  }
}

class TaxLineWireFixtures {
  TaxLineWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TaxLineMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('taxRate'));
    maps.add(Map<String, Object?>.of(base)..['taxRate'] = 'not-a-number');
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

/// Typed lenses over [TaxLine] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TaxLine.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TaxLineLenses {
  const TaxLineLenses();

  ZorphyLens<TaxLine, String> get description =>
      const ZorphyLens<TaxLine, String>(
        path: TaxLine.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(TaxLine root) => root.description;

  static TaxLine _setDescription(TaxLine root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<TaxLine, double> get taxRate => const ZorphyLens<TaxLine, double>(
    path: TaxLine.taxRatePointer,
    get: _getTaxRate,
    set: _setTaxRate,
  );

  static double _getTaxRate(TaxLine root) => root.taxRate;

  static TaxLine _setTaxRate(TaxLine root, double value) =>
      root.copyWith(taxRate: value);
}

/// Typed field descriptors over [TaxLine] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TaxLineFields.all`.
abstract final class TaxLineFields {
  static const ZorphyField<TaxLine, String> description =
      ZorphyField<TaxLine, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: TaxLine.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<TaxLine, double> taxRate =
      ZorphyField<TaxLine, double>(
        name: 'taxRate',
        jsonKey: 'taxRate',
        pointer: TaxLine.taxRatePointer,
        get: _getTaxRate,
        set: _setTaxRate,
      );

  static final List<ZorphyField<TaxLine, Object?>> all = List.unmodifiable([
    description.asObject,
    taxRate.asObject,
  ]);

  static String _getDescription(TaxLine root) => root.description;

  static TaxLine _setDescription(TaxLine root, String value) =>
      root.copyWith(description: value);

  static double _getTaxRate(TaxLine root) => root.taxRate;

  static TaxLine _setTaxRate(TaxLine root, double value) =>
      root.copyWith(taxRate: value);
}

/// The reflection-free value descriptor for [TaxLine] (arrrrny/zorphy#1167).
final class _TaxLineDescriptor implements ZorphyValueDescriptor<TaxLine> {
  const _TaxLineDescriptor._();

  static final List<ZorphyDescriptorField<TaxLine, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TaxLine, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<TaxLine, Object?>(
      'taxRate',
      (entity) => entity.taxRate,
      (entity, value) => entity.copyWith(taxRate: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TaxLine.descriptionPointer,
    TaxLine.taxRatePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TaxLine.descriptionPointer,
    TaxLine.taxRatePointer,
  ];

  String get typeName {
    return 'TaxLine';
  }

  List<ZorphyDescriptorField<TaxLine, Object?>> get fields {
    return [
      ZorphyDescriptorField<TaxLine, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<TaxLine, Object?>(
        'taxRate',
        (entity) => entity.taxRate,
        (entity, value) => entity.copyWith(taxRate: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(TaxLine entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TaxLine> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TaxLine.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TaxLine, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TaxLine, Object?>? _descriptorByPointer(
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
