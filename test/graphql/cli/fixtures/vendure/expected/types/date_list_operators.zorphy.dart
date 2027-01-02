// dart format width=80
part of 'date_list_operators.dart';

// ignore_for_file: type=lint
final class DateListOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DateListOperators.fromTrusted({required this.inList});

  final DateTime inList;

  static const DateListOperatorsLenses lenses = DateListOperatorsLenses();

  static const ZorphyValueDescriptor<DateListOperators> descriptor =
      _DateListOperatorsDescriptor._();

  static const String inListPointer = '/inList';

  DateListOperatorsCopyWith get copyWith => _DateListOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DateListOperators && this.inList == other.inList;
  }

  @override
  int get hashCode => Object.hashAll([inList]);

  @override
  String toString() => 'DateListOperators(inList: ${inList})';

  static ZorphyBoundaryResult<DateListOperators> fromWire(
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
      return BoundaryErr<DateListOperators>(
        targetType: 'DateListOperators',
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
        if (!<String>{'inList'}.contains(key)) {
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
    final Object? raw_inList = rawMap['inList'];
    final DateTime? _inList = _boundaryDateTime(
      raw_inList,
      inListPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<DateListOperators>(
        targetType: 'DateListOperators',
        violations: violations,
      );
    }
    return BoundaryOk<DateListOperators>(
      DateListOperators.fromTrusted(inList: _inList!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DateListOperators',
      );
    }
    final map = <String, Object?>{};
    map['inList'] = this.inList.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<DateListOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return DateListOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DateListOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DateListOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      inListPointer => ZorphyLens<DateListOperators, Object?>(
        path: inListPointer,
        get: (root) => root.inList,
        set: (root, value) => root.copyWith(inList: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class DateListOperatorsCopyWith {
  DateListOperators call({DateTime? inList});
}

final class _DateListOperatorsCopyWith implements DateListOperatorsCopyWith {
  const _DateListOperatorsCopyWith(this._value);

  final DateListOperators _value;

  @override
  DateListOperators call({Object? inList}) {
    _value;
    return DateListOperators.fromTrusted(
      inList: inList == null ? _value.inList : inList as DateTime,
    );
  }
}

class DateListOperatorsMockData {
  DateListOperatorsMockData._();

  static DateListOperators single({int seed = 0, int depth = 0}) {
    return DateListOperators.fromTrusted(
      inList: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 867)),
    );
  }

  static DateListOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DateListOperators> list({int count = 10}) {
    return List<DateListOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DateListOperatorsWireFixtures {
  DateListOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DateListOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('inList'));
    maps.add(Map<String, Object?>.of(base)..['inList'] = 'not-a-datetime');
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

/// Typed lenses over [DateListOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DateListOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DateListOperatorsLenses {
  const DateListOperatorsLenses();

  ZorphyLens<DateListOperators, DateTime> get inList =>
      const ZorphyLens<DateListOperators, DateTime>(
        path: DateListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static DateTime _getInList(DateListOperators root) => root.inList;

  static DateListOperators _setInList(DateListOperators root, DateTime value) =>
      root.copyWith(inList: value);
}

/// Typed field descriptors over [DateListOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DateListOperatorsFields.all`.
abstract final class DateListOperatorsFields {
  static const ZorphyField<DateListOperators, DateTime> inList =
      ZorphyField<DateListOperators, DateTime>(
        name: 'inList',
        jsonKey: 'inList',
        pointer: DateListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static final List<ZorphyField<DateListOperators, Object?>> all =
      List.unmodifiable([inList.asObject]);

  static DateTime _getInList(DateListOperators root) => root.inList;

  static DateListOperators _setInList(DateListOperators root, DateTime value) =>
      root.copyWith(inList: value);
}

/// The reflection-free value descriptor for [DateListOperators] (arrrrny/zorphy#1167).
final class _DateListOperatorsDescriptor
    implements ZorphyValueDescriptor<DateListOperators> {
  const _DateListOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<DateListOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DateListOperators, Object?>(
      'inList',
      (entity) => entity.inList,
      (entity, value) => entity.copyWith(inList: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DateListOperators.inListPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DateListOperators.inListPointer,
  ];

  String get typeName {
    return 'DateListOperators';
  }

  List<ZorphyDescriptorField<DateListOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<DateListOperators, Object?>(
        'inList',
        (entity) => entity.inList,
        (entity, value) => entity.copyWith(inList: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(DateListOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DateListOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DateListOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DateListOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DateListOperators, Object?>?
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
