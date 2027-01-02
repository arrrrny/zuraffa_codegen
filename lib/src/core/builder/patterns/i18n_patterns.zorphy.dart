// dart format width=80
part of 'i18n_patterns.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class IcuPlural implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const IcuPlural({required this.cases});

  IcuPlural.fromTrusted({required Map<String, String> cases})
    : cases = Map<String, String>.unmodifiable(cases);

  final Map<String, String> cases;

  static const IcuPluralLenses lenses = IcuPluralLenses();

  static const ZorphyValueDescriptor<IcuPlural> descriptor =
      _IcuPluralDescriptor._();

  static const String casesPointer = '/cases';

  IcuPluralCopyWith get copyWith => _IcuPluralCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IcuPlural &&
        ZorphyCollections.equals(this.cases, other.cases);
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(cases)]);

  @override
  String toString() => 'IcuPlural(cases: ${cases})';

  static ZorphyBoundaryResult<IcuPlural> fromWire(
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
      return BoundaryErr<IcuPlural>(
        targetType: 'IcuPlural',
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
        if (!<String>{'cases'}.contains(key)) {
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
    final Object? raw_cases = rawMap['cases'];
    Map<String, String>? _cases;
    final map_cases = _boundaryObject(raw_cases, casesPointer, violations);
    if (map_cases != null) {
      final decoded_cases = <String, String>{};
      for (final entry in map_cases.entries) {
        final path_cases =
            casesPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
        final element_cases = _boundaryAs<String>(
          map_cases[entry.key],
          path_cases,
          violations,
        );
        if (element_cases != null) {
          decoded_cases[entry.key] = element_cases;
        }
      }
      _cases = decoded_cases;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<IcuPlural>(
        targetType: 'IcuPlural',
        violations: violations,
      );
    }
    return BoundaryOk<IcuPlural>(IcuPlural.fromTrusted(cases: _cases!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IcuPlural',
      );
    }
    final map = <String, Object?>{};
    map['cases'] = this.cases;
    return map;
  }

  static ZorphyBoundaryResult<IcuPlural> fromJson(Map<String, dynamic> json) {
    return IcuPlural.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IcuPlural].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IcuPlural, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      casesPointer => ZorphyLens<IcuPlural, Object?>(
        path: casesPointer,
        get: (root) => root.cases,
        set: (root, value) =>
            root.copyWith(cases: value as Map<String, String>),
      ),
      _ => null,
    };
  }
}

abstract interface class IcuPluralCopyWith {
  IcuPlural call({Map<String, String>? cases});
}

final class _IcuPluralCopyWith implements IcuPluralCopyWith {
  const _IcuPluralCopyWith(this._value);

  final IcuPlural _value;

  @override
  IcuPlural call({Object? cases}) {
    _value;
    return IcuPlural.fromTrusted(
      cases: cases == null ? _value.cases : cases as Map<String, String>,
    );
  }
}

class IcuPluralMockData {
  IcuPluralMockData._();

  static IcuPlural single({int seed = 0, int depth = 0}) {
    return IcuPlural.fromTrusted(cases: {'cases-${seed}': 'cases-${seed}'});
  }

  static IcuPlural? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IcuPlural> list({int count = 10}) {
    return List<IcuPlural>.generate(count, (index) => single(seed: index));
  }
}

class IcuPluralWireFixtures {
  IcuPluralWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return IcuPluralMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('cases'));
    maps.add(Map<String, Object?>.of(base)..['cases'] = 'not-a-map');
    return maps;
  }
}

