// dart format width=80
part of 'remove_all_order_lines_operation.dart';

// ignore_for_file: type=lint
final class RemoveAllOrderLinesData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RemoveAllOrderLinesData.fromTrusted({
    required this.removeAllOrderLines,
  });

  final RemoveOrderItemsResult removeAllOrderLines;

  static const RemoveAllOrderLinesDataLenses lenses =
      RemoveAllOrderLinesDataLenses();

  static const ZorphyValueDescriptor<RemoveAllOrderLinesData> descriptor =
      _RemoveAllOrderLinesDataDescriptor._();

  static const String removeAllOrderLinesPointer = '/removeAllOrderLines';

  RemoveAllOrderLinesDataCopyWith get copyWith =>
      _RemoveAllOrderLinesDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RemoveAllOrderLinesData &&
        this.removeAllOrderLines == other.removeAllOrderLines;
  }

  @override
  int get hashCode => Object.hashAll([removeAllOrderLines]);

  @override
  String toString() =>
      'RemoveAllOrderLinesData(removeAllOrderLines: ${removeAllOrderLines})';

  static ZorphyBoundaryResult<RemoveAllOrderLinesData> fromWire(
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
      return BoundaryErr<RemoveAllOrderLinesData>(
        targetType: 'RemoveAllOrderLinesData',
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
        if (!<String>{'removeAllOrderLines'}.contains(key)) {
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
    final Object? raw_removeAllOrderLines = rawMap['removeAllOrderLines'];
    RemoveOrderItemsResult? _removeAllOrderLines;
    final map_removeAllOrderLines = _boundaryObject(
      raw_removeAllOrderLines,
      removeAllOrderLinesPointer,
      violations,
    );
    if (map_removeAllOrderLines != null) {
      RemoveOrderItemsResultGraphqlWire.fromWire(
        map_removeAllOrderLines,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _removeAllOrderLines = _boundaryAs<RemoveOrderItemsResult>(
            value,
            removeAllOrderLinesPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, removeAllOrderLinesPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RemoveAllOrderLinesData>(
        targetType: 'RemoveAllOrderLinesData',
        violations: violations,
      );
    }
    return BoundaryOk<RemoveAllOrderLinesData>(
      RemoveAllOrderLinesData.fromTrusted(
        removeAllOrderLines: _removeAllOrderLines!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RemoveAllOrderLinesData',
      );
    }
    final map = <String, Object?>{};
    map['removeAllOrderLines'] = this.removeAllOrderLines.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<RemoveAllOrderLinesData> fromJson(
    Map<String, dynamic> json,
  ) {
    return RemoveAllOrderLinesData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RemoveAllOrderLinesData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RemoveAllOrderLinesData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/removeAllOrderLines/')) {
        final nested = RemoveOrderItemsResult.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<RemoveAllOrderLinesData, RemoveOrderItemsResult>(
          path: removeAllOrderLinesPointer,
          get: (root) => root.removeAllOrderLines,
          set: (root, value) => root.copyWith(removeAllOrderLines: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      removeAllOrderLinesPointer =>
        ZorphyLens<RemoveAllOrderLinesData, Object?>(
          path: removeAllOrderLinesPointer,
          get: (root) => root.removeAllOrderLines,
          set: (root, value) => root.copyWith(
            removeAllOrderLines: value as RemoveOrderItemsResult,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class RemoveAllOrderLinesDataCopyWith {
  RemoveAllOrderLinesData call({RemoveOrderItemsResult? removeAllOrderLines});
}

final class _RemoveAllOrderLinesDataCopyWith
    implements RemoveAllOrderLinesDataCopyWith {
  const _RemoveAllOrderLinesDataCopyWith(this._value);

  final RemoveAllOrderLinesData _value;

  @override
  RemoveAllOrderLinesData call({Object? removeAllOrderLines}) {
    _value;
    return RemoveAllOrderLinesData.fromTrusted(
      removeAllOrderLines: removeAllOrderLines == null
          ? _value.removeAllOrderLines
          : removeAllOrderLines as RemoveOrderItemsResult,
    );
  }
}

class RemoveAllOrderLinesDataMockData {
  RemoveAllOrderLinesDataMockData._();

  static RemoveAllOrderLinesData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RemoveAllOrderLinesDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RemoveAllOrderLinesData.fromTrusted(
      removeAllOrderLines: RemoveOrderItemsResultMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static RemoveAllOrderLinesData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RemoveAllOrderLinesData> list({int count = 10}) {
    return List<RemoveAllOrderLinesData>.generate(
      count,
      (index) => single(seed: index),
    );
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

/// Typed lenses over [RemoveAllOrderLinesData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RemoveAllOrderLinesData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RemoveAllOrderLinesDataLenses {
  const RemoveAllOrderLinesDataLenses();

  ZorphyLens<RemoveAllOrderLinesData, RemoveOrderItemsResult>
  get removeAllOrderLines =>
      const ZorphyLens<RemoveAllOrderLinesData, RemoveOrderItemsResult>(
        path: RemoveAllOrderLinesData.removeAllOrderLinesPointer,
        get: _getRemoveAllOrderLines,
        set: _setRemoveAllOrderLines,
      );

  static RemoveOrderItemsResult _getRemoveAllOrderLines(
    RemoveAllOrderLinesData root,
  ) => root.removeAllOrderLines;

  static RemoveAllOrderLinesData _setRemoveAllOrderLines(
    RemoveAllOrderLinesData root,
    RemoveOrderItemsResult value,
  ) => root.copyWith(removeAllOrderLines: value);
}

/// Typed field descriptors over [RemoveAllOrderLinesData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RemoveAllOrderLinesDataFields.all`.
abstract final class RemoveAllOrderLinesDataFields {
  static const ZorphyField<RemoveAllOrderLinesData, RemoveOrderItemsResult>
  removeAllOrderLines =
      ZorphyField<RemoveAllOrderLinesData, RemoveOrderItemsResult>(
        name: 'removeAllOrderLines',
        jsonKey: 'removeAllOrderLines',
        pointer: RemoveAllOrderLinesData.removeAllOrderLinesPointer,
        get: _getRemoveAllOrderLines,
        set: _setRemoveAllOrderLines,
      );

  static final List<ZorphyField<RemoveAllOrderLinesData, Object?>> all =
      List.unmodifiable([removeAllOrderLines.asObject]);

  static RemoveOrderItemsResult _getRemoveAllOrderLines(
    RemoveAllOrderLinesData root,
  ) => root.removeAllOrderLines;

  static RemoveAllOrderLinesData _setRemoveAllOrderLines(
    RemoveAllOrderLinesData root,
    RemoveOrderItemsResult value,
  ) => root.copyWith(removeAllOrderLines: value);
}

/// The reflection-free value descriptor for [RemoveAllOrderLinesData] (arrrrny/zorphy#1167).
final class _RemoveAllOrderLinesDataDescriptor
    implements ZorphyValueDescriptor<RemoveAllOrderLinesData> {
  const _RemoveAllOrderLinesDataDescriptor._();

  String get typeName {
    return 'RemoveAllOrderLinesData';
  }

  List<Field<RemoveAllOrderLinesData, Object?>> get fields {
    return [
      Field<RemoveAllOrderLinesData, Object?>(
        'removeAllOrderLines',
        (entity) => entity.removeAllOrderLines,
        (entity, value) => entity.copyWith(
          removeAllOrderLines: value as RemoveOrderItemsResult,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(RemoveAllOrderLinesData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RemoveAllOrderLinesData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RemoveAllOrderLinesData.fromWire(raw, mode: mode);
  }

  Field<RemoveAllOrderLinesData, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
