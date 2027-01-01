// dart format width=80
part of 'ui_node_registry.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UiNodeContract
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const UiNodeContract({
    required this.contractId,
    required this.kind,
    this.bindings = const [],
    this.visibleWhen,
  });

  UiNodeContract.fromTrusted({
    required this.contractId,
    required this.kind,
    List<String> bindings = const [],
    this.visibleWhen,
  }) : bindings = List<String>.unmodifiable(bindings);

  final String contractId;

  final String kind;

  final List<String> bindings;

  final String? visibleWhen;

  static const UiNodeContractLenses lenses = UiNodeContractLenses();

  static const ZorphyValueDescriptor<UiNodeContract> descriptor =
      _UiNodeContractDescriptor._();

  static const String contractIdPointer = '/contractId';

  static const String kindPointer = '/kind';

  static const String bindingsPointer = '/bindings';

  static const String visibleWhenPointer = '/visibleWhen';

  UiNodeContractCopyWith get copyWith => _UiNodeContractCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiNodeContract &&
        this.contractId == other.contractId &&
        this.kind == other.kind &&
        ZorphyCollections.equals(this.bindings, other.bindings) &&
        this.visibleWhen == other.visibleWhen;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    kind,
    ZorphyCollections.hash(bindings),
    visibleWhen,
  ]);

  @override
  String toString() =>
      'UiNodeContract(contractId: ${contractId}, kind: ${kind}, bindings: ${bindings}, visibleWhen: ${visibleWhen})';

  static ZorphyBoundaryResult<UiNodeContract> fromWire(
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
      return BoundaryErr<UiNodeContract>(
        targetType: 'UiNodeContract',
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
          'contractId',
          'kind',
          'bindings',
          'visibleWhen',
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
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_kind = rawMap['kind'];
    final String? _kind = _boundaryAs<String>(
      raw_kind,
      kindPointer,
      violations,
    );
    final Object? raw_bindings = rawMap['bindings'];
    List<String>? _bindings;
    if (rawMap.containsKey('bindings')) {
      final list_bindings = _boundaryList(
        raw_bindings,
        bindingsPointer,
        violations,
      );
      if (list_bindings != null) {
        final decoded_bindings = <String>[];
        for (var i = 0; i < list_bindings.length; i++) {
          final path_bindings = bindingsPointer + '[$i]';
          final element_bindings = _boundaryAs<String>(
            list_bindings[i],
            path_bindings,
            violations,
          );
          if (element_bindings != null) {
            decoded_bindings.add(element_bindings);
          }
        }
        _bindings = decoded_bindings;
      }
    }
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UiNodeContract>(
        targetType: 'UiNodeContract',
        violations: violations,
      );
    }
    return BoundaryOk<UiNodeContract>(
      UiNodeContract.fromTrusted(
        contractId: _contractId!,
        kind: _kind!,
        bindings: rawMap.containsKey('bindings')
            ? _bindings!
            : _zorphyDefault_bindings(),
        visibleWhen: _visibleWhen,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiNodeContract',
      );
    }
    final map = <String, Object?>{};
    map['contractId'] = this.contractId;
    map['kind'] = this.kind;
    map['bindings'] = this.bindings;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    return map;
  }

  static List<String> _zorphyDefault_bindings() {
    return const [];
  }

  static ZorphyBoundaryResult<UiNodeContract> fromJson(
    Map<String, dynamic> json,
  ) {
    return UiNodeContract.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiNodeContract].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiNodeContract, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      contractIdPointer => ZorphyLens<UiNodeContract, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      kindPointer => ZorphyLens<UiNodeContract, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) => root.copyWith(kind: value as String),
      ),
      bindingsPointer => ZorphyLens<UiNodeContract, Object?>(
        path: bindingsPointer,
        get: (root) => root.bindings,
        set: (root, value) => root.copyWith(bindings: value as List<String>),
      ),
      visibleWhenPointer => ZorphyLens<UiNodeContract, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UiNodeContractCopyWith {
  UiNodeContract call({
    String? contractId,
    String? kind,
    List<String>? bindings,
    Object? visibleWhen = _sentinel,
  });
}

final class _UiNodeContractCopyWith implements UiNodeContractCopyWith {
  const _UiNodeContractCopyWith(this._value);

  final UiNodeContract _value;

  @override
  UiNodeContract call({
    Object? contractId,
    Object? kind,
    Object? bindings,
    Object? visibleWhen = _sentinel,
  }) {
    _value;
    return UiNodeContract.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      kind: kind == null ? _value.kind : kind as String,
      bindings: bindings == null ? _value.bindings : bindings as List<String>,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
    );
  }
}

class UiNodeContractMockData {
  UiNodeContractMockData._();

  static UiNodeContract single({int seed = 0, int depth = 0}) {
    return UiNodeContract.fromTrusted(
      contractId: 'contractid-${seed}',
      kind: 'kind-${seed}',
      bindings: ['bindings-${seed}'],
      visibleWhen: 'visiblewhen-${seed}',
    );
  }

  static UiNodeContract? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiNodeContract> list({int count = 10}) {
    return List<UiNodeContract>.generate(count, (index) => single(seed: index));
  }
}