final class IcuGender implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const IcuGender({required this.cases});

  IcuGender.fromTrusted({required Map<String, String> cases})
    : cases = Map<String, String>.unmodifiable(cases);

  final Map<String, String> cases;

  static const IcuGenderLenses lenses = IcuGenderLenses();

  static const ZorphyValueDescriptor<IcuGender> descriptor =
      _IcuGenderDescriptor._();

  static const String casesPointer = '/cases';

  IcuGenderCopyWith get copyWith => _IcuGenderCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IcuGender &&
        ZorphyCollections.equals(this.cases, other.cases);
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(cases)]);

  @override
  String toString() => 'IcuGender(cases: ${cases})';

  static ZorphyBoundaryResult<IcuGender> fromWire(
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
      return BoundaryErr<IcuGender>(
        targetType: 'IcuGender',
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
        if (!<String>{'cases'}.contains(key)) {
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
    final Object? raw_cases = rawMap['cases'];
    Map<String, String>? _cases;
    final map_cases = _boundaryObject(raw_cases, casesPointer, violations);
    if (map_cases != null) {
      final decoded_cases = <String, String>{};
      for (final entry in map_cases.entries) {
        final path_cases =
            casesPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
        final element_cases = _boundaryAs<String>(
          map_cases[entry.key],
          path_cases,
          violations,
        );
        if (element_cases != null) {
          decoded_cases[entry.key] = element_cases;
        }
      }
      _cases = decoded_cases;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<IcuGender>(
        targetType: 'IcuGender',
        violations: violations,
      );
    }
    return BoundaryOk<IcuGender>(IcuGender.fromTrusted(cases: _cases!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IcuGender',
      );
    }
    final map = <String, Object?>{};
    map['cases'] = this.cases;
    return map;
  }

  static ZorphyBoundaryResult<IcuGender> fromJson(Map<String, dynamic> json) {
    return IcuGender.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IcuGender].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IcuGender, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      casesPointer => ZorphyLens<IcuGender, Object?>(
        path: casesPointer,
        get: (root) => root.cases,
        set: (root, value) =>
            root.copyWith(cases: value as Map<String, String>),
      ),
      _ => null,
    };
  }
}

abstract interface class IcuGenderCopyWith {
  IcuGender call({Map<String, String>? cases});
}

final class _IcuGenderCopyWith implements IcuGenderCopyWith {
  const _IcuGenderCopyWith(this._value);

  final IcuGender _value;

  @override
  IcuGender call({Object? cases}) {
    _value;
    return IcuGender.fromTrusted(
      cases: cases == null ? _value.cases : cases as Map<String, String>,
    );
  }
}

class IcuGenderMockData {
  IcuGenderMockData._();

  static IcuGender single({int seed = 0, int depth = 0}) {
    return IcuGender.fromTrusted(cases: {'cases-${seed}': 'cases-${seed}'});
  }

  static IcuGender? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IcuGender> list({int count = 10}) {
    return List<IcuGender>.generate(count, (index) => single(seed: index));
  }
}

class IcuGenderWireFixtures {
  IcuGenderWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return IcuGenderMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('cases'));
    maps.add(Map<String, Object?>.of(base)..['cases'] = 'not-a-map');
    return maps;
  }
}

