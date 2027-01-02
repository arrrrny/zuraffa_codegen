// dart format width=80
part of 'semantics_audit.dart';

// ignore_for_file: type=lint
final class ZfaDiagnostic
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const ZfaDiagnostic({
    required this.code,
    required this.nodePath,
    required this.message,
  });

  const ZfaDiagnostic.fromTrusted({
    required this.code,
    required this.nodePath,
    required this.message,
  });

  final ZfaDiagnosticCode code;

  final String nodePath;

  final String message;

  static const ZfaDiagnosticLenses lenses = ZfaDiagnosticLenses();

  static const ZorphyValueDescriptor<ZfaDiagnostic> descriptor =
      _ZfaDiagnosticDescriptor._();

  static const String codePointer = '/code';

  static const String nodePathPointer = '/nodePath';

  static const String messagePointer = '/message';

  ZfaDiagnosticCopyWith get copyWith => _ZfaDiagnosticCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaDiagnostic &&
        this.code == other.code &&
        this.nodePath == other.nodePath &&
        this.message == other.message;
  }

  @override
  int get hashCode => Object.hashAll([code, nodePath, message]);

  @override
  String toString() =>
      'ZfaDiagnostic(code: ${code}, nodePath: ${nodePath}, message: ${message})';

  static ZorphyBoundaryResult<ZfaDiagnostic> fromWire(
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
      return BoundaryErr<ZfaDiagnostic>(
        targetType: 'ZfaDiagnostic',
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
        if (!<String>{'code', 'nodePath', 'message'}.contains(key)) {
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
    final ZfaDiagnosticCode? _code =
        ZorphyPatchWire.enumByName<ZfaDiagnosticCode>(
          ZfaDiagnosticCode.values,
          raw_code,
          codePointer,
          violations,
        );
    final Object? raw_nodePath = rawMap['nodePath'];
    final String? _nodePath = _boundaryAs<String>(
      raw_nodePath,
      nodePathPointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaDiagnostic>(
        targetType: 'ZfaDiagnostic',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaDiagnostic>(
      ZfaDiagnostic.fromTrusted(
        code: _code!,
        nodePath: _nodePath!,
        message: _message!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaDiagnostic',
      );
    }
    final map = <String, Object?>{};
    map['code'] = EnumName(this.code).name;
    map['nodePath'] = this.nodePath;
    map['message'] = this.message;
    return map;
  }

  static ZorphyBoundaryResult<ZfaDiagnostic> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaDiagnostic.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaDiagnostic].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaDiagnostic, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<ZfaDiagnostic, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as ZfaDiagnosticCode),
      ),
      nodePathPointer => ZorphyLens<ZfaDiagnostic, Object?>(
        path: nodePathPointer,
        get: (root) => root.nodePath,
        set: (root, value) => root.copyWith(nodePath: value as String),
      ),
      messagePointer => ZorphyLens<ZfaDiagnostic, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaDiagnosticCopyWith {
  ZfaDiagnostic call({
    ZfaDiagnosticCode? code,
    String? nodePath,
    String? message,
  });
}

final class _ZfaDiagnosticCopyWith implements ZfaDiagnosticCopyWith {
  const _ZfaDiagnosticCopyWith(this._value);

  final ZfaDiagnostic _value;

  @override
  ZfaDiagnostic call({Object? code, Object? nodePath, Object? message}) {
    _value;
    return ZfaDiagnostic.fromTrusted(
      code: code == null ? _value.code : code as ZfaDiagnosticCode,
      nodePath: nodePath == null ? _value.nodePath : nodePath as String,
      message: message == null ? _value.message : message as String,
    );
  }
}

class ZfaDiagnosticMockData {
  ZfaDiagnosticMockData._();

  static ZfaDiagnostic single({int seed = 0, int depth = 0}) {
    return ZfaDiagnostic.fromTrusted(
      code: ZfaDiagnosticCode.values[seed % ZfaDiagnosticCode.values.length],
      nodePath: 'nodepath-${seed}',
      message: 'message-${seed}',
    );
  }

  static ZfaDiagnostic? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaDiagnostic> list({int count = 10}) {
    return List<ZfaDiagnostic>.generate(count, (index) => single(seed: index));
  }
}

class ZfaDiagnosticWireFixtures {
  ZfaDiagnosticWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ZfaDiagnosticMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..remove('nodePath'));
    maps.add(Map<String, Object?>.of(base)..['nodePath'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('message'));
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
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

/// Typed lenses over [ZfaDiagnostic] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaDiagnostic.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaDiagnosticLenses {
  const ZfaDiagnosticLenses();

  ZorphyLens<ZfaDiagnostic, ZfaDiagnosticCode> get code =>
      const ZorphyLens<ZfaDiagnostic, ZfaDiagnosticCode>(
        path: ZfaDiagnostic.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static ZfaDiagnosticCode _getCode(ZfaDiagnostic root) => root.code;

  static ZfaDiagnostic _setCode(ZfaDiagnostic root, ZfaDiagnosticCode value) =>
      root.copyWith(code: value);

  ZorphyLens<ZfaDiagnostic, String> get nodePath =>
      const ZorphyLens<ZfaDiagnostic, String>(
        path: ZfaDiagnostic.nodePathPointer,
        get: _getNodePath,
        set: _setNodePath,
      );

  static String _getNodePath(ZfaDiagnostic root) => root.nodePath;

  static ZfaDiagnostic _setNodePath(ZfaDiagnostic root, String value) =>
      root.copyWith(nodePath: value);

  ZorphyLens<ZfaDiagnostic, String> get message =>
      const ZorphyLens<ZfaDiagnostic, String>(
        path: ZfaDiagnostic.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(ZfaDiagnostic root) => root.message;

  static ZfaDiagnostic _setMessage(ZfaDiagnostic root, String value) =>
      root.copyWith(message: value);
}

/// Typed field descriptors over [ZfaDiagnostic] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaDiagnosticFields.all`.
abstract final class ZfaDiagnosticFields {
  static const ZorphyField<ZfaDiagnostic, ZfaDiagnosticCode> code =
      ZorphyField<ZfaDiagnostic, ZfaDiagnosticCode>(
        name: 'code',
        jsonKey: 'code',
        pointer: ZfaDiagnostic.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ZfaDiagnostic, String> nodePath =
      ZorphyField<ZfaDiagnostic, String>(
        name: 'nodePath',
        jsonKey: 'nodePath',
        pointer: ZfaDiagnostic.nodePathPointer,
        get: _getNodePath,
        set: _setNodePath,
      );

  static const ZorphyField<ZfaDiagnostic, String> message =
      ZorphyField<ZfaDiagnostic, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: ZfaDiagnostic.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static final List<ZorphyField<ZfaDiagnostic, Object?>> all =
      List.unmodifiable([code.asObject, nodePath.asObject, message.asObject]);

  static ZfaDiagnosticCode _getCode(ZfaDiagnostic root) => root.code;

  static ZfaDiagnostic _setCode(ZfaDiagnostic root, ZfaDiagnosticCode value) =>
      root.copyWith(code: value);

  static String _getNodePath(ZfaDiagnostic root) => root.nodePath;

  static ZfaDiagnostic _setNodePath(ZfaDiagnostic root, String value) =>
      root.copyWith(nodePath: value);

  static String _getMessage(ZfaDiagnostic root) => root.message;

  static ZfaDiagnostic _setMessage(ZfaDiagnostic root, String value) =>
      root.copyWith(message: value);
}

/// The reflection-free value descriptor for [ZfaDiagnostic] (arrrrny/zorphy#1167).
final class _ZfaDiagnosticDescriptor
    implements ZorphyValueDescriptor<ZfaDiagnostic> {
  const _ZfaDiagnosticDescriptor._();

  static final List<ZorphyDescriptorField<ZfaDiagnostic, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ZfaDiagnostic, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as ZfaDiagnosticCode),
    )),
    (ZorphyDescriptorField<ZfaDiagnostic, Object?>(
      'nodePath',
      (entity) => entity.nodePath,
      (entity, value) => entity.copyWith(nodePath: value as String),
    )),
    (ZorphyDescriptorField<ZfaDiagnostic, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ZfaDiagnostic.codePointer,
    ZfaDiagnostic.nodePathPointer,
    ZfaDiagnostic.messagePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ZfaDiagnostic.codePointer,
    ZfaDiagnostic.nodePathPointer,
    ZfaDiagnostic.messagePointer,
  ];

  String get typeName {
    return 'ZfaDiagnostic';
  }

  List<ZorphyDescriptorField<ZfaDiagnostic, Object?>> get fields {
    return [
      ZorphyDescriptorField<ZfaDiagnostic, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as ZfaDiagnosticCode),
      ),
      ZorphyDescriptorField<ZfaDiagnostic, Object?>(
        'nodePath',
        (entity) => entity.nodePath,
        (entity, value) => entity.copyWith(nodePath: value as String),
      ),
      ZorphyDescriptorField<ZfaDiagnostic, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaDiagnostic entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaDiagnostic> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaDiagnostic.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ZfaDiagnostic, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ZfaDiagnostic, Object?>? _descriptorByPointer(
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
