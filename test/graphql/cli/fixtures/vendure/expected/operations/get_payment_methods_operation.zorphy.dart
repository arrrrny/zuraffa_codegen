// dart format width=80
part of 'get_payment_methods_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetPaymentMethodsData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetPaymentMethodsData.fromTrusted({
    required List<GetPaymentMethodsDataEligiblePaymentMethods>
    eligiblePaymentMethods,
  }) : eligiblePaymentMethods =
           List<GetPaymentMethodsDataEligiblePaymentMethods>.unmodifiable(
             eligiblePaymentMethods,
           );

  final List<GetPaymentMethodsDataEligiblePaymentMethods>
  eligiblePaymentMethods;

  static const GetPaymentMethodsDataLenses lenses =
      GetPaymentMethodsDataLenses();

  static const ZorphyValueDescriptor<GetPaymentMethodsData> descriptor =
      _GetPaymentMethodsDataDescriptor._();

  static const String eligiblePaymentMethodsPointer = '/eligiblePaymentMethods';

  GetPaymentMethodsDataCopyWith get copyWith =>
      _GetPaymentMethodsDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetPaymentMethodsData &&
        ZorphyCollections.equals(
          this.eligiblePaymentMethods,
          other.eligiblePaymentMethods,
        );
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(eligiblePaymentMethods)]);

  @override
  String toString() =>
      'GetPaymentMethodsData(eligiblePaymentMethods: ${eligiblePaymentMethods})';

  static ZorphyBoundaryResult<GetPaymentMethodsData> fromWire(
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
      return BoundaryErr<GetPaymentMethodsData>(
        targetType: 'GetPaymentMethodsData',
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
        if (!<String>{'eligiblePaymentMethods'}.contains(key)) {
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
    final Object? raw_eligiblePaymentMethods = rawMap['eligiblePaymentMethods'];
    List<GetPaymentMethodsDataEligiblePaymentMethods>? _eligiblePaymentMethods;
    final list_eligiblePaymentMethods = _boundaryList(
      raw_eligiblePaymentMethods,
      eligiblePaymentMethodsPointer,
      violations,
    );
    if (list_eligiblePaymentMethods != null) {
      final decoded_eligiblePaymentMethods =
          <GetPaymentMethodsDataEligiblePaymentMethods>[];
      for (var i = 0; i < list_eligiblePaymentMethods.length; i++) {
        final path_eligiblePaymentMethods =
            eligiblePaymentMethodsPointer + '[$i]';
        final element_eligiblePaymentMethods = _boundaryObject(
          list_eligiblePaymentMethods[i],
          path_eligiblePaymentMethods,
          violations,
        );
        if (element_eligiblePaymentMethods != null) {
          GetPaymentMethodsDataEligiblePaymentMethods.fromWire(
            element_eligiblePaymentMethods,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_eligiblePaymentMethods.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_eligiblePaymentMethods),
            ),
          );
        }
      }
      _eligiblePaymentMethods = decoded_eligiblePaymentMethods;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetPaymentMethodsData>(
        targetType: 'GetPaymentMethodsData',
        violations: violations,
      );
    }
    return BoundaryOk<GetPaymentMethodsData>(
      GetPaymentMethodsData.fromTrusted(
        eligiblePaymentMethods: _eligiblePaymentMethods!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetPaymentMethodsData',
      );
    }
    final map = <String, Object?>{};
    map['eligiblePaymentMethods'] = this.eligiblePaymentMethods
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetPaymentMethodsData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetPaymentMethodsData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetPaymentMethodsData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetPaymentMethodsData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      eligiblePaymentMethodsPointer =>
        ZorphyLens<GetPaymentMethodsData, Object?>(
          path: eligiblePaymentMethodsPointer,
          get: (root) => root.eligiblePaymentMethods,
          set: (root, value) => root.copyWith(
            eligiblePaymentMethods:
                value as List<GetPaymentMethodsDataEligiblePaymentMethods>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetPaymentMethodsDataCopyWith {
  GetPaymentMethodsData call({
    List<GetPaymentMethodsDataEligiblePaymentMethods>? eligiblePaymentMethods,
  });
}

final class _GetPaymentMethodsDataCopyWith
    implements GetPaymentMethodsDataCopyWith {
  const _GetPaymentMethodsDataCopyWith(this._value);

  final GetPaymentMethodsData _value;

  @override
  GetPaymentMethodsData call({Object? eligiblePaymentMethods}) {
    _value;
    return GetPaymentMethodsData.fromTrusted(
      eligiblePaymentMethods: eligiblePaymentMethods == null
          ? _value.eligiblePaymentMethods
          : eligiblePaymentMethods
                as List<GetPaymentMethodsDataEligiblePaymentMethods>,
    );
  }
}

class GetPaymentMethodsDataMockData {
  GetPaymentMethodsDataMockData._();

  static GetPaymentMethodsData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetPaymentMethodsDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetPaymentMethodsData.fromTrusted(
      eligiblePaymentMethods: [
        ?GetPaymentMethodsDataEligiblePaymentMethodsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetPaymentMethodsData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetPaymentMethodsData> list({int count = 10}) {
    return List<GetPaymentMethodsData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetPaymentMethodsDataWireFixtures {
  GetPaymentMethodsDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetPaymentMethodsDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('eligiblePaymentMethods'));
    maps.add(
      Map<String, Object?>.of(base)..['eligiblePaymentMethods'] = 'not-a-list',
    );
    return maps;
  }
}

final class GetPaymentMethodsDataEligiblePaymentMethods
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetPaymentMethodsDataEligiblePaymentMethods.fromTrusted({
    required this.id,
    required this.code,
    required this.name,
    required this.description,
    required this.isEligible,
    this.eligibilityMessage,
    this.customFields,
  });

  final String id;

  final String code;

  final String name;

  final String description;

  final bool isEligible;

  final String? eligibilityMessage;

  final Object? customFields;

  static const GetPaymentMethodsDataEligiblePaymentMethodsLenses lenses =
      GetPaymentMethodsDataEligiblePaymentMethodsLenses();

  static const ZorphyValueDescriptor<
    GetPaymentMethodsDataEligiblePaymentMethods
  >
  descriptor = _GetPaymentMethodsDataEligiblePaymentMethodsDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  static const String descriptionPointer = '/description';

  static const String isEligiblePointer = '/isEligible';

  static const String eligibilityMessagePointer = '/eligibilityMessage';

  static const String customFieldsPointer = '/customFields';

  GetPaymentMethodsDataEligiblePaymentMethodsCopyWith get copyWith =>
      _GetPaymentMethodsDataEligiblePaymentMethodsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetPaymentMethodsDataEligiblePaymentMethods &&
        this.id == other.id &&
        this.code == other.code &&
        this.name == other.name &&
        this.description == other.description &&
        this.isEligible == other.isEligible &&
        this.eligibilityMessage == other.eligibilityMessage &&
        this.customFields == other.customFields;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    code,
    name,
    description,
    isEligible,
    eligibilityMessage,
    customFields,
  ]);

  @override
  String toString() =>
      'GetPaymentMethodsDataEligiblePaymentMethods(id: ${id}, code: ${code}, name: ${name}, description: ${description}, isEligible: ${isEligible}, eligibilityMessage: ${eligibilityMessage}, customFields: ${customFields})';

  static ZorphyBoundaryResult<GetPaymentMethodsDataEligiblePaymentMethods>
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
      return BoundaryErr<GetPaymentMethodsDataEligiblePaymentMethods>(
        targetType: 'GetPaymentMethodsDataEligiblePaymentMethods',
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
          'id',
          'code',
          'name',
          'description',
          'isEligible',
          'eligibilityMessage',
          'customFields',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_isEligible = rawMap['isEligible'];
    final bool? _isEligible = _boundaryAs<bool>(
      raw_isEligible,
      isEligiblePointer,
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
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetPaymentMethodsDataEligiblePaymentMethods>(
        targetType: 'GetPaymentMethodsDataEligiblePaymentMethods',
        violations: violations,
      );
    }
    return BoundaryOk<GetPaymentMethodsDataEligiblePaymentMethods>(
      GetPaymentMethodsDataEligiblePaymentMethods.fromTrusted(
        id: _id!,
        code: _code!,
        name: _name!,
        description: _description!,
        isEligible: _isEligible!,
        eligibilityMessage: _eligibilityMessage,
        customFields: _customFields,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetPaymentMethodsDataEligiblePaymentMethods',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    map['name'] = this.name;
    map['description'] = this.description;
    map['isEligible'] = this.isEligible;
    final _eligibilityMessage = this.eligibilityMessage;
    if (_eligibilityMessage != null) {
      map['eligibilityMessage'] = _eligibilityMessage;
    }
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    return map;
  }

  static ZorphyBoundaryResult<GetPaymentMethodsDataEligiblePaymentMethods>
  fromJson(Map<String, dynamic> json) {
    return GetPaymentMethodsDataEligiblePaymentMethods.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetPaymentMethodsDataEligiblePaymentMethods].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      codePointer =>
        ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      namePointer =>
        ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      descriptionPointer =>
        ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
          path: descriptionPointer,
          get: (root) => root.description,
          set: (root, value) => root.copyWith(description: value as String),
        ),
      isEligiblePointer =>
        ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
          path: isEligiblePointer,
          get: (root) => root.isEligible,
          set: (root, value) => root.copyWith(isEligible: value as bool),
        ),
      eligibilityMessagePointer =>
        ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
          path: eligibilityMessagePointer,
          get: (root) => root.eligibilityMessage,
          set: (root, value) =>
              root.copyWith(eligibilityMessage: value as String?),
        ),
      customFieldsPointer =>
        ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
          path: customFieldsPointer,
          get: (root) => root.customFields,
          set: (root, value) => root.copyWith(customFields: value),
        ),
      _ => null,
    };
  }
}

