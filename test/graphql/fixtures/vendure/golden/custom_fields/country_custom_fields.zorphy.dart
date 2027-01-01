// dart format width=80
part of 'country_custom_fields.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CountryCustomFields
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CountryCustomFields.fromTrusted({this.flagEmoji});

  final String? flagEmoji;

  static const CountryCustomFieldsLenses lenses = CountryCustomFieldsLenses();

  static const ZorphyValueDescriptor<CountryCustomFields> descriptor =
      _CountryCustomFieldsDescriptor._();

  static const String flagEmojiPointer = '/flagEmoji';

  CountryCustomFieldsCopyWith get copyWith =>
      _CountryCustomFieldsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CountryCustomFields && this.flagEmoji == other.flagEmoji;
  }

  @override
  int get hashCode => Object.hashAll([flagEmoji]);

  @override
  String toString() => 'CountryCustomFields(flagEmoji: ${flagEmoji})';

  static ZorphyBoundaryResult<CountryCustomFields> fromWire(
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
      return BoundaryErr<CountryCustomFields>(
        targetType: 'CountryCustomFields',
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
        if (!<String>{'flagEmoji'}.contains(key)) {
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
    final Object? raw_flagEmoji = rawMap['flagEmoji'];
    String? _flagEmoji;
    if (raw_flagEmoji != null) {
      _flagEmoji = _boundaryAs<String>(
        raw_flagEmoji,
        flagEmojiPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CountryCustomFields>(
        targetType: 'CountryCustomFields',
        violations: violations,
      );
    }
    return BoundaryOk<CountryCustomFields>(
      CountryCustomFields.fromTrusted(flagEmoji: _flagEmoji),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CountryCustomFields',
      );
    }
    final map = <String, Object?>{};
    final _flagEmoji = this.flagEmoji;
    if (_flagEmoji != null) {
      map['flagEmoji'] = _flagEmoji;
    }
    return map;
  }

  static ZorphyBoundaryResult<CountryCustomFields> fromJson(
    Map<String, dynamic> json,
  ) {
    return CountryCustomFields.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CountryCustomFields].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CountryCustomFields, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      flagEmojiPointer => ZorphyLens<CountryCustomFields, Object?>(
        path: flagEmojiPointer,
        get: (root) => root.flagEmoji,
        set: (root, value) => root.copyWith(flagEmoji: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CountryCustomFieldsCopyWith {
  CountryCustomFields call({Object? flagEmoji = _sentinel});
}

final class _CountryCustomFieldsCopyWith
    implements CountryCustomFieldsCopyWith {
  const _CountryCustomFieldsCopyWith(this._value);

  final CountryCustomFields _value;

  @override
  CountryCustomFields call({Object? flagEmoji = _sentinel}) {
    _value;
    return CountryCustomFields.fromTrusted(
      flagEmoji: _zorphyCopyWithIdentical(flagEmoji, _sentinel)
          ? _value.flagEmoji
          : flagEmoji as String?,
    );
  }
}

class CountryCustomFieldsMockData {
  CountryCustomFieldsMockData._();

  static CountryCustomFields single({int seed = 0, int depth = 0}) {
    return CountryCustomFields.fromTrusted(flagEmoji: 'flagemoji-${seed}');
  }

  static CountryCustomFields? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CountryCustomFields> list({int count = 10}) {
    return List<CountryCustomFields>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CountryCustomFieldsWireFixtures {
  CountryCustomFieldsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CountryCustomFieldsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['flagEmoji'] = 12345);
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

/// Typed lenses over [CountryCustomFields] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CountryCustomFields.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CountryCustomFieldsLenses {
  const CountryCustomFieldsLenses();

  ZorphyLens<CountryCustomFields, String?> get flagEmoji =>
      const ZorphyLens<CountryCustomFields, String?>(
        path: CountryCustomFields.flagEmojiPointer,
        get: _getFlagEmoji,
        set: _setFlagEmoji,
      );

  static String? _getFlagEmoji(CountryCustomFields root) => root.flagEmoji;

  static CountryCustomFields _setFlagEmoji(
    CountryCustomFields root,
    String? value,
  ) => root.copyWith(flagEmoji: value);
}

/// Typed field descriptors over [CountryCustomFields] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CountryCustomFieldsFields.all`.
abstract final class CountryCustomFieldsFields {
  static const ZorphyField<CountryCustomFields, String?> flagEmoji =
      ZorphyField<CountryCustomFields, String?>(
        name: 'flagEmoji',
        jsonKey: 'flagEmoji',
        pointer: CountryCustomFields.flagEmojiPointer,
        get: _getFlagEmoji,
        set: _setFlagEmoji,
      );

  static final List<ZorphyField<CountryCustomFields, Object?>> all =
      List.unmodifiable([flagEmoji.asObject]);

  static String? _getFlagEmoji(CountryCustomFields root) => root.flagEmoji;

  static CountryCustomFields _setFlagEmoji(
    CountryCustomFields root,
    String? value,
  ) => root.copyWith(flagEmoji: value);
}

/// The reflection-free value descriptor for [CountryCustomFields] (arrrrny/zorphy#1167).
final class _CountryCustomFieldsDescriptor
    implements ZorphyValueDescriptor<CountryCustomFields> {
  const _CountryCustomFieldsDescriptor._();

  static final List<ZorphyDescriptorField<CountryCustomFields, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CountryCustomFields, Object?>(
      'flagEmoji',
      (entity) => entity.flagEmoji,
      (entity, value) => entity.copyWith(flagEmoji: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CountryCustomFields.flagEmojiPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CountryCustomFields.flagEmojiPointer,
  ];

  String get typeName {
    return 'CountryCustomFields';
  }

  List<ZorphyDescriptorField<CountryCustomFields, Object?>> get fields {
    return [
      ZorphyDescriptorField<CountryCustomFields, Object?>(
        'flagEmoji',
        (entity) => entity.flagEmoji,
        (entity, value) => entity.copyWith(flagEmoji: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(CountryCustomFields entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CountryCustomFields> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CountryCustomFields.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CountryCustomFields, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CountryCustomFields, Object?>?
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