final class I18nMessage implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const I18nMessage({required this.key, this.value, this.plural, this.gender});

  const I18nMessage.fromTrusted({
    required this.key,
    this.value,
    this.plural,
    this.gender,
  });

  final String key;

  final String? value;

  final IcuPlural? plural;

  final IcuGender? gender;

  static const I18nMessageLenses lenses = I18nMessageLenses();

  static const ZorphyValueDescriptor<I18nMessage> descriptor =
      _I18nMessageDescriptor._();

  static const String keyPointer = '/key';

  static const String valuePointer = '/value';

  static const String pluralPointer = '/plural';

  static const String genderPointer = '/gender';

  I18nMessageCopyWith get copyWith => _I18nMessageCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is I18nMessage &&
        this.key == other.key &&
        this.value == other.value &&
        this.plural == other.plural &&
        this.gender == other.gender;
  }

  @override
  int get hashCode => Object.hashAll([key, value, plural, gender]);

  @override
  String toString() =>
      'I18nMessage(key: ${key}, value: ${value}, plural: ${plural}, gender: ${gender})';

  static ZorphyBoundaryResult<I18nMessage> fromWire(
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
      return BoundaryErr<I18nMessage>(
        targetType: 'I18nMessage',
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
        if (!<String>{'key', 'value', 'plural', 'gender'}.contains(key)) {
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
    final Object? raw_key = rawMap['key'];
    final String? _key = _boundaryAs<String>(raw_key, keyPointer, violations);
    final Object? raw_value = rawMap['value'];
    String? _value;
    if (raw_value != null) {
      _value = _boundaryAs<String>(raw_value, valuePointer, violations);
    }
    final Object? raw_plural = rawMap['plural'];
    IcuPlural? _plural;
    if (raw_plural != null) {
      final map_plural = _boundaryObject(raw_plural, pluralPointer, violations);
      if (map_plural != null) {
        IcuPlural.fromWire(
          map_plural,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _plural = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, pluralPointer),
          ),
        );
      }
    }
    final Object? raw_gender = rawMap['gender'];
    IcuGender? _gender;
    if (raw_gender != null) {
      final map_gender = _boundaryObject(raw_gender, genderPointer, violations);
      if (map_gender != null) {
        IcuGender.fromWire(
          map_gender,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _gender = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, genderPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<I18nMessage>(
        targetType: 'I18nMessage',
        violations: violations,
      );
    }
    return BoundaryOk<I18nMessage>(
      I18nMessage.fromTrusted(
        key: _key!,
        value: _value,
        plural: _plural,
        gender: _gender,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding I18nMessage',
      );
    }
    final map = <String, Object?>{};
    map['key'] = this.key;
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _plural = this.plural;
    if (_plural != null) {
      map['plural'] = _plural.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _gender = this.gender;
    if (_gender != null) {
      map['gender'] = _gender.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<I18nMessage> fromJson(Map<String, dynamic> json) {
    return I18nMessage.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [I18nMessage].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<I18nMessage, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/plural/')) {
        final nested = IcuPlural.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<I18nMessage, Object?>(
          path: pluralPointer + nested.path,
          get: (root) {
            final plural = root.plural;
            return plural == null ? null : nested.get(plural);
          },
          set: (root, value) {
            final plural = root.plural;
            if (plural == null) return root;
            if (value == null) return root;
            return root.copyWith(plural: nested.set(plural, value));
          },
        );
      }
      if (pointer.startsWith('/gender/')) {
        final nested = IcuGender.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<I18nMessage, Object?>(
          path: genderPointer + nested.path,
          get: (root) {
            final gender = root.gender;
            return gender == null ? null : nested.get(gender);
          },
          set: (root, value) {
            final gender = root.gender;
            if (gender == null) return root;
            if (value == null) return root;
            return root.copyWith(gender: nested.set(gender, value));
          },
        );
      }
    }
    return switch (pointer) {
      keyPointer => ZorphyLens<I18nMessage, Object?>(
        path: keyPointer,
        get: (root) => root.key,
        set: (root, value) => root.copyWith(key: value as String),
      ),
      valuePointer => ZorphyLens<I18nMessage, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String?),
      ),
      pluralPointer => ZorphyLens<I18nMessage, Object?>(
        path: pluralPointer,
        get: (root) => root.plural,
        set: (root, value) => root.copyWith(plural: value as IcuPlural?),
      ),
      genderPointer => ZorphyLens<I18nMessage, Object?>(
        path: genderPointer,
        get: (root) => root.gender,
        set: (root, value) => root.copyWith(gender: value as IcuGender?),
      ),
      _ => null,
    };
  }
}

abstract interface class I18nMessageCopyWith {
  I18nMessage call({
    String? key,
    Object? value = _sentinel,
    Object? plural = _sentinel,
    Object? gender = _sentinel,
  });
}

final class _I18nMessageCopyWith implements I18nMessageCopyWith {
  const _I18nMessageCopyWith(this._value);

  final I18nMessage _value;

  @override
  I18nMessage call({
    Object? key,
    Object? value = _sentinel,
    Object? plural = _sentinel,
    Object? gender = _sentinel,
  }) {
    _value;
    return I18nMessage.fromTrusted(
      key: key == null ? _value.key : key as String,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as String?,
      plural: _zorphyCopyWithIdentical(plural, _sentinel)
          ? _value.plural
          : plural as IcuPlural?,
      gender: _zorphyCopyWithIdentical(gender, _sentinel)
          ? _value.gender
          : gender as IcuGender?,
    );
  }
}

class I18nMessageMockData {
  I18nMessageMockData._();

  static I18nMessage single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'I18nMessageMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return I18nMessage.fromTrusted(
      key: 'key-${seed}',
      value: 'value-${seed}',
      plural: IcuPluralMockData.maybeSingle(seed: seed, depth: depth + 1),
      gender: IcuGenderMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static I18nMessage? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<I18nMessage> list({int count = 10}) {
    return List<I18nMessage>.generate(count, (index) => single(seed: index));
  }
}