abstract interface class GetPaymentMethodsDataEligiblePaymentMethodsCopyWith {
  GetPaymentMethodsDataEligiblePaymentMethods call({
    String? id,
    String? code,
    String? name,
    String? description,
    bool? isEligible,
    Object? eligibilityMessage = _sentinel,
    Object? customFields = _sentinel,
  });
}

final class _GetPaymentMethodsDataEligiblePaymentMethodsCopyWith
    implements GetPaymentMethodsDataEligiblePaymentMethodsCopyWith {
  const _GetPaymentMethodsDataEligiblePaymentMethodsCopyWith(this._value);

  final GetPaymentMethodsDataEligiblePaymentMethods _value;

  @override
  GetPaymentMethodsDataEligiblePaymentMethods call({
    Object? id,
    Object? code,
    Object? name,
    Object? description,
    Object? isEligible,
    Object? eligibilityMessage = _sentinel,
    Object? customFields = _sentinel,
  }) {
    _value;
    return GetPaymentMethodsDataEligiblePaymentMethods.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
      description: description == null
          ? _value.description
          : description as String,
      isEligible: isEligible == null ? _value.isEligible : isEligible as bool,
      eligibilityMessage:
          _zorphyCopyWithIdentical(eligibilityMessage, _sentinel)
          ? _value.eligibilityMessage
          : eligibilityMessage as String?,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
    );
  }
}

