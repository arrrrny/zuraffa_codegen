// dart format width=80
part of 'custom_field_config.dart';

// ignore_for_file: type=lint
sealed class CustomFieldConfig
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        CustomFieldConfigGraphqlWire {
  const CustomFieldConfig();

  static const ZorphyValueDescriptor<CustomFieldConfig> descriptor =
      _CustomFieldConfigDescriptor._();

  static const String booleanCustomFieldConfigPointer =
      '/booleanCustomFieldConfig';

  static const String dateTimeCustomFieldConfigPointer =
      '/dateTimeCustomFieldConfig';

  static const String floatCustomFieldConfigPointer = '/floatCustomFieldConfig';

  static const String intCustomFieldConfigPointer = '/intCustomFieldConfig';

  static const String localeStringCustomFieldConfigPointer =
      '/localeStringCustomFieldConfig';

  static const String localeTextCustomFieldConfigPointer =
      '/localeTextCustomFieldConfig';

  static const String relationCustomFieldConfigPointer =
      '/relationCustomFieldConfig';

  static const String stringCustomFieldConfigPointer =
      '/stringCustomFieldConfig';

  static const String textCustomFieldConfigPointer = '/textCustomFieldConfig';

  static ZorphyBoundaryResult<CustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'custom_field_config_boolean_custom_field_config':
          return CustomFieldConfigBooleanCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_date_time_custom_field_config':
          return CustomFieldConfigDateTimeCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_float_custom_field_config':
          return CustomFieldConfigFloatCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_int_custom_field_config':
          return CustomFieldConfigIntCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_locale_string_custom_field_config':
          return CustomFieldConfigLocaleStringCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_locale_text_custom_field_config':
          return CustomFieldConfigLocaleTextCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_relation_custom_field_config':
          return CustomFieldConfigRelationCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_string_custom_field_config':
          return CustomFieldConfigStringCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'custom_field_config_text_custom_field_config':
          return CustomFieldConfigTextCustomFieldConfig.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<CustomFieldConfig>>(
            (value) => BoundaryOk<CustomFieldConfig>(value),
            (error) => BoundaryErr<CustomFieldConfig>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<CustomFieldConfig>(
      targetType: 'CustomFieldConfig',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: custom_field_config_boolean_custom_field_config, custom_field_config_date_time_custom_field_config, custom_field_config_float_custom_field_config, custom_field_config_int_custom_field_config, custom_field_config_locale_string_custom_field_config, custom_field_config_locale_text_custom_field_config, custom_field_config_relation_custom_field_config, custom_field_config_string_custom_field_config, custom_field_config_text_custom_field_config)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<CustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfig, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      booleanCustomFieldConfigPointer => ZorphyLens<CustomFieldConfig, Object?>(
        path: booleanCustomFieldConfigPointer,
        get: (root) => switch (root) {
          CustomFieldConfigBooleanCustomFieldConfig _node =>
            _node.booleanCustomFieldConfig,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CustomFieldConfigBooleanCustomFieldConfig _node => _node.copyWith(
            booleanCustomFieldConfig: value as BooleanCustomFieldConfig,
          ),
          _ => root,
        },
      ),
      dateTimeCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfig, Object?>(
          path: dateTimeCustomFieldConfigPointer,
          get: (root) => switch (root) {
            CustomFieldConfigDateTimeCustomFieldConfig _node =>
              _node.dateTimeCustomFieldConfig,
            _ => null,
          },
          set: (root, value) => switch (root) {
            CustomFieldConfigDateTimeCustomFieldConfig _node => _node.copyWith(
              dateTimeCustomFieldConfig: value as DateTimeCustomFieldConfig,
            ),
            _ => root,
          },
        ),
      floatCustomFieldConfigPointer => ZorphyLens<CustomFieldConfig, Object?>(
        path: floatCustomFieldConfigPointer,
        get: (root) => switch (root) {
          CustomFieldConfigFloatCustomFieldConfig _node =>
            _node.floatCustomFieldConfig,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CustomFieldConfigFloatCustomFieldConfig _node => _node.copyWith(
            floatCustomFieldConfig: value as FloatCustomFieldConfig,
          ),
          _ => root,
        },
      ),
      intCustomFieldConfigPointer => ZorphyLens<CustomFieldConfig, Object?>(
        path: intCustomFieldConfigPointer,
        get: (root) => switch (root) {
          CustomFieldConfigIntCustomFieldConfig _node =>
            _node.intCustomFieldConfig,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CustomFieldConfigIntCustomFieldConfig _node => _node.copyWith(
            intCustomFieldConfig: value as IntCustomFieldConfig,
          ),
          _ => root,
        },
      ),
      localeStringCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfig, Object?>(
          path: localeStringCustomFieldConfigPointer,
          get: (root) => switch (root) {
            CustomFieldConfigLocaleStringCustomFieldConfig _node =>
              _node.localeStringCustomFieldConfig,
            _ => null,
          },
          set: (root, value) => switch (root) {
            CustomFieldConfigLocaleStringCustomFieldConfig _node =>
              _node.copyWith(
                localeStringCustomFieldConfig:
                    value as LocaleStringCustomFieldConfig,
              ),
            _ => root,
          },
        ),
      localeTextCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfig, Object?>(
          path: localeTextCustomFieldConfigPointer,
          get: (root) => switch (root) {
            CustomFieldConfigLocaleTextCustomFieldConfig _node =>
              _node.localeTextCustomFieldConfig,
            _ => null,
          },
          set: (root, value) => switch (root) {
            CustomFieldConfigLocaleTextCustomFieldConfig _node =>
              _node.copyWith(
                localeTextCustomFieldConfig:
                    value as LocaleTextCustomFieldConfig,
              ),
            _ => root,
          },
        ),
      relationCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfig, Object?>(
          path: relationCustomFieldConfigPointer,
          get: (root) => switch (root) {
            CustomFieldConfigRelationCustomFieldConfig _node =>
              _node.relationCustomFieldConfig,
            _ => null,
          },
          set: (root, value) => switch (root) {
            CustomFieldConfigRelationCustomFieldConfig _node => _node.copyWith(
              relationCustomFieldConfig: value as RelationCustomFieldConfig,
            ),
            _ => root,
          },
        ),
      stringCustomFieldConfigPointer => ZorphyLens<CustomFieldConfig, Object?>(
        path: stringCustomFieldConfigPointer,
        get: (root) => switch (root) {
          CustomFieldConfigStringCustomFieldConfig _node =>
            _node.stringCustomFieldConfig,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CustomFieldConfigStringCustomFieldConfig _node => _node.copyWith(
            stringCustomFieldConfig: value as StringCustomFieldConfig,
          ),
          _ => root,
        },
      ),
      textCustomFieldConfigPointer => ZorphyLens<CustomFieldConfig, Object?>(
        path: textCustomFieldConfigPointer,
        get: (root) => switch (root) {
          CustomFieldConfigTextCustomFieldConfig _node =>
            _node.textCustomFieldConfig,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CustomFieldConfigTextCustomFieldConfig _node => _node.copyWith(
            textCustomFieldConfig: value as TextCustomFieldConfig,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class CustomFieldConfigBooleanCustomFieldConfig extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigBooleanCustomFieldConfig.fromTrusted({
    required this.booleanCustomFieldConfig,
  });

  final BooleanCustomFieldConfig booleanCustomFieldConfig;

  static const CustomFieldConfigBooleanCustomFieldConfigLenses lenses =
      CustomFieldConfigBooleanCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<CustomFieldConfigBooleanCustomFieldConfig>
  descriptor = _CustomFieldConfigBooleanCustomFieldConfigDescriptor._();

  static const String booleanCustomFieldConfigPointer =
      '/booleanCustomFieldConfig';

  CustomFieldConfigBooleanCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigBooleanCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigBooleanCustomFieldConfig &&
        this.booleanCustomFieldConfig == other.booleanCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([booleanCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigBooleanCustomFieldConfig(booleanCustomFieldConfig: ${booleanCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigBooleanCustomFieldConfig>
  fromWire(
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
      return BoundaryErr<CustomFieldConfigBooleanCustomFieldConfig>(
        targetType: 'CustomFieldConfigBooleanCustomFieldConfig',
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
        if (!<String>{'booleanCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_booleanCustomFieldConfig =
        rawMap['booleanCustomFieldConfig'];
    BooleanCustomFieldConfig? _booleanCustomFieldConfig;
    final map_booleanCustomFieldConfig = _boundaryObject(
      raw_booleanCustomFieldConfig,
      booleanCustomFieldConfigPointer,
      violations,
    );
    if (map_booleanCustomFieldConfig != null) {
      BooleanCustomFieldConfig.fromWire(
        map_booleanCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _booleanCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, booleanCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigBooleanCustomFieldConfig>(
        targetType: 'CustomFieldConfigBooleanCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigBooleanCustomFieldConfig>(
      CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
        booleanCustomFieldConfig: _booleanCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigBooleanCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_boolean_custom_field_config',
    };
    map['booleanCustomFieldConfig'] = this.booleanCustomFieldConfig.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigBooleanCustomFieldConfig>
  fromJson(Map<String, dynamic> json) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigBooleanCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigBooleanCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      booleanCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigBooleanCustomFieldConfig, Object?>(
          path: booleanCustomFieldConfigPointer,
          get: (root) => root.booleanCustomFieldConfig,
          set: (root, value) => root.copyWith(
            booleanCustomFieldConfig: value as BooleanCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigBooleanCustomFieldConfigCopyWith {
  CustomFieldConfigBooleanCustomFieldConfig call({
    BooleanCustomFieldConfig? booleanCustomFieldConfig,
  });
}

final class _CustomFieldConfigBooleanCustomFieldConfigCopyWith
    implements CustomFieldConfigBooleanCustomFieldConfigCopyWith {
  const _CustomFieldConfigBooleanCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigBooleanCustomFieldConfig _value;

  @override
  CustomFieldConfigBooleanCustomFieldConfig call({
    Object? booleanCustomFieldConfig,
  }) {
    _value;
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig == null
          ? _value.booleanCustomFieldConfig
          : booleanCustomFieldConfig as BooleanCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigDateTimeCustomFieldConfig extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted({
    required this.dateTimeCustomFieldConfig,
  });

  final DateTimeCustomFieldConfig dateTimeCustomFieldConfig;

  static const CustomFieldConfigDateTimeCustomFieldConfigLenses lenses =
      CustomFieldConfigDateTimeCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<CustomFieldConfigDateTimeCustomFieldConfig>
  descriptor = _CustomFieldConfigDateTimeCustomFieldConfigDescriptor._();

  static const String dateTimeCustomFieldConfigPointer =
      '/dateTimeCustomFieldConfig';

  CustomFieldConfigDateTimeCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigDateTimeCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigDateTimeCustomFieldConfig &&
        this.dateTimeCustomFieldConfig == other.dateTimeCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([dateTimeCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigDateTimeCustomFieldConfig(dateTimeCustomFieldConfig: ${dateTimeCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigDateTimeCustomFieldConfig>
  fromWire(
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
      return BoundaryErr<CustomFieldConfigDateTimeCustomFieldConfig>(
        targetType: 'CustomFieldConfigDateTimeCustomFieldConfig',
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
        if (!<String>{'dateTimeCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_dateTimeCustomFieldConfig =
        rawMap['dateTimeCustomFieldConfig'];
    DateTimeCustomFieldConfig? _dateTimeCustomFieldConfig;
    final map_dateTimeCustomFieldConfig = _boundaryObject(
      raw_dateTimeCustomFieldConfig,
      dateTimeCustomFieldConfigPointer,
      violations,
    );
    if (map_dateTimeCustomFieldConfig != null) {
      DateTimeCustomFieldConfig.fromWire(
        map_dateTimeCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _dateTimeCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, dateTimeCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigDateTimeCustomFieldConfig>(
        targetType: 'CustomFieldConfigDateTimeCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigDateTimeCustomFieldConfig>(
      CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
        dateTimeCustomFieldConfig: _dateTimeCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigDateTimeCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_date_time_custom_field_config',
    };
    map['dateTimeCustomFieldConfig'] = this.dateTimeCustomFieldConfig.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigDateTimeCustomFieldConfig>
  fromJson(Map<String, dynamic> json) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigDateTimeCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigDateTimeCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      dateTimeCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigDateTimeCustomFieldConfig, Object?>(
          path: dateTimeCustomFieldConfigPointer,
          get: (root) => root.dateTimeCustomFieldConfig,
          set: (root, value) => root.copyWith(
            dateTimeCustomFieldConfig: value as DateTimeCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigDateTimeCustomFieldConfigCopyWith {
  CustomFieldConfigDateTimeCustomFieldConfig call({
    DateTimeCustomFieldConfig? dateTimeCustomFieldConfig,
  });
}

final class _CustomFieldConfigDateTimeCustomFieldConfigCopyWith
    implements CustomFieldConfigDateTimeCustomFieldConfigCopyWith {
  const _CustomFieldConfigDateTimeCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigDateTimeCustomFieldConfig _value;

  @override
  CustomFieldConfigDateTimeCustomFieldConfig call({
    Object? dateTimeCustomFieldConfig,
  }) {
    _value;
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig == null
          ? _value.dateTimeCustomFieldConfig
          : dateTimeCustomFieldConfig as DateTimeCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigFloatCustomFieldConfig extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigFloatCustomFieldConfig.fromTrusted({
    required this.floatCustomFieldConfig,
  });

  final FloatCustomFieldConfig floatCustomFieldConfig;

  static const CustomFieldConfigFloatCustomFieldConfigLenses lenses =
      CustomFieldConfigFloatCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<CustomFieldConfigFloatCustomFieldConfig>
  descriptor = _CustomFieldConfigFloatCustomFieldConfigDescriptor._();

  static const String floatCustomFieldConfigPointer = '/floatCustomFieldConfig';

  CustomFieldConfigFloatCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigFloatCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigFloatCustomFieldConfig &&
        this.floatCustomFieldConfig == other.floatCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([floatCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigFloatCustomFieldConfig(floatCustomFieldConfig: ${floatCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigFloatCustomFieldConfig> fromWire(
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
      return BoundaryErr<CustomFieldConfigFloatCustomFieldConfig>(
        targetType: 'CustomFieldConfigFloatCustomFieldConfig',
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
        if (!<String>{'floatCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_floatCustomFieldConfig = rawMap['floatCustomFieldConfig'];
    FloatCustomFieldConfig? _floatCustomFieldConfig;
    final map_floatCustomFieldConfig = _boundaryObject(
      raw_floatCustomFieldConfig,
      floatCustomFieldConfigPointer,
      violations,
    );
    if (map_floatCustomFieldConfig != null) {
      FloatCustomFieldConfig.fromWire(
        map_floatCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _floatCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, floatCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigFloatCustomFieldConfig>(
        targetType: 'CustomFieldConfigFloatCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigFloatCustomFieldConfig>(
      CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
        floatCustomFieldConfig: _floatCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigFloatCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_float_custom_field_config',
    };
    map['floatCustomFieldConfig'] = this.floatCustomFieldConfig.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigFloatCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomFieldConfigFloatCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigFloatCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigFloatCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      floatCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigFloatCustomFieldConfig, Object?>(
          path: floatCustomFieldConfigPointer,
          get: (root) => root.floatCustomFieldConfig,
          set: (root, value) => root.copyWith(
            floatCustomFieldConfig: value as FloatCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigFloatCustomFieldConfigCopyWith {
  CustomFieldConfigFloatCustomFieldConfig call({
    FloatCustomFieldConfig? floatCustomFieldConfig,
  });
}

final class _CustomFieldConfigFloatCustomFieldConfigCopyWith
    implements CustomFieldConfigFloatCustomFieldConfigCopyWith {
  const _CustomFieldConfigFloatCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigFloatCustomFieldConfig _value;

  @override
  CustomFieldConfigFloatCustomFieldConfig call({
    Object? floatCustomFieldConfig,
  }) {
    _value;
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig == null
          ? _value.floatCustomFieldConfig
          : floatCustomFieldConfig as FloatCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigIntCustomFieldConfig extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigIntCustomFieldConfig.fromTrusted({
    required this.intCustomFieldConfig,
  });

  final IntCustomFieldConfig intCustomFieldConfig;

  static const CustomFieldConfigIntCustomFieldConfigLenses lenses =
      CustomFieldConfigIntCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<CustomFieldConfigIntCustomFieldConfig>
  descriptor = _CustomFieldConfigIntCustomFieldConfigDescriptor._();

  static const String intCustomFieldConfigPointer = '/intCustomFieldConfig';

  CustomFieldConfigIntCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigIntCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigIntCustomFieldConfig &&
        this.intCustomFieldConfig == other.intCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([intCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigIntCustomFieldConfig(intCustomFieldConfig: ${intCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigIntCustomFieldConfig> fromWire(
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
      return BoundaryErr<CustomFieldConfigIntCustomFieldConfig>(
        targetType: 'CustomFieldConfigIntCustomFieldConfig',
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
        if (!<String>{'intCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_intCustomFieldConfig = rawMap['intCustomFieldConfig'];
    IntCustomFieldConfig? _intCustomFieldConfig;
    final map_intCustomFieldConfig = _boundaryObject(
      raw_intCustomFieldConfig,
      intCustomFieldConfigPointer,
      violations,
    );
    if (map_intCustomFieldConfig != null) {
      IntCustomFieldConfig.fromWire(
        map_intCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _intCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, intCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigIntCustomFieldConfig>(
        targetType: 'CustomFieldConfigIntCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigIntCustomFieldConfig>(
      CustomFieldConfigIntCustomFieldConfig.fromTrusted(
        intCustomFieldConfig: _intCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigIntCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_int_custom_field_config',
    };
    map['intCustomFieldConfig'] = this.intCustomFieldConfig.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigIntCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomFieldConfigIntCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigIntCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigIntCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      intCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigIntCustomFieldConfig, Object?>(
          path: intCustomFieldConfigPointer,
          get: (root) => root.intCustomFieldConfig,
          set: (root, value) => root.copyWith(
            intCustomFieldConfig: value as IntCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigIntCustomFieldConfigCopyWith {
  CustomFieldConfigIntCustomFieldConfig call({
    IntCustomFieldConfig? intCustomFieldConfig,
  });
}

final class _CustomFieldConfigIntCustomFieldConfigCopyWith
    implements CustomFieldConfigIntCustomFieldConfigCopyWith {
  const _CustomFieldConfigIntCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigIntCustomFieldConfig _value;

  @override
  CustomFieldConfigIntCustomFieldConfig call({Object? intCustomFieldConfig}) {
    _value;
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig == null
          ? _value.intCustomFieldConfig
          : intCustomFieldConfig as IntCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigLocaleStringCustomFieldConfig
    extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted({
    required this.localeStringCustomFieldConfig,
  });

  final LocaleStringCustomFieldConfig localeStringCustomFieldConfig;

  static const CustomFieldConfigLocaleStringCustomFieldConfigLenses lenses =
      CustomFieldConfigLocaleStringCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<
    CustomFieldConfigLocaleStringCustomFieldConfig
  >
  descriptor = _CustomFieldConfigLocaleStringCustomFieldConfigDescriptor._();

  static const String localeStringCustomFieldConfigPointer =
      '/localeStringCustomFieldConfig';

  CustomFieldConfigLocaleStringCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigLocaleStringCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigLocaleStringCustomFieldConfig &&
        this.localeStringCustomFieldConfig ==
            other.localeStringCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([localeStringCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigLocaleStringCustomFieldConfig(localeStringCustomFieldConfig: ${localeStringCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigLocaleStringCustomFieldConfig>
  fromWire(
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
      return BoundaryErr<CustomFieldConfigLocaleStringCustomFieldConfig>(
        targetType: 'CustomFieldConfigLocaleStringCustomFieldConfig',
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
        if (!<String>{'localeStringCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_localeStringCustomFieldConfig =
        rawMap['localeStringCustomFieldConfig'];
    LocaleStringCustomFieldConfig? _localeStringCustomFieldConfig;
    final map_localeStringCustomFieldConfig = _boundaryObject(
      raw_localeStringCustomFieldConfig,
      localeStringCustomFieldConfigPointer,
      violations,
    );
    if (map_localeStringCustomFieldConfig != null) {
      LocaleStringCustomFieldConfig.fromWire(
        map_localeStringCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _localeStringCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(
            error.violations,
            localeStringCustomFieldConfigPointer,
          ),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigLocaleStringCustomFieldConfig>(
        targetType: 'CustomFieldConfigLocaleStringCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigLocaleStringCustomFieldConfig>(
      CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
        localeStringCustomFieldConfig: _localeStringCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigLocaleStringCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_locale_string_custom_field_config',
    };
    map['localeStringCustomFieldConfig'] = this.localeStringCustomFieldConfig
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigLocaleStringCustomFieldConfig>
  fromJson(Map<String, dynamic> json) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigLocaleStringCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigLocaleStringCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      localeStringCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigLocaleStringCustomFieldConfig, Object?>(
          path: localeStringCustomFieldConfigPointer,
          get: (root) => root.localeStringCustomFieldConfig,
          set: (root, value) => root.copyWith(
            localeStringCustomFieldConfig:
                value as LocaleStringCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigLocaleStringCustomFieldConfigCopyWith {
  CustomFieldConfigLocaleStringCustomFieldConfig call({
    LocaleStringCustomFieldConfig? localeStringCustomFieldConfig,
  });
}

final class _CustomFieldConfigLocaleStringCustomFieldConfigCopyWith
    implements CustomFieldConfigLocaleStringCustomFieldConfigCopyWith {
  const _CustomFieldConfigLocaleStringCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigLocaleStringCustomFieldConfig _value;

  @override
  CustomFieldConfigLocaleStringCustomFieldConfig call({
    Object? localeStringCustomFieldConfig,
  }) {
    _value;
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig == null
          ? _value.localeStringCustomFieldConfig
          : localeStringCustomFieldConfig as LocaleStringCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigLocaleTextCustomFieldConfig
    extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted({
    required this.localeTextCustomFieldConfig,
  });

  final LocaleTextCustomFieldConfig localeTextCustomFieldConfig;

  static const CustomFieldConfigLocaleTextCustomFieldConfigLenses lenses =
      CustomFieldConfigLocaleTextCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<
    CustomFieldConfigLocaleTextCustomFieldConfig
  >
  descriptor = _CustomFieldConfigLocaleTextCustomFieldConfigDescriptor._();

  static const String localeTextCustomFieldConfigPointer =
      '/localeTextCustomFieldConfig';

  CustomFieldConfigLocaleTextCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigLocaleTextCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigLocaleTextCustomFieldConfig &&
        this.localeTextCustomFieldConfig == other.localeTextCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([localeTextCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigLocaleTextCustomFieldConfig(localeTextCustomFieldConfig: ${localeTextCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigLocaleTextCustomFieldConfig>
  fromWire(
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
      return BoundaryErr<CustomFieldConfigLocaleTextCustomFieldConfig>(
        targetType: 'CustomFieldConfigLocaleTextCustomFieldConfig',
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
        if (!<String>{'localeTextCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_localeTextCustomFieldConfig =
        rawMap['localeTextCustomFieldConfig'];
    LocaleTextCustomFieldConfig? _localeTextCustomFieldConfig;
    final map_localeTextCustomFieldConfig = _boundaryObject(
      raw_localeTextCustomFieldConfig,
      localeTextCustomFieldConfigPointer,
      violations,
    );
    if (map_localeTextCustomFieldConfig != null) {
      LocaleTextCustomFieldConfig.fromWire(
        map_localeTextCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _localeTextCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, localeTextCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigLocaleTextCustomFieldConfig>(
        targetType: 'CustomFieldConfigLocaleTextCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigLocaleTextCustomFieldConfig>(
      CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
        localeTextCustomFieldConfig: _localeTextCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigLocaleTextCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_locale_text_custom_field_config',
    };
    map['localeTextCustomFieldConfig'] = this.localeTextCustomFieldConfig
        .toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigLocaleTextCustomFieldConfig>
  fromJson(Map<String, dynamic> json) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigLocaleTextCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigLocaleTextCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      localeTextCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigLocaleTextCustomFieldConfig, Object?>(
          path: localeTextCustomFieldConfigPointer,
          get: (root) => root.localeTextCustomFieldConfig,
          set: (root, value) => root.copyWith(
            localeTextCustomFieldConfig: value as LocaleTextCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigLocaleTextCustomFieldConfigCopyWith {
  CustomFieldConfigLocaleTextCustomFieldConfig call({
    LocaleTextCustomFieldConfig? localeTextCustomFieldConfig,
  });
}

final class _CustomFieldConfigLocaleTextCustomFieldConfigCopyWith
    implements CustomFieldConfigLocaleTextCustomFieldConfigCopyWith {
  const _CustomFieldConfigLocaleTextCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigLocaleTextCustomFieldConfig _value;

  @override
  CustomFieldConfigLocaleTextCustomFieldConfig call({
    Object? localeTextCustomFieldConfig,
  }) {
    _value;
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig == null
          ? _value.localeTextCustomFieldConfig
          : localeTextCustomFieldConfig as LocaleTextCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigRelationCustomFieldConfig extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigRelationCustomFieldConfig.fromTrusted({
    required this.relationCustomFieldConfig,
  });

  final RelationCustomFieldConfig relationCustomFieldConfig;

  static const CustomFieldConfigRelationCustomFieldConfigLenses lenses =
      CustomFieldConfigRelationCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<CustomFieldConfigRelationCustomFieldConfig>
  descriptor = _CustomFieldConfigRelationCustomFieldConfigDescriptor._();

  static const String relationCustomFieldConfigPointer =
      '/relationCustomFieldConfig';

  CustomFieldConfigRelationCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigRelationCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigRelationCustomFieldConfig &&
        this.relationCustomFieldConfig == other.relationCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([relationCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigRelationCustomFieldConfig(relationCustomFieldConfig: ${relationCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigRelationCustomFieldConfig>
  fromWire(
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
      return BoundaryErr<CustomFieldConfigRelationCustomFieldConfig>(
        targetType: 'CustomFieldConfigRelationCustomFieldConfig',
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
        if (!<String>{'relationCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_relationCustomFieldConfig =
        rawMap['relationCustomFieldConfig'];
    RelationCustomFieldConfig? _relationCustomFieldConfig;
    final map_relationCustomFieldConfig = _boundaryObject(
      raw_relationCustomFieldConfig,
      relationCustomFieldConfigPointer,
      violations,
    );
    if (map_relationCustomFieldConfig != null) {
      RelationCustomFieldConfig.fromWire(
        map_relationCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _relationCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, relationCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigRelationCustomFieldConfig>(
        targetType: 'CustomFieldConfigRelationCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigRelationCustomFieldConfig>(
      CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
        relationCustomFieldConfig: _relationCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigRelationCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_relation_custom_field_config',
    };
    map['relationCustomFieldConfig'] = this.relationCustomFieldConfig.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigRelationCustomFieldConfig>
  fromJson(Map<String, dynamic> json) {
    return CustomFieldConfigRelationCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigRelationCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigRelationCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      relationCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigRelationCustomFieldConfig, Object?>(
          path: relationCustomFieldConfigPointer,
          get: (root) => root.relationCustomFieldConfig,
          set: (root, value) => root.copyWith(
            relationCustomFieldConfig: value as RelationCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigRelationCustomFieldConfigCopyWith {
  CustomFieldConfigRelationCustomFieldConfig call({
    RelationCustomFieldConfig? relationCustomFieldConfig,
  });
}

final class _CustomFieldConfigRelationCustomFieldConfigCopyWith
    implements CustomFieldConfigRelationCustomFieldConfigCopyWith {
  const _CustomFieldConfigRelationCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigRelationCustomFieldConfig _value;

  @override
  CustomFieldConfigRelationCustomFieldConfig call({
    Object? relationCustomFieldConfig,
  }) {
    _value;
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig == null
          ? _value.relationCustomFieldConfig
          : relationCustomFieldConfig as RelationCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigStringCustomFieldConfig extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigStringCustomFieldConfig.fromTrusted({
    required this.stringCustomFieldConfig,
  });

  final StringCustomFieldConfig stringCustomFieldConfig;

  static const CustomFieldConfigStringCustomFieldConfigLenses lenses =
      CustomFieldConfigStringCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<CustomFieldConfigStringCustomFieldConfig>
  descriptor = _CustomFieldConfigStringCustomFieldConfigDescriptor._();

  static const String stringCustomFieldConfigPointer =
      '/stringCustomFieldConfig';

  CustomFieldConfigStringCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigStringCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigStringCustomFieldConfig &&
        this.stringCustomFieldConfig == other.stringCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([stringCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigStringCustomFieldConfig(stringCustomFieldConfig: ${stringCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigStringCustomFieldConfig>
  fromWire(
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
      return BoundaryErr<CustomFieldConfigStringCustomFieldConfig>(
        targetType: 'CustomFieldConfigStringCustomFieldConfig',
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
        if (!<String>{'stringCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_stringCustomFieldConfig =
        rawMap['stringCustomFieldConfig'];
    StringCustomFieldConfig? _stringCustomFieldConfig;
    final map_stringCustomFieldConfig = _boundaryObject(
      raw_stringCustomFieldConfig,
      stringCustomFieldConfigPointer,
      violations,
    );
    if (map_stringCustomFieldConfig != null) {
      StringCustomFieldConfig.fromWire(
        map_stringCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _stringCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, stringCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigStringCustomFieldConfig>(
        targetType: 'CustomFieldConfigStringCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigStringCustomFieldConfig>(
      CustomFieldConfigStringCustomFieldConfig.fromTrusted(
        stringCustomFieldConfig: _stringCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigStringCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_string_custom_field_config',
    };
    map['stringCustomFieldConfig'] = this.stringCustomFieldConfig.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigStringCustomFieldConfig>
  fromJson(Map<String, dynamic> json) {
    return CustomFieldConfigStringCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigStringCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigStringCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      stringCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigStringCustomFieldConfig, Object?>(
          path: stringCustomFieldConfigPointer,
          get: (root) => root.stringCustomFieldConfig,
          set: (root, value) => root.copyWith(
            stringCustomFieldConfig: value as StringCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigStringCustomFieldConfigCopyWith {
  CustomFieldConfigStringCustomFieldConfig call({
    StringCustomFieldConfig? stringCustomFieldConfig,
  });
}

final class _CustomFieldConfigStringCustomFieldConfigCopyWith
    implements CustomFieldConfigStringCustomFieldConfigCopyWith {
  const _CustomFieldConfigStringCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigStringCustomFieldConfig _value;

  @override
  CustomFieldConfigStringCustomFieldConfig call({
    Object? stringCustomFieldConfig,
  }) {
    _value;
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig == null
          ? _value.stringCustomFieldConfig
          : stringCustomFieldConfig as StringCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigTextCustomFieldConfig extends CustomFieldConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CustomFieldConfigTextCustomFieldConfig.fromTrusted({
    required this.textCustomFieldConfig,
  });

  final TextCustomFieldConfig textCustomFieldConfig;

  static const CustomFieldConfigTextCustomFieldConfigLenses lenses =
      CustomFieldConfigTextCustomFieldConfigLenses();

  static const ZorphyValueDescriptor<CustomFieldConfigTextCustomFieldConfig>
  descriptor = _CustomFieldConfigTextCustomFieldConfigDescriptor._();

  static const String textCustomFieldConfigPointer = '/textCustomFieldConfig';

  CustomFieldConfigTextCustomFieldConfigCopyWith get copyWith =>
      _CustomFieldConfigTextCustomFieldConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomFieldConfigTextCustomFieldConfig &&
        this.textCustomFieldConfig == other.textCustomFieldConfig;
  }

  @override
  int get hashCode => Object.hashAll([textCustomFieldConfig]);

  @override
  String toString() =>
      'CustomFieldConfigTextCustomFieldConfig(textCustomFieldConfig: ${textCustomFieldConfig})';

  static ZorphyBoundaryResult<CustomFieldConfigTextCustomFieldConfig> fromWire(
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
      return BoundaryErr<CustomFieldConfigTextCustomFieldConfig>(
        targetType: 'CustomFieldConfigTextCustomFieldConfig',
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
        if (!<String>{'textCustomFieldConfig', 'kind'}.contains(key)) {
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
    final Object? raw_textCustomFieldConfig = rawMap['textCustomFieldConfig'];
    TextCustomFieldConfig? _textCustomFieldConfig;
    final map_textCustomFieldConfig = _boundaryObject(
      raw_textCustomFieldConfig,
      textCustomFieldConfigPointer,
      violations,
    );
    if (map_textCustomFieldConfig != null) {
      TextCustomFieldConfig.fromWire(
        map_textCustomFieldConfig,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _textCustomFieldConfig = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, textCustomFieldConfigPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CustomFieldConfigTextCustomFieldConfig>(
        targetType: 'CustomFieldConfigTextCustomFieldConfig',
        violations: violations,
      );
    }
    return BoundaryOk<CustomFieldConfigTextCustomFieldConfig>(
      CustomFieldConfigTextCustomFieldConfig.fromTrusted(
        textCustomFieldConfig: _textCustomFieldConfig!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CustomFieldConfigTextCustomFieldConfig',
      );
    }
    final map = <String, Object?>{
      'kind': 'custom_field_config_text_custom_field_config',
    };
    map['textCustomFieldConfig'] = this.textCustomFieldConfig.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<CustomFieldConfigTextCustomFieldConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return CustomFieldConfigTextCustomFieldConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CustomFieldConfigTextCustomFieldConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CustomFieldConfigTextCustomFieldConfig, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      textCustomFieldConfigPointer =>
        ZorphyLens<CustomFieldConfigTextCustomFieldConfig, Object?>(
          path: textCustomFieldConfigPointer,
          get: (root) => root.textCustomFieldConfig,
          set: (root, value) => root.copyWith(
            textCustomFieldConfig: value as TextCustomFieldConfig,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class CustomFieldConfigTextCustomFieldConfigCopyWith {
  CustomFieldConfigTextCustomFieldConfig call({
    TextCustomFieldConfig? textCustomFieldConfig,
  });
}

final class _CustomFieldConfigTextCustomFieldConfigCopyWith
    implements CustomFieldConfigTextCustomFieldConfigCopyWith {
  const _CustomFieldConfigTextCustomFieldConfigCopyWith(this._value);

  final CustomFieldConfigTextCustomFieldConfig _value;

  @override
  CustomFieldConfigTextCustomFieldConfig call({Object? textCustomFieldConfig}) {
    _value;
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig == null
          ? _value.textCustomFieldConfig
          : textCustomFieldConfig as TextCustomFieldConfig,
    );
  }
}

class CustomFieldConfigMockData {
  CustomFieldConfigMockData._();

  static CustomFieldConfig single({int seed = 0, int depth = 0}) {
    return switch (seed % 9) {
      0 => CustomFieldConfigBooleanCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      1 => CustomFieldConfigDateTimeCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      2 => CustomFieldConfigFloatCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      3 => CustomFieldConfigIntCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      4 => CustomFieldConfigLocaleStringCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      5 => CustomFieldConfigLocaleTextCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      6 => CustomFieldConfigRelationCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      7 => CustomFieldConfigStringCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      8 => CustomFieldConfigTextCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static CustomFieldConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfig> list({int count = 10}) {
    return List<CustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigWireFixtures {
  CustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('kind'),
    ); // missing discriminator
    maps.add(
      Map<String, Object?>.of(base)..['kind'] = '__unknown_discriminator__',
    ); // unknown discriminator
    maps.add(Map<String, Object?>.of(base)..remove('booleanCustomFieldConfig'));
    final base1 = validMap(seed: 1);
    maps.add(
      Map<String, Object?>.of(base1)..remove('dateTimeCustomFieldConfig'),
    );
    final base2 = validMap(seed: 2);
    maps.add(Map<String, Object?>.of(base2)..remove('floatCustomFieldConfig'));
    final base3 = validMap(seed: 3);
    maps.add(Map<String, Object?>.of(base3)..remove('intCustomFieldConfig'));
    final base4 = validMap(seed: 4);
    maps.add(
      Map<String, Object?>.of(base4)..remove('localeStringCustomFieldConfig'),
    );
    final base5 = validMap(seed: 5);
    maps.add(
      Map<String, Object?>.of(base5)..remove('localeTextCustomFieldConfig'),
    );
    final base6 = validMap(seed: 6);
    maps.add(
      Map<String, Object?>.of(base6)..remove('relationCustomFieldConfig'),
    );
    final base7 = validMap(seed: 7);
    maps.add(Map<String, Object?>.of(base7)..remove('stringCustomFieldConfig'));
    final base8 = validMap(seed: 8);
    maps.add(Map<String, Object?>.of(base8)..remove('textCustomFieldConfig'));
    return maps;
  }
}

class CustomFieldConfigBooleanCustomFieldConfigMockData {
  CustomFieldConfigBooleanCustomFieldConfigMockData._();

  static CustomFieldConfigBooleanCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigBooleanCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: BooleanCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigBooleanCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigBooleanCustomFieldConfig> list({
    int count = 10,
  }) {
    return List<CustomFieldConfigBooleanCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigBooleanCustomFieldConfigWireFixtures {
  CustomFieldConfigBooleanCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigBooleanCustomFieldConfigMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('booleanCustomFieldConfig'));
    return maps;
  }
}

class CustomFieldConfigDateTimeCustomFieldConfigMockData {
  CustomFieldConfigDateTimeCustomFieldConfigMockData._();

  static CustomFieldConfigDateTimeCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigDateTimeCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: DateTimeCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigDateTimeCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigDateTimeCustomFieldConfig> list({
    int count = 10,
  }) {
    return List<CustomFieldConfigDateTimeCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigDateTimeCustomFieldConfigWireFixtures {
  CustomFieldConfigDateTimeCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigDateTimeCustomFieldConfigMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('dateTimeCustomFieldConfig'),
    );
    return maps;
  }
}

class CustomFieldConfigFloatCustomFieldConfigMockData {
  CustomFieldConfigFloatCustomFieldConfigMockData._();

  static CustomFieldConfigFloatCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigFloatCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: FloatCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigFloatCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigFloatCustomFieldConfig> list({int count = 10}) {
    return List<CustomFieldConfigFloatCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigFloatCustomFieldConfigWireFixtures {
  CustomFieldConfigFloatCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigFloatCustomFieldConfigMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('floatCustomFieldConfig'));
    return maps;
  }
}

class CustomFieldConfigIntCustomFieldConfigMockData {
  CustomFieldConfigIntCustomFieldConfigMockData._();

  static CustomFieldConfigIntCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigIntCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: IntCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigIntCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigIntCustomFieldConfig> list({int count = 10}) {
    return List<CustomFieldConfigIntCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigIntCustomFieldConfigWireFixtures {
  CustomFieldConfigIntCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigIntCustomFieldConfigMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('intCustomFieldConfig'));
    return maps;
  }
}

class CustomFieldConfigLocaleStringCustomFieldConfigMockData {
  CustomFieldConfigLocaleStringCustomFieldConfigMockData._();

  static CustomFieldConfigLocaleStringCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigLocaleStringCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig:
          LocaleStringCustomFieldConfigMockData.single(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static CustomFieldConfigLocaleStringCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigLocaleStringCustomFieldConfig> list({
    int count = 10,
  }) {
    return List<CustomFieldConfigLocaleStringCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigLocaleStringCustomFieldConfigWireFixtures {
  CustomFieldConfigLocaleStringCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigLocaleStringCustomFieldConfigMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('localeStringCustomFieldConfig'),
    );
    return maps;
  }
}

class CustomFieldConfigLocaleTextCustomFieldConfigMockData {
  CustomFieldConfigLocaleTextCustomFieldConfigMockData._();

  static CustomFieldConfigLocaleTextCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigLocaleTextCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: LocaleTextCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigLocaleTextCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigLocaleTextCustomFieldConfig> list({
    int count = 10,
  }) {
    return List<CustomFieldConfigLocaleTextCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigLocaleTextCustomFieldConfigWireFixtures {
  CustomFieldConfigLocaleTextCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigLocaleTextCustomFieldConfigMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('localeTextCustomFieldConfig'),
    );
    return maps;
  }
}

class CustomFieldConfigRelationCustomFieldConfigMockData {
  CustomFieldConfigRelationCustomFieldConfigMockData._();

  static CustomFieldConfigRelationCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigRelationCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: RelationCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigRelationCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigRelationCustomFieldConfig> list({
    int count = 10,
  }) {
    return List<CustomFieldConfigRelationCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigRelationCustomFieldConfigWireFixtures {
  CustomFieldConfigRelationCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigRelationCustomFieldConfigMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('relationCustomFieldConfig'),
    );
    return maps;
  }
}

class CustomFieldConfigStringCustomFieldConfigMockData {
  CustomFieldConfigStringCustomFieldConfigMockData._();

  static CustomFieldConfigStringCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigStringCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: StringCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigStringCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigStringCustomFieldConfig> list({int count = 10}) {
    return List<CustomFieldConfigStringCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigStringCustomFieldConfigWireFixtures {
  CustomFieldConfigStringCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigStringCustomFieldConfigMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('stringCustomFieldConfig'));
    return maps;
  }
}

class CustomFieldConfigTextCustomFieldConfigMockData {
  CustomFieldConfigTextCustomFieldConfigMockData._();

  static CustomFieldConfigTextCustomFieldConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'CustomFieldConfigTextCustomFieldConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: TextCustomFieldConfigMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CustomFieldConfigTextCustomFieldConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CustomFieldConfigTextCustomFieldConfig> list({int count = 10}) {
    return List<CustomFieldConfigTextCustomFieldConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CustomFieldConfigTextCustomFieldConfigWireFixtures {
  CustomFieldConfigTextCustomFieldConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CustomFieldConfigTextCustomFieldConfigMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('textCustomFieldConfig'));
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

/// Typed lenses over [CustomFieldConfigBooleanCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigBooleanCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigBooleanCustomFieldConfigLenses {
  const CustomFieldConfigBooleanCustomFieldConfigLenses();

  ZorphyLens<
    CustomFieldConfigBooleanCustomFieldConfig,
    BooleanCustomFieldConfig
  >
  get booleanCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigBooleanCustomFieldConfig,
        BooleanCustomFieldConfig
      >(
        path: CustomFieldConfigBooleanCustomFieldConfig
            .booleanCustomFieldConfigPointer,
        get: _getBooleanCustomFieldConfig,
        set: _setBooleanCustomFieldConfig,
      );

  static BooleanCustomFieldConfig _getBooleanCustomFieldConfig(
    CustomFieldConfigBooleanCustomFieldConfig root,
  ) => root.booleanCustomFieldConfig;

  static CustomFieldConfigBooleanCustomFieldConfig _setBooleanCustomFieldConfig(
    CustomFieldConfigBooleanCustomFieldConfig root,
    BooleanCustomFieldConfig value,
  ) => root.copyWith(booleanCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigDateTimeCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigDateTimeCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigDateTimeCustomFieldConfigLenses {
  const CustomFieldConfigDateTimeCustomFieldConfigLenses();

  ZorphyLens<
    CustomFieldConfigDateTimeCustomFieldConfig,
    DateTimeCustomFieldConfig
  >
  get dateTimeCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigDateTimeCustomFieldConfig,
        DateTimeCustomFieldConfig
      >(
        path: CustomFieldConfigDateTimeCustomFieldConfig
            .dateTimeCustomFieldConfigPointer,
        get: _getDateTimeCustomFieldConfig,
        set: _setDateTimeCustomFieldConfig,
      );

  static DateTimeCustomFieldConfig _getDateTimeCustomFieldConfig(
    CustomFieldConfigDateTimeCustomFieldConfig root,
  ) => root.dateTimeCustomFieldConfig;

  static CustomFieldConfigDateTimeCustomFieldConfig
  _setDateTimeCustomFieldConfig(
    CustomFieldConfigDateTimeCustomFieldConfig root,
    DateTimeCustomFieldConfig value,
  ) => root.copyWith(dateTimeCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigFloatCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigFloatCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigFloatCustomFieldConfigLenses {
  const CustomFieldConfigFloatCustomFieldConfigLenses();

  ZorphyLens<CustomFieldConfigFloatCustomFieldConfig, FloatCustomFieldConfig>
  get floatCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigFloatCustomFieldConfig,
        FloatCustomFieldConfig
      >(
        path: CustomFieldConfigFloatCustomFieldConfig
            .floatCustomFieldConfigPointer,
        get: _getFloatCustomFieldConfig,
        set: _setFloatCustomFieldConfig,
      );

  static FloatCustomFieldConfig _getFloatCustomFieldConfig(
    CustomFieldConfigFloatCustomFieldConfig root,
  ) => root.floatCustomFieldConfig;

  static CustomFieldConfigFloatCustomFieldConfig _setFloatCustomFieldConfig(
    CustomFieldConfigFloatCustomFieldConfig root,
    FloatCustomFieldConfig value,
  ) => root.copyWith(floatCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigIntCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigIntCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigIntCustomFieldConfigLenses {
  const CustomFieldConfigIntCustomFieldConfigLenses();

  ZorphyLens<CustomFieldConfigIntCustomFieldConfig, IntCustomFieldConfig>
  get intCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigIntCustomFieldConfig,
        IntCustomFieldConfig
      >(
        path: CustomFieldConfigIntCustomFieldConfig.intCustomFieldConfigPointer,
        get: _getIntCustomFieldConfig,
        set: _setIntCustomFieldConfig,
      );

  static IntCustomFieldConfig _getIntCustomFieldConfig(
    CustomFieldConfigIntCustomFieldConfig root,
  ) => root.intCustomFieldConfig;

  static CustomFieldConfigIntCustomFieldConfig _setIntCustomFieldConfig(
    CustomFieldConfigIntCustomFieldConfig root,
    IntCustomFieldConfig value,
  ) => root.copyWith(intCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigLocaleStringCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigLocaleStringCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigLocaleStringCustomFieldConfigLenses {
  const CustomFieldConfigLocaleStringCustomFieldConfigLenses();

  ZorphyLens<
    CustomFieldConfigLocaleStringCustomFieldConfig,
    LocaleStringCustomFieldConfig
  >
  get localeStringCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigLocaleStringCustomFieldConfig,
        LocaleStringCustomFieldConfig
      >(
        path: CustomFieldConfigLocaleStringCustomFieldConfig
            .localeStringCustomFieldConfigPointer,
        get: _getLocaleStringCustomFieldConfig,
        set: _setLocaleStringCustomFieldConfig,
      );

  static LocaleStringCustomFieldConfig _getLocaleStringCustomFieldConfig(
    CustomFieldConfigLocaleStringCustomFieldConfig root,
  ) => root.localeStringCustomFieldConfig;

  static CustomFieldConfigLocaleStringCustomFieldConfig
  _setLocaleStringCustomFieldConfig(
    CustomFieldConfigLocaleStringCustomFieldConfig root,
    LocaleStringCustomFieldConfig value,
  ) => root.copyWith(localeStringCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigLocaleTextCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigLocaleTextCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigLocaleTextCustomFieldConfigLenses {
  const CustomFieldConfigLocaleTextCustomFieldConfigLenses();

  ZorphyLens<
    CustomFieldConfigLocaleTextCustomFieldConfig,
    LocaleTextCustomFieldConfig
  >
  get localeTextCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigLocaleTextCustomFieldConfig,
        LocaleTextCustomFieldConfig
      >(
        path: CustomFieldConfigLocaleTextCustomFieldConfig
            .localeTextCustomFieldConfigPointer,
        get: _getLocaleTextCustomFieldConfig,
        set: _setLocaleTextCustomFieldConfig,
      );

  static LocaleTextCustomFieldConfig _getLocaleTextCustomFieldConfig(
    CustomFieldConfigLocaleTextCustomFieldConfig root,
  ) => root.localeTextCustomFieldConfig;

  static CustomFieldConfigLocaleTextCustomFieldConfig
  _setLocaleTextCustomFieldConfig(
    CustomFieldConfigLocaleTextCustomFieldConfig root,
    LocaleTextCustomFieldConfig value,
  ) => root.copyWith(localeTextCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigRelationCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigRelationCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigRelationCustomFieldConfigLenses {
  const CustomFieldConfigRelationCustomFieldConfigLenses();

  ZorphyLens<
    CustomFieldConfigRelationCustomFieldConfig,
    RelationCustomFieldConfig
  >
  get relationCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigRelationCustomFieldConfig,
        RelationCustomFieldConfig
      >(
        path: CustomFieldConfigRelationCustomFieldConfig
            .relationCustomFieldConfigPointer,
        get: _getRelationCustomFieldConfig,
        set: _setRelationCustomFieldConfig,
      );

  static RelationCustomFieldConfig _getRelationCustomFieldConfig(
    CustomFieldConfigRelationCustomFieldConfig root,
  ) => root.relationCustomFieldConfig;

  static CustomFieldConfigRelationCustomFieldConfig
  _setRelationCustomFieldConfig(
    CustomFieldConfigRelationCustomFieldConfig root,
    RelationCustomFieldConfig value,
  ) => root.copyWith(relationCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigStringCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigStringCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigStringCustomFieldConfigLenses {
  const CustomFieldConfigStringCustomFieldConfigLenses();

  ZorphyLens<CustomFieldConfigStringCustomFieldConfig, StringCustomFieldConfig>
  get stringCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigStringCustomFieldConfig,
        StringCustomFieldConfig
      >(
        path: CustomFieldConfigStringCustomFieldConfig
            .stringCustomFieldConfigPointer,
        get: _getStringCustomFieldConfig,
        set: _setStringCustomFieldConfig,
      );

  static StringCustomFieldConfig _getStringCustomFieldConfig(
    CustomFieldConfigStringCustomFieldConfig root,
  ) => root.stringCustomFieldConfig;

  static CustomFieldConfigStringCustomFieldConfig _setStringCustomFieldConfig(
    CustomFieldConfigStringCustomFieldConfig root,
    StringCustomFieldConfig value,
  ) => root.copyWith(stringCustomFieldConfig: value);
}

/// Typed lenses over [CustomFieldConfigTextCustomFieldConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CustomFieldConfigTextCustomFieldConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CustomFieldConfigTextCustomFieldConfigLenses {
  const CustomFieldConfigTextCustomFieldConfigLenses();

  ZorphyLens<CustomFieldConfigTextCustomFieldConfig, TextCustomFieldConfig>
  get textCustomFieldConfig =>
      const ZorphyLens<
        CustomFieldConfigTextCustomFieldConfig,
        TextCustomFieldConfig
      >(
        path:
            CustomFieldConfigTextCustomFieldConfig.textCustomFieldConfigPointer,
        get: _getTextCustomFieldConfig,
        set: _setTextCustomFieldConfig,
      );

  static TextCustomFieldConfig _getTextCustomFieldConfig(
    CustomFieldConfigTextCustomFieldConfig root,
  ) => root.textCustomFieldConfig;

  static CustomFieldConfigTextCustomFieldConfig _setTextCustomFieldConfig(
    CustomFieldConfigTextCustomFieldConfig root,
    TextCustomFieldConfig value,
  ) => root.copyWith(textCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigBooleanCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigBooleanCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigBooleanCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigBooleanCustomFieldConfig,
    BooleanCustomFieldConfig
  >
  booleanCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigBooleanCustomFieldConfig,
        BooleanCustomFieldConfig
      >(
        name: 'booleanCustomFieldConfig',
        jsonKey: 'booleanCustomFieldConfig',
        pointer: CustomFieldConfigBooleanCustomFieldConfig
            .booleanCustomFieldConfigPointer,
        get: _getBooleanCustomFieldConfig,
        set: _setBooleanCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigBooleanCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([booleanCustomFieldConfig.asObject]);

  static BooleanCustomFieldConfig _getBooleanCustomFieldConfig(
    CustomFieldConfigBooleanCustomFieldConfig root,
  ) => root.booleanCustomFieldConfig;

  static CustomFieldConfigBooleanCustomFieldConfig _setBooleanCustomFieldConfig(
    CustomFieldConfigBooleanCustomFieldConfig root,
    BooleanCustomFieldConfig value,
  ) => root.copyWith(booleanCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigDateTimeCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigDateTimeCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigDateTimeCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigDateTimeCustomFieldConfig,
    DateTimeCustomFieldConfig
  >
  dateTimeCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigDateTimeCustomFieldConfig,
        DateTimeCustomFieldConfig
      >(
        name: 'dateTimeCustomFieldConfig',
        jsonKey: 'dateTimeCustomFieldConfig',
        pointer: CustomFieldConfigDateTimeCustomFieldConfig
            .dateTimeCustomFieldConfigPointer,
        get: _getDateTimeCustomFieldConfig,
        set: _setDateTimeCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigDateTimeCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([dateTimeCustomFieldConfig.asObject]);

  static DateTimeCustomFieldConfig _getDateTimeCustomFieldConfig(
    CustomFieldConfigDateTimeCustomFieldConfig root,
  ) => root.dateTimeCustomFieldConfig;

  static CustomFieldConfigDateTimeCustomFieldConfig
  _setDateTimeCustomFieldConfig(
    CustomFieldConfigDateTimeCustomFieldConfig root,
    DateTimeCustomFieldConfig value,
  ) => root.copyWith(dateTimeCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigFloatCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigFloatCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigFloatCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigFloatCustomFieldConfig,
    FloatCustomFieldConfig
  >
  floatCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigFloatCustomFieldConfig,
        FloatCustomFieldConfig
      >(
        name: 'floatCustomFieldConfig',
        jsonKey: 'floatCustomFieldConfig',
        pointer: CustomFieldConfigFloatCustomFieldConfig
            .floatCustomFieldConfigPointer,
        get: _getFloatCustomFieldConfig,
        set: _setFloatCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigFloatCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([floatCustomFieldConfig.asObject]);

  static FloatCustomFieldConfig _getFloatCustomFieldConfig(
    CustomFieldConfigFloatCustomFieldConfig root,
  ) => root.floatCustomFieldConfig;

  static CustomFieldConfigFloatCustomFieldConfig _setFloatCustomFieldConfig(
    CustomFieldConfigFloatCustomFieldConfig root,
    FloatCustomFieldConfig value,
  ) => root.copyWith(floatCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigIntCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigIntCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigIntCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigIntCustomFieldConfig,
    IntCustomFieldConfig
  >
  intCustomFieldConfig =
      ZorphyField<CustomFieldConfigIntCustomFieldConfig, IntCustomFieldConfig>(
        name: 'intCustomFieldConfig',
        jsonKey: 'intCustomFieldConfig',
        pointer:
            CustomFieldConfigIntCustomFieldConfig.intCustomFieldConfigPointer,
        get: _getIntCustomFieldConfig,
        set: _setIntCustomFieldConfig,
      );

  static final List<ZorphyField<CustomFieldConfigIntCustomFieldConfig, Object?>>
  all = List.unmodifiable([intCustomFieldConfig.asObject]);

  static IntCustomFieldConfig _getIntCustomFieldConfig(
    CustomFieldConfigIntCustomFieldConfig root,
  ) => root.intCustomFieldConfig;

  static CustomFieldConfigIntCustomFieldConfig _setIntCustomFieldConfig(
    CustomFieldConfigIntCustomFieldConfig root,
    IntCustomFieldConfig value,
  ) => root.copyWith(intCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigLocaleStringCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigLocaleStringCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigLocaleStringCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigLocaleStringCustomFieldConfig,
    LocaleStringCustomFieldConfig
  >
  localeStringCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigLocaleStringCustomFieldConfig,
        LocaleStringCustomFieldConfig
      >(
        name: 'localeStringCustomFieldConfig',
        jsonKey: 'localeStringCustomFieldConfig',
        pointer: CustomFieldConfigLocaleStringCustomFieldConfig
            .localeStringCustomFieldConfigPointer,
        get: _getLocaleStringCustomFieldConfig,
        set: _setLocaleStringCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigLocaleStringCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([localeStringCustomFieldConfig.asObject]);

  static LocaleStringCustomFieldConfig _getLocaleStringCustomFieldConfig(
    CustomFieldConfigLocaleStringCustomFieldConfig root,
  ) => root.localeStringCustomFieldConfig;

  static CustomFieldConfigLocaleStringCustomFieldConfig
  _setLocaleStringCustomFieldConfig(
    CustomFieldConfigLocaleStringCustomFieldConfig root,
    LocaleStringCustomFieldConfig value,
  ) => root.copyWith(localeStringCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigLocaleTextCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigLocaleTextCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigLocaleTextCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigLocaleTextCustomFieldConfig,
    LocaleTextCustomFieldConfig
  >
  localeTextCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigLocaleTextCustomFieldConfig,
        LocaleTextCustomFieldConfig
      >(
        name: 'localeTextCustomFieldConfig',
        jsonKey: 'localeTextCustomFieldConfig',
        pointer: CustomFieldConfigLocaleTextCustomFieldConfig
            .localeTextCustomFieldConfigPointer,
        get: _getLocaleTextCustomFieldConfig,
        set: _setLocaleTextCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigLocaleTextCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([localeTextCustomFieldConfig.asObject]);

  static LocaleTextCustomFieldConfig _getLocaleTextCustomFieldConfig(
    CustomFieldConfigLocaleTextCustomFieldConfig root,
  ) => root.localeTextCustomFieldConfig;

  static CustomFieldConfigLocaleTextCustomFieldConfig
  _setLocaleTextCustomFieldConfig(
    CustomFieldConfigLocaleTextCustomFieldConfig root,
    LocaleTextCustomFieldConfig value,
  ) => root.copyWith(localeTextCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigRelationCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigRelationCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigRelationCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigRelationCustomFieldConfig,
    RelationCustomFieldConfig
  >
  relationCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigRelationCustomFieldConfig,
        RelationCustomFieldConfig
      >(
        name: 'relationCustomFieldConfig',
        jsonKey: 'relationCustomFieldConfig',
        pointer: CustomFieldConfigRelationCustomFieldConfig
            .relationCustomFieldConfigPointer,
        get: _getRelationCustomFieldConfig,
        set: _setRelationCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigRelationCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([relationCustomFieldConfig.asObject]);

  static RelationCustomFieldConfig _getRelationCustomFieldConfig(
    CustomFieldConfigRelationCustomFieldConfig root,
  ) => root.relationCustomFieldConfig;

  static CustomFieldConfigRelationCustomFieldConfig
  _setRelationCustomFieldConfig(
    CustomFieldConfigRelationCustomFieldConfig root,
    RelationCustomFieldConfig value,
  ) => root.copyWith(relationCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigStringCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigStringCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigStringCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigStringCustomFieldConfig,
    StringCustomFieldConfig
  >
  stringCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigStringCustomFieldConfig,
        StringCustomFieldConfig
      >(
        name: 'stringCustomFieldConfig',
        jsonKey: 'stringCustomFieldConfig',
        pointer: CustomFieldConfigStringCustomFieldConfig
            .stringCustomFieldConfigPointer,
        get: _getStringCustomFieldConfig,
        set: _setStringCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigStringCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([stringCustomFieldConfig.asObject]);

  static StringCustomFieldConfig _getStringCustomFieldConfig(
    CustomFieldConfigStringCustomFieldConfig root,
  ) => root.stringCustomFieldConfig;

  static CustomFieldConfigStringCustomFieldConfig _setStringCustomFieldConfig(
    CustomFieldConfigStringCustomFieldConfig root,
    StringCustomFieldConfig value,
  ) => root.copyWith(stringCustomFieldConfig: value);
}

/// Typed field descriptors over [CustomFieldConfigTextCustomFieldConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CustomFieldConfigTextCustomFieldConfigFields.all`.
abstract final class CustomFieldConfigTextCustomFieldConfigFields {
  static const ZorphyField<
    CustomFieldConfigTextCustomFieldConfig,
    TextCustomFieldConfig
  >
  textCustomFieldConfig =
      ZorphyField<
        CustomFieldConfigTextCustomFieldConfig,
        TextCustomFieldConfig
      >(
        name: 'textCustomFieldConfig',
        jsonKey: 'textCustomFieldConfig',
        pointer:
            CustomFieldConfigTextCustomFieldConfig.textCustomFieldConfigPointer,
        get: _getTextCustomFieldConfig,
        set: _setTextCustomFieldConfig,
      );

  static final List<
    ZorphyField<CustomFieldConfigTextCustomFieldConfig, Object?>
  >
  all = List.unmodifiable([textCustomFieldConfig.asObject]);

  static TextCustomFieldConfig _getTextCustomFieldConfig(
    CustomFieldConfigTextCustomFieldConfig root,
  ) => root.textCustomFieldConfig;

  static CustomFieldConfigTextCustomFieldConfig _setTextCustomFieldConfig(
    CustomFieldConfigTextCustomFieldConfig root,
    TextCustomFieldConfig value,
  ) => root.copyWith(textCustomFieldConfig: value);
}

/// The reflection-free value descriptor for [CustomFieldConfigBooleanCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigBooleanCustomFieldConfigDescriptor
    implements
        ZorphyValueDescriptor<CustomFieldConfigBooleanCustomFieldConfig> {
  const _CustomFieldConfigBooleanCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigBooleanCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomFieldConfigBooleanCustomFieldConfig, Object?>(
      'booleanCustomFieldConfig',
      (entity) => entity.booleanCustomFieldConfig,
      (entity, value) => entity.copyWith(
        booleanCustomFieldConfig: value as BooleanCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigBooleanCustomFieldConfig.booleanCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigBooleanCustomFieldConfig.booleanCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigBooleanCustomFieldConfig';
  }

  List<
    ZorphyDescriptorField<CustomFieldConfigBooleanCustomFieldConfig, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<CustomFieldConfigBooleanCustomFieldConfig, Object?>(
        'booleanCustomFieldConfig',
        (entity) => entity.booleanCustomFieldConfig,
        (entity, value) => entity.copyWith(
          booleanCustomFieldConfig: value as BooleanCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CustomFieldConfigBooleanCustomFieldConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigBooleanCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfigBooleanCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CustomFieldConfigBooleanCustomFieldConfig,
    Object?
  >?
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

/// The reflection-free value descriptor for [CustomFieldConfigDateTimeCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigDateTimeCustomFieldConfigDescriptor
    implements
        ZorphyValueDescriptor<CustomFieldConfigDateTimeCustomFieldConfig> {
  const _CustomFieldConfigDateTimeCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigDateTimeCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomFieldConfigDateTimeCustomFieldConfig, Object?>(
      'dateTimeCustomFieldConfig',
      (entity) => entity.dateTimeCustomFieldConfig,
      (entity, value) => entity.copyWith(
        dateTimeCustomFieldConfig: value as DateTimeCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigDateTimeCustomFieldConfig.dateTimeCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigDateTimeCustomFieldConfig.dateTimeCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigDateTimeCustomFieldConfig';
  }

  List<
    ZorphyDescriptorField<CustomFieldConfigDateTimeCustomFieldConfig, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CustomFieldConfigDateTimeCustomFieldConfig,
        Object?
      >(
        'dateTimeCustomFieldConfig',
        (entity) => entity.dateTimeCustomFieldConfig,
        (entity, value) => entity.copyWith(
          dateTimeCustomFieldConfig: value as DateTimeCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CustomFieldConfigDateTimeCustomFieldConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigDateTimeCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfigDateTimeCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CustomFieldConfigDateTimeCustomFieldConfig,
    Object?
  >?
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

/// The reflection-free value descriptor for [CustomFieldConfigFloatCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigFloatCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<CustomFieldConfigFloatCustomFieldConfig> {
  const _CustomFieldConfigFloatCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigFloatCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomFieldConfigFloatCustomFieldConfig, Object?>(
      'floatCustomFieldConfig',
      (entity) => entity.floatCustomFieldConfig,
      (entity, value) => entity.copyWith(
        floatCustomFieldConfig: value as FloatCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigFloatCustomFieldConfig.floatCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigFloatCustomFieldConfig.floatCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigFloatCustomFieldConfig';
  }

  List<ZorphyDescriptorField<CustomFieldConfigFloatCustomFieldConfig, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<CustomFieldConfigFloatCustomFieldConfig, Object?>(
        'floatCustomFieldConfig',
        (entity) => entity.floatCustomFieldConfig,
        (entity, value) => entity.copyWith(
          floatCustomFieldConfig: value as FloatCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomFieldConfigFloatCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigFloatCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfigFloatCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CustomFieldConfigFloatCustomFieldConfig,
    Object?
  >?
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

/// The reflection-free value descriptor for [CustomFieldConfigIntCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigIntCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<CustomFieldConfigIntCustomFieldConfig> {
  const _CustomFieldConfigIntCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigIntCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomFieldConfigIntCustomFieldConfig, Object?>(
      'intCustomFieldConfig',
      (entity) => entity.intCustomFieldConfig,
      (entity, value) =>
          entity.copyWith(intCustomFieldConfig: value as IntCustomFieldConfig),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigIntCustomFieldConfig.intCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigIntCustomFieldConfig.intCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigIntCustomFieldConfig';
  }

  List<ZorphyDescriptorField<CustomFieldConfigIntCustomFieldConfig, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<CustomFieldConfigIntCustomFieldConfig, Object?>(
        'intCustomFieldConfig',
        (entity) => entity.intCustomFieldConfig,
        (entity, value) => entity.copyWith(
          intCustomFieldConfig: value as IntCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomFieldConfigIntCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigIntCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfigIntCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CustomFieldConfigIntCustomFieldConfig, Object?>?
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

/// The reflection-free value descriptor for [CustomFieldConfigLocaleStringCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigLocaleStringCustomFieldConfigDescriptor
    implements
        ZorphyValueDescriptor<CustomFieldConfigLocaleStringCustomFieldConfig> {
  const _CustomFieldConfigLocaleStringCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<
      CustomFieldConfigLocaleStringCustomFieldConfig,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      CustomFieldConfigLocaleStringCustomFieldConfig,
      Object?
    >(
      'localeStringCustomFieldConfig',
      (entity) => entity.localeStringCustomFieldConfig,
      (entity, value) => entity.copyWith(
        localeStringCustomFieldConfig: value as LocaleStringCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigLocaleStringCustomFieldConfig
        .localeStringCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigLocaleStringCustomFieldConfig
        .localeStringCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigLocaleStringCustomFieldConfig';
  }

  List<
    ZorphyDescriptorField<
      CustomFieldConfigLocaleStringCustomFieldConfig,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CustomFieldConfigLocaleStringCustomFieldConfig,
        Object?
      >(
        'localeStringCustomFieldConfig',
        (entity) => entity.localeStringCustomFieldConfig,
        (entity, value) => entity.copyWith(
          localeStringCustomFieldConfig: value as LocaleStringCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CustomFieldConfigLocaleStringCustomFieldConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigLocaleStringCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    CustomFieldConfigLocaleStringCustomFieldConfig,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CustomFieldConfigLocaleStringCustomFieldConfig,
    Object?
  >?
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

/// The reflection-free value descriptor for [CustomFieldConfigLocaleTextCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigLocaleTextCustomFieldConfigDescriptor
    implements
        ZorphyValueDescriptor<CustomFieldConfigLocaleTextCustomFieldConfig> {
  const _CustomFieldConfigLocaleTextCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigLocaleTextCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      CustomFieldConfigLocaleTextCustomFieldConfig,
      Object?
    >(
      'localeTextCustomFieldConfig',
      (entity) => entity.localeTextCustomFieldConfig,
      (entity, value) => entity.copyWith(
        localeTextCustomFieldConfig: value as LocaleTextCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigLocaleTextCustomFieldConfig
        .localeTextCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigLocaleTextCustomFieldConfig
        .localeTextCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigLocaleTextCustomFieldConfig';
  }

  List<
    ZorphyDescriptorField<CustomFieldConfigLocaleTextCustomFieldConfig, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CustomFieldConfigLocaleTextCustomFieldConfig,
        Object?
      >(
        'localeTextCustomFieldConfig',
        (entity) => entity.localeTextCustomFieldConfig,
        (entity, value) => entity.copyWith(
          localeTextCustomFieldConfig: value as LocaleTextCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CustomFieldConfigLocaleTextCustomFieldConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigLocaleTextCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<CustomFieldConfigLocaleTextCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CustomFieldConfigLocaleTextCustomFieldConfig,
    Object?
  >?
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

/// The reflection-free value descriptor for [CustomFieldConfigRelationCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigRelationCustomFieldConfigDescriptor
    implements
        ZorphyValueDescriptor<CustomFieldConfigRelationCustomFieldConfig> {
  const _CustomFieldConfigRelationCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigRelationCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomFieldConfigRelationCustomFieldConfig, Object?>(
      'relationCustomFieldConfig',
      (entity) => entity.relationCustomFieldConfig,
      (entity, value) => entity.copyWith(
        relationCustomFieldConfig: value as RelationCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigRelationCustomFieldConfig.relationCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigRelationCustomFieldConfig.relationCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigRelationCustomFieldConfig';
  }

  List<
    ZorphyDescriptorField<CustomFieldConfigRelationCustomFieldConfig, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        CustomFieldConfigRelationCustomFieldConfig,
        Object?
      >(
        'relationCustomFieldConfig',
        (entity) => entity.relationCustomFieldConfig,
        (entity, value) => entity.copyWith(
          relationCustomFieldConfig: value as RelationCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    CustomFieldConfigRelationCustomFieldConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigRelationCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfigRelationCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CustomFieldConfigRelationCustomFieldConfig,
    Object?
  >?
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

/// The reflection-free value descriptor for [CustomFieldConfigStringCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigStringCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<CustomFieldConfigStringCustomFieldConfig> {
  const _CustomFieldConfigStringCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigStringCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomFieldConfigStringCustomFieldConfig, Object?>(
      'stringCustomFieldConfig',
      (entity) => entity.stringCustomFieldConfig,
      (entity, value) => entity.copyWith(
        stringCustomFieldConfig: value as StringCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigStringCustomFieldConfig.stringCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigStringCustomFieldConfig.stringCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigStringCustomFieldConfig';
  }

  List<ZorphyDescriptorField<CustomFieldConfigStringCustomFieldConfig, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<CustomFieldConfigStringCustomFieldConfig, Object?>(
        'stringCustomFieldConfig',
        (entity) => entity.stringCustomFieldConfig,
        (entity, value) => entity.copyWith(
          stringCustomFieldConfig: value as StringCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomFieldConfigStringCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigStringCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfigStringCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    CustomFieldConfigStringCustomFieldConfig,
    Object?
  >?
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

/// The reflection-free value descriptor for [CustomFieldConfigTextCustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigTextCustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<CustomFieldConfigTextCustomFieldConfig> {
  const _CustomFieldConfigTextCustomFieldConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<CustomFieldConfigTextCustomFieldConfig, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<CustomFieldConfigTextCustomFieldConfig, Object?>(
      'textCustomFieldConfig',
      (entity) => entity.textCustomFieldConfig,
      (entity, value) => entity.copyWith(
        textCustomFieldConfig: value as TextCustomFieldConfig,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CustomFieldConfigTextCustomFieldConfig.textCustomFieldConfigPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CustomFieldConfigTextCustomFieldConfig.textCustomFieldConfigPointer,
  ];

  String get typeName {
    return 'CustomFieldConfigTextCustomFieldConfig';
  }

  List<ZorphyDescriptorField<CustomFieldConfigTextCustomFieldConfig, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<CustomFieldConfigTextCustomFieldConfig, Object?>(
        'textCustomFieldConfig',
        (entity) => entity.textCustomFieldConfig,
        (entity, value) => entity.copyWith(
          textCustomFieldConfig: value as TextCustomFieldConfig,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(CustomFieldConfigTextCustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfigTextCustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfigTextCustomFieldConfig, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CustomFieldConfigTextCustomFieldConfig, Object?>?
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

/// The reflection-free value descriptor for [CustomFieldConfig] (arrrrny/zorphy#1167).
final class _CustomFieldConfigDescriptor
    implements ZorphyValueDescriptor<CustomFieldConfig> {
  const _CustomFieldConfigDescriptor._();

  static final List<ZorphyDescriptorField<CustomFieldConfig, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'CustomFieldConfig';
  }

  List<ZorphyDescriptorField<CustomFieldConfig, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(CustomFieldConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CustomFieldConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CustomFieldConfig.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CustomFieldConfig, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CustomFieldConfig, Object?>?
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

extension CustomFieldConfigWhenE on CustomFieldConfig {
  T when<T>({
    required T Function(CustomFieldConfigBooleanCustomFieldConfig)
    customFieldConfigBooleanCustomFieldConfig,
    required T Function(CustomFieldConfigDateTimeCustomFieldConfig)
    customFieldConfigDateTimeCustomFieldConfig,
    required T Function(CustomFieldConfigFloatCustomFieldConfig)
    customFieldConfigFloatCustomFieldConfig,
    required T Function(CustomFieldConfigIntCustomFieldConfig)
    customFieldConfigIntCustomFieldConfig,
    required T Function(CustomFieldConfigLocaleStringCustomFieldConfig)
    customFieldConfigLocaleStringCustomFieldConfig,
    required T Function(CustomFieldConfigLocaleTextCustomFieldConfig)
    customFieldConfigLocaleTextCustomFieldConfig,
    required T Function(CustomFieldConfigRelationCustomFieldConfig)
    customFieldConfigRelationCustomFieldConfig,
    required T Function(CustomFieldConfigStringCustomFieldConfig)
    customFieldConfigStringCustomFieldConfig,
    required T Function(CustomFieldConfigTextCustomFieldConfig)
    customFieldConfigTextCustomFieldConfig,
  }) {
    return switch (this) {
      CustomFieldConfigBooleanCustomFieldConfig value =>
        customFieldConfigBooleanCustomFieldConfig(value),
      CustomFieldConfigDateTimeCustomFieldConfig value =>
        customFieldConfigDateTimeCustomFieldConfig(value),
      CustomFieldConfigFloatCustomFieldConfig value =>
        customFieldConfigFloatCustomFieldConfig(value),
      CustomFieldConfigIntCustomFieldConfig value =>
        customFieldConfigIntCustomFieldConfig(value),
      CustomFieldConfigLocaleStringCustomFieldConfig value =>
        customFieldConfigLocaleStringCustomFieldConfig(value),
      CustomFieldConfigLocaleTextCustomFieldConfig value =>
        customFieldConfigLocaleTextCustomFieldConfig(value),
      CustomFieldConfigRelationCustomFieldConfig value =>
        customFieldConfigRelationCustomFieldConfig(value),
      CustomFieldConfigStringCustomFieldConfig value =>
        customFieldConfigStringCustomFieldConfig(value),
      CustomFieldConfigTextCustomFieldConfig value =>
        customFieldConfigTextCustomFieldConfig(value),
    };
  }

  T maybeWhen<T>({
    T Function(CustomFieldConfigBooleanCustomFieldConfig)?
    customFieldConfigBooleanCustomFieldConfig,
    T Function(CustomFieldConfigDateTimeCustomFieldConfig)?
    customFieldConfigDateTimeCustomFieldConfig,
    T Function(CustomFieldConfigFloatCustomFieldConfig)?
    customFieldConfigFloatCustomFieldConfig,
    T Function(CustomFieldConfigIntCustomFieldConfig)?
    customFieldConfigIntCustomFieldConfig,
    T Function(CustomFieldConfigLocaleStringCustomFieldConfig)?
    customFieldConfigLocaleStringCustomFieldConfig,
    T Function(CustomFieldConfigLocaleTextCustomFieldConfig)?
    customFieldConfigLocaleTextCustomFieldConfig,
    T Function(CustomFieldConfigRelationCustomFieldConfig)?
    customFieldConfigRelationCustomFieldConfig,
    T Function(CustomFieldConfigStringCustomFieldConfig)?
    customFieldConfigStringCustomFieldConfig,
    T Function(CustomFieldConfigTextCustomFieldConfig)?
    customFieldConfigTextCustomFieldConfig,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is CustomFieldConfigBooleanCustomFieldConfig) {
      final callback = customFieldConfigBooleanCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigDateTimeCustomFieldConfig) {
      final callback = customFieldConfigDateTimeCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigFloatCustomFieldConfig) {
      final callback = customFieldConfigFloatCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigIntCustomFieldConfig) {
      final callback = customFieldConfigIntCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigLocaleStringCustomFieldConfig) {
      final callback = customFieldConfigLocaleStringCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigLocaleTextCustomFieldConfig) {
      final callback = customFieldConfigLocaleTextCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigRelationCustomFieldConfig) {
      final callback = customFieldConfigRelationCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigStringCustomFieldConfig) {
      final callback = customFieldConfigStringCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CustomFieldConfigTextCustomFieldConfig) {
      final callback = customFieldConfigTextCustomFieldConfig;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension CustomFieldConfigBooleanCustomFieldConfigMorphing
    on CustomFieldConfigBooleanCustomFieldConfig {
  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigDateTimeCustomFieldConfigMorphing
    on CustomFieldConfigDateTimeCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigFloatCustomFieldConfigMorphing
    on CustomFieldConfigFloatCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigIntCustomFieldConfigMorphing
    on CustomFieldConfigIntCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigLocaleStringCustomFieldConfigMorphing
    on CustomFieldConfigLocaleStringCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigLocaleTextCustomFieldConfigMorphing
    on CustomFieldConfigLocaleTextCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigRelationCustomFieldConfigMorphing
    on CustomFieldConfigRelationCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigStringCustomFieldConfigMorphing
    on CustomFieldConfigStringCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigTextCustomFieldConfig
  changeToCustomFieldConfigTextCustomFieldConfig({
    required TextCustomFieldConfig textCustomFieldConfig,
  }) {
    return CustomFieldConfigTextCustomFieldConfig.fromTrusted(
      textCustomFieldConfig: textCustomFieldConfig,
    );
  }
}

extension CustomFieldConfigTextCustomFieldConfigMorphing
    on CustomFieldConfigTextCustomFieldConfig {
  CustomFieldConfigBooleanCustomFieldConfig
  changeToCustomFieldConfigBooleanCustomFieldConfig({
    required BooleanCustomFieldConfig booleanCustomFieldConfig,
  }) {
    return CustomFieldConfigBooleanCustomFieldConfig.fromTrusted(
      booleanCustomFieldConfig: booleanCustomFieldConfig,
    );
  }

  CustomFieldConfigDateTimeCustomFieldConfig
  changeToCustomFieldConfigDateTimeCustomFieldConfig({
    required DateTimeCustomFieldConfig dateTimeCustomFieldConfig,
  }) {
    return CustomFieldConfigDateTimeCustomFieldConfig.fromTrusted(
      dateTimeCustomFieldConfig: dateTimeCustomFieldConfig,
    );
  }

  CustomFieldConfigFloatCustomFieldConfig
  changeToCustomFieldConfigFloatCustomFieldConfig({
    required FloatCustomFieldConfig floatCustomFieldConfig,
  }) {
    return CustomFieldConfigFloatCustomFieldConfig.fromTrusted(
      floatCustomFieldConfig: floatCustomFieldConfig,
    );
  }

  CustomFieldConfigIntCustomFieldConfig
  changeToCustomFieldConfigIntCustomFieldConfig({
    required IntCustomFieldConfig intCustomFieldConfig,
  }) {
    return CustomFieldConfigIntCustomFieldConfig.fromTrusted(
      intCustomFieldConfig: intCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleStringCustomFieldConfig
  changeToCustomFieldConfigLocaleStringCustomFieldConfig({
    required LocaleStringCustomFieldConfig localeStringCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleStringCustomFieldConfig.fromTrusted(
      localeStringCustomFieldConfig: localeStringCustomFieldConfig,
    );
  }

  CustomFieldConfigLocaleTextCustomFieldConfig
  changeToCustomFieldConfigLocaleTextCustomFieldConfig({
    required LocaleTextCustomFieldConfig localeTextCustomFieldConfig,
  }) {
    return CustomFieldConfigLocaleTextCustomFieldConfig.fromTrusted(
      localeTextCustomFieldConfig: localeTextCustomFieldConfig,
    );
  }

  CustomFieldConfigRelationCustomFieldConfig
  changeToCustomFieldConfigRelationCustomFieldConfig({
    required RelationCustomFieldConfig relationCustomFieldConfig,
  }) {
    return CustomFieldConfigRelationCustomFieldConfig.fromTrusted(
      relationCustomFieldConfig: relationCustomFieldConfig,
    );
  }

  CustomFieldConfigStringCustomFieldConfig
  changeToCustomFieldConfigStringCustomFieldConfig({
    required StringCustomFieldConfig stringCustomFieldConfig,
  }) {
    return CustomFieldConfigStringCustomFieldConfig.fromTrusted(
      stringCustomFieldConfig: stringCustomFieldConfig,
    );
  }
}

final class CustomFieldConfigWireCodecs {
  CustomFieldConfigWireCodecs._();

  static final ZorphyWireCodecTable<CustomFieldConfig>
  table = ZorphyWireCodecTable<CustomFieldConfig>(<
    ZorphyWireCodecEntry<CustomFieldConfig>
  >[
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_boolean_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigBooleanCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigBooleanCustomFieldConfig.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigBooleanCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_date_time_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigDateTimeCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigDateTimeCustomFieldConfig.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigDateTimeCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_float_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigFloatCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigFloatCustomFieldConfig.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigFloatCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_int_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigIntCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigIntCustomFieldConfig.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigIntCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_locale_string_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigLocaleStringCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigLocaleStringCustomFieldConfig.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigLocaleStringCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_locale_text_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigLocaleTextCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigLocaleTextCustomFieldConfig.fromWire(wire)
              .valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigLocaleTextCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_relation_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigRelationCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigRelationCustomFieldConfig.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigRelationCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_string_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigStringCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigStringCustomFieldConfig.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigStringCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
    ZorphyWireCodecEntry<CustomFieldConfig>(
      typeName: 'custom_field_config_text_custom_field_config',
      matches: (Object? value) =>
          value is CustomFieldConfigTextCustomFieldConfig,
      encode: (CustomFieldConfig value) => value.toWire(),
      decode: (Map<String, Object?> wire) =>
          CustomFieldConfigTextCustomFieldConfig.fromWire(wire).valueOrNull,
      decodeResult:
          (Map<String, Object?> wire, {ZorphyWireMode? mode, int? maxDepth}) =>
              CustomFieldConfigTextCustomFieldConfig.fromWire(
                wire,
                mode: mode ?? ZorphyWireMode.tolerant,
                maxDepth: maxDepth ?? 64,
              ),
    ),
  ]);
}