class UiNodeContractWireFixtures {
  UiNodeContractWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UiNodeContractMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('contractId'));
    maps.add(Map<String, Object?>.of(base)..['contractId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('kind'));
    maps.add(Map<String, Object?>.of(base)..['kind'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['bindings'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['visibleWhen'] = 12345);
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

/// Typed lenses over [UiNodeContract] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiNodeContract.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiNodeContractLenses {
  const UiNodeContractLenses();

  ZorphyLens<UiNodeContract, String> get contractId =>
      const ZorphyLens<UiNodeContract, String>(
        path: UiNodeContract.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(UiNodeContract root) => root.contractId;

  static UiNodeContract _setContractId(UiNodeContract root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<UiNodeContract, String> get kind =>
      const ZorphyLens<UiNodeContract, String>(
        path: UiNodeContract.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static String _getKind(UiNodeContract root) => root.kind;

  static UiNodeContract _setKind(UiNodeContract root, String value) =>
      root.copyWith(kind: value);

  ZorphyLens<UiNodeContract, List<String>> get bindings =>
      const ZorphyLens<UiNodeContract, List<String>>(
        path: UiNodeContract.bindingsPointer,
        get: _getBindings,
        set: _setBindings,
      );

  static List<String> _getBindings(UiNodeContract root) => root.bindings;

  static UiNodeContract _setBindings(UiNodeContract root, List<String> value) =>
      root.copyWith(bindings: value);

  ZorphyLens<UiNodeContract, String?> get visibleWhen =>
      const ZorphyLens<UiNodeContract, String?>(
        path: UiNodeContract.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(UiNodeContract root) => root.visibleWhen;

  static UiNodeContract _setVisibleWhen(UiNodeContract root, String? value) =>
      root.copyWith(visibleWhen: value);
}

/// Typed field descriptors over [UiNodeContract] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiNodeContractFields.all`.
abstract final class UiNodeContractFields {
  static const ZorphyField<UiNodeContract, String> contractId =
      ZorphyField<UiNodeContract, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: UiNodeContract.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<UiNodeContract, String> kind =
      ZorphyField<UiNodeContract, String>(
        name: 'kind',
        jsonKey: 'kind',
        pointer: UiNodeContract.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static const ZorphyField<UiNodeContract, List<String>> bindings =
      ZorphyField<UiNodeContract, List<String>>(
        name: 'bindings',
        jsonKey: 'bindings',
        pointer: UiNodeContract.bindingsPointer,
        get: _getBindings,
        set: _setBindings,
      );

  static const ZorphyField<UiNodeContract, String?> visibleWhen =
      ZorphyField<UiNodeContract, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: UiNodeContract.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static final List<ZorphyField<UiNodeContract, Object?>> all =
      List.unmodifiable([
        contractId.asObject,
        kind.asObject,
        bindings.asObject,
        visibleWhen.asObject,
      ]);

  static String _getContractId(UiNodeContract root) => root.contractId;

  static UiNodeContract _setContractId(UiNodeContract root, String value) =>
      root.copyWith(contractId: value);

  static String _getKind(UiNodeContract root) => root.kind;

  static UiNodeContract _setKind(UiNodeContract root, String value) =>
      root.copyWith(kind: value);

  static List<String> _getBindings(UiNodeContract root) => root.bindings;

  static UiNodeContract _setBindings(UiNodeContract root, List<String> value) =>
      root.copyWith(bindings: value);

  static String? _getVisibleWhen(UiNodeContract root) => root.visibleWhen;

  static UiNodeContract _setVisibleWhen(UiNodeContract root, String? value) =>
      root.copyWith(visibleWhen: value);
}

/// The reflection-free value descriptor for [UiNodeContract] (arrrrny/zorphy#1167).
final class _UiNodeContractDescriptor
    implements ZorphyValueDescriptor<UiNodeContract> {
  const _UiNodeContractDescriptor._();

  static final List<ZorphyDescriptorField<UiNodeContract, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UiNodeContract, Object?>(
      'contractId',
      (entity) => entity.contractId,
      (entity, value) => entity.copyWith(contractId: value as String),
    )),
    (ZorphyDescriptorField<UiNodeContract, Object?>(
      'kind',
      (entity) => entity.kind,
      (entity, value) => entity.copyWith(kind: value as String),
    )),
    (ZorphyDescriptorField<UiNodeContract, Object?>(
      'bindings',
      (entity) => entity.bindings,
      (entity, value) => entity.copyWith(bindings: value as List<String>),
    )),
    (ZorphyDescriptorField<UiNodeContract, Object?>(
      'visibleWhen',
      (entity) => entity.visibleWhen,
      (entity, value) => entity.copyWith(visibleWhen: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UiNodeContract.contractIdPointer,
    UiNodeContract.kindPointer,
    UiNodeContract.bindingsPointer,
    UiNodeContract.visibleWhenPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UiNodeContract.contractIdPointer,
    UiNodeContract.kindPointer,
    UiNodeContract.bindingsPointer,
    UiNodeContract.visibleWhenPointer,
  ];

  String get typeName {
    return 'UiNodeContract';
  }

  List<ZorphyDescriptorField<UiNodeContract, Object?>> get fields {
    return [
      ZorphyDescriptorField<UiNodeContract, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      ZorphyDescriptorField<UiNodeContract, Object?>(
        'kind',
        (entity) => entity.kind,
        (entity, value) => entity.copyWith(kind: value as String),
      ),
      ZorphyDescriptorField<UiNodeContract, Object?>(
        'bindings',
        (entity) => entity.bindings,
        (entity, value) => entity.copyWith(bindings: value as List<String>),
      ),
      ZorphyDescriptorField<UiNodeContract, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UiNodeContract entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiNodeContract> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiNodeContract.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UiNodeContract, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UiNodeContract, Object?>? _descriptorByPointer(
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