class GetPaymentMethodsDataEligiblePaymentMethodsMockData {
  GetPaymentMethodsDataEligiblePaymentMethodsMockData._();

  static GetPaymentMethodsDataEligiblePaymentMethods single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetPaymentMethodsDataEligiblePaymentMethods.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
      name: 'name-${seed}',
      description: 'description-${seed}',
      isEligible: (seed + 577) % 2 == 0,
      eligibilityMessage: 'eligibilitymessage-${seed}',
    );
  }

  static GetPaymentMethodsDataEligiblePaymentMethods? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetPaymentMethodsDataEligiblePaymentMethods> list({
    int count = 10,
  }) {
    return List<GetPaymentMethodsDataEligiblePaymentMethods>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetPaymentMethodsDataEligiblePaymentMethodsWireFixtures {
  GetPaymentMethodsDataEligiblePaymentMethodsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetPaymentMethodsDataEligiblePaymentMethodsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('isEligible'));
    maps.add(Map<String, Object?>.of(base)..['isEligible'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['eligibilityMessage'] = 12345);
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

/// Typed lenses over [GetPaymentMethodsData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetPaymentMethodsData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetPaymentMethodsDataLenses {
  const GetPaymentMethodsDataLenses();

  ZorphyLens<
    GetPaymentMethodsData,
    List<GetPaymentMethodsDataEligiblePaymentMethods>
  >
  get eligiblePaymentMethods =>
      const ZorphyLens<
        GetPaymentMethodsData,
        List<GetPaymentMethodsDataEligiblePaymentMethods>
      >(
        path: GetPaymentMethodsData.eligiblePaymentMethodsPointer,
        get: _getEligiblePaymentMethods,
        set: _setEligiblePaymentMethods,
      );

  static List<GetPaymentMethodsDataEligiblePaymentMethods>
  _getEligiblePaymentMethods(GetPaymentMethodsData root) =>
      root.eligiblePaymentMethods;

  static GetPaymentMethodsData _setEligiblePaymentMethods(
    GetPaymentMethodsData root,
    List<GetPaymentMethodsDataEligiblePaymentMethods> value,
  ) => root.copyWith(eligiblePaymentMethods: value);
}

/// Typed lenses over [GetPaymentMethodsDataEligiblePaymentMethods] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetPaymentMethodsDataEligiblePaymentMethods.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetPaymentMethodsDataEligiblePaymentMethodsLenses {
  const GetPaymentMethodsDataEligiblePaymentMethodsLenses();

  ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String> get id =>
      const ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String>(
        path: GetPaymentMethodsDataEligiblePaymentMethods.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetPaymentMethodsDataEligiblePaymentMethods root) =>
      root.id;

  static GetPaymentMethodsDataEligiblePaymentMethods _setId(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String> get code =>
      const ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String>(
        path: GetPaymentMethodsDataEligiblePaymentMethods.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetPaymentMethodsDataEligiblePaymentMethods root) =>
      root.code;

  static GetPaymentMethodsDataEligiblePaymentMethods _setCode(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String> get name =>
      const ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String>(
        path: GetPaymentMethodsDataEligiblePaymentMethods.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetPaymentMethodsDataEligiblePaymentMethods root) =>
      root.name;

  static GetPaymentMethodsDataEligiblePaymentMethods _setName(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String>
  get description =>
      const ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String>(
        path: GetPaymentMethodsDataEligiblePaymentMethods.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.description;

  static GetPaymentMethodsDataEligiblePaymentMethods _setDescription(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, bool>
  get isEligible =>
      const ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, bool>(
        path: GetPaymentMethodsDataEligiblePaymentMethods.isEligiblePointer,
        get: _getIsEligible,
        set: _setIsEligible,
      );

  static bool _getIsEligible(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.isEligible;

  static GetPaymentMethodsDataEligiblePaymentMethods _setIsEligible(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    bool value,
  ) => root.copyWith(isEligible: value);

  ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String?>
  get eligibilityMessage =>
      const ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, String?>(
        path: GetPaymentMethodsDataEligiblePaymentMethods
            .eligibilityMessagePointer,
        get: _getEligibilityMessage,
        set: _setEligibilityMessage,
      );

  static String? _getEligibilityMessage(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.eligibilityMessage;

  static GetPaymentMethodsDataEligiblePaymentMethods _setEligibilityMessage(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String? value,
  ) => root.copyWith(eligibilityMessage: value);

  ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>
  get customFields =>
      const ZorphyLens<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
        path: GetPaymentMethodsDataEligiblePaymentMethods.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.customFields;

  static GetPaymentMethodsDataEligiblePaymentMethods _setCustomFields(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    Object? value,
  ) => root.copyWith(customFields: value);
}

/// Typed field descriptors over [GetPaymentMethodsData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetPaymentMethodsDataFields.all`.
abstract final class GetPaymentMethodsDataFields {
  static const ZorphyField<
    GetPaymentMethodsData,
    List<GetPaymentMethodsDataEligiblePaymentMethods>
  >
  eligiblePaymentMethods =
      ZorphyField<
        GetPaymentMethodsData,
        List<GetPaymentMethodsDataEligiblePaymentMethods>
      >(
        name: 'eligiblePaymentMethods',
        jsonKey: 'eligiblePaymentMethods',
        pointer: GetPaymentMethodsData.eligiblePaymentMethodsPointer,
        get: _getEligiblePaymentMethods,
        set: _setEligiblePaymentMethods,
      );

  static final List<ZorphyField<GetPaymentMethodsData, Object?>> all =
      List.unmodifiable([eligiblePaymentMethods.asObject]);

  static List<GetPaymentMethodsDataEligiblePaymentMethods>
  _getEligiblePaymentMethods(GetPaymentMethodsData root) =>
      root.eligiblePaymentMethods;

  static GetPaymentMethodsData _setEligiblePaymentMethods(
    GetPaymentMethodsData root,
    List<GetPaymentMethodsDataEligiblePaymentMethods> value,
  ) => root.copyWith(eligiblePaymentMethods: value);
}

/// Typed field descriptors over [GetPaymentMethodsDataEligiblePaymentMethods] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetPaymentMethodsDataEligiblePaymentMethodsFields.all`.
abstract final class GetPaymentMethodsDataEligiblePaymentMethodsFields {
  static const ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>
  id = ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetPaymentMethodsDataEligiblePaymentMethods.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>
  code = ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetPaymentMethodsDataEligiblePaymentMethods.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>
  name = ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetPaymentMethodsDataEligiblePaymentMethods.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>
  description =
      ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: GetPaymentMethodsDataEligiblePaymentMethods.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, bool>
  isEligible = ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, bool>(
    name: 'isEligible',
    jsonKey: 'isEligible',
    pointer: GetPaymentMethodsDataEligiblePaymentMethods.isEligiblePointer,
    get: _getIsEligible,
    set: _setIsEligible,
  );

  static const ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String?>
  eligibilityMessage =
      ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, String?>(
        name: 'eligibilityMessage',
        jsonKey: 'eligibilityMessage',
        pointer: GetPaymentMethodsDataEligiblePaymentMethods
            .eligibilityMessagePointer,
        get: _getEligibilityMessage,
        set: _setEligibilityMessage,
      );

  static const ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, Object?>
  customFields =
      ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer:
            GetPaymentMethodsDataEligiblePaymentMethods.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static final List<
    ZorphyField<GetPaymentMethodsDataEligiblePaymentMethods, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    code.asObject,
    name.asObject,
    description.asObject,
    isEligible.asObject,
    eligibilityMessage.asObject,
    customFields.asObject,
  ]);

  static String _getId(GetPaymentMethodsDataEligiblePaymentMethods root) =>
      root.id;

  static GetPaymentMethodsDataEligiblePaymentMethods _setId(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(GetPaymentMethodsDataEligiblePaymentMethods root) =>
      root.code;

  static GetPaymentMethodsDataEligiblePaymentMethods _setCode(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetPaymentMethodsDataEligiblePaymentMethods root) =>
      root.name;

  static GetPaymentMethodsDataEligiblePaymentMethods _setName(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(name: value);

  static String _getDescription(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.description;

  static GetPaymentMethodsDataEligiblePaymentMethods _setDescription(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String value,
  ) => root.copyWith(description: value);

  static bool _getIsEligible(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.isEligible;

  static GetPaymentMethodsDataEligiblePaymentMethods _setIsEligible(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    bool value,
  ) => root.copyWith(isEligible: value);

  static String? _getEligibilityMessage(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.eligibilityMessage;

  static GetPaymentMethodsDataEligiblePaymentMethods _setEligibilityMessage(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    String? value,
  ) => root.copyWith(eligibilityMessage: value);

  static Object? _getCustomFields(
    GetPaymentMethodsDataEligiblePaymentMethods root,
  ) => root.customFields;

  static GetPaymentMethodsDataEligiblePaymentMethods _setCustomFields(
    GetPaymentMethodsDataEligiblePaymentMethods root,
    Object? value,
  ) => root.copyWith(customFields: value);
}

/// The reflection-free value descriptor for [GetPaymentMethodsData] (arrrrny/zorphy#1167).
final class _GetPaymentMethodsDataDescriptor
    implements ZorphyValueDescriptor<GetPaymentMethodsData> {
  const _GetPaymentMethodsDataDescriptor._();

  static final List<ZorphyDescriptorField<GetPaymentMethodsData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetPaymentMethodsData, Object?>(
      'eligiblePaymentMethods',
      (entity) => entity.eligiblePaymentMethods,
      (entity, value) => entity.copyWith(
        eligiblePaymentMethods:
            value as List<GetPaymentMethodsDataEligiblePaymentMethods>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetPaymentMethodsData.eligiblePaymentMethodsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetPaymentMethodsData.eligiblePaymentMethodsPointer,
  ];

  String get typeName {
    return 'GetPaymentMethodsData';
  }

  List<ZorphyDescriptorField<GetPaymentMethodsData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetPaymentMethodsData, Object?>(
        'eligiblePaymentMethods',
        (entity) => entity.eligiblePaymentMethods,
        (entity, value) => entity.copyWith(
          eligiblePaymentMethods:
              value as List<GetPaymentMethodsDataEligiblePaymentMethods>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetPaymentMethodsData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetPaymentMethodsData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetPaymentMethodsData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetPaymentMethodsData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetPaymentMethodsData, Object?>?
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

/// The reflection-free value descriptor for [GetPaymentMethodsDataEligiblePaymentMethods] (arrrrny/zorphy#1167).
final class _GetPaymentMethodsDataEligiblePaymentMethodsDescriptor
    implements
        ZorphyValueDescriptor<GetPaymentMethodsDataEligiblePaymentMethods> {
  const _GetPaymentMethodsDataEligiblePaymentMethodsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetPaymentMethodsDataEligiblePaymentMethods, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetPaymentMethodsDataEligiblePaymentMethods,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetPaymentMethodsDataEligiblePaymentMethods,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      GetPaymentMethodsDataEligiblePaymentMethods,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetPaymentMethodsDataEligiblePaymentMethods,
      Object?
    >(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<
      GetPaymentMethodsDataEligiblePaymentMethods,
      Object?
    >(
      'isEligible',
      (entity) => entity.isEligible,
      (entity, value) => entity.copyWith(isEligible: value as bool),
    )),
    (ZorphyDescriptorField<
      GetPaymentMethodsDataEligiblePaymentMethods,
      Object?
    >(
      'eligibilityMessage',
      (entity) => entity.eligibilityMessage,
      (entity, value) => entity.copyWith(eligibilityMessage: value as String?),
    )),
    (ZorphyDescriptorField<
      GetPaymentMethodsDataEligiblePaymentMethods,
      Object?
    >(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetPaymentMethodsDataEligiblePaymentMethods.idPointer,
    GetPaymentMethodsDataEligiblePaymentMethods.codePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.namePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.descriptionPointer,
    GetPaymentMethodsDataEligiblePaymentMethods.isEligiblePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.eligibilityMessagePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.customFieldsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetPaymentMethodsDataEligiblePaymentMethods.idPointer,
    GetPaymentMethodsDataEligiblePaymentMethods.codePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.namePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.descriptionPointer,
    GetPaymentMethodsDataEligiblePaymentMethods.isEligiblePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.eligibilityMessagePointer,
    GetPaymentMethodsDataEligiblePaymentMethods.customFieldsPointer,
  ];

  String get typeName {
    return 'GetPaymentMethodsDataEligiblePaymentMethods';
  }

  List<
    ZorphyDescriptorField<GetPaymentMethodsDataEligiblePaymentMethods, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetPaymentMethodsDataEligiblePaymentMethods,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetPaymentMethodsDataEligiblePaymentMethods,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        GetPaymentMethodsDataEligiblePaymentMethods,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetPaymentMethodsDataEligiblePaymentMethods,
        Object?
      >(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<
        GetPaymentMethodsDataEligiblePaymentMethods,
        Object?
      >(
        'isEligible',
        (entity) => entity.isEligible,
        (entity, value) => entity.copyWith(isEligible: value as bool),
      ),
      ZorphyDescriptorField<
        GetPaymentMethodsDataEligiblePaymentMethods,
        Object?
      >(
        'eligibilityMessage',
        (entity) => entity.eligibilityMessage,
        (entity, value) =>
            entity.copyWith(eligibilityMessage: value as String?),
      ),
      ZorphyDescriptorField<
        GetPaymentMethodsDataEligiblePaymentMethods,
        Object?
      >(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetPaymentMethodsDataEligiblePaymentMethods entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetPaymentMethodsDataEligiblePaymentMethods> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetPaymentMethodsDataEligiblePaymentMethods.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetPaymentMethodsDataEligiblePaymentMethods, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetPaymentMethodsDataEligiblePaymentMethods,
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
