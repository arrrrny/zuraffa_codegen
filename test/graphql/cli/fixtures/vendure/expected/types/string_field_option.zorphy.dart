// dart format width=80
part of 'string_field_option.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class StringFieldOption
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  StringFieldOption.fromTrusted({
    List<LocalizedString>? label,
    required this.value,
  }) : label = label == null ? null : List<LocalizedString>.unmodifiable(label);

  final List<LocalizedString>? label;

  final String value;

  static const StringFieldOptionLenses lenses = StringFieldOptionLenses();

  static const ZorphyValueDescriptor<StringFieldOption> descriptor =
      _StringFieldOptionDescriptor._();

  static const String labelPointer = '/label';

  static const String valuePointer = '/value';

  StringFieldOptionCopyWith get copyWith => _StringFieldOptionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StringFieldOption &&
        ZorphyCollections.equals(this.label, other.label) &&
        this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(label), value]);

  @override
  String toString() => 'StringFieldOption(label: ${label}, value: ${value})';

  static ZorphyBoundaryResult<StringFieldOption> fromWire(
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
      return BoundaryErr<StringFieldOption>(
        targetType: 'StringFieldOption',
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
        if (!<String>{'label', 'value'}.contains(key)) {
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
    final Object? raw_label = rawMap['label'];
    List<LocalizedString>? _label;
    if (raw_label != null) {
      final list_label = _boundaryList(raw_label, labelPointer, violations);
      if (list_label != null) {
        final decoded_label = <LocalizedString>[];
        for (var i = 0; i < list_label.length; i++) {
          final path_label = labelPointer + '[$i]';
          final element_label = _boundaryObject(
            list_label[i],
            path_label,
            violations,
          );
          if (element_label != null) {
            LocalizedString.fromWire(
              element_label,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_label.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_label),
              ),
            );
          }
        }
        _label = decoded_label;
      }
    }
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<StringFieldOption>(
        targetType: 'StringFieldOption',
        violations: violations,
      );
    }
    return BoundaryOk<StringFieldOption>(
      StringFieldOption.fromTrusted(label: _label, value: _value!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StringFieldOption',
      );
    }
    final map = <String, Object?>{};
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['value'] = this.value;
    return map;
  }

  static ZorphyBoundaryResult<StringFieldOption> fromJson(
    Map<String, dynamic> json,
  ) {
    return StringFieldOption.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StringFieldOption].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StringFieldOption, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      labelPointer => ZorphyLens<StringFieldOption, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) =>
            root.copyWith(label: value as List<LocalizedString>?),
      ),
      valuePointer => ZorphyLens<StringFieldOption, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class StringFieldOptionCopyWith {
  StringFieldOption call({Object? label = _sentinel, String? value});
}

final class _StringFieldOptionCopyWith implements StringFieldOptionCopyWith {
  const _StringFieldOptionCopyWith(this._value);

  final StringFieldOption _value;

  @override
  StringFieldOption call({Object? label = _sentinel, Object? value}) {
    _value;
    return StringFieldOption.fromTrusted(
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as List<LocalizedString>?,
      value: value == null ? _value.value : value as String,
    );
  }
}

class StringFieldOptionMockData {
  StringFieldOptionMockData._();

  static StringFieldOption single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'StringFieldOptionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return StringFieldOption.fromTrusted(
      label: [
        ?LocalizedStringMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      value: 'value-${seed}',
    );
  }

  static StringFieldOption? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StringFieldOption> list({int count = 10}) {
    return List<StringFieldOption>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class StringFieldOptionWireFixtures {
  StringFieldOptionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StringFieldOptionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['label'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('value'));
    maps.add(Map<String, Object?>.of(base)..['value'] = 12345);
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

/// Typed lenses over [StringFieldOption] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StringFieldOption.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StringFieldOptionLenses {
  const StringFieldOptionLenses();

  ZorphyLens<StringFieldOption, List<LocalizedString>?> get label =>
      const ZorphyLens<StringFieldOption, List<LocalizedString>?>(
        path: StringFieldOption.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static List<LocalizedString>? _getLabel(StringFieldOption root) => root.label;

  static StringFieldOption _setLabel(
    StringFieldOption root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  ZorphyLens<StringFieldOption, String> get value =>
      const ZorphyLens<StringFieldOption, String>(
        path: StringFieldOption.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(StringFieldOption root) => root.value;

  static StringFieldOption _setValue(StringFieldOption root, String value) =>
      root.copyWith(value: value);
}

/// Typed field descriptors over [StringFieldOption] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StringFieldOptionFields.all`.
abstract final class StringFieldOptionFields {
  static const ZorphyField<StringFieldOption, List<LocalizedString>?> label =
      ZorphyField<StringFieldOption, List<LocalizedString>?>(
        name: 'label',
        jsonKey: 'label',
        pointer: StringFieldOption.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<StringFieldOption, String> value =
      ZorphyField<StringFieldOption, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: StringFieldOption.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static final List<ZorphyField<StringFieldOption, Object?>> all =
      List.unmodifiable([label.asObject, value.asObject]);

  static List<LocalizedString>? _getLabel(StringFieldOption root) => root.label;

  static StringFieldOption _setLabel(
    StringFieldOption root,
    List<LocalizedString>? value,
  ) => root.copyWith(label: value);

  static String _getValue(StringFieldOption root) => root.value;

  static StringFieldOption _setValue(StringFieldOption root, String value) =>
      root.copyWith(value: value);
}

/// The reflection-free value descriptor for [StringFieldOption] (arrrrny/zorphy#1167).
final class _StringFieldOptionDescriptor
    implements ZorphyValueDescriptor<StringFieldOption> {
  const _StringFieldOptionDescriptor._();

  static final List<ZorphyDescriptorField<StringFieldOption, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<StringFieldOption, Object?>(
      'label',
      (entity) => entity.label,
      (entity, value) =>
          entity.copyWith(label: value as List<LocalizedString>?),
    )),
    (ZorphyDescriptorField<StringFieldOption, Object?>(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    StringFieldOption.labelPointer,
    StringFieldOption.valuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    StringFieldOption.labelPointer,
    StringFieldOption.valuePointer,
  ];

  String get typeName {
    return 'StringFieldOption';
  }

  List<ZorphyDescriptorField<StringFieldOption, Object?>> get fields {
    return [
      ZorphyDescriptorField<StringFieldOption, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) =>
            entity.copyWith(label: value as List<LocalizedString>?),
      ),
      ZorphyDescriptorField<StringFieldOption, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(StringFieldOption entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StringFieldOption> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StringFieldOption.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<StringFieldOption, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<StringFieldOption, Object?>?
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
