// dart format width=80
part of 'transition_order_to_state_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class TransitionOrderToStateVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const TransitionOrderToStateVariables.fromTrusted({required this.state});

  final String state;

  static const TransitionOrderToStateVariablesLenses lenses =
      TransitionOrderToStateVariablesLenses();

  static const ZorphyValueDescriptor<TransitionOrderToStateVariables>
  descriptor = _TransitionOrderToStateVariablesDescriptor._();

  static const String statePointer = '/state';

  TransitionOrderToStateVariablesCopyWith get copyWith =>
      _TransitionOrderToStateVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransitionOrderToStateVariables &&
        this.state == other.state;
  }

  @override
  int get hashCode => Object.hashAll([state]);

  @override
  String toString() => 'TransitionOrderToStateVariables(state: ${state})';

  static ZorphyBoundaryResult<TransitionOrderToStateVariables> fromWire(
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
      return BoundaryErr<TransitionOrderToStateVariables>(
        targetType: 'TransitionOrderToStateVariables',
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
        if (!<String>{'state'}.contains(key)) {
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
    final Object? raw_state = rawMap['state'];
    final String? _state = _boundaryAs<String>(
      raw_state,
      statePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<TransitionOrderToStateVariables>(
        targetType: 'TransitionOrderToStateVariables',
        violations: violations,
      );
    }
    return BoundaryOk<TransitionOrderToStateVariables>(
      TransitionOrderToStateVariables.fromTrusted(state: _state!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TransitionOrderToStateVariables',
      );
    }
    final map = <String, Object?>{};
    map['state'] = this.state;
    return map;
  }

  static ZorphyBoundaryResult<TransitionOrderToStateVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return TransitionOrderToStateVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TransitionOrderToStateVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TransitionOrderToStateVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      statePointer => ZorphyLens<TransitionOrderToStateVariables, Object?>(
        path: statePointer,
        get: (root) => root.state,
        set: (root, value) => root.copyWith(state: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class TransitionOrderToStateVariablesCopyWith {
  TransitionOrderToStateVariables call({String? state});
}

final class _TransitionOrderToStateVariablesCopyWith
    implements TransitionOrderToStateVariablesCopyWith {
  const _TransitionOrderToStateVariablesCopyWith(this._value);

  final TransitionOrderToStateVariables _value;

  @override
  TransitionOrderToStateVariables call({Object? state}) {
    _value;
    return TransitionOrderToStateVariables.fromTrusted(
      state: state == null ? _value.state : state as String,
    );
  }
}

class TransitionOrderToStateVariablesMockData {
  TransitionOrderToStateVariablesMockData._();

  static TransitionOrderToStateVariables single({int seed = 0, int depth = 0}) {
    return TransitionOrderToStateVariables.fromTrusted(state: 'state-${seed}');
  }

  static TransitionOrderToStateVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TransitionOrderToStateVariables> list({int count = 10}) {
    return List<TransitionOrderToStateVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class TransitionOrderToStateVariablesWireFixtures {
  TransitionOrderToStateVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TransitionOrderToStateVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('state'));
    maps.add(Map<String, Object?>.of(base)..['state'] = 12345);
    return maps;
  }
}

final class TransitionOrderToStateData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const TransitionOrderToStateData.fromTrusted({this.transitionOrderToState});

  final TransitionOrderToStateResult? transitionOrderToState;

  static const TransitionOrderToStateDataLenses lenses =
      TransitionOrderToStateDataLenses();

  static const ZorphyValueDescriptor<TransitionOrderToStateData> descriptor =
      _TransitionOrderToStateDataDescriptor._();

  static const String transitionOrderToStatePointer = '/transitionOrderToState';

  TransitionOrderToStateDataCopyWith get copyWith =>
      _TransitionOrderToStateDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransitionOrderToStateData &&
        this.transitionOrderToState == other.transitionOrderToState;
  }

  @override
  int get hashCode => Object.hashAll([transitionOrderToState]);

  @override
  String toString() =>
      'TransitionOrderToStateData(transitionOrderToState: ${transitionOrderToState})';

  static ZorphyBoundaryResult<TransitionOrderToStateData> fromWire(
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
      return BoundaryErr<TransitionOrderToStateData>(
        targetType: 'TransitionOrderToStateData',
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
        if (!<String>{'transitionOrderToState'}.contains(key)) {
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
    final Object? raw_transitionOrderToState = rawMap['transitionOrderToState'];
    TransitionOrderToStateResult? _transitionOrderToState;
    if (raw_transitionOrderToState != null) {
      final map_transitionOrderToState = _boundaryObject(
        raw_transitionOrderToState,
        transitionOrderToStatePointer,
        violations,
      );
      if (map_transitionOrderToState != null) {
        TransitionOrderToStateResultGraphqlWire.fromWire(
          map_transitionOrderToState,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _transitionOrderToState = _boundaryAs<TransitionOrderToStateResult>(
              value,
              transitionOrderToStatePointer,
              violations,
            );
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, transitionOrderToStatePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TransitionOrderToStateData>(
        targetType: 'TransitionOrderToStateData',
        violations: violations,
      );
    }
    return BoundaryOk<TransitionOrderToStateData>(
      TransitionOrderToStateData.fromTrusted(
        transitionOrderToState: _transitionOrderToState,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TransitionOrderToStateData',
      );
    }
    final map = <String, Object?>{};
    final _transitionOrderToState = this.transitionOrderToState;
    if (_transitionOrderToState != null) {
      map['transitionOrderToState'] = _transitionOrderToState.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<TransitionOrderToStateData> fromJson(
    Map<String, dynamic> json,
  ) {
    return TransitionOrderToStateData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TransitionOrderToStateData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TransitionOrderToStateData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      transitionOrderToStatePointer =>
        ZorphyLens<TransitionOrderToStateData, Object?>(
          path: transitionOrderToStatePointer,
          get: (root) => root.transitionOrderToState,
          set: (root, value) => root.copyWith(
            transitionOrderToState: value as TransitionOrderToStateResult?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class TransitionOrderToStateDataCopyWith {
  TransitionOrderToStateData call({Object? transitionOrderToState = _sentinel});
}

final class _TransitionOrderToStateDataCopyWith
    implements TransitionOrderToStateDataCopyWith {
  const _TransitionOrderToStateDataCopyWith(this._value);

  final TransitionOrderToStateData _value;

  @override
  TransitionOrderToStateData call({
    Object? transitionOrderToState = _sentinel,
  }) {
    _value;
    return TransitionOrderToStateData.fromTrusted(
      transitionOrderToState:
          _zorphyCopyWithIdentical(transitionOrderToState, _sentinel)
          ? _value.transitionOrderToState
          : transitionOrderToState as TransitionOrderToStateResult?,
    );
  }
}

class TransitionOrderToStateDataMockData {
  TransitionOrderToStateDataMockData._();

  static TransitionOrderToStateData single({int seed = 0, int depth = 0}) {
    return TransitionOrderToStateData.fromTrusted();
  }

  static TransitionOrderToStateData? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TransitionOrderToStateData> list({int count = 10}) {
    return List<TransitionOrderToStateData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class TransitionOrderToStateDataWireFixtures {
  TransitionOrderToStateDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TransitionOrderToStateDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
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

/// Typed lenses over [TransitionOrderToStateVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TransitionOrderToStateVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TransitionOrderToStateVariablesLenses {
  const TransitionOrderToStateVariablesLenses();

  ZorphyLens<TransitionOrderToStateVariables, String> get state =>
      const ZorphyLens<TransitionOrderToStateVariables, String>(
        path: TransitionOrderToStateVariables.statePointer,
        get: _getState,
        set: _setState,
      );

  static String _getState(TransitionOrderToStateVariables root) => root.state;

  static TransitionOrderToStateVariables _setState(
    TransitionOrderToStateVariables root,
    String value,
  ) => root.copyWith(state: value);
}

/// Typed lenses over [TransitionOrderToStateData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TransitionOrderToStateData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TransitionOrderToStateDataLenses {
  const TransitionOrderToStateDataLenses();

  ZorphyLens<TransitionOrderToStateData, TransitionOrderToStateResult?>
  get transitionOrderToState =>
      const ZorphyLens<
        TransitionOrderToStateData,
        TransitionOrderToStateResult?
      >(
        path: TransitionOrderToStateData.transitionOrderToStatePointer,
        get: _getTransitionOrderToState,
        set: _setTransitionOrderToState,
      );

  static TransitionOrderToStateResult? _getTransitionOrderToState(
    TransitionOrderToStateData root,
  ) => root.transitionOrderToState;

  static TransitionOrderToStateData _setTransitionOrderToState(
    TransitionOrderToStateData root,
    TransitionOrderToStateResult? value,
  ) => root.copyWith(transitionOrderToState: value);
}

/// Typed field descriptors over [TransitionOrderToStateVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TransitionOrderToStateVariablesFields.all`.
abstract final class TransitionOrderToStateVariablesFields {
  static const ZorphyField<TransitionOrderToStateVariables, String> state =
      ZorphyField<TransitionOrderToStateVariables, String>(
        name: 'state',
        jsonKey: 'state',
        pointer: TransitionOrderToStateVariables.statePointer,
        get: _getState,
        set: _setState,
      );

  static final List<ZorphyField<TransitionOrderToStateVariables, Object?>> all =
      List.unmodifiable([state.asObject]);

  static String _getState(TransitionOrderToStateVariables root) => root.state;

  static TransitionOrderToStateVariables _setState(
    TransitionOrderToStateVariables root,
    String value,
  ) => root.copyWith(state: value);
}

/// Typed field descriptors over [TransitionOrderToStateData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TransitionOrderToStateDataFields.all`.
abstract final class TransitionOrderToStateDataFields {
  static const ZorphyField<
    TransitionOrderToStateData,
    TransitionOrderToStateResult?
  >
  transitionOrderToState =
      ZorphyField<TransitionOrderToStateData, TransitionOrderToStateResult?>(
        name: 'transitionOrderToState',
        jsonKey: 'transitionOrderToState',
        pointer: TransitionOrderToStateData.transitionOrderToStatePointer,
        get: _getTransitionOrderToState,
        set: _setTransitionOrderToState,
      );

  static final List<ZorphyField<TransitionOrderToStateData, Object?>> all =
      List.unmodifiable([transitionOrderToState.asObject]);

  static TransitionOrderToStateResult? _getTransitionOrderToState(
    TransitionOrderToStateData root,
  ) => root.transitionOrderToState;

  static TransitionOrderToStateData _setTransitionOrderToState(
    TransitionOrderToStateData root,
    TransitionOrderToStateResult? value,
  ) => root.copyWith(transitionOrderToState: value);
}

/// The reflection-free value descriptor for [TransitionOrderToStateVariables] (arrrrny/zorphy#1167).
final class _TransitionOrderToStateVariablesDescriptor
    implements ZorphyValueDescriptor<TransitionOrderToStateVariables> {
  const _TransitionOrderToStateVariablesDescriptor._();

  static final List<
    ZorphyDescriptorField<TransitionOrderToStateVariables, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<TransitionOrderToStateVariables, Object?>(
      'state',
      (entity) => entity.state,
      (entity, value) => entity.copyWith(state: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TransitionOrderToStateVariables.statePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TransitionOrderToStateVariables.statePointer,
  ];

  String get typeName {
    return 'TransitionOrderToStateVariables';
  }

  List<ZorphyDescriptorField<TransitionOrderToStateVariables, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<TransitionOrderToStateVariables, Object?>(
        'state',
        (entity) => entity.state,
        (entity, value) => entity.copyWith(state: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(TransitionOrderToStateVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TransitionOrderToStateVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TransitionOrderToStateVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TransitionOrderToStateVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TransitionOrderToStateVariables, Object?>?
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

/// The reflection-free value descriptor for [TransitionOrderToStateData] (arrrrny/zorphy#1167).
final class _TransitionOrderToStateDataDescriptor
    implements ZorphyValueDescriptor<TransitionOrderToStateData> {
  const _TransitionOrderToStateDataDescriptor._();

  static final List<ZorphyDescriptorField<TransitionOrderToStateData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TransitionOrderToStateData, Object?>(
      'transitionOrderToState',
      (entity) => entity.transitionOrderToState,
      (entity, value) => entity.copyWith(
        transitionOrderToState: value as TransitionOrderToStateResult?,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TransitionOrderToStateData.transitionOrderToStatePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TransitionOrderToStateData.transitionOrderToStatePointer,
  ];

  String get typeName {
    return 'TransitionOrderToStateData';
  }

  List<ZorphyDescriptorField<TransitionOrderToStateData, Object?>> get fields {
    return [
      ZorphyDescriptorField<TransitionOrderToStateData, Object?>(
        'transitionOrderToState',
        (entity) => entity.transitionOrderToState,
        (entity, value) => entity.copyWith(
          transitionOrderToState: value as TransitionOrderToStateResult?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(TransitionOrderToStateData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TransitionOrderToStateData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TransitionOrderToStateData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TransitionOrderToStateData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TransitionOrderToStateData, Object?>?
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