class I18nMessageWireFixtures {
  I18nMessageWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return I18nMessageMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('key'));
    maps.add(Map<String, Object?>.of(base)..['key'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['value'] = 12345);
    return maps;
  }
}

final class I18nSpec implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const I18nSpec({
    required this.className,
    required this.defaultLocale,
    this.messages = const [],
  });

  I18nSpec.fromTrusted({
    required this.className,
    required this.defaultLocale,
    List<I18nMessage> messages = const [],
  }) : messages = List<I18nMessage>.unmodifiable(messages);

  final String className;

  final String defaultLocale;

  final List<I18nMessage> messages;

  static const I18nSpecLenses lenses = I18nSpecLenses();

  static const ZorphyValueDescriptor<I18nSpec> descriptor =
      _I18nSpecDescriptor._();

  static const String classNamePointer = '/className';

  static const String defaultLocalePointer = '/defaultLocale';

  static const String messagesPointer = '/messages';

  I18nSpecCopyWith get copyWith => _I18nSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is I18nSpec &&
        this.className == other.className &&
        this.defaultLocale == other.defaultLocale &&
        ZorphyCollections.equals(this.messages, other.messages);
  }

  @override
  int get hashCode => Object.hashAll([
    className,
    defaultLocale,
    ZorphyCollections.hash(messages),
  ]);

  @override
  String toString() =>
      'I18nSpec(className: ${className}, defaultLocale: ${defaultLocale}, messages: ${messages})';

  static ZorphyBoundaryResult<I18nSpec> fromWire(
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
      return BoundaryErr<I18nSpec>(
        targetType: 'I18nSpec',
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
        if (!<String>{'className', 'defaultLocale', 'messages'}.contains(key)) {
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
    final Object? raw_className = rawMap['className'];
    final String? _className = _boundaryAs<String>(
      raw_className,
      classNamePointer,
      violations,
    );
    final Object? raw_defaultLocale = rawMap['defaultLocale'];
    final String? _defaultLocale = _boundaryAs<String>(
      raw_defaultLocale,
      defaultLocalePointer,
      violations,
    );
    final Object? raw_messages = rawMap['messages'];
    List<I18nMessage>? _messages;
    if (rawMap.containsKey('messages')) {
      final list_messages = _boundaryList(
        raw_messages,
        messagesPointer,
        violations,
      );
      if (list_messages != null) {
        final decoded_messages = <I18nMessage>[];
        for (var i = 0; i < list_messages.length; i++) {
          final path_messages = messagesPointer + '[$i]';
          final element_messages = _boundaryObject(
            list_messages[i],
            path_messages,
            violations,
          );
          if (element_messages != null) {
            I18nMessage.fromWire(
              element_messages,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_messages.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_messages),
              ),
            );
          }
        }
        _messages = decoded_messages;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<I18nSpec>(
        targetType: 'I18nSpec',
        violations: violations,
      );
    }
    return BoundaryOk<I18nSpec>(
      I18nSpec.fromTrusted(
        className: _className!,
        defaultLocale: _defaultLocale!,
        messages: rawMap.containsKey('messages')
            ? _messages!
            : _zorphyDefault_messages(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding I18nSpec',
      );
    }
    final map = <String, Object?>{};
    map['className'] = this.className;
    map['defaultLocale'] = this.defaultLocale;
    map['messages'] = this.messages
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static List<I18nMessage> _zorphyDefault_messages() {
    return const [];
  }

  static ZorphyBoundaryResult<I18nSpec> fromJson(Map<String, dynamic> json) {
    return I18nSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [I18nSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<I18nSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      classNamePointer => ZorphyLens<I18nSpec, Object?>(
        path: classNamePointer,
        get: (root) => root.className,
        set: (root, value) => root.copyWith(className: value as String),
      ),
      defaultLocalePointer => ZorphyLens<I18nSpec, Object?>(
        path: defaultLocalePointer,
        get: (root) => root.defaultLocale,
        set: (root, value) => root.copyWith(defaultLocale: value as String),
      ),
      messagesPointer => ZorphyLens<I18nSpec, Object?>(
        path: messagesPointer,
        get: (root) => root.messages,
        set: (root, value) =>
            root.copyWith(messages: value as List<I18nMessage>),
      ),
      _ => null,
    };
  }
}

abstract interface class I18nSpecCopyWith {
  I18nSpec call({
    String? className,
    String? defaultLocale,
    List<I18nMessage>? messages,
  });
}

final class _I18nSpecCopyWith implements I18nSpecCopyWith {
  const _I18nSpecCopyWith(this._value);

  final I18nSpec _value;

  @override
  I18nSpec call({Object? className, Object? defaultLocale, Object? messages}) {
    _value;
    return I18nSpec.fromTrusted(
      className: className == null ? _value.className : className as String,
      defaultLocale: defaultLocale == null
          ? _value.defaultLocale
          : defaultLocale as String,
      messages: messages == null
          ? _value.messages
          : messages as List<I18nMessage>,
    );
  }
}

class I18nSpecMockData {
  I18nSpecMockData._();

  static I18nSpec single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'I18nSpecMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return I18nSpec.fromTrusted(
      className: 'classname-${seed}',
      defaultLocale: 'defaultlocale-${seed}',
      messages: [
        ?I18nMessageMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static I18nSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<I18nSpec> list({int count = 10}) {
    return List<I18nSpec>.generate(count, (index) => single(seed: index));
  }
}

class I18nSpecWireFixtures {
  I18nSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return I18nSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('className'));
    maps.add(Map<String, Object?>.of(base)..['className'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('defaultLocale'));
    maps.add(Map<String, Object?>.of(base)..['defaultLocale'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['messages'] = 'not-a-list');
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

/// Typed lenses over [IcuPlural] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IcuPlural.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IcuPluralLenses {
  const IcuPluralLenses();

  ZorphyLens<IcuPlural, Map<String, String>> get cases =>
      const ZorphyLens<IcuPlural, Map<String, String>>(
        path: IcuPlural.casesPointer,
        get: _getCases,
        set: _setCases,
      );

  static Map<String, String> _getCases(IcuPlural root) => root.cases;

  static IcuPlural _setCases(IcuPlural root, Map<String, String> value) =>
      root.copyWith(cases: value);
}

/// Typed lenses over [IcuGender] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IcuGender.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IcuGenderLenses {
  const IcuGenderLenses();

  ZorphyLens<IcuGender, Map<String, String>> get cases =>
      const ZorphyLens<IcuGender, Map<String, String>>(
        path: IcuGender.casesPointer,
        get: _getCases,
        set: _setCases,
      );

  static Map<String, String> _getCases(IcuGender root) => root.cases;

  static IcuGender _setCases(IcuGender root, Map<String, String> value) =>
      root.copyWith(cases: value);
}

/// Typed lenses over [I18nMessage] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `I18nMessage.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class I18nMessageLenses {
  const I18nMessageLenses();

  ZorphyLens<I18nMessage, String> get key =>
      const ZorphyLens<I18nMessage, String>(
        path: I18nMessage.keyPointer,
        get: _getKey,
        set: _setKey,
      );

  static String _getKey(I18nMessage root) => root.key;

  static I18nMessage _setKey(I18nMessage root, String value) =>
      root.copyWith(key: value);

  ZorphyLens<I18nMessage, String?> get value =>
      const ZorphyLens<I18nMessage, String?>(
        path: I18nMessage.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String? _getValue(I18nMessage root) => root.value;

  static I18nMessage _setValue(I18nMessage root, String? value) =>
      root.copyWith(value: value);

  ZorphyLens<I18nMessage, IcuPlural?> get plural =>
      const ZorphyLens<I18nMessage, IcuPlural?>(
        path: I18nMessage.pluralPointer,
        get: _getPlural,
        set: _setPlural,
      );

  static IcuPlural? _getPlural(I18nMessage root) => root.plural;

  static I18nMessage _setPlural(I18nMessage root, IcuPlural? value) =>
      root.copyWith(plural: value);

  ZorphyLens<I18nMessage, IcuGender?> get gender =>
      const ZorphyLens<I18nMessage, IcuGender?>(
        path: I18nMessage.genderPointer,
        get: _getGender,
        set: _setGender,
      );

  static IcuGender? _getGender(I18nMessage root) => root.gender;

  static I18nMessage _setGender(I18nMessage root, IcuGender? value) =>
      root.copyWith(gender: value);
}

/// Typed lenses over [I18nSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `I18nSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class I18nSpecLenses {
  const I18nSpecLenses();

  ZorphyLens<I18nSpec, String> get className =>
      const ZorphyLens<I18nSpec, String>(
        path: I18nSpec.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static String _getClassName(I18nSpec root) => root.className;

  static I18nSpec _setClassName(I18nSpec root, String value) =>
      root.copyWith(className: value);

  ZorphyLens<I18nSpec, String> get defaultLocale =>
      const ZorphyLens<I18nSpec, String>(
        path: I18nSpec.defaultLocalePointer,
        get: _getDefaultLocale,
        set: _setDefaultLocale,
      );

  static String _getDefaultLocale(I18nSpec root) => root.defaultLocale;

  static I18nSpec _setDefaultLocale(I18nSpec root, String value) =>
      root.copyWith(defaultLocale: value);

  ZorphyLens<I18nSpec, List<I18nMessage>> get messages =>
      const ZorphyLens<I18nSpec, List<I18nMessage>>(
        path: I18nSpec.messagesPointer,
        get: _getMessages,
        set: _setMessages,
      );

  static List<I18nMessage> _getMessages(I18nSpec root) => root.messages;

  static I18nSpec _setMessages(I18nSpec root, List<I18nMessage> value) =>
      root.copyWith(messages: value);
}

/// Typed field descriptors over [IcuPlural] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IcuPluralFields.all`.
abstract final class IcuPluralFields {
  static const ZorphyField<IcuPlural, Map<String, String>> cases =
      ZorphyField<IcuPlural, Map<String, String>>(
        name: 'cases',
        jsonKey: 'cases',
        pointer: IcuPlural.casesPointer,
        get: _getCases,
        set: _setCases,
      );

  static final List<ZorphyField<IcuPlural, Object?>> all = List.unmodifiable([
    cases.asObject,
  ]);

  static Map<String, String> _getCases(IcuPlural root) => root.cases;

  static IcuPlural _setCases(IcuPlural root, Map<String, String> value) =>
      root.copyWith(cases: value);
}

/// Typed field descriptors over [IcuGender] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IcuGenderFields.all`.
abstract final class IcuGenderFields {
  static const ZorphyField<IcuGender, Map<String, String>> cases =
      ZorphyField<IcuGender, Map<String, String>>(
        name: 'cases',
        jsonKey: 'cases',
        pointer: IcuGender.casesPointer,
        get: _getCases,
        set: _setCases,
      );

  static final List<ZorphyField<IcuGender, Object?>> all = List.unmodifiable([
    cases.asObject,
  ]);

  static Map<String, String> _getCases(IcuGender root) => root.cases;

  static IcuGender _setCases(IcuGender root, Map<String, String> value) =>
      root.copyWith(cases: value);
}

/// Typed field descriptors over [I18nMessage] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `I18nMessageFields.all`.
abstract final class I18nMessageFields {
  static const ZorphyField<I18nMessage, String> key =
      ZorphyField<I18nMessage, String>(
        name: 'key',
        jsonKey: 'key',
        pointer: I18nMessage.keyPointer,
        get: _getKey,
        set: _setKey,
      );

  static const ZorphyField<I18nMessage, String?> value =
      ZorphyField<I18nMessage, String?>(
        name: 'value',
        jsonKey: 'value',
        pointer: I18nMessage.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<I18nMessage, IcuPlural?> plural =
      ZorphyField<I18nMessage, IcuPlural?>(
        name: 'plural',
        jsonKey: 'plural',
        pointer: I18nMessage.pluralPointer,
        get: _getPlural,
        set: _setPlural,
      );

  static const ZorphyField<I18nMessage, IcuGender?> gender =
      ZorphyField<I18nMessage, IcuGender?>(
        name: 'gender',
        jsonKey: 'gender',
        pointer: I18nMessage.genderPointer,
        get: _getGender,
        set: _setGender,
      );

  static final List<ZorphyField<I18nMessage, Object?>> all = List.unmodifiable([
    key.asObject,
    value.asObject,
    plural.asObject,
    gender.asObject,
  ]);

  static String _getKey(I18nMessage root) => root.key;

  static I18nMessage _setKey(I18nMessage root, String value) =>
      root.copyWith(key: value);

  static String? _getValue(I18nMessage root) => root.value;

  static I18nMessage _setValue(I18nMessage root, String? value) =>
      root.copyWith(value: value);

  static IcuPlural? _getPlural(I18nMessage root) => root.plural;

  static I18nMessage _setPlural(I18nMessage root, IcuPlural? value) =>
      root.copyWith(plural: value);

  static IcuGender? _getGender(I18nMessage root) => root.gender;

  static I18nMessage _setGender(I18nMessage root, IcuGender? value) =>
      root.copyWith(gender: value);
}

/// Typed field descriptors over [I18nSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `I18nSpecFields.all`.
abstract final class I18nSpecFields {
  static const ZorphyField<I18nSpec, String> className =
      ZorphyField<I18nSpec, String>(
        name: 'className',
        jsonKey: 'className',
        pointer: I18nSpec.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static const ZorphyField<I18nSpec, String> defaultLocale =
      ZorphyField<I18nSpec, String>(
        name: 'defaultLocale',
        jsonKey: 'defaultLocale',
        pointer: I18nSpec.defaultLocalePointer,
        get: _getDefaultLocale,
        set: _setDefaultLocale,
      );

  static const ZorphyField<I18nSpec, List<I18nMessage>> messages =
      ZorphyField<I18nSpec, List<I18nMessage>>(
        name: 'messages',
        jsonKey: 'messages',
        pointer: I18nSpec.messagesPointer,
        get: _getMessages,
        set: _setMessages,
      );

  static final List<ZorphyField<I18nSpec, Object?>> all = List.unmodifiable([
    className.asObject,
    defaultLocale.asObject,
    messages.asObject,
  ]);

  static String _getClassName(I18nSpec root) => root.className;

  static I18nSpec _setClassName(I18nSpec root, String value) =>
      root.copyWith(className: value);

  static String _getDefaultLocale(I18nSpec root) => root.defaultLocale;

  static I18nSpec _setDefaultLocale(I18nSpec root, String value) =>
      root.copyWith(defaultLocale: value);

  static List<I18nMessage> _getMessages(I18nSpec root) => root.messages;

  static I18nSpec _setMessages(I18nSpec root, List<I18nMessage> value) =>
      root.copyWith(messages: value);
}

/// The reflection-free value descriptor for [IcuPlural] (arrrrny/zorphy#1167).
final class _IcuPluralDescriptor implements ZorphyValueDescriptor<IcuPlural> {
  const _IcuPluralDescriptor._();

  static final List<ZorphyDescriptorField<IcuPlural, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<IcuPlural, Object?>(
      'cases',
      (entity) => entity.cases,
      (entity, value) => entity.copyWith(cases: value as Map<String, String>),
    )),
  ];

  static final List<String> _descriptorPointers = [IcuPlural.casesPointer];

  static final List<String> _descriptorWirePointers = [IcuPlural.casesPointer];

  String get typeName {
    return 'IcuPlural';
  }

  List<ZorphyDescriptorField<IcuPlural, Object?>> get fields {
    return [
      ZorphyDescriptorField<IcuPlural, Object?>(
        'cases',
        (entity) => entity.cases,
        (entity, value) => entity.copyWith(cases: value as Map<String, String>),
      ),
    ];
  }

  Map<String, Object?> toWire(IcuPlural entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<IcuPlural> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return IcuPlural.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<IcuPlural, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<IcuPlural, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [IcuGender] (arrrrny/zorphy#1167).
final class _IcuGenderDescriptor implements ZorphyValueDescriptor<IcuGender> {
  const _IcuGenderDescriptor._();

  static final List<ZorphyDescriptorField<IcuGender, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<IcuGender, Object?>(
      'cases',
      (entity) => entity.cases,
      (entity, value) => entity.copyWith(cases: value as Map<String, String>),
    )),
  ];

  static final List<String> _descriptorPointers = [IcuGender.casesPointer];

  static final List<String> _descriptorWirePointers = [IcuGender.casesPointer];

  String get typeName {
    return 'IcuGender';
  }

  List<ZorphyDescriptorField<IcuGender, Object?>> get fields {
    return [
      ZorphyDescriptorField<IcuGender, Object?>(
        'cases',
        (entity) => entity.cases,
        (entity, value) => entity.copyWith(cases: value as Map<String, String>),
      ),
    ];
  }

  Map<String, Object?> toWire(IcuGender entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<IcuGender> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return IcuGender.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<IcuGender, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<IcuGender, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [I18nMessage] (arrrrny/zorphy#1167).
final class _I18nMessageDescriptor
    implements ZorphyValueDescriptor<I18nMessage> {
  const _I18nMessageDescriptor._();

  static final List<ZorphyDescriptorField<I18nMessage, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<I18nMessage, Object?>(
      'key',
      (entity) => entity.key,
      (entity, value) => entity.copyWith(key: value as String),
    )),
    (ZorphyDescriptorField<I18nMessage, Object?>(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String?),
    )),
    (ZorphyDescriptorField<I18nMessage, Object?>(
      'plural',
      (entity) => entity.plural,
      (entity, value) => entity.copyWith(plural: value as IcuPlural?),
    )),
    (ZorphyDescriptorField<I18nMessage, Object?>(
      'gender',
      (entity) => entity.gender,
      (entity, value) => entity.copyWith(gender: value as IcuGender?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    I18nMessage.keyPointer,
    I18nMessage.valuePointer,
    I18nMessage.pluralPointer,
    I18nMessage.genderPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    I18nMessage.keyPointer,
    I18nMessage.valuePointer,
    I18nMessage.pluralPointer,
    I18nMessage.genderPointer,
  ];

  String get typeName {
    return 'I18nMessage';
  }

  List<ZorphyDescriptorField<I18nMessage, Object?>> get fields {
    return [
      ZorphyDescriptorField<I18nMessage, Object?>(
        'key',
        (entity) => entity.key,
        (entity, value) => entity.copyWith(key: value as String),
      ),
      ZorphyDescriptorField<I18nMessage, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String?),
      ),
      ZorphyDescriptorField<I18nMessage, Object?>(
        'plural',
        (entity) => entity.plural,
        (entity, value) => entity.copyWith(plural: value as IcuPlural?),
      ),
      ZorphyDescriptorField<I18nMessage, Object?>(
        'gender',
        (entity) => entity.gender,
        (entity, value) => entity.copyWith(gender: value as IcuGender?),
      ),
    ];
  }

  Map<String, Object?> toWire(I18nMessage entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<I18nMessage> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return I18nMessage.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<I18nMessage, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<I18nMessage, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [I18nSpec] (arrrrny/zorphy#1167).
final class _I18nSpecDescriptor implements ZorphyValueDescriptor<I18nSpec> {
  const _I18nSpecDescriptor._();

  static final List<ZorphyDescriptorField<I18nSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<I18nSpec, Object?>(
      'className',
      (entity) => entity.className,
      (entity, value) => entity.copyWith(className: value as String),
    )),
    (ZorphyDescriptorField<I18nSpec, Object?>(
      'defaultLocale',
      (entity) => entity.defaultLocale,
      (entity, value) => entity.copyWith(defaultLocale: value as String),
    )),
    (ZorphyDescriptorField<I18nSpec, Object?>(
      'messages',
      (entity) => entity.messages,
      (entity, value) => entity.copyWith(messages: value as List<I18nMessage>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    I18nSpec.classNamePointer,
    I18nSpec.defaultLocalePointer,
    I18nSpec.messagesPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    I18nSpec.classNamePointer,
    I18nSpec.defaultLocalePointer,
    I18nSpec.messagesPointer,
  ];

  String get typeName {
    return 'I18nSpec';
  }

  List<ZorphyDescriptorField<I18nSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<I18nSpec, Object?>(
        'className',
        (entity) => entity.className,
        (entity, value) => entity.copyWith(className: value as String),
      ),
      ZorphyDescriptorField<I18nSpec, Object?>(
        'defaultLocale',
        (entity) => entity.defaultLocale,
        (entity, value) => entity.copyWith(defaultLocale: value as String),
      ),
      ZorphyDescriptorField<I18nSpec, Object?>(
        'messages',
        (entity) => entity.messages,
        (entity, value) =>
            entity.copyWith(messages: value as List<I18nMessage>),
      ),
    ];
  }

  Map<String, Object?> toWire(I18nSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<I18nSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return I18nSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<I18nSpec, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<I18nSpec, Object?>? _descriptorByPointer(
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
