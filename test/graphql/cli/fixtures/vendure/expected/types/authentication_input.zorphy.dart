// dart format width=80
part of 'authentication_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class AuthenticationInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const AuthenticationInput.fromTrusted({this.native});

  final NativeAuthInput? native;

  static const AuthenticationInputLenses lenses = AuthenticationInputLenses();

  static const ZorphyValueDescriptor<AuthenticationInput> descriptor =
      _AuthenticationInputDescriptor._();

  static const String nativePointer = '/native';

  AuthenticationInputCopyWith get copyWith =>
      _AuthenticationInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthenticationInput && this.native == other.native;
  }

  @override
  int get hashCode => Object.hashAll([native]);

  @override
  String toString() => 'AuthenticationInput(native: ${native})';

  static ZorphyBoundaryResult<AuthenticationInput> fromWire(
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
      return BoundaryErr<AuthenticationInput>(
        targetType: 'AuthenticationInput',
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
        if (!<String>{'native'}.contains(key)) {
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
    final Object? raw_native = rawMap['native'];
    NativeAuthInput? _native;
    if (raw_native != null) {
      final map_native = _boundaryObject(raw_native, nativePointer, violations);
      if (map_native != null) {
        NativeAuthInput.fromWire(
          map_native,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _native = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, nativePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AuthenticationInput>(
        targetType: 'AuthenticationInput',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticationInput>(
      AuthenticationInput.fromTrusted(native: _native),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AuthenticationInput',
      );
    }
    final map = <String, Object?>{};
    final _native = this.native;
    if (_native != null) {
      map['native'] = _native.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<AuthenticationInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthenticationInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticationInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticationInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      nativePointer => ZorphyLens<AuthenticationInput, Object?>(
        path: nativePointer,
        get: (root) => root.native,
        set: (root, value) => root.copyWith(native: value as NativeAuthInput?),
      ),
      _ => null,
    };
  }
}

abstract interface class AuthenticationInputCopyWith {
  AuthenticationInput call({Object? native = _sentinel});
}

final class _AuthenticationInputCopyWith
    implements AuthenticationInputCopyWith {
  const _AuthenticationInputCopyWith(this._value);

  final AuthenticationInput _value;

  @override
  AuthenticationInput call({Object? native = _sentinel}) {
    _value;
    return AuthenticationInput.fromTrusted(
      native: _zorphyCopyWithIdentical(native, _sentinel)
          ? _value.native
          : native as NativeAuthInput?,
    );
  }
}

class AuthenticationInputMockData {
  AuthenticationInputMockData._();

  static AuthenticationInput single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AuthenticationInputMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AuthenticationInput.fromTrusted(
      native: NativeAuthInputMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static AuthenticationInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticationInput> list({int count = 10}) {
    return List<AuthenticationInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class AuthenticationInputWireFixtures {
  AuthenticationInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticationInputMockData.single(seed: seed).toWire();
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

/// Typed lenses over [AuthenticationInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AuthenticationInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AuthenticationInputLenses {
  const AuthenticationInputLenses();

  ZorphyLens<AuthenticationInput, NativeAuthInput?> get native =>
      const ZorphyLens<AuthenticationInput, NativeAuthInput?>(
        path: AuthenticationInput.nativePointer,
        get: _getNative,
        set: _setNative,
      );

  static NativeAuthInput? _getNative(AuthenticationInput root) => root.native;

  static AuthenticationInput _setNative(
    AuthenticationInput root,
    NativeAuthInput? value,
  ) => root.copyWith(native: value);
}

/// Typed field descriptors over [AuthenticationInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AuthenticationInputFields.all`.
abstract final class AuthenticationInputFields {
  static const ZorphyField<AuthenticationInput, NativeAuthInput?> native =
      ZorphyField<AuthenticationInput, NativeAuthInput?>(
        name: 'native',
        jsonKey: 'native',
        pointer: AuthenticationInput.nativePointer,
        get: _getNative,
        set: _setNative,
      );

  static final List<ZorphyField<AuthenticationInput, Object?>> all =
      List.unmodifiable([native.asObject]);

  static NativeAuthInput? _getNative(AuthenticationInput root) => root.native;

  static AuthenticationInput _setNative(
    AuthenticationInput root,
    NativeAuthInput? value,
  ) => root.copyWith(native: value);
}

/// The reflection-free value descriptor for [AuthenticationInput] (arrrrny/zorphy#1167).
final class _AuthenticationInputDescriptor
    implements ZorphyValueDescriptor<AuthenticationInput> {
  const _AuthenticationInputDescriptor._();

  static final List<ZorphyDescriptorField<AuthenticationInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AuthenticationInput, Object?>(
      'native',
      (entity) => entity.native,
      (entity, value) => entity.copyWith(native: value as NativeAuthInput?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AuthenticationInput.nativePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AuthenticationInput.nativePointer,
  ];

  String get typeName {
    return 'AuthenticationInput';
  }

  List<ZorphyDescriptorField<AuthenticationInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<AuthenticationInput, Object?>(
        'native',
        (entity) => entity.native,
        (entity, value) => entity.copyWith(native: value as NativeAuthInput?),
      ),
    ];
  }

  Map<String, Object?> toWire(AuthenticationInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticationInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticationInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<AuthenticationInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<AuthenticationInput, Object?>?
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
