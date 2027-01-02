// dart format width=80
part of 'localized_string.dart';

// ignore_for_file: type=lint
final class LocalizedString
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const LocalizedString.fromTrusted({
    required this.languageCode,
    required this.value,
  });

  final LanguageCode languageCode;

  final String value;

  static const LocalizedStringLenses lenses = LocalizedStringLenses();

  static const ZorphyValueDescriptor<LocalizedString> descriptor =
      _LocalizedStringDescriptor._();

  static const String languageCodePointer = '/languageCode';

  static const String valuePointer = '/value';

  LocalizedStringCopyWith get copyWith => _LocalizedStringCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocalizedString &&
        this.languageCode == other.languageCode &&
        this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([languageCode, value]);

  @override
  String toString() =>
      'LocalizedString(languageCode: ${languageCode}, value: ${value})';

  static ZorphyBoundaryResult<LocalizedString> fromWire(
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
      return BoundaryErr<LocalizedString>(
        targetType: 'LocalizedString',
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
        if (!<String>{'languageCode', 'value'}.contains(key)) {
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
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<LocalizedString>(
        targetType: 'LocalizedString',
        violations: violations,
      );
    }
    return BoundaryOk<LocalizedString>(
      LocalizedString.fromTrusted(languageCode: _languageCode!, value: _value!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LocalizedString',
      );
    }
    final map = <String, Object?>{};
    map['languageCode'] = this.languageCode.toWire();
    map['value'] = this.value;
    return map;
  }

  static ZorphyBoundaryResult<LocalizedString> fromJson(
    Map<String, dynamic> json,
  ) {
    return LocalizedString.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LocalizedString].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LocalizedString, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      languageCodePointer => ZorphyLens<LocalizedString, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      valuePointer => ZorphyLens<LocalizedString, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class LocalizedStringCopyWith {
  LocalizedString call({LanguageCode? languageCode, String? value});
}

final class _LocalizedStringCopyWith implements LocalizedStringCopyWith {
  const _LocalizedStringCopyWith(this._value);

  final LocalizedString _value;

  @override
  LocalizedString call({Object? languageCode, Object? value}) {
    _value;
    return LocalizedString.fromTrusted(
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      value: value == null ? _value.value : value as String,
    );
  }
}

class LocalizedStringMockData {
  LocalizedStringMockData._();

  static LocalizedString single({int seed = 0, int depth = 0}) {
    return LocalizedString.fromTrusted(
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      value: 'value-${seed}',
    );
  }

  static LocalizedString? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LocalizedString> list({int count = 10}) {
    return List<LocalizedString>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class LocalizedStringWireFixtures {
  LocalizedStringWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return LocalizedStringMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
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

/// Typed lenses over [LocalizedString] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LocalizedString.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LocalizedStringLenses {
  const LocalizedStringLenses();

  ZorphyLens<LocalizedString, LanguageCode> get languageCode =>
      const ZorphyLens<LocalizedString, LanguageCode>(
        path: LocalizedString.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(LocalizedString root) =>
      root.languageCode;

  static LocalizedString _setLanguageCode(
    LocalizedString root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<LocalizedString, String> get value =>
      const ZorphyLens<LocalizedString, String>(
        path: LocalizedString.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(LocalizedString root) => root.value;

  static LocalizedString _setValue(LocalizedString root, String value) =>
      root.copyWith(value: value);
}

/// Typed field descriptors over [LocalizedString] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LocalizedStringFields.all`.
abstract final class LocalizedStringFields {
  static const ZorphyField<LocalizedString, LanguageCode> languageCode =
      ZorphyField<LocalizedString, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: LocalizedString.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<LocalizedString, String> value =
      ZorphyField<LocalizedString, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: LocalizedString.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static final List<ZorphyField<LocalizedString, Object?>> all =
      List.unmodifiable([languageCode.asObject, value.asObject]);

  static LanguageCode _getLanguageCode(LocalizedString root) =>
      root.languageCode;

  static LocalizedString _setLanguageCode(
    LocalizedString root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getValue(LocalizedString root) => root.value;

  static LocalizedString _setValue(LocalizedString root, String value) =>
      root.copyWith(value: value);
}

/// The reflection-free value descriptor for [LocalizedString] (arrrrny/zorphy#1167).
final class _LocalizedStringDescriptor
    implements ZorphyValueDescriptor<LocalizedString> {
  const _LocalizedStringDescriptor._();

  static final List<ZorphyDescriptorField<LocalizedString, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<LocalizedString, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<LocalizedString, Object?>(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    LocalizedString.languageCodePointer,
    LocalizedString.valuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    LocalizedString.languageCodePointer,
    LocalizedString.valuePointer,
  ];

  String get typeName {
    return 'LocalizedString';
  }

  List<ZorphyDescriptorField<LocalizedString, Object?>> get fields {
    return [
      ZorphyDescriptorField<LocalizedString, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<LocalizedString, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(LocalizedString entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<LocalizedString> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return LocalizedString.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<LocalizedString, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<LocalizedString, Object?>? _descriptorByPointer(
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
