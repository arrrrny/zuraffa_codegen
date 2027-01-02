// dart format width=80
part of 'deletion_response.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class DeletionResponse
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DeletionResponse.fromTrusted({this.message, required this.result});

  final String? message;

  final DeletionResult result;

  static const DeletionResponseLenses lenses = DeletionResponseLenses();

  static const ZorphyValueDescriptor<DeletionResponse> descriptor =
      _DeletionResponseDescriptor._();

  static const String messagePointer = '/message';

  static const String resultPointer = '/result';

  DeletionResponseCopyWith get copyWith => _DeletionResponseCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeletionResponse &&
        this.message == other.message &&
        this.result == other.result;
  }

  @override
  int get hashCode => Object.hashAll([message, result]);

  @override
  String toString() =>
      'DeletionResponse(message: ${message}, result: ${result})';

  static ZorphyBoundaryResult<DeletionResponse> fromWire(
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
      return BoundaryErr<DeletionResponse>(
        targetType: 'DeletionResponse',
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
        if (!<String>{'message', 'result'}.contains(key)) {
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
    final Object? raw_message = rawMap['message'];
    String? _message;
    if (raw_message != null) {
      _message = _boundaryAs<String>(raw_message, messagePointer, violations);
    }
    final Object? raw_result = rawMap['result'];
    final DeletionResult? _result = _boundaryEnumFromWire<DeletionResult>(
      DeletionResult.values,
      raw_result,
      (v) => DeletionResult.fromWire(v),
      resultPointer,
      violations,
      mode: mode,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<DeletionResponse>(
        targetType: 'DeletionResponse',
        violations: violations,
      );
    }
    return BoundaryOk<DeletionResponse>(
      DeletionResponse.fromTrusted(message: _message, result: _result!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DeletionResponse',
      );
    }
    final map = <String, Object?>{};
    final _message = this.message;
    if (_message != null) {
      map['message'] = _message;
    }
    map['result'] = this.result.toWire();
    return map;
  }

  static ZorphyBoundaryResult<DeletionResponse> fromJson(
    Map<String, dynamic> json,
  ) {
    return DeletionResponse.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DeletionResponse].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DeletionResponse, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      messagePointer => ZorphyLens<DeletionResponse, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String?),
      ),
      resultPointer => ZorphyLens<DeletionResponse, Object?>(
        path: resultPointer,
        get: (root) => root.result,
        set: (root, value) => root.copyWith(result: value as DeletionResult),
      ),
      _ => null,
    };
  }
}

abstract interface class DeletionResponseCopyWith {
  DeletionResponse call({Object? message = _sentinel, DeletionResult? result});
}

final class _DeletionResponseCopyWith implements DeletionResponseCopyWith {
  const _DeletionResponseCopyWith(this._value);

  final DeletionResponse _value;

  @override
  DeletionResponse call({Object? message = _sentinel, Object? result}) {
    _value;
    return DeletionResponse.fromTrusted(
      message: _zorphyCopyWithIdentical(message, _sentinel)
          ? _value.message
          : message as String?,
      result: result == null ? _value.result : result as DeletionResult,
    );
  }
}

class DeletionResponseMockData {
  DeletionResponseMockData._();

  static DeletionResponse single({int seed = 0, int depth = 0}) {
    return DeletionResponse.fromTrusted(
      message: 'message-${seed}',
      result: DeletionResult.values[seed % DeletionResult.values.length],
    );
  }

  static DeletionResponse? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DeletionResponse> list({int count = 10}) {
    return List<DeletionResponse>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DeletionResponseWireFixtures {
  DeletionResponseWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DeletionResponseMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('result'));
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

T? _boundaryEnumFromWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T? Function(String) parse,
  String path,
  List<FieldViolation> violations, {
  T? unknownValue = null,
  ZorphyWireMode mode = ZorphyWireMode.tolerant,
}) {
  if (raw is String) {
    try {
      final parsed = parse(raw);
      if (parsed != null) {
        return parsed;
      }
    } on Object {
      return ZorphyPatchWire.enumByName<T>(
        values,
        raw,
        path,
        violations,
        unknownValue: unknownValue,
        mode: mode,
      );
    }
  }
  return ZorphyPatchWire.enumByName<T>(
    values,
    raw,
    path,
    violations,
    unknownValue: unknownValue,
    mode: mode,
  );
}

/// Typed lenses over [DeletionResponse] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DeletionResponse.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DeletionResponseLenses {
  const DeletionResponseLenses();

  ZorphyLens<DeletionResponse, String?> get message =>
      const ZorphyLens<DeletionResponse, String?>(
        path: DeletionResponse.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String? _getMessage(DeletionResponse root) => root.message;

  static DeletionResponse _setMessage(DeletionResponse root, String? value) =>
      root.copyWith(message: value);

  ZorphyLens<DeletionResponse, DeletionResult> get result =>
      const ZorphyLens<DeletionResponse, DeletionResult>(
        path: DeletionResponse.resultPointer,
        get: _getResult,
        set: _setResult,
      );

  static DeletionResult _getResult(DeletionResponse root) => root.result;

  static DeletionResponse _setResult(
    DeletionResponse root,
    DeletionResult value,
  ) => root.copyWith(result: value);
}

/// Typed field descriptors over [DeletionResponse] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DeletionResponseFields.all`.
abstract final class DeletionResponseFields {
  static const ZorphyField<DeletionResponse, String?> message =
      ZorphyField<DeletionResponse, String?>(
        name: 'message',
        jsonKey: 'message',
        pointer: DeletionResponse.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<DeletionResponse, DeletionResult> result =
      ZorphyField<DeletionResponse, DeletionResult>(
        name: 'result',
        jsonKey: 'result',
        pointer: DeletionResponse.resultPointer,
        get: _getResult,
        set: _setResult,
      );

  static final List<ZorphyField<DeletionResponse, Object?>> all =
      List.unmodifiable([message.asObject, result.asObject]);

  static String? _getMessage(DeletionResponse root) => root.message;

  static DeletionResponse _setMessage(DeletionResponse root, String? value) =>
      root.copyWith(message: value);

  static DeletionResult _getResult(DeletionResponse root) => root.result;

  static DeletionResponse _setResult(
    DeletionResponse root,
    DeletionResult value,
  ) => root.copyWith(result: value);
}

/// The reflection-free value descriptor for [DeletionResponse] (arrrrny/zorphy#1167).
final class _DeletionResponseDescriptor
    implements ZorphyValueDescriptor<DeletionResponse> {
  const _DeletionResponseDescriptor._();

  static final List<ZorphyDescriptorField<DeletionResponse, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DeletionResponse, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String?),
    )),
    (ZorphyDescriptorField<DeletionResponse, Object?>(
      'result',
      (entity) => entity.result,
      (entity, value) => entity.copyWith(result: value as DeletionResult),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DeletionResponse.messagePointer,
    DeletionResponse.resultPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DeletionResponse.messagePointer,
    DeletionResponse.resultPointer,
  ];

  String get typeName {
    return 'DeletionResponse';
  }

  List<ZorphyDescriptorField<DeletionResponse, Object?>> get fields {
    return [
      ZorphyDescriptorField<DeletionResponse, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String?),
      ),
      ZorphyDescriptorField<DeletionResponse, Object?>(
        'result',
        (entity) => entity.result,
        (entity, value) => entity.copyWith(result: value as DeletionResult),
      ),
    ];
  }

  Map<String, Object?> toWire(DeletionResponse entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DeletionResponse> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DeletionResponse.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DeletionResponse, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DeletionResponse, Object?>? _descriptorByPointer(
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
