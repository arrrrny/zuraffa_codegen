// dart format width=80
part of 'success.dart';

// ignore_for_file: type=lint
final class Success implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const Success.fromTrusted({required this.success});

  final bool success;

  static const SuccessLenses lenses = SuccessLenses();

  static const ZorphyValueDescriptor<Success> descriptor =
      _SuccessDescriptor._();

  static const String successPointer = '/success';

  SuccessCopyWith get copyWith => _SuccessCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Success && this.success == other.success;
  }

  @override
  int get hashCode => Object.hashAll([success]);

  @override
  String toString() => 'Success(success: ${success})';

  static ZorphyBoundaryResult<Success> fromWire(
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
      return BoundaryErr<Success>(
        targetType: 'Success',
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
        if (!<String>{'success'}.contains(key)) {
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
    final Object? raw_success = rawMap['success'];
    final bool? _success = _boundaryAs<bool>(
      raw_success,
      successPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Success>(
        targetType: 'Success',
        violations: violations,
      );
    }
    return BoundaryOk<Success>(Success.fromTrusted(success: _success!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Success',
      );
    }
    final map = <String, Object?>{};
    map['success'] = this.success;
    return map;
  }

  static ZorphyBoundaryResult<Success> fromJson(Map<String, dynamic> json) {
    return Success.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Success].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Success, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      successPointer => ZorphyLens<Success, Object?>(
        path: successPointer,
        get: (root) => root.success,
        set: (root, value) => root.copyWith(success: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class SuccessCopyWith {
  Success call({bool? success});
}

final class _SuccessCopyWith implements SuccessCopyWith {
  const _SuccessCopyWith(this._value);

  final Success _value;

  @override
  Success call({Object? success}) {
    _value;
    return Success.fromTrusted(
      success: success == null ? _value.success : success as bool,
    );
  }
}

class SuccessMockData {
  SuccessMockData._();

  static Success single({int seed = 0, int depth = 0}) {
    return Success.fromTrusted(success: (seed + 611) % 2 == 0);
  }

  static Success? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Success> list({int count = 10}) {
    return List<Success>.generate(count, (index) => single(seed: index));
  }
}

class SuccessWireFixtures {
  SuccessWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SuccessMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('success'));
    maps.add(Map<String, Object?>.of(base)..['success'] = 'not-a-bool');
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

/// Typed lenses over [Success] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Success.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SuccessLenses {
  const SuccessLenses();

  ZorphyLens<Success, bool> get success => const ZorphyLens<Success, bool>(
    path: Success.successPointer,
    get: _getSuccess,
    set: _setSuccess,
  );

  static bool _getSuccess(Success root) => root.success;

  static Success _setSuccess(Success root, bool value) =>
      root.copyWith(success: value);
}

/// Typed field descriptors over [Success] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SuccessFields.all`.
abstract final class SuccessFields {
  static const ZorphyField<Success, bool> success = ZorphyField<Success, bool>(
    name: 'success',
    jsonKey: 'success',
    pointer: Success.successPointer,
    get: _getSuccess,
    set: _setSuccess,
  );

  static final List<ZorphyField<Success, Object?>> all = List.unmodifiable([
    success.asObject,
  ]);

  static bool _getSuccess(Success root) => root.success;

  static Success _setSuccess(Success root, bool value) =>
      root.copyWith(success: value);
}

/// The reflection-free value descriptor for [Success] (arrrrny/zorphy#1167).
final class _SuccessDescriptor implements ZorphyValueDescriptor<Success> {
  const _SuccessDescriptor._();

  static final List<ZorphyDescriptorField<Success, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Success, Object?>(
      'success',
      (entity) => entity.success,
      (entity, value) => entity.copyWith(success: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [Success.successPointer];

  static final List<String> _descriptorWirePointers = [Success.successPointer];

  String get typeName {
    return 'Success';
  }

  List<ZorphyDescriptorField<Success, Object?>> get fields {
    return [
      ZorphyDescriptorField<Success, Object?>(
        'success',
        (entity) => entity.success,
        (entity, value) => entity.copyWith(success: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(Success entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Success> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Success.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<Success, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<Success, Object?>? _descriptorByPointer(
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
