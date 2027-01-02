// dart format width=80
part of 'get_active_channel_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetActiveChannelData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelData.fromTrusted({required this.activeChannel});

  final GetActiveChannelDataActiveChannel activeChannel;

  static const GetActiveChannelDataLenses lenses = GetActiveChannelDataLenses();

  static const ZorphyValueDescriptor<GetActiveChannelData> descriptor =
      _GetActiveChannelDataDescriptor._();

  static const String activeChannelPointer = '/activeChannel';

  GetActiveChannelDataCopyWith get copyWith =>
      _GetActiveChannelDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelData &&
        this.activeChannel == other.activeChannel;
  }

  @override
  int get hashCode => Object.hashAll([activeChannel]);

  @override
  String toString() => 'GetActiveChannelData(activeChannel: ${activeChannel})';

  static ZorphyBoundaryResult<GetActiveChannelData> fromWire(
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
      return BoundaryErr<GetActiveChannelData>(
        targetType: 'GetActiveChannelData',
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
        if (!<String>{'activeChannel'}.contains(key)) {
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
    final Object? raw_activeChannel = rawMap['activeChannel'];
    GetActiveChannelDataActiveChannel? _activeChannel;
    final map_activeChannel = _boundaryObject(
      raw_activeChannel,
      activeChannelPointer,
      violations,
    );
    if (map_activeChannel != null) {
      GetActiveChannelDataActiveChannel.fromWire(
        map_activeChannel,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _activeChannel = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, activeChannelPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelData>(
        targetType: 'GetActiveChannelData',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelData>(
      GetActiveChannelData.fromTrusted(activeChannel: _activeChannel!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelData',
      );
    }
    final map = <String, Object?>{};
    map['activeChannel'] = this.activeChannel.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveChannelData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/activeChannel/')) {
        final nested = GetActiveChannelDataActiveChannel.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<
              GetActiveChannelData,
              GetActiveChannelDataActiveChannel
            >(
              path: activeChannelPointer,
              get: (root) => root.activeChannel,
              set: (root, value) => root.copyWith(activeChannel: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      activeChannelPointer => ZorphyLens<GetActiveChannelData, Object?>(
        path: activeChannelPointer,
        get: (root) => root.activeChannel,
        set: (root, value) => root.copyWith(
          activeChannel: value as GetActiveChannelDataActiveChannel,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataCopyWith {
  GetActiveChannelData call({GetActiveChannelDataActiveChannel? activeChannel});
}

final class _GetActiveChannelDataCopyWith
    implements GetActiveChannelDataCopyWith {
  const _GetActiveChannelDataCopyWith(this._value);

  final GetActiveChannelData _value;

  @override
  GetActiveChannelData call({Object? activeChannel}) {
    _value;
    return GetActiveChannelData.fromTrusted(
      activeChannel: activeChannel == null
          ? _value.activeChannel
          : activeChannel as GetActiveChannelDataActiveChannel,
    );
  }
}

class GetActiveChannelDataMockData {
  GetActiveChannelDataMockData._();

  static GetActiveChannelData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelData.fromTrusted(
      activeChannel: GetActiveChannelDataActiveChannelMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetActiveChannelData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelData> list({int count = 10}) {
    return List<GetActiveChannelData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetActiveChannelDataWireFixtures {
  GetActiveChannelDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('activeChannel'));
    return maps;
  }
}

final class GetActiveChannelDataActiveChannel
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetActiveChannelDataActiveChannel.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.code,
    required this.token,
    required this.currencyCode,
    this.defaultTaxZone,
    this.defaultShippingZone,
    required this.defaultLanguageCode,
    List<LanguageCode>? availableLanguageCodes,
    required this.defaultCurrencyCode,
    required List<CurrencyCode> availableCurrencyCodes,
    this.trackInventory,
    this.outOfStockThreshold,
    required this.pricesIncludeTax,
    this.seller,
  }) : availableLanguageCodes = availableLanguageCodes == null
           ? null
           : List<LanguageCode>.unmodifiable(availableLanguageCodes),
       availableCurrencyCodes = List<CurrencyCode>.unmodifiable(
         availableCurrencyCodes,
       );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String code;

  final String token;

  final CurrencyCode currencyCode;

  final GetActiveChannelDataActiveChannelDefaultTaxZone? defaultTaxZone;

  final GetActiveChannelDataActiveChannelDefaultShippingZone?
  defaultShippingZone;

  final LanguageCode defaultLanguageCode;

  final List<LanguageCode>? availableLanguageCodes;

  final CurrencyCode defaultCurrencyCode;

  final List<CurrencyCode> availableCurrencyCodes;

  final bool? trackInventory;

  final int? outOfStockThreshold;

  final bool pricesIncludeTax;

  final GetActiveChannelDataActiveChannelSeller? seller;

  static const GetActiveChannelDataActiveChannelLenses lenses =
      GetActiveChannelDataActiveChannelLenses();

  static const ZorphyValueDescriptor<GetActiveChannelDataActiveChannel>
  descriptor = _GetActiveChannelDataActiveChannelDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String codePointer = '/code';

  static const String tokenPointer = '/token';

  static const String currencyCodePointer = '/currencyCode';

  static const String defaultTaxZonePointer = '/defaultTaxZone';

  static const String defaultShippingZonePointer = '/defaultShippingZone';

  static const String defaultLanguageCodePointer = '/defaultLanguageCode';

  static const String availableLanguageCodesPointer = '/availableLanguageCodes';

  static const String defaultCurrencyCodePointer = '/defaultCurrencyCode';

  static const String availableCurrencyCodesPointer = '/availableCurrencyCodes';

  static const String trackInventoryPointer = '/trackInventory';

  static const String outOfStockThresholdPointer = '/outOfStockThreshold';

  static const String pricesIncludeTaxPointer = '/pricesIncludeTax';

  static const String sellerPointer = '/seller';

  GetActiveChannelDataActiveChannelCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannel &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.code == other.code &&
        this.token == other.token &&
        this.currencyCode == other.currencyCode &&
        this.defaultTaxZone == other.defaultTaxZone &&
        this.defaultShippingZone == other.defaultShippingZone &&
        this.defaultLanguageCode == other.defaultLanguageCode &&
        ZorphyCollections.equals(
          this.availableLanguageCodes,
          other.availableLanguageCodes,
        ) &&
        this.defaultCurrencyCode == other.defaultCurrencyCode &&
        ZorphyCollections.equals(
          this.availableCurrencyCodes,
          other.availableCurrencyCodes,
        ) &&
        this.trackInventory == other.trackInventory &&
        this.outOfStockThreshold == other.outOfStockThreshold &&
        this.pricesIncludeTax == other.pricesIncludeTax &&
        this.seller == other.seller;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    code,
    token,
    currencyCode,
    defaultTaxZone,
    defaultShippingZone,
    defaultLanguageCode,
    ZorphyCollections.hash(availableLanguageCodes),
    defaultCurrencyCode,
    ZorphyCollections.hash(availableCurrencyCodes),
    trackInventory,
    outOfStockThreshold,
    pricesIncludeTax,
    seller,
  ]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannel(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, code: ${code}, token: ${token}, currencyCode: ${currencyCode}, defaultTaxZone: ${defaultTaxZone}, defaultShippingZone: ${defaultShippingZone}, defaultLanguageCode: ${defaultLanguageCode}, availableLanguageCodes: ${availableLanguageCodes}, defaultCurrencyCode: ${defaultCurrencyCode}, availableCurrencyCodes: ${availableCurrencyCodes}, trackInventory: ${trackInventory}, outOfStockThreshold: ${outOfStockThreshold}, pricesIncludeTax: ${pricesIncludeTax}, seller: ${seller})';

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannel> fromWire(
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
      return BoundaryErr<GetActiveChannelDataActiveChannel>(
        targetType: 'GetActiveChannelDataActiveChannel',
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
        if (!<String>{
          'id',
          'createdAt',
          'updatedAt',
          'code',
          'token',
          'currencyCode',
          'defaultTaxZone',
          'defaultShippingZone',
          'defaultLanguageCode',
          'availableLanguageCodes',
          'defaultCurrencyCode',
          'availableCurrencyCodes',
          'trackInventory',
          'outOfStockThreshold',
          'pricesIncludeTax',
          'seller',
        }.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    final Object? raw_currencyCode = rawMap['currencyCode'];
    final CurrencyCode? _currencyCode = _boundaryEnumFromWire<CurrencyCode>(
      CurrencyCode.values,
      raw_currencyCode,
      (v) => CurrencyCode.fromWire(v),
      currencyCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_defaultTaxZone = rawMap['defaultTaxZone'];
    GetActiveChannelDataActiveChannelDefaultTaxZone? _defaultTaxZone;
    if (raw_defaultTaxZone != null) {
      final map_defaultTaxZone = _boundaryObject(
        raw_defaultTaxZone,
        defaultTaxZonePointer,
        violations,
      );
      if (map_defaultTaxZone != null) {
        GetActiveChannelDataActiveChannelDefaultTaxZone.fromWire(
          map_defaultTaxZone,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _defaultTaxZone = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, defaultTaxZonePointer),
          ),
        );
      }
    }
    final Object? raw_defaultShippingZone = rawMap['defaultShippingZone'];
    GetActiveChannelDataActiveChannelDefaultShippingZone? _defaultShippingZone;
    if (raw_defaultShippingZone != null) {
      final map_defaultShippingZone = _boundaryObject(
        raw_defaultShippingZone,
        defaultShippingZonePointer,
        violations,
      );
      if (map_defaultShippingZone != null) {
        GetActiveChannelDataActiveChannelDefaultShippingZone.fromWire(
          map_defaultShippingZone,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _defaultShippingZone = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, defaultShippingZonePointer),
          ),
        );
      }
    }
    final Object? raw_defaultLanguageCode = rawMap['defaultLanguageCode'];
    final LanguageCode? _defaultLanguageCode =
        _boundaryEnumFromWire<LanguageCode>(
          LanguageCode.values,
          raw_defaultLanguageCode,
          (v) => LanguageCode.fromWire(v),
          defaultLanguageCodePointer,
          violations,
          mode: mode,
        );
    final Object? raw_availableLanguageCodes = rawMap['availableLanguageCodes'];
    List<LanguageCode>? _availableLanguageCodes;
    if (raw_availableLanguageCodes != null) {
      final list_availableLanguageCodes = _boundaryList(
        raw_availableLanguageCodes,
        availableLanguageCodesPointer,
        violations,
      );
      if (list_availableLanguageCodes != null) {
        final decoded_availableLanguageCodes = <LanguageCode>[];
        for (var i = 0; i < list_availableLanguageCodes.length; i++) {
          final path_availableLanguageCodes =
              availableLanguageCodesPointer + '[$i]';
          final element_availableLanguageCodes =
              _boundaryEnumFromWire<LanguageCode>(
                LanguageCode.values,
                list_availableLanguageCodes[i],
                (v) => LanguageCode.fromWire(v),
                path_availableLanguageCodes,
                violations,
                mode: mode,
              );
          if (element_availableLanguageCodes != null) {
            decoded_availableLanguageCodes.add(element_availableLanguageCodes);
          }
        }
        _availableLanguageCodes = decoded_availableLanguageCodes;
      }
    }
    final Object? raw_defaultCurrencyCode = rawMap['defaultCurrencyCode'];
    final CurrencyCode? _defaultCurrencyCode =
        _boundaryEnumFromWire<CurrencyCode>(
          CurrencyCode.values,
          raw_defaultCurrencyCode,
          (v) => CurrencyCode.fromWire(v),
          defaultCurrencyCodePointer,
          violations,
          mode: mode,
        );
    final Object? raw_availableCurrencyCodes = rawMap['availableCurrencyCodes'];
    List<CurrencyCode>? _availableCurrencyCodes;
    final list_availableCurrencyCodes = _boundaryList(
      raw_availableCurrencyCodes,
      availableCurrencyCodesPointer,
      violations,
    );
    if (list_availableCurrencyCodes != null) {
      final decoded_availableCurrencyCodes = <CurrencyCode>[];
      for (var i = 0; i < list_availableCurrencyCodes.length; i++) {
        final path_availableCurrencyCodes =
            availableCurrencyCodesPointer + '[$i]';
        final element_availableCurrencyCodes =
            _boundaryEnumFromWire<CurrencyCode>(
              CurrencyCode.values,
              list_availableCurrencyCodes[i],
              (v) => CurrencyCode.fromWire(v),
              path_availableCurrencyCodes,
              violations,
              mode: mode,
            );
        if (element_availableCurrencyCodes != null) {
          decoded_availableCurrencyCodes.add(element_availableCurrencyCodes);
        }
      }
      _availableCurrencyCodes = decoded_availableCurrencyCodes;
    }
    final Object? raw_trackInventory = rawMap['trackInventory'];
    bool? _trackInventory;
    if (raw_trackInventory != null) {
      _trackInventory = _boundaryAs<bool>(
        raw_trackInventory,
        trackInventoryPointer,
        violations,
      );
    }
    final Object? raw_outOfStockThreshold = rawMap['outOfStockThreshold'];
    int? _outOfStockThreshold;
    if (raw_outOfStockThreshold != null) {
      _outOfStockThreshold = _boundaryAs<int>(
        raw_outOfStockThreshold,
        outOfStockThresholdPointer,
        violations,
      );
    }
    final Object? raw_pricesIncludeTax = rawMap['pricesIncludeTax'];
    final bool? _pricesIncludeTax = _boundaryAs<bool>(
      raw_pricesIncludeTax,
      pricesIncludeTaxPointer,
      violations,
    );
    final Object? raw_seller = rawMap['seller'];
    GetActiveChannelDataActiveChannelSeller? _seller;
    if (raw_seller != null) {
      final map_seller = _boundaryObject(raw_seller, sellerPointer, violations);
      if (map_seller != null) {
        GetActiveChannelDataActiveChannelSeller.fromWire(
          map_seller,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _seller = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, sellerPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannel>(
        targetType: 'GetActiveChannelDataActiveChannel',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannel>(
      GetActiveChannelDataActiveChannel.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        code: _code!,
        token: _token!,
        currencyCode: _currencyCode!,
        defaultTaxZone: _defaultTaxZone,
        defaultShippingZone: _defaultShippingZone,
        defaultLanguageCode: _defaultLanguageCode!,
        availableLanguageCodes: _availableLanguageCodes,
        defaultCurrencyCode: _defaultCurrencyCode!,
        availableCurrencyCodes: _availableCurrencyCodes!,
        trackInventory: _trackInventory,
        outOfStockThreshold: _outOfStockThreshold,
        pricesIncludeTax: _pricesIncludeTax!,
        seller: _seller,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannel',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['code'] = this.code;
    map['token'] = this.token;
    map['currencyCode'] = this.currencyCode.toWire();
    final _defaultTaxZone = this.defaultTaxZone;
    if (_defaultTaxZone != null) {
      map['defaultTaxZone'] = _defaultTaxZone.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _defaultShippingZone = this.defaultShippingZone;
    if (_defaultShippingZone != null) {
      map['defaultShippingZone'] = _defaultShippingZone.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['defaultLanguageCode'] = this.defaultLanguageCode.toWire();
    final _availableLanguageCodes = this.availableLanguageCodes;
    if (_availableLanguageCodes != null) {
      map['availableLanguageCodes'] = _availableLanguageCodes
          .map((e) => e.toWire())
          .toList();
    }
    map['defaultCurrencyCode'] = this.defaultCurrencyCode.toWire();
    map['availableCurrencyCodes'] = this.availableCurrencyCodes
        .map((e) => e.toWire())
        .toList();
    final _trackInventory = this.trackInventory;
    if (_trackInventory != null) {
      map['trackInventory'] = _trackInventory;
    }
    final _outOfStockThreshold = this.outOfStockThreshold;
    if (_outOfStockThreshold != null) {
      map['outOfStockThreshold'] = _outOfStockThreshold;
    }
    map['pricesIncludeTax'] = this.pricesIncludeTax;
    final _seller = this.seller;
    if (_seller != null) {
      map['seller'] = _seller.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannel> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveChannelDataActiveChannel.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannel].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelDataActiveChannel, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/defaultTaxZone/')) {
        final nested =
            GetActiveChannelDataActiveChannelDefaultTaxZone.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultTaxZonePointer + nested.path,
          get: (root) {
            final defaultTaxZone = root.defaultTaxZone;
            return defaultTaxZone == null ? null : nested.get(defaultTaxZone);
          },
          set: (root, value) {
            final defaultTaxZone = root.defaultTaxZone;
            if (defaultTaxZone == null) return root;
            if (value == null) return root;
            return root.copyWith(
              defaultTaxZone: nested.set(defaultTaxZone, value),
            );
          },
        );
      }
      if (pointer.startsWith('/defaultShippingZone/')) {
        final nested =
            GetActiveChannelDataActiveChannelDefaultShippingZone.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultShippingZonePointer + nested.path,
          get: (root) {
            final defaultShippingZone = root.defaultShippingZone;
            return defaultShippingZone == null
                ? null
                : nested.get(defaultShippingZone);
          },
          set: (root, value) {
            final defaultShippingZone = root.defaultShippingZone;
            if (defaultShippingZone == null) return root;
            if (value == null) return root;
            return root.copyWith(
              defaultShippingZone: nested.set(defaultShippingZone, value),
            );
          },
        );
      }
      if (pointer.startsWith('/seller/')) {
        final nested = GetActiveChannelDataActiveChannelSeller.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: sellerPointer + nested.path,
          get: (root) {
            final seller = root.seller;
            return seller == null ? null : nested.get(seller);
          },
          set: (root, value) {
            final seller = root.seller;
            if (seller == null) return root;
            if (value == null) return root;
            return root.copyWith(seller: nested.set(seller, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      codePointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      tokenPointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      currencyCodePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: currencyCodePointer,
          get: (root) => root.currencyCode,
          set: (root, value) =>
              root.copyWith(currencyCode: value as CurrencyCode),
        ),
      defaultTaxZonePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultTaxZonePointer,
          get: (root) => root.defaultTaxZone,
          set: (root, value) => root.copyWith(
            defaultTaxZone:
                value as GetActiveChannelDataActiveChannelDefaultTaxZone?,
          ),
        ),
      defaultShippingZonePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultShippingZonePointer,
          get: (root) => root.defaultShippingZone,
          set: (root, value) => root.copyWith(
            defaultShippingZone:
                value as GetActiveChannelDataActiveChannelDefaultShippingZone?,
          ),
        ),
      defaultLanguageCodePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultLanguageCodePointer,
          get: (root) => root.defaultLanguageCode,
          set: (root, value) =>
              root.copyWith(defaultLanguageCode: value as LanguageCode),
        ),
      availableLanguageCodesPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: availableLanguageCodesPointer,
          get: (root) => root.availableLanguageCodes,
          set: (root, value) => root.copyWith(
            availableLanguageCodes: value as List<LanguageCode>?,
          ),
        ),
      defaultCurrencyCodePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: defaultCurrencyCodePointer,
          get: (root) => root.defaultCurrencyCode,
          set: (root, value) =>
              root.copyWith(defaultCurrencyCode: value as CurrencyCode),
        ),
      availableCurrencyCodesPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: availableCurrencyCodesPointer,
          get: (root) => root.availableCurrencyCodes,
          set: (root, value) => root.copyWith(
            availableCurrencyCodes: value as List<CurrencyCode>,
          ),
        ),
      trackInventoryPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: trackInventoryPointer,
          get: (root) => root.trackInventory,
          set: (root, value) => root.copyWith(trackInventory: value as bool?),
        ),
      outOfStockThresholdPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: outOfStockThresholdPointer,
          get: (root) => root.outOfStockThreshold,
          set: (root, value) =>
              root.copyWith(outOfStockThreshold: value as int?),
        ),
      pricesIncludeTaxPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
          path: pricesIncludeTaxPointer,
          get: (root) => root.pricesIncludeTax,
          set: (root, value) => root.copyWith(pricesIncludeTax: value as bool),
        ),
      sellerPointer => ZorphyLens<GetActiveChannelDataActiveChannel, Object?>(
        path: sellerPointer,
        get: (root) => root.seller,
        set: (root, value) => root.copyWith(
          seller: value as GetActiveChannelDataActiveChannelSeller?,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelCopyWith {
  GetActiveChannelDataActiveChannel call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? code,
    String? token,
    CurrencyCode? currencyCode,
    Object? defaultTaxZone = _sentinel,
    Object? defaultShippingZone = _sentinel,
    LanguageCode? defaultLanguageCode,
    Object? availableLanguageCodes = _sentinel,
    CurrencyCode? defaultCurrencyCode,
    List<CurrencyCode>? availableCurrencyCodes,
    Object? trackInventory = _sentinel,
    Object? outOfStockThreshold = _sentinel,
    bool? pricesIncludeTax,
    Object? seller = _sentinel,
  });
}

final class _GetActiveChannelDataActiveChannelCopyWith
    implements GetActiveChannelDataActiveChannelCopyWith {
  const _GetActiveChannelDataActiveChannelCopyWith(this._value);

  final GetActiveChannelDataActiveChannel _value;

  @override
  GetActiveChannelDataActiveChannel call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? code,
    Object? token,
    Object? currencyCode,
    Object? defaultTaxZone = _sentinel,
    Object? defaultShippingZone = _sentinel,
    Object? defaultLanguageCode,
    Object? availableLanguageCodes = _sentinel,
    Object? defaultCurrencyCode,
    Object? availableCurrencyCodes,
    Object? trackInventory = _sentinel,
    Object? outOfStockThreshold = _sentinel,
    Object? pricesIncludeTax,
    Object? seller = _sentinel,
  }) {
    _value;
    return GetActiveChannelDataActiveChannel.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      code: code == null ? _value.code : code as String,
      token: token == null ? _value.token : token as String,
      currencyCode: currencyCode == null
          ? _value.currencyCode
          : currencyCode as CurrencyCode,
      defaultTaxZone: _zorphyCopyWithIdentical(defaultTaxZone, _sentinel)
          ? _value.defaultTaxZone
          : defaultTaxZone as GetActiveChannelDataActiveChannelDefaultTaxZone?,
      defaultShippingZone:
          _zorphyCopyWithIdentical(defaultShippingZone, _sentinel)
          ? _value.defaultShippingZone
          : defaultShippingZone
                as GetActiveChannelDataActiveChannelDefaultShippingZone?,
      defaultLanguageCode: defaultLanguageCode == null
          ? _value.defaultLanguageCode
          : defaultLanguageCode as LanguageCode,
      availableLanguageCodes:
          _zorphyCopyWithIdentical(availableLanguageCodes, _sentinel)
          ? _value.availableLanguageCodes
          : availableLanguageCodes as List<LanguageCode>?,
      defaultCurrencyCode: defaultCurrencyCode == null
          ? _value.defaultCurrencyCode
          : defaultCurrencyCode as CurrencyCode,
      availableCurrencyCodes: availableCurrencyCodes == null
          ? _value.availableCurrencyCodes
          : availableCurrencyCodes as List<CurrencyCode>,
      trackInventory: _zorphyCopyWithIdentical(trackInventory, _sentinel)
          ? _value.trackInventory
          : trackInventory as bool?,
      outOfStockThreshold:
          _zorphyCopyWithIdentical(outOfStockThreshold, _sentinel)
          ? _value.outOfStockThreshold
          : outOfStockThreshold as int?,
      pricesIncludeTax: pricesIncludeTax == null
          ? _value.pricesIncludeTax
          : pricesIncludeTax as bool,
      seller: _zorphyCopyWithIdentical(seller, _sentinel)
          ? _value.seller
          : seller as GetActiveChannelDataActiveChannelSeller?,
    );
  }
}

class GetActiveChannelDataActiveChannelMockData {
  GetActiveChannelDataActiveChannelMockData._();

  static GetActiveChannelDataActiveChannel single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataActiveChannelMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelDataActiveChannel.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      code: 'code-${seed}',
      token: 'token-${seed}',
      currencyCode: CurrencyCode.values[seed % CurrencyCode.values.length],
      defaultTaxZone:
          GetActiveChannelDataActiveChannelDefaultTaxZoneMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      defaultShippingZone:
          GetActiveChannelDataActiveChannelDefaultShippingZoneMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      defaultLanguageCode:
          LanguageCode.values[seed % LanguageCode.values.length],
      availableLanguageCodes: [
        LanguageCode.values[seed % LanguageCode.values.length],
      ],
      defaultCurrencyCode:
          CurrencyCode.values[seed % CurrencyCode.values.length],
      availableCurrencyCodes: [
        CurrencyCode.values[seed % CurrencyCode.values.length],
      ],
      trackInventory: (seed + 417) % 2 == 0,
      outOfStockThreshold: seed % 97 + 442,
      pricesIncludeTax: (seed + 85) % 2 == 0,
      seller: GetActiveChannelDataActiveChannelSellerMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetActiveChannelDataActiveChannel? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannel> list({int count = 10}) {
    return List<GetActiveChannelDataActiveChannel>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetActiveChannelDataActiveChannelWireFixtures {
  GetActiveChannelDataActiveChannelWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('token'));
    maps.add(Map<String, Object?>.of(base)..['token'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('currencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('defaultLanguageCode'));
    maps.add(
      Map<String, Object?>.of(base)..['availableLanguageCodes'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..remove('defaultCurrencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('availableCurrencyCodes'));
    maps.add(
      Map<String, Object?>.of(base)..['availableCurrencyCodes'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..['trackInventory'] = 'not-a-bool');
    maps.add(
      Map<String, Object?>.of(base)..['outOfStockThreshold'] = 'not-an-int',
    );
    maps.add(Map<String, Object?>.of(base)..remove('pricesIncludeTax'));
    maps.add(
      Map<String, Object?>.of(base)..['pricesIncludeTax'] = 'not-a-bool',
    );
    return maps;
  }
}

final class GetActiveChannelDataActiveChannelDefaultTaxZone
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
    members,
  }) : members =
           List<
             GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
           >.unmodifiable(members);

  final String id;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  final List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers> members;

  static const GetActiveChannelDataActiveChannelDefaultTaxZoneLenses lenses =
      GetActiveChannelDataActiveChannelDefaultTaxZoneLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultTaxZone
  >
  descriptor = _GetActiveChannelDataActiveChannelDefaultTaxZoneDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String membersPointer = '/members';

  GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannelDefaultTaxZone &&
        this.id == other.id &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        ZorphyCollections.equals(this.members, other.members);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    createdAt,
    updatedAt,
    ZorphyCollections.hash(members),
  ]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultTaxZone(id: ${id}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, members: ${members})';

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultTaxZone>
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
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultTaxZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZone',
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
        if (!<String>{
          'id',
          'name',
          'createdAt',
          'updatedAt',
          'members',
        }.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_members = rawMap['members'];
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>? _members;
    final list_members = _boundaryList(raw_members, membersPointer, violations);
    if (list_members != null) {
      final decoded_members =
          <GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>[];
      for (var i = 0; i < list_members.length; i++) {
        final path_members = membersPointer + '[$i]';
        final element_members = _boundaryObject(
          list_members[i],
          path_members,
          violations,
        );
        if (element_members != null) {
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.fromWire(
            element_members,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_members.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_members),
            ),
          );
        }
      }
      _members = decoded_members;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultTaxZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZone',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannelDefaultTaxZone>(
      GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted(
        id: _id!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        members: _members!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultTaxZone',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['members'] = this.members
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultTaxZone>
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultTaxZone].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      membersPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>(
          path: membersPointer,
          get: (root) => root.members,
          set: (root, value) => root.copyWith(
            members:
                value
                    as List<
                      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith {
  GetActiveChannelDataActiveChannelDefaultTaxZone call({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>? members,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith
    implements GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneCopyWith(this._value);

  final GetActiveChannelDataActiveChannelDefaultTaxZone _value;

  @override
  GetActiveChannelDataActiveChannelDefaultTaxZone call({
    Object? id,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
    Object? members,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      members: members == null
          ? _value.members
          : members
                as List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultTaxZoneMockData {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMockData._();

  static GetActiveChannelDataActiveChannelDefaultTaxZone single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataActiveChannelDefaultTaxZoneMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      members: [
        ?GetActiveChannelDataActiveChannelDefaultTaxZoneMembersMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetActiveChannelDataActiveChannelDefaultTaxZone? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelDefaultTaxZone> list({
    int count = 10,
  }) {
    return List<GetActiveChannelDataActiveChannelDefaultTaxZone>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultTaxZoneWireFixtures {
  GetActiveChannelDataActiveChannelDefaultTaxZoneWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('members'));
    maps.add(Map<String, Object?>.of(base)..['members'] = 'not-a-list');
    return maps;
  }
}

final class GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.fromTrusted({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.enabled,
    required this.languageCode,
    required this.createdAt,
    required this.updatedAt,
    this.parentId,
    required List<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
    >
    translations,
  }) : translations =
           List<
             GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
           >.unmodifiable(translations);

  final String id;

  final String name;

  final String code;

  final String type;

  final bool enabled;

  final LanguageCode languageCode;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String? parentId;

  final List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>
  translations;

  static const GetActiveChannelDataActiveChannelDefaultTaxZoneMembersLenses
  lenses = GetActiveChannelDataActiveChannelDefaultTaxZoneMembersLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
  >
  descriptor =
      _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String codePointer = '/code';

  static const String typePointer = '/type';

  static const String enabledPointer = '/enabled';

  static const String languageCodePointer = '/languageCode';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String parentIdPointer = '/parentId';

  static const String translationsPointer = '/translations';

  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannelDefaultTaxZoneMembers &&
        this.id == other.id &&
        this.name == other.name &&
        this.code == other.code &&
        this.type == other.type &&
        this.enabled == other.enabled &&
        this.languageCode == other.languageCode &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.parentId == other.parentId &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    code,
    type,
    enabled,
    languageCode,
    createdAt,
    updatedAt,
    parentId,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultTaxZoneMembers(id: ${id}, name: ${name}, code: ${code}, type: ${type}, enabled: ${enabled}, languageCode: ${languageCode}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, parentId: ${parentId}, translations: ${translations})';

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
  >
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
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
      >(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZoneMembers',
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
        if (!<String>{
          'id',
          'name',
          'code',
          'type',
          'enabled',
          'languageCode',
          'createdAt',
          'updatedAt',
          'parentId',
          'translations',
        }.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_parentId = rawMap['parentId'];
    String? _parentId;
    if (raw_parentId != null) {
      _parentId = _boundaryAs<String>(
        raw_parentId,
        parentIdPointer,
        violations,
      );
    }
    final Object? raw_translations = rawMap['translations'];
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>?
    _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
          >[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
      >(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZoneMembers',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>(
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.fromTrusted(
        id: _id!,
        name: _name!,
        code: _code!,
        type: _type!,
        enabled: _enabled!,
        languageCode: _languageCode!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        parentId: _parentId,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultTaxZoneMembers',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['code'] = this.code;
    map['type'] = this.type;
    map['enabled'] = this.enabled;
    map['languageCode'] = this.languageCode.toWire();
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId;
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
  >
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultTaxZoneMembers].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      codePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      typePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      enabledPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: enabledPointer,
          get: (root) => root.enabled,
          set: (root, value) => root.copyWith(enabled: value as bool),
        ),
      languageCodePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      parentIdPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: parentIdPointer,
          get: (root) => root.parentId,
          set: (root, value) => root.copyWith(parentId: value as String?),
        ),
      translationsPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
          Object?
        >(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<
                      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersCopyWith {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembers call({
    String? id,
    String? name,
    String? code,
    String? type,
    bool? enabled,
    LanguageCode? languageCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? parentId = _sentinel,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>?
    translations,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersCopyWith
    implements GetActiveChannelDataActiveChannelDefaultTaxZoneMembersCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersCopyWith(
    this._value,
  );

  final GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _value;

  @override
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembers call({
    Object? id,
    Object? name,
    Object? code,
    Object? type,
    Object? enabled,
    Object? languageCode,
    Object? createdAt,
    Object? updatedAt,
    Object? parentId = _sentinel,
    Object? translations,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      code: code == null ? _value.code : code as String,
      type: type == null ? _value.type : type as String,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as String?,
      translations: translations == null
          ? _value.translations
          : translations
                as List<
                  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                >,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersMockData {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersMockData._();

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataActiveChannelDefaultTaxZoneMembersMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      code: 'code-${seed}',
      type: 'type-${seed}',
      enabled: (seed + 465) % 2 == 0,
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      parentId: 'parentid-${seed}',
      translations: [
        ?GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers> list({
    int count = 10,
  }) {
    return List<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
    >.generate(count, (index) => single(seed: index));
  }
}

class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersWireFixtures {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembersMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.fromTrusted({
    required this.id,
    required this.languageCode,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsLenses
  lenses =
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  >
  descriptor =
      _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsCopyWith
  get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, languageCode, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  >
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
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
      >(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations',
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
        if (!<String>{
          'id',
          'languageCode',
          'name',
          'createdAt',
          'updatedAt',
        }.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
      >(
        targetType: 'GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
    >(
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.fromTrusted(
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsCopyWith {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsCopyWith
    implements
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsCopyWith(
    this._value,
  );

  final GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _value;

  @override
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.fromTrusted(
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsMockData {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsMockData._();

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  single({int seed = 0, int depth = 0}) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  >
  list({int count = 10}) {
    return List<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
    >.generate(count, (index) => single(seed: index));
  }
}

class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsWireFixtures {
  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class GetActiveChannelDataActiveChannelDefaultShippingZone
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
    members,
  }) : members =
           List<
             GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
           >.unmodifiable(members);

  final String id;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  final List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
  members;

  static const GetActiveChannelDataActiveChannelDefaultShippingZoneLenses
  lenses = GetActiveChannelDataActiveChannelDefaultShippingZoneLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultShippingZone
  >
  descriptor =
      _GetActiveChannelDataActiveChannelDefaultShippingZoneDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String membersPointer = '/members';

  GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannelDefaultShippingZone &&
        this.id == other.id &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        ZorphyCollections.equals(this.members, other.members);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    createdAt,
    updatedAt,
    ZorphyCollections.hash(members),
  ]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultShippingZone(id: ${id}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, members: ${members})';

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZone
  >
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
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultShippingZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultShippingZone',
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
        if (!<String>{
          'id',
          'name',
          'createdAt',
          'updatedAt',
          'members',
        }.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_members = rawMap['members'];
    List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>? _members;
    final list_members = _boundaryList(raw_members, membersPointer, violations);
    if (list_members != null) {
      final decoded_members =
          <GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>[];
      for (var i = 0; i < list_members.length; i++) {
        final path_members = membersPointer + '[$i]';
        final element_members = _boundaryObject(
          list_members[i],
          path_members,
          violations,
        );
        if (element_members != null) {
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.fromWire(
            element_members,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_members.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_members),
            ),
          );
        }
      }
      _members = decoded_members;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannelDefaultShippingZone>(
        targetType: 'GetActiveChannelDataActiveChannelDefaultShippingZone',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannelDefaultShippingZone>(
      GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted(
        id: _id!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        members: _members!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultShippingZone',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['members'] = this.members
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZone
  >
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultShippingZone].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      membersPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZone,
          Object?
        >(
          path: membersPointer,
          get: (root) => root.members,
          set: (root, value) => root.copyWith(
            members:
                value
                    as List<
                      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith {
  GetActiveChannelDataActiveChannelDefaultShippingZone call({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>? members,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith
    implements GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneCopyWith(
    this._value,
  );

  final GetActiveChannelDataActiveChannelDefaultShippingZone _value;

  @override
  GetActiveChannelDataActiveChannelDefaultShippingZone call({
    Object? id,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
    Object? members,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      members: members == null
          ? _value.members
          : members
                as List<
                  GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
                >,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultShippingZoneMockData {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMockData._();

  static GetActiveChannelDataActiveChannelDefaultShippingZone single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataActiveChannelDefaultShippingZoneMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      members: [
        ?GetActiveChannelDataActiveChannelDefaultShippingZoneMembersMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetActiveChannelDataActiveChannelDefaultShippingZone? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelDefaultShippingZone> list({
    int count = 10,
  }) {
    return List<GetActiveChannelDataActiveChannelDefaultShippingZone>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultShippingZoneWireFixtures {
  GetActiveChannelDataActiveChannelDefaultShippingZoneWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('members'));
    maps.add(Map<String, Object?>.of(base)..['members'] = 'not-a-list');
    return maps;
  }
}

final class GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.fromTrusted({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.enabled,
    required this.languageCode,
    required this.createdAt,
    required this.updatedAt,
    this.parentId,
    required List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >
    translations,
  }) : translations =
           List<
             GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
           >.unmodifiable(translations);

  final String id;

  final String name;

  final String code;

  final String type;

  final bool enabled;

  final LanguageCode languageCode;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String? parentId;

  final List<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
  translations;

  static const GetActiveChannelDataActiveChannelDefaultShippingZoneMembersLenses
  lenses = GetActiveChannelDataActiveChannelDefaultShippingZoneMembersLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  >
  descriptor =
      _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String codePointer = '/code';

  static const String typePointer = '/type';

  static const String enabledPointer = '/enabled';

  static const String languageCodePointer = '/languageCode';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String parentIdPointer = '/parentId';

  static const String translationsPointer = '/translations';

  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersCopyWith
  get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is GetActiveChannelDataActiveChannelDefaultShippingZoneMembers &&
        this.id == other.id &&
        this.name == other.name &&
        this.code == other.code &&
        this.type == other.type &&
        this.enabled == other.enabled &&
        this.languageCode == other.languageCode &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.parentId == other.parentId &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    code,
    type,
    enabled,
    languageCode,
    createdAt,
    updatedAt,
    parentId,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultShippingZoneMembers(id: ${id}, name: ${name}, code: ${code}, type: ${type}, enabled: ${enabled}, languageCode: ${languageCode}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, parentId: ${parentId}, translations: ${translations})';

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  >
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
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
      >(
        targetType:
            'GetActiveChannelDataActiveChannelDefaultShippingZoneMembers',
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
        if (!<String>{
          'id',
          'name',
          'code',
          'type',
          'enabled',
          'languageCode',
          'createdAt',
          'updatedAt',
          'parentId',
          'translations',
        }.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_parentId = rawMap['parentId'];
    String? _parentId;
    if (raw_parentId != null) {
      _parentId = _boundaryAs<String>(
        raw_parentId,
        parentIdPointer,
        violations,
      );
    }
    final Object? raw_translations = rawMap['translations'];
    List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >?
    _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
          >[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
      >(
        targetType:
            'GetActiveChannelDataActiveChannelDefaultShippingZoneMembers',
        violations: violations,
      );
    }
    return BoundaryOk<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
    >(
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.fromTrusted(
        id: _id!,
        name: _name!,
        code: _code!,
        type: _type!,
        enabled: _enabled!,
        languageCode: _languageCode!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        parentId: _parentId,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultShippingZoneMembers',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['code'] = this.code;
    map['type'] = this.type;
    map['enabled'] = this.enabled;
    map['languageCode'] = this.languageCode.toWire();
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId;
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  >
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultShippingZoneMembers].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      codePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      typePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      enabledPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: enabledPointer,
          get: (root) => root.enabled,
          set: (root, value) => root.copyWith(enabled: value as bool),
        ),
      languageCodePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      parentIdPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: parentIdPointer,
          get: (root) => root.parentId,
          set: (root, value) => root.copyWith(parentId: value as String?),
        ),
      translationsPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
          Object?
        >(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<
                      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersCopyWith {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembers call({
    String? id,
    String? name,
    String? code,
    String? type,
    bool? enabled,
    LanguageCode? languageCode,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? parentId = _sentinel,
    List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >?
    translations,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersCopyWith
    implements
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersCopyWith(
    this._value,
  );

  final GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _value;

  @override
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembers call({
    Object? id,
    Object? name,
    Object? code,
    Object? type,
    Object? enabled,
    Object? languageCode,
    Object? createdAt,
    Object? updatedAt,
    Object? parentId = _sentinel,
    Object? translations,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      code: code == null ? _value.code : code as String,
      type: type == null ? _value.type : type as String,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as String?,
      translations: translations == null
          ? _value.translations
          : translations
                as List<
                  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                >,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersMockData {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersMockData._();

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetActiveChannelDataActiveChannelDefaultShippingZoneMembersMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      code: 'code-${seed}',
      type: 'type-${seed}',
      enabled: (seed + 465) % 2 == 0,
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      parentId: 'parentid-${seed}',
      translations: [
        ?GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
  list({int count = 10}) {
    return List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
    >.generate(count, (index) => single(seed: index));
  }
}

class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersWireFixtures {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembersMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.fromTrusted({
    required this.id,
    required this.languageCode,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsLenses
  lenses =
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsLenses();

  static const ZorphyValueDescriptor<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
  descriptor =
      _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsCopyWith
  get copyWith =>
      _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, languageCode, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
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
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
      >(
        targetType: 'GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations',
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
        if (!<String>{
          'id',
          'languageCode',
          'name',
          'createdAt',
          'updatedAt',
        }.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
      >(
        targetType: 'GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >(
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.fromTrusted(
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsCopyWith {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsCopyWith
    implements
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsCopyWith {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsCopyWith(
    this._value,
  );

  final GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _value;

  @override
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.fromTrusted(
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsMockData {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsMockData._();

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  single({int seed = 0, int depth = 0}) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
  list({int count = 10}) {
    return List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >.generate(count, (index) => single(seed: index));
  }
}

class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsWireFixtures {
  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class GetActiveChannelDataActiveChannelSeller
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetActiveChannelDataActiveChannelSeller.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String name;

  static const GetActiveChannelDataActiveChannelSellerLenses lenses =
      GetActiveChannelDataActiveChannelSellerLenses();

  static const ZorphyValueDescriptor<GetActiveChannelDataActiveChannelSeller>
  descriptor = _GetActiveChannelDataActiveChannelSellerDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String namePointer = '/name';

  GetActiveChannelDataActiveChannelSellerCopyWith get copyWith =>
      _GetActiveChannelDataActiveChannelSellerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetActiveChannelDataActiveChannelSeller &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([id, createdAt, updatedAt, name]);

  @override
  String toString() =>
      'GetActiveChannelDataActiveChannelSeller(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, name: ${name})';

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelSeller> fromWire(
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
      return BoundaryErr<GetActiveChannelDataActiveChannelSeller>(
        targetType: 'GetActiveChannelDataActiveChannelSeller',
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
        if (!<String>{'id', 'createdAt', 'updatedAt', 'name'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetActiveChannelDataActiveChannelSeller>(
        targetType: 'GetActiveChannelDataActiveChannelSeller',
        violations: violations,
      );
    }
    return BoundaryOk<GetActiveChannelDataActiveChannelSeller>(
      GetActiveChannelDataActiveChannelSeller.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetActiveChannelDataActiveChannelSeller',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<GetActiveChannelDataActiveChannelSeller> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetActiveChannelDataActiveChannelSeller.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetActiveChannelDataActiveChannelSeller].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      namePointer =>
        ZorphyLens<GetActiveChannelDataActiveChannelSeller, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetActiveChannelDataActiveChannelSellerCopyWith {
  GetActiveChannelDataActiveChannelSeller call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
  });
}

final class _GetActiveChannelDataActiveChannelSellerCopyWith
    implements GetActiveChannelDataActiveChannelSellerCopyWith {
  const _GetActiveChannelDataActiveChannelSellerCopyWith(this._value);

  final GetActiveChannelDataActiveChannelSeller _value;

  @override
  GetActiveChannelDataActiveChannelSeller call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? name,
  }) {
    _value;
    return GetActiveChannelDataActiveChannelSeller.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetActiveChannelDataActiveChannelSellerMockData {
  GetActiveChannelDataActiveChannelSellerMockData._();

  static GetActiveChannelDataActiveChannelSeller single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetActiveChannelDataActiveChannelSeller.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      name: 'name-${seed}',
    );
  }

  static GetActiveChannelDataActiveChannelSeller? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetActiveChannelDataActiveChannelSeller> list({int count = 10}) {
    return List<GetActiveChannelDataActiveChannelSeller>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetActiveChannelDataActiveChannelSellerWireFixtures {
  GetActiveChannelDataActiveChannelSellerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetActiveChannelDataActiveChannelSellerMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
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

/// Typed lenses over [GetActiveChannelData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataLenses {
  const GetActiveChannelDataLenses();

  ZorphyLens<GetActiveChannelData, GetActiveChannelDataActiveChannel>
  get activeChannel =>
      const ZorphyLens<GetActiveChannelData, GetActiveChannelDataActiveChannel>(
        path: GetActiveChannelData.activeChannelPointer,
        get: _getActiveChannel,
        set: _setActiveChannel,
      );

  static GetActiveChannelDataActiveChannel _getActiveChannel(
    GetActiveChannelData root,
  ) => root.activeChannel;

  static GetActiveChannelData _setActiveChannel(
    GetActiveChannelData root,
    GetActiveChannelDataActiveChannel value,
  ) => root.copyWith(activeChannel: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannel] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannel.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelLenses {
  const GetActiveChannelDataActiveChannelLenses();

  ZorphyLens<GetActiveChannelDataActiveChannel, String> get id =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, String>(
        path: GetActiveChannelDataActiveChannel.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetActiveChannelDataActiveChannel root) => root.id;

  static GetActiveChannelDataActiveChannel _setId(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, DateTime> get createdAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, DateTime>(
        path: GetActiveChannelDataActiveChannel.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannel root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannel _setCreatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, DateTime> get updatedAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, DateTime>(
        path: GetActiveChannelDataActiveChannel.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannel root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannel _setUpdatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, String> get code =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, String>(
        path: GetActiveChannelDataActiveChannel.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetActiveChannelDataActiveChannel root) => root.code;

  static GetActiveChannelDataActiveChannel _setCode(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, String> get token =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, String>(
        path: GetActiveChannelDataActiveChannel.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(GetActiveChannelDataActiveChannel root) => root.token;

  static GetActiveChannelDataActiveChannel _setToken(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(token: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>
  get currencyCode =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>(
        path: GetActiveChannelDataActiveChannel.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static CurrencyCode _getCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.currencyCode;

  static GetActiveChannelDataActiveChannel _setCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultTaxZone?
  >
  get defaultTaxZone =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultTaxZone?
      >(
        path: GetActiveChannelDataActiveChannel.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static GetActiveChannelDataActiveChannelDefaultTaxZone? _getDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultTaxZone;

  static GetActiveChannelDataActiveChannel _setDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultTaxZone? value,
  ) => root.copyWith(defaultTaxZone: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultShippingZone?
  >
  get defaultShippingZone =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultShippingZone?
      >(
        path: GetActiveChannelDataActiveChannel.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static GetActiveChannelDataActiveChannelDefaultShippingZone?
  _getDefaultShippingZone(GetActiveChannelDataActiveChannel root) =>
      root.defaultShippingZone;

  static GetActiveChannelDataActiveChannel _setDefaultShippingZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultShippingZone? value,
  ) => root.copyWith(defaultShippingZone: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, LanguageCode>
  get defaultLanguageCode =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, LanguageCode>(
        path: GetActiveChannelDataActiveChannel.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static LanguageCode _getDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultLanguageCode;

  static GetActiveChannelDataActiveChannel _setDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
    LanguageCode value,
  ) => root.copyWith(defaultLanguageCode: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, List<LanguageCode>?>
  get availableLanguageCodes =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, List<LanguageCode>?>(
        path: GetActiveChannelDataActiveChannel.availableLanguageCodesPointer,
        get: _getAvailableLanguageCodes,
        set: _setAvailableLanguageCodes,
      );

  static List<LanguageCode>? _getAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableLanguageCodes;

  static GetActiveChannelDataActiveChannel _setAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>
  get defaultCurrencyCode =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, CurrencyCode>(
        path: GetActiveChannelDataActiveChannel.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static CurrencyCode _getDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultCurrencyCode;

  static GetActiveChannelDataActiveChannel _setDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(defaultCurrencyCode: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, List<CurrencyCode>>
  get availableCurrencyCodes =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, List<CurrencyCode>>(
        path: GetActiveChannelDataActiveChannel.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static List<CurrencyCode> _getAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableCurrencyCodes;

  static GetActiveChannelDataActiveChannel _setAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, bool?> get trackInventory =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, bool?>(
        path: GetActiveChannelDataActiveChannel.trackInventoryPointer,
        get: _getTrackInventory,
        set: _setTrackInventory,
      );

  static bool? _getTrackInventory(GetActiveChannelDataActiveChannel root) =>
      root.trackInventory;

  static GetActiveChannelDataActiveChannel _setTrackInventory(
    GetActiveChannelDataActiveChannel root,
    bool? value,
  ) => root.copyWith(trackInventory: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, int?> get outOfStockThreshold =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, int?>(
        path: GetActiveChannelDataActiveChannel.outOfStockThresholdPointer,
        get: _getOutOfStockThreshold,
        set: _setOutOfStockThreshold,
      );

  static int? _getOutOfStockThreshold(GetActiveChannelDataActiveChannel root) =>
      root.outOfStockThreshold;

  static GetActiveChannelDataActiveChannel _setOutOfStockThreshold(
    GetActiveChannelDataActiveChannel root,
    int? value,
  ) => root.copyWith(outOfStockThreshold: value);

  ZorphyLens<GetActiveChannelDataActiveChannel, bool> get pricesIncludeTax =>
      const ZorphyLens<GetActiveChannelDataActiveChannel, bool>(
        path: GetActiveChannelDataActiveChannel.pricesIncludeTaxPointer,
        get: _getPricesIncludeTax,
        set: _setPricesIncludeTax,
      );

  static bool _getPricesIncludeTax(GetActiveChannelDataActiveChannel root) =>
      root.pricesIncludeTax;

  static GetActiveChannelDataActiveChannel _setPricesIncludeTax(
    GetActiveChannelDataActiveChannel root,
    bool value,
  ) => root.copyWith(pricesIncludeTax: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelSeller?
  >
  get seller =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelSeller?
      >(
        path: GetActiveChannelDataActiveChannel.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static GetActiveChannelDataActiveChannelSeller? _getSeller(
    GetActiveChannelDataActiveChannel root,
  ) => root.seller;

  static GetActiveChannelDataActiveChannel _setSeller(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelSeller? value,
  ) => root.copyWith(seller: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultTaxZone] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultTaxZone.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultTaxZoneLenses {
  const GetActiveChannelDataActiveChannelDefaultTaxZoneLenses();

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String> get id =>
      const ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetActiveChannelDataActiveChannelDefaultTaxZone root) =>
      root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String>
  get name =>
      const ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
  >
  get members =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZone.membersPointer,
        get: _getMembers,
        set: _setMembers,
      );

  static List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
  _getMembers(GetActiveChannelDataActiveChannelDefaultTaxZone root) =>
      root.members;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setMembers(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers> value,
  ) => root.copyWith(members: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultTaxZoneMembers] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersLenses {
  const GetActiveChannelDataActiveChannelDefaultTaxZoneMembersLenses();

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, String>
  get id =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, String>
  get name =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, String>
  get code =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.code;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, String>
  get type =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.type;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setType(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, bool>
  get enabled =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        bool
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.enabled;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setEnabled(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    bool value,
  ) => root.copyWith(enabled: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        LanguageCode
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, String?>
  get parentId =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String?
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String? _getParentId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.parentId;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setParentId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String? value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>
  >
  get translations =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  >
  _getTranslations(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.translations;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
  _setTranslations(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>
    value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsLenses {
  const GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsLenses();

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    String
  >
  get id =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        LanguageCode
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    String
  >
  get name =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    DateTime
  >
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    DateTime
  >
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultShippingZone] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultShippingZone.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultShippingZoneLenses {
  const GetActiveChannelDataActiveChannelDefaultShippingZoneLenses();

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, String>
  get id =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, String>
  get name =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZone, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZone
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
  >
  get members =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultShippingZone.membersPointer,
        get: _getMembers,
        set: _setMembers,
      );

  static List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
  _getMembers(GetActiveChannelDataActiveChannelDefaultShippingZone root) =>
      root.members;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setMembers(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers> value,
  ) => root.copyWith(members: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultShippingZoneMembers] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersLenses {
  const GetActiveChannelDataActiveChannelDefaultShippingZoneMembersLenses();

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  get id =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  get name =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  get code =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.code;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  get type =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.type;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setType(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers, bool>
  get enabled =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        bool
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.enabled;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setEnabled(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    bool value,
  ) => root.copyWith(enabled: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        LanguageCode
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    DateTime
  >
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    DateTime
  >
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        DateTime
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String?
  >
  get parentId =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String?
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String? _getParentId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.parentId;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setParentId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String? value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >
  >
  get translations =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        List<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        >
      >(
        path: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
  _getTranslations(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.translations;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setTranslations(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >
    value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsLenses {
  const GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsLenses();

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    String
  >
  get id =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        String
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        LanguageCode
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    String
  >
  get name =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        String
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    DateTime
  >
  get createdAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        DateTime
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    DateTime
  >
  get updatedAt =>
      const ZorphyLens<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        DateTime
      >(
        path:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetActiveChannelDataActiveChannelSeller] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetActiveChannelDataActiveChannelSeller.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetActiveChannelDataActiveChannelSellerLenses {
  const GetActiveChannelDataActiveChannelSellerLenses();

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, String> get id =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, String>(
        path: GetActiveChannelDataActiveChannelSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetActiveChannelDataActiveChannelSeller root) => root.id;

  static GetActiveChannelDataActiveChannelSeller _setId(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime> get createdAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime>(
        path: GetActiveChannelDataActiveChannelSeller.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannelSeller _setCreatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime> get updatedAt =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, DateTime>(
        path: GetActiveChannelDataActiveChannelSeller.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannelSeller _setUpdatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetActiveChannelDataActiveChannelSeller, String> get name =>
      const ZorphyLens<GetActiveChannelDataActiveChannelSeller, String>(
        path: GetActiveChannelDataActiveChannelSeller.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetActiveChannelDataActiveChannelSeller root) =>
      root.name;

  static GetActiveChannelDataActiveChannelSeller _setName(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetActiveChannelData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataFields.all`.
abstract final class GetActiveChannelDataFields {
  static const ZorphyField<
    GetActiveChannelData,
    GetActiveChannelDataActiveChannel
  >
  activeChannel =
      ZorphyField<GetActiveChannelData, GetActiveChannelDataActiveChannel>(
        name: 'activeChannel',
        jsonKey: 'activeChannel',
        pointer: GetActiveChannelData.activeChannelPointer,
        get: _getActiveChannel,
        set: _setActiveChannel,
      );

  static final List<ZorphyField<GetActiveChannelData, Object?>> all =
      List.unmodifiable([activeChannel.asObject]);

  static GetActiveChannelDataActiveChannel _getActiveChannel(
    GetActiveChannelData root,
  ) => root.activeChannel;

  static GetActiveChannelData _setActiveChannel(
    GetActiveChannelData root,
    GetActiveChannelDataActiveChannel value,
  ) => root.copyWith(activeChannel: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannel] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelFields.all`.
abstract final class GetActiveChannelDataActiveChannelFields {
  static const ZorphyField<GetActiveChannelDataActiveChannel, String> id =
      ZorphyField<GetActiveChannelDataActiveChannel, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveChannelDataActiveChannel.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, DateTime>
  createdAt = ZorphyField<GetActiveChannelDataActiveChannel, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetActiveChannelDataActiveChannel.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, DateTime>
  updatedAt = ZorphyField<GetActiveChannelDataActiveChannel, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetActiveChannelDataActiveChannel.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, String> code =
      ZorphyField<GetActiveChannelDataActiveChannel, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetActiveChannelDataActiveChannel.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, String> token =
      ZorphyField<GetActiveChannelDataActiveChannel, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: GetActiveChannelDataActiveChannel.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>
  currencyCode = ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>(
    name: 'currencyCode',
    jsonKey: 'currencyCode',
    pointer: GetActiveChannelDataActiveChannel.currencyCodePointer,
    get: _getCurrencyCode,
    set: _setCurrencyCode,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultTaxZone?
  >
  defaultTaxZone =
      ZorphyField<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultTaxZone?
      >(
        name: 'defaultTaxZone',
        jsonKey: 'defaultTaxZone',
        pointer: GetActiveChannelDataActiveChannel.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelDefaultShippingZone?
  >
  defaultShippingZone =
      ZorphyField<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelDefaultShippingZone?
      >(
        name: 'defaultShippingZone',
        jsonKey: 'defaultShippingZone',
        pointer: GetActiveChannelDataActiveChannel.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, LanguageCode>
  defaultLanguageCode =
      ZorphyField<GetActiveChannelDataActiveChannel, LanguageCode>(
        name: 'defaultLanguageCode',
        jsonKey: 'defaultLanguageCode',
        pointer: GetActiveChannelDataActiveChannel.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    List<LanguageCode>?
  >
  availableLanguageCodes =
      ZorphyField<GetActiveChannelDataActiveChannel, List<LanguageCode>?>(
        name: 'availableLanguageCodes',
        jsonKey: 'availableLanguageCodes',
        pointer:
            GetActiveChannelDataActiveChannel.availableLanguageCodesPointer,
        get: _getAvailableLanguageCodes,
        set: _setAvailableLanguageCodes,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>
  defaultCurrencyCode =
      ZorphyField<GetActiveChannelDataActiveChannel, CurrencyCode>(
        name: 'defaultCurrencyCode',
        jsonKey: 'defaultCurrencyCode',
        pointer: GetActiveChannelDataActiveChannel.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    List<CurrencyCode>
  >
  availableCurrencyCodes =
      ZorphyField<GetActiveChannelDataActiveChannel, List<CurrencyCode>>(
        name: 'availableCurrencyCodes',
        jsonKey: 'availableCurrencyCodes',
        pointer:
            GetActiveChannelDataActiveChannel.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannel, bool?>
  trackInventory = ZorphyField<GetActiveChannelDataActiveChannel, bool?>(
    name: 'trackInventory',
    jsonKey: 'trackInventory',
    pointer: GetActiveChannelDataActiveChannel.trackInventoryPointer,
    get: _getTrackInventory,
    set: _setTrackInventory,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, int?>
  outOfStockThreshold = ZorphyField<GetActiveChannelDataActiveChannel, int?>(
    name: 'outOfStockThreshold',
    jsonKey: 'outOfStockThreshold',
    pointer: GetActiveChannelDataActiveChannel.outOfStockThresholdPointer,
    get: _getOutOfStockThreshold,
    set: _setOutOfStockThreshold,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannel, bool>
  pricesIncludeTax = ZorphyField<GetActiveChannelDataActiveChannel, bool>(
    name: 'pricesIncludeTax',
    jsonKey: 'pricesIncludeTax',
    pointer: GetActiveChannelDataActiveChannel.pricesIncludeTaxPointer,
    get: _getPricesIncludeTax,
    set: _setPricesIncludeTax,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannel,
    GetActiveChannelDataActiveChannelSeller?
  >
  seller =
      ZorphyField<
        GetActiveChannelDataActiveChannel,
        GetActiveChannelDataActiveChannelSeller?
      >(
        name: 'seller',
        jsonKey: 'seller',
        pointer: GetActiveChannelDataActiveChannel.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static final List<ZorphyField<GetActiveChannelDataActiveChannel, Object?>>
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    code.asObject,
    token.asObject,
    currencyCode.asObject,
    defaultTaxZone.asObject,
    defaultShippingZone.asObject,
    defaultLanguageCode.asObject,
    availableLanguageCodes.asObject,
    defaultCurrencyCode.asObject,
    availableCurrencyCodes.asObject,
    trackInventory.asObject,
    outOfStockThreshold.asObject,
    pricesIncludeTax.asObject,
    seller.asObject,
  ]);

  static String _getId(GetActiveChannelDataActiveChannel root) => root.id;

  static GetActiveChannelDataActiveChannel _setId(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannel root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannel _setCreatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannel root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannel _setUpdatedAt(
    GetActiveChannelDataActiveChannel root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getCode(GetActiveChannelDataActiveChannel root) => root.code;

  static GetActiveChannelDataActiveChannel _setCode(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(code: value);

  static String _getToken(GetActiveChannelDataActiveChannel root) => root.token;

  static GetActiveChannelDataActiveChannel _setToken(
    GetActiveChannelDataActiveChannel root,
    String value,
  ) => root.copyWith(token: value);

  static CurrencyCode _getCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.currencyCode;

  static GetActiveChannelDataActiveChannel _setCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  static GetActiveChannelDataActiveChannelDefaultTaxZone? _getDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultTaxZone;

  static GetActiveChannelDataActiveChannel _setDefaultTaxZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultTaxZone? value,
  ) => root.copyWith(defaultTaxZone: value);

  static GetActiveChannelDataActiveChannelDefaultShippingZone?
  _getDefaultShippingZone(GetActiveChannelDataActiveChannel root) =>
      root.defaultShippingZone;

  static GetActiveChannelDataActiveChannel _setDefaultShippingZone(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelDefaultShippingZone? value,
  ) => root.copyWith(defaultShippingZone: value);

  static LanguageCode _getDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultLanguageCode;

  static GetActiveChannelDataActiveChannel _setDefaultLanguageCode(
    GetActiveChannelDataActiveChannel root,
    LanguageCode value,
  ) => root.copyWith(defaultLanguageCode: value);

  static List<LanguageCode>? _getAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableLanguageCodes;

  static GetActiveChannelDataActiveChannel _setAvailableLanguageCodes(
    GetActiveChannelDataActiveChannel root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  static CurrencyCode _getDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
  ) => root.defaultCurrencyCode;

  static GetActiveChannelDataActiveChannel _setDefaultCurrencyCode(
    GetActiveChannelDataActiveChannel root,
    CurrencyCode value,
  ) => root.copyWith(defaultCurrencyCode: value);

  static List<CurrencyCode> _getAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
  ) => root.availableCurrencyCodes;

  static GetActiveChannelDataActiveChannel _setAvailableCurrencyCodes(
    GetActiveChannelDataActiveChannel root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  static bool? _getTrackInventory(GetActiveChannelDataActiveChannel root) =>
      root.trackInventory;

  static GetActiveChannelDataActiveChannel _setTrackInventory(
    GetActiveChannelDataActiveChannel root,
    bool? value,
  ) => root.copyWith(trackInventory: value);

  static int? _getOutOfStockThreshold(GetActiveChannelDataActiveChannel root) =>
      root.outOfStockThreshold;

  static GetActiveChannelDataActiveChannel _setOutOfStockThreshold(
    GetActiveChannelDataActiveChannel root,
    int? value,
  ) => root.copyWith(outOfStockThreshold: value);

  static bool _getPricesIncludeTax(GetActiveChannelDataActiveChannel root) =>
      root.pricesIncludeTax;

  static GetActiveChannelDataActiveChannel _setPricesIncludeTax(
    GetActiveChannelDataActiveChannel root,
    bool value,
  ) => root.copyWith(pricesIncludeTax: value);

  static GetActiveChannelDataActiveChannelSeller? _getSeller(
    GetActiveChannelDataActiveChannel root,
  ) => root.seller;

  static GetActiveChannelDataActiveChannel _setSeller(
    GetActiveChannelDataActiveChannel root,
    GetActiveChannelDataActiveChannelSeller? value,
  ) => root.copyWith(seller: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultTaxZone] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultTaxZoneFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultTaxZoneFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    String
  >
  id = ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetActiveChannelDataActiveChannelDefaultTaxZone.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    String
  >
  name = ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetActiveChannelDataActiveChannelDefaultTaxZone.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    DateTime
  >
  createdAt =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZone.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    DateTime
  >
  updatedAt =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZone.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
  >
  members =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
      >(
        name: 'members',
        jsonKey: 'members',
        pointer: GetActiveChannelDataActiveChannelDefaultTaxZone.membersPointer,
        get: _getMembers,
        set: _setMembers,
      );

  static final List<
    ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZone, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    members.asObject,
  ]);

  static String _getId(GetActiveChannelDataActiveChannelDefaultTaxZone root) =>
      root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
  _getMembers(GetActiveChannelDataActiveChannelDefaultTaxZone root) =>
      root.members;

  static GetActiveChannelDataActiveChannelDefaultTaxZone _setMembers(
    GetActiveChannelDataActiveChannelDefaultTaxZone root,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers> value,
  ) => root.copyWith(members: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultTaxZoneMembers] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultTaxZoneMembersFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    String
  >
  id =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    String
  >
  name =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    String
  >
  code =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        name: 'code',
        jsonKey: 'code',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    String
  >
  type =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String
      >(
        name: 'type',
        jsonKey: 'type',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    bool
  >
  enabled =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, bool>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    String?
  >
  parentId =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        String?
      >(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>
  >
  translations =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    name.asObject,
    code.asObject,
    type.asObject,
    enabled.asObject,
    languageCode.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    parentId.asObject,
    translations.asObject,
  ]);

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(name: value);

  static String _getCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.code;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(code: value);

  static String _getType(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.type;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setType(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String value,
  ) => root.copyWith(type: value);

  static bool _getEnabled(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.enabled;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setEnabled(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    bool value,
  ) => root.copyWith(enabled: value);

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String? _getParentId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.parentId;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers _setParentId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    String? value,
  ) => root.copyWith(parentId: value);

  static List<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  >
  _getTranslations(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
  ) => root.translations;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
  _setTranslations(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers root,
    List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations>
    value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    String
  >
  id =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    String
  >
  name =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setId(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setName(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultShippingZone] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultShippingZoneFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultShippingZoneFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    String
  >
  id =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultShippingZone, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    String
  >
  name =
      ZorphyField<GetActiveChannelDataActiveChannelDefaultShippingZone, String>(
        name: 'name',
        jsonKey: 'name',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZone
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZone
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
  >
  members =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
      >(
        name: 'members',
        jsonKey: 'members',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZone.membersPointer,
        get: _getMembers,
        set: _setMembers,
      );

  static final List<
    ZorphyField<GetActiveChannelDataActiveChannelDefaultShippingZone, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    members.asObject,
  ]);

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers>
  _getMembers(GetActiveChannelDataActiveChannelDefaultShippingZone root) =>
      root.members;

  static GetActiveChannelDataActiveChannelDefaultShippingZone _setMembers(
    GetActiveChannelDataActiveChannelDefaultShippingZone root,
    List<GetActiveChannelDataActiveChannelDefaultShippingZoneMembers> value,
  ) => root.copyWith(members: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultShippingZoneMembers] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultShippingZoneMembersFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  id =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  name =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  code =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        name: 'code',
        jsonKey: 'code',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String
  >
  type =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String
      >(
        name: 'type',
        jsonKey: 'type',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    bool
  >
  enabled =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        bool
      >(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    String?
  >
  parentId =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        String?
      >(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >
  >
  translations =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        List<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        >
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
            .translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    name.asObject,
    code.asObject,
    type.asObject,
    enabled.asObject,
    languageCode.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    parentId.asObject,
    translations.asObject,
  ]);

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(name: value);

  static String _getCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.code;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(code: value);

  static String _getType(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.type;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers _setType(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String value,
  ) => root.copyWith(type: value);

  static bool _getEnabled(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.enabled;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setEnabled(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    bool value,
  ) => root.copyWith(enabled: value);

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String? _getParentId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.parentId;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setParentId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    String? value,
  ) => root.copyWith(parentId: value);

  static List<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
  _getTranslations(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
  ) => root.translations;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  _setTranslations(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers root,
    List<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    >
    value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsFields.all`.
abstract final class GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsFields {
  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    String
  >
  id =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    String
  >
  name =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.id;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setId(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.languageCode;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setLanguageCode(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.name;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setName(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.createdAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setCreatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
  ) => root.updatedAt;

  static GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  _setUpdatedAt(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetActiveChannelDataActiveChannelSeller] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetActiveChannelDataActiveChannelSellerFields.all`.
abstract final class GetActiveChannelDataActiveChannelSellerFields {
  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, String> id =
      ZorphyField<GetActiveChannelDataActiveChannelSeller, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetActiveChannelDataActiveChannelSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>
  createdAt = ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetActiveChannelDataActiveChannelSeller.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>
  updatedAt = ZorphyField<GetActiveChannelDataActiveChannelSeller, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetActiveChannelDataActiveChannelSeller.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetActiveChannelDataActiveChannelSeller, String>
  name = ZorphyField<GetActiveChannelDataActiveChannelSeller, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetActiveChannelDataActiveChannelSeller.namePointer,
    get: _getName,
    set: _setName,
  );

  static final List<
    ZorphyField<GetActiveChannelDataActiveChannelSeller, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    name.asObject,
  ]);

  static String _getId(GetActiveChannelDataActiveChannelSeller root) => root.id;

  static GetActiveChannelDataActiveChannelSeller _setId(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.createdAt;

  static GetActiveChannelDataActiveChannelSeller _setCreatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetActiveChannelDataActiveChannelSeller root) =>
      root.updatedAt;

  static GetActiveChannelDataActiveChannelSeller _setUpdatedAt(
    GetActiveChannelDataActiveChannelSeller root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getName(GetActiveChannelDataActiveChannelSeller root) =>
      root.name;

  static GetActiveChannelDataActiveChannelSeller _setName(
    GetActiveChannelDataActiveChannelSeller root,
    String value,
  ) => root.copyWith(name: value);
}

/// The reflection-free value descriptor for [GetActiveChannelData] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataDescriptor
    implements ZorphyValueDescriptor<GetActiveChannelData> {
  const _GetActiveChannelDataDescriptor._();

  static final List<ZorphyDescriptorField<GetActiveChannelData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'id',
      (entity) => entity.activeChannel.id,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(id: value as String),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'createdAt',
      (entity) => entity.activeChannel.createdAt,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          createdAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'updatedAt',
      (entity) => entity.activeChannel.updatedAt,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          updatedAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'code',
      (entity) => entity.activeChannel.code,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(code: value as String),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'token',
      (entity) => entity.activeChannel.token,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(token: value as String),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'currencyCode',
      (entity) => entity.activeChannel.currencyCode,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          currencyCode: value as CurrencyCode,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'id',
      (entity) => entity.activeChannel.defaultTaxZone != null
          ? entity.activeChannel.defaultTaxZone!.id
          : null,
      (entity, value) => entity.activeChannel.defaultTaxZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultTaxZone: entity.activeChannel.defaultTaxZone!.copyWith(
                  id: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'name',
      (entity) => entity.activeChannel.defaultTaxZone != null
          ? entity.activeChannel.defaultTaxZone!.name
          : null,
      (entity, value) => entity.activeChannel.defaultTaxZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultTaxZone: entity.activeChannel.defaultTaxZone!.copyWith(
                  name: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'createdAt',
      (entity) => entity.activeChannel.defaultTaxZone != null
          ? entity.activeChannel.defaultTaxZone!.createdAt
          : null,
      (entity, value) => entity.activeChannel.defaultTaxZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultTaxZone: entity.activeChannel.defaultTaxZone!.copyWith(
                  createdAt: value as DateTime,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'updatedAt',
      (entity) => entity.activeChannel.defaultTaxZone != null
          ? entity.activeChannel.defaultTaxZone!.updatedAt
          : null,
      (entity, value) => entity.activeChannel.defaultTaxZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultTaxZone: entity.activeChannel.defaultTaxZone!.copyWith(
                  updatedAt: value as DateTime,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'members',
      (entity) => entity.activeChannel.defaultTaxZone != null
          ? entity.activeChannel.defaultTaxZone!.members
          : null,
      (entity, value) => entity.activeChannel.defaultTaxZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultTaxZone: entity.activeChannel.defaultTaxZone!.copyWith(
                  members:
                      value
                          as List<
                            GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
                          >,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'id',
      (entity) => entity.activeChannel.defaultShippingZone != null
          ? entity.activeChannel.defaultShippingZone!.id
          : null,
      (entity, value) => entity.activeChannel.defaultShippingZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultShippingZone: entity.activeChannel.defaultShippingZone!
                    .copyWith(id: value as String),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'name',
      (entity) => entity.activeChannel.defaultShippingZone != null
          ? entity.activeChannel.defaultShippingZone!.name
          : null,
      (entity, value) => entity.activeChannel.defaultShippingZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultShippingZone: entity.activeChannel.defaultShippingZone!
                    .copyWith(name: value as String),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'createdAt',
      (entity) => entity.activeChannel.defaultShippingZone != null
          ? entity.activeChannel.defaultShippingZone!.createdAt
          : null,
      (entity, value) => entity.activeChannel.defaultShippingZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultShippingZone: entity.activeChannel.defaultShippingZone!
                    .copyWith(createdAt: value as DateTime),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'updatedAt',
      (entity) => entity.activeChannel.defaultShippingZone != null
          ? entity.activeChannel.defaultShippingZone!.updatedAt
          : null,
      (entity, value) => entity.activeChannel.defaultShippingZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultShippingZone: entity.activeChannel.defaultShippingZone!
                    .copyWith(updatedAt: value as DateTime),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'members',
      (entity) => entity.activeChannel.defaultShippingZone != null
          ? entity.activeChannel.defaultShippingZone!.members
          : null,
      (entity, value) => entity.activeChannel.defaultShippingZone != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                defaultShippingZone: entity.activeChannel.defaultShippingZone!
                    .copyWith(
                      members:
                          value
                              as List<
                                GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
                              >,
                    ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'defaultLanguageCode',
      (entity) => entity.activeChannel.defaultLanguageCode,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          defaultLanguageCode: value as LanguageCode,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'availableLanguageCodes',
      (entity) => entity.activeChannel.availableLanguageCodes,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          availableLanguageCodes: value as List<LanguageCode>?,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'defaultCurrencyCode',
      (entity) => entity.activeChannel.defaultCurrencyCode,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          defaultCurrencyCode: value as CurrencyCode,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'availableCurrencyCodes',
      (entity) => entity.activeChannel.availableCurrencyCodes,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          availableCurrencyCodes: value as List<CurrencyCode>,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'trackInventory',
      (entity) => entity.activeChannel.trackInventory,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          trackInventory: value as bool?,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'outOfStockThreshold',
      (entity) => entity.activeChannel.outOfStockThreshold,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          outOfStockThreshold: value as int?,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'pricesIncludeTax',
      (entity) => entity.activeChannel.pricesIncludeTax,
      (entity, value) => entity.copyWith(
        activeChannel: entity.activeChannel.copyWith(
          pricesIncludeTax: value as bool,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'id',
      (entity) => entity.activeChannel.seller != null
          ? entity.activeChannel.seller!.id
          : null,
      (entity, value) => entity.activeChannel.seller != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                seller: entity.activeChannel.seller!.copyWith(
                  id: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'createdAt',
      (entity) => entity.activeChannel.seller != null
          ? entity.activeChannel.seller!.createdAt
          : null,
      (entity, value) => entity.activeChannel.seller != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                seller: entity.activeChannel.seller!.copyWith(
                  createdAt: value as DateTime,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'updatedAt',
      (entity) => entity.activeChannel.seller != null
          ? entity.activeChannel.seller!.updatedAt
          : null,
      (entity, value) => entity.activeChannel.seller != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                seller: entity.activeChannel.seller!.copyWith(
                  updatedAt: value as DateTime,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelData, Object?>(
      'name',
      (entity) => entity.activeChannel.seller != null
          ? entity.activeChannel.seller!.name
          : null,
      (entity, value) => entity.activeChannel.seller != null
          ? entity.copyWith(
              activeChannel: entity.activeChannel.copyWith(
                seller: entity.activeChannel.seller!.copyWith(
                  name: value as String,
                ),
              ),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/activeChannel/id',
    '/activeChannel/createdAt',
    '/activeChannel/updatedAt',
    '/activeChannel/code',
    '/activeChannel/token',
    '/activeChannel/currencyCode',
    '/activeChannel/defaultTaxZone/id',
    '/activeChannel/defaultTaxZone/name',
    '/activeChannel/defaultTaxZone/createdAt',
    '/activeChannel/defaultTaxZone/updatedAt',
    '/activeChannel/defaultTaxZone/members',
    '/activeChannel/defaultShippingZone/id',
    '/activeChannel/defaultShippingZone/name',
    '/activeChannel/defaultShippingZone/createdAt',
    '/activeChannel/defaultShippingZone/updatedAt',
    '/activeChannel/defaultShippingZone/members',
    '/activeChannel/defaultLanguageCode',
    '/activeChannel/availableLanguageCodes',
    '/activeChannel/defaultCurrencyCode',
    '/activeChannel/availableCurrencyCodes',
    '/activeChannel/trackInventory',
    '/activeChannel/outOfStockThreshold',
    '/activeChannel/pricesIncludeTax',
    '/activeChannel/seller/id',
    '/activeChannel/seller/createdAt',
    '/activeChannel/seller/updatedAt',
    '/activeChannel/seller/name',
  ];

  static final List<String> _descriptorWirePointers = [
    '/activeChannel/id',
    '/activeChannel/createdAt',
    '/activeChannel/updatedAt',
    '/activeChannel/code',
    '/activeChannel/token',
    '/activeChannel/currencyCode',
    '/activeChannel/defaultTaxZone/id',
    '/activeChannel/defaultTaxZone/name',
    '/activeChannel/defaultTaxZone/createdAt',
    '/activeChannel/defaultTaxZone/updatedAt',
    '/activeChannel/defaultTaxZone/members',
    '/activeChannel/defaultShippingZone/id',
    '/activeChannel/defaultShippingZone/name',
    '/activeChannel/defaultShippingZone/createdAt',
    '/activeChannel/defaultShippingZone/updatedAt',
    '/activeChannel/defaultShippingZone/members',
    '/activeChannel/defaultLanguageCode',
    '/activeChannel/availableLanguageCodes',
    '/activeChannel/defaultCurrencyCode',
    '/activeChannel/availableCurrencyCodes',
    '/activeChannel/trackInventory',
    '/activeChannel/outOfStockThreshold',
    '/activeChannel/pricesIncludeTax',
    '/activeChannel/seller/id',
    '/activeChannel/seller/createdAt',
    '/activeChannel/seller/updatedAt',
    '/activeChannel/seller/name',
  ];

  String get typeName {
    return 'GetActiveChannelData';
  }

  List<ZorphyDescriptorField<GetActiveChannelData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetActiveChannelData, Object?>(
        'activeChannel',
        (entity) => entity.activeChannel,
        (entity, value) => entity.copyWith(
          activeChannel: value as GetActiveChannelDataActiveChannel,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveChannelData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetActiveChannelData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetActiveChannelData, Object?>?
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannel] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDescriptor
    implements ZorphyValueDescriptor<GetActiveChannelDataActiveChannel> {
  const _GetActiveChannelDataActiveChannelDescriptor._();

  static final List<
    ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'token',
      (entity) => entity.token,
      (entity, value) => entity.copyWith(token: value as String),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'currencyCode',
      (entity) => entity.currencyCode,
      (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'id',
      (entity) =>
          entity.defaultTaxZone != null ? entity.defaultTaxZone!.id : null,
      (entity, value) => entity.defaultTaxZone != null
          ? entity.copyWith(
              defaultTaxZone: entity.defaultTaxZone!.copyWith(
                id: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'name',
      (entity) =>
          entity.defaultTaxZone != null ? entity.defaultTaxZone!.name : null,
      (entity, value) => entity.defaultTaxZone != null
          ? entity.copyWith(
              defaultTaxZone: entity.defaultTaxZone!.copyWith(
                name: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'createdAt',
      (entity) => entity.defaultTaxZone != null
          ? entity.defaultTaxZone!.createdAt
          : null,
      (entity, value) => entity.defaultTaxZone != null
          ? entity.copyWith(
              defaultTaxZone: entity.defaultTaxZone!.copyWith(
                createdAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'updatedAt',
      (entity) => entity.defaultTaxZone != null
          ? entity.defaultTaxZone!.updatedAt
          : null,
      (entity, value) => entity.defaultTaxZone != null
          ? entity.copyWith(
              defaultTaxZone: entity.defaultTaxZone!.copyWith(
                updatedAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'members',
      (entity) =>
          entity.defaultTaxZone != null ? entity.defaultTaxZone!.members : null,
      (entity, value) => entity.defaultTaxZone != null
          ? entity.copyWith(
              defaultTaxZone: entity.defaultTaxZone!.copyWith(
                members:
                    value
                        as List<
                          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
                        >,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'id',
      (entity) => entity.defaultShippingZone != null
          ? entity.defaultShippingZone!.id
          : null,
      (entity, value) => entity.defaultShippingZone != null
          ? entity.copyWith(
              defaultShippingZone: entity.defaultShippingZone!.copyWith(
                id: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'name',
      (entity) => entity.defaultShippingZone != null
          ? entity.defaultShippingZone!.name
          : null,
      (entity, value) => entity.defaultShippingZone != null
          ? entity.copyWith(
              defaultShippingZone: entity.defaultShippingZone!.copyWith(
                name: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'createdAt',
      (entity) => entity.defaultShippingZone != null
          ? entity.defaultShippingZone!.createdAt
          : null,
      (entity, value) => entity.defaultShippingZone != null
          ? entity.copyWith(
              defaultShippingZone: entity.defaultShippingZone!.copyWith(
                createdAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'updatedAt',
      (entity) => entity.defaultShippingZone != null
          ? entity.defaultShippingZone!.updatedAt
          : null,
      (entity, value) => entity.defaultShippingZone != null
          ? entity.copyWith(
              defaultShippingZone: entity.defaultShippingZone!.copyWith(
                updatedAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'members',
      (entity) => entity.defaultShippingZone != null
          ? entity.defaultShippingZone!.members
          : null,
      (entity, value) => entity.defaultShippingZone != null
          ? entity.copyWith(
              defaultShippingZone: entity.defaultShippingZone!.copyWith(
                members:
                    value
                        as List<
                          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
                        >,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'defaultLanguageCode',
      (entity) => entity.defaultLanguageCode,
      (entity, value) =>
          entity.copyWith(defaultLanguageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'availableLanguageCodes',
      (entity) => entity.availableLanguageCodes,
      (entity, value) =>
          entity.copyWith(availableLanguageCodes: value as List<LanguageCode>?),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'defaultCurrencyCode',
      (entity) => entity.defaultCurrencyCode,
      (entity, value) =>
          entity.copyWith(defaultCurrencyCode: value as CurrencyCode),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'availableCurrencyCodes',
      (entity) => entity.availableCurrencyCodes,
      (entity, value) =>
          entity.copyWith(availableCurrencyCodes: value as List<CurrencyCode>),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'trackInventory',
      (entity) => entity.trackInventory,
      (entity, value) => entity.copyWith(trackInventory: value as bool?),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'outOfStockThreshold',
      (entity) => entity.outOfStockThreshold,
      (entity, value) => entity.copyWith(outOfStockThreshold: value as int?),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'pricesIncludeTax',
      (entity) => entity.pricesIncludeTax,
      (entity, value) => entity.copyWith(pricesIncludeTax: value as bool),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'id',
      (entity) => entity.seller != null ? entity.seller!.id : null,
      (entity, value) => entity.seller != null
          ? entity.copyWith(
              seller: entity.seller!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'createdAt',
      (entity) => entity.seller != null ? entity.seller!.createdAt : null,
      (entity, value) => entity.seller != null
          ? entity.copyWith(
              seller: entity.seller!.copyWith(createdAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'updatedAt',
      (entity) => entity.seller != null ? entity.seller!.updatedAt : null,
      (entity, value) => entity.seller != null
          ? entity.copyWith(
              seller: entity.seller!.copyWith(updatedAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
      'name',
      (entity) => entity.seller != null ? entity.seller!.name : null,
      (entity, value) => entity.seller != null
          ? entity.copyWith(
              seller: entity.seller!.copyWith(name: value as String),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannel.idPointer,
    GetActiveChannelDataActiveChannel.createdAtPointer,
    GetActiveChannelDataActiveChannel.updatedAtPointer,
    GetActiveChannelDataActiveChannel.codePointer,
    GetActiveChannelDataActiveChannel.tokenPointer,
    GetActiveChannelDataActiveChannel.currencyCodePointer,
    '/defaultTaxZone/id',
    '/defaultTaxZone/name',
    '/defaultTaxZone/createdAt',
    '/defaultTaxZone/updatedAt',
    '/defaultTaxZone/members',
    '/defaultShippingZone/id',
    '/defaultShippingZone/name',
    '/defaultShippingZone/createdAt',
    '/defaultShippingZone/updatedAt',
    '/defaultShippingZone/members',
    GetActiveChannelDataActiveChannel.defaultLanguageCodePointer,
    GetActiveChannelDataActiveChannel.availableLanguageCodesPointer,
    GetActiveChannelDataActiveChannel.defaultCurrencyCodePointer,
    GetActiveChannelDataActiveChannel.availableCurrencyCodesPointer,
    GetActiveChannelDataActiveChannel.trackInventoryPointer,
    GetActiveChannelDataActiveChannel.outOfStockThresholdPointer,
    GetActiveChannelDataActiveChannel.pricesIncludeTaxPointer,
    '/seller/id',
    '/seller/createdAt',
    '/seller/updatedAt',
    '/seller/name',
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannel.idPointer,
    GetActiveChannelDataActiveChannel.createdAtPointer,
    GetActiveChannelDataActiveChannel.updatedAtPointer,
    GetActiveChannelDataActiveChannel.codePointer,
    GetActiveChannelDataActiveChannel.tokenPointer,
    GetActiveChannelDataActiveChannel.currencyCodePointer,
    '/defaultTaxZone/id',
    '/defaultTaxZone/name',
    '/defaultTaxZone/createdAt',
    '/defaultTaxZone/updatedAt',
    '/defaultTaxZone/members',
    '/defaultShippingZone/id',
    '/defaultShippingZone/name',
    '/defaultShippingZone/createdAt',
    '/defaultShippingZone/updatedAt',
    '/defaultShippingZone/members',
    GetActiveChannelDataActiveChannel.defaultLanguageCodePointer,
    GetActiveChannelDataActiveChannel.availableLanguageCodesPointer,
    GetActiveChannelDataActiveChannel.defaultCurrencyCodePointer,
    GetActiveChannelDataActiveChannel.availableCurrencyCodesPointer,
    GetActiveChannelDataActiveChannel.trackInventoryPointer,
    GetActiveChannelDataActiveChannel.outOfStockThresholdPointer,
    GetActiveChannelDataActiveChannel.pricesIncludeTaxPointer,
    '/seller/id',
    '/seller/createdAt',
    '/seller/updatedAt',
    '/seller/name',
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannel';
  }

  List<ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'defaultTaxZone',
        (entity) => entity.defaultTaxZone,
        (entity, value) => entity.copyWith(
          defaultTaxZone:
              value as GetActiveChannelDataActiveChannelDefaultTaxZone?,
        ),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'defaultShippingZone',
        (entity) => entity.defaultShippingZone,
        (entity, value) => entity.copyWith(
          defaultShippingZone:
              value as GetActiveChannelDataActiveChannelDefaultShippingZone?,
        ),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'defaultLanguageCode',
        (entity) => entity.defaultLanguageCode,
        (entity, value) =>
            entity.copyWith(defaultLanguageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'availableLanguageCodes',
        (entity) => entity.availableLanguageCodes,
        (entity, value) => entity.copyWith(
          availableLanguageCodes: value as List<LanguageCode>?,
        ),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'defaultCurrencyCode',
        (entity) => entity.defaultCurrencyCode,
        (entity, value) =>
            entity.copyWith(defaultCurrencyCode: value as CurrencyCode),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'availableCurrencyCodes',
        (entity) => entity.availableCurrencyCodes,
        (entity, value) => entity.copyWith(
          availableCurrencyCodes: value as List<CurrencyCode>,
        ),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'trackInventory',
        (entity) => entity.trackInventory,
        (entity, value) => entity.copyWith(trackInventory: value as bool?),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'outOfStockThreshold',
        (entity) => entity.outOfStockThreshold,
        (entity, value) => entity.copyWith(outOfStockThreshold: value as int?),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'pricesIncludeTax',
        (entity) => entity.pricesIncludeTax,
        (entity, value) => entity.copyWith(pricesIncludeTax: value as bool),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>(
        'seller',
        (entity) => entity.seller,
        (entity, value) => entity.copyWith(
          seller: value as GetActiveChannelDataActiveChannelSeller?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveChannelDataActiveChannel entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannel> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannel.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetActiveChannelDataActiveChannel, Object?>?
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultTaxZone] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultTaxZoneDescriptor
    implements
        ZorphyValueDescriptor<GetActiveChannelDataActiveChannelDefaultTaxZone> {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZone,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZone,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZone,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZone,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZone,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZone,
      Object?
    >(
      'members',
      (entity) => entity.members,
      (entity, value) => entity.copyWith(
        members:
            value
                as List<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannelDefaultTaxZone.idPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.namePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.membersPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannelDefaultTaxZone.idPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.namePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZone.membersPointer,
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultTaxZone';
  }

  List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZone,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZone,
        Object?
      >(
        'members',
        (entity) => entity.members,
        (entity, value) => entity.copyWith(
          members:
              value
                  as List<
                    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultTaxZone entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultTaxZone>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultTaxZone.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultTaxZone,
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultTaxZoneMembers] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersDescriptor
    implements
        ZorphyValueDescriptor<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembers
        > {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String?),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value
                as List<
                  GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.idPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.namePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.codePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.typePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.enabledPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.parentIdPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.idPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.namePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.codePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.typePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.enabledPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.parentIdPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.translationsPointer,
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultTaxZoneMembers';
  }

  List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String?),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
        Object?
      >(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value
                  as List<
                    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultTaxZoneMembers>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembers.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembers,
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        > {
  const _GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .idPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .namePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .idPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .namePointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
        .updatedAtPointer,
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations';
  }

  List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultTaxZoneMembersTranslations,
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultShippingZone] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultShippingZoneDescriptor
    implements
        ZorphyValueDescriptor<
          GetActiveChannelDataActiveChannelDefaultShippingZone
        > {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZone,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZone,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZone,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZone,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZone,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZone,
      Object?
    >(
      'members',
      (entity) => entity.members,
      (entity, value) => entity.copyWith(
        members:
            value
                as List<
                  GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannelDefaultShippingZone.idPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.namePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.membersPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannelDefaultShippingZone.idPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.namePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZone.membersPointer,
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultShippingZone';
  }

  List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZone,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZone,
        Object?
      >(
        'members',
        (entity) => entity.members,
        (entity, value) => entity.copyWith(
          members:
              value
                  as List<
                    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultShippingZone entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannelDefaultShippingZone>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultShippingZone.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultShippingZone,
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultShippingZoneMembers] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersDescriptor
    implements
        ZorphyValueDescriptor<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        > {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'enabled',
      (entity) => entity.enabled,
      (entity, value) => entity.copyWith(enabled: value as bool),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String?),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value
                as List<
                  GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.idPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.namePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.codePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.typePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.enabledPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.parentIdPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.idPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.namePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.codePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.typePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.enabledPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .updatedAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.parentIdPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
        .translationsPointer,
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultShippingZoneMembers';
  }

  List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String?),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
        Object?
      >(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value
                  as List<
                    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembers.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembers,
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        > {
  const _GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .idPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .namePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .idPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .languageCodePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .namePointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .createdAtPointer,
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
        .updatedAtPointer,
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations';
  }

  List<
    ZorphyDescriptorField<
      GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
    entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelDefaultShippingZoneMembersTranslations,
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

/// The reflection-free value descriptor for [GetActiveChannelDataActiveChannelSeller] (arrrrny/zorphy#1167).
final class _GetActiveChannelDataActiveChannelSellerDescriptor
    implements ZorphyValueDescriptor<GetActiveChannelDataActiveChannelSeller> {
  const _GetActiveChannelDataActiveChannelSellerDescriptor._();

  static final List<
    ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetActiveChannelDataActiveChannelSeller.idPointer,
    GetActiveChannelDataActiveChannelSeller.createdAtPointer,
    GetActiveChannelDataActiveChannelSeller.updatedAtPointer,
    GetActiveChannelDataActiveChannelSeller.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetActiveChannelDataActiveChannelSeller.idPointer,
    GetActiveChannelDataActiveChannelSeller.createdAtPointer,
    GetActiveChannelDataActiveChannelSeller.updatedAtPointer,
    GetActiveChannelDataActiveChannelSeller.namePointer,
  ];

  String get typeName {
    return 'GetActiveChannelDataActiveChannelSeller';
  }

  List<ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetActiveChannelDataActiveChannelSeller entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetActiveChannelDataActiveChannelSeller> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetActiveChannelDataActiveChannelSeller.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetActiveChannelDataActiveChannelSeller, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetActiveChannelDataActiveChannelSeller,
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
