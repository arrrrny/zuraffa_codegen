// dart format width=80
part of 'get_channel_list_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetChannelListData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetChannelListData.fromTrusted({required this.channels});

  final GetChannelListDataChannels channels;

  static const GetChannelListDataLenses lenses = GetChannelListDataLenses();

  static const ZorphyValueDescriptor<GetChannelListData> descriptor =
      _GetChannelListDataDescriptor._();

  static const String channelsPointer = '/channels';

  GetChannelListDataCopyWith get copyWith => _GetChannelListDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetChannelListData && this.channels == other.channels;
  }

  @override
  int get hashCode => Object.hashAll([channels]);

  @override
  String toString() => 'GetChannelListData(channels: ${channels})';

  static ZorphyBoundaryResult<GetChannelListData> fromWire(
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
      return BoundaryErr<GetChannelListData>(
        targetType: 'GetChannelListData',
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
        if (!<String>{'channels'}.contains(key)) {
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
    final Object? raw_channels = rawMap['channels'];
    GetChannelListDataChannels? _channels;
    final map_channels = _boundaryObject(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (map_channels != null) {
      GetChannelListDataChannels.fromWire(
        map_channels,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _channels = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, channelsPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetChannelListData>(
        targetType: 'GetChannelListData',
        violations: violations,
      );
    }
    return BoundaryOk<GetChannelListData>(
      GetChannelListData.fromTrusted(channels: _channels!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetChannelListData',
      );
    }
    final map = <String, Object?>{};
    map['channels'] = this.channels.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<GetChannelListData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetChannelListData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetChannelListData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetChannelListData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/channels/')) {
        final nested = GetChannelListDataChannels.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetChannelListData, GetChannelListDataChannels>(
          path: channelsPointer,
          get: (root) => root.channels,
          set: (root, value) => root.copyWith(channels: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      channelsPointer => ZorphyLens<GetChannelListData, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) =>
            root.copyWith(channels: value as GetChannelListDataChannels),
      ),
      _ => null,
    };
  }
}

abstract interface class GetChannelListDataCopyWith {
  GetChannelListData call({GetChannelListDataChannels? channels});
}

final class _GetChannelListDataCopyWith implements GetChannelListDataCopyWith {
  const _GetChannelListDataCopyWith(this._value);

  final GetChannelListData _value;

  @override
  GetChannelListData call({Object? channels}) {
    _value;
    return GetChannelListData.fromTrusted(
      channels: channels == null
          ? _value.channels
          : channels as GetChannelListDataChannels,
    );
  }
}

class GetChannelListDataMockData {
  GetChannelListDataMockData._();

  static GetChannelListData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetChannelListDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetChannelListData.fromTrusted(
      channels: GetChannelListDataChannelsMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetChannelListData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetChannelListData> list({int count = 10}) {
    return List<GetChannelListData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetChannelListDataWireFixtures {
  GetChannelListDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetChannelListDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    return maps;
  }
}

final class GetChannelListDataChannels
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetChannelListDataChannels.fromTrusted({
    required List<GetChannelListDataChannelsItems> items,
    required this.totalItems,
  }) : items = List<GetChannelListDataChannelsItems>.unmodifiable(items);

  final List<GetChannelListDataChannelsItems> items;

  final int totalItems;

  static const GetChannelListDataChannelsLenses lenses =
      GetChannelListDataChannelsLenses();

  static const ZorphyValueDescriptor<GetChannelListDataChannels> descriptor =
      _GetChannelListDataChannelsDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  GetChannelListDataChannelsCopyWith get copyWith =>
      _GetChannelListDataChannelsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetChannelListDataChannels &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'GetChannelListDataChannels(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<GetChannelListDataChannels> fromWire(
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
      return BoundaryErr<GetChannelListDataChannels>(
        targetType: 'GetChannelListDataChannels',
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
        if (!<String>{'items', 'totalItems'}.contains(key)) {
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
    final Object? raw_items = rawMap['items'];
    List<GetChannelListDataChannelsItems>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <GetChannelListDataChannelsItems>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          GetChannelListDataChannelsItems.fromWire(
            element_items,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_items.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_items),
            ),
          );
        }
      }
      _items = decoded_items;
    }
    final Object? raw_totalItems = rawMap['totalItems'];
    final int? _totalItems = _boundaryAs<int>(
      raw_totalItems,
      totalItemsPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<GetChannelListDataChannels>(
        targetType: 'GetChannelListDataChannels',
        violations: violations,
      );
    }
    return BoundaryOk<GetChannelListDataChannels>(
      GetChannelListDataChannels.fromTrusted(
        items: _items!,
        totalItems: _totalItems!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetChannelListDataChannels',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<GetChannelListDataChannels> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetChannelListDataChannels.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetChannelListDataChannels].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetChannelListDataChannels, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<GetChannelListDataChannels, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(
          items: value as List<GetChannelListDataChannelsItems>,
        ),
      ),
      totalItemsPointer => ZorphyLens<GetChannelListDataChannels, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class GetChannelListDataChannelsCopyWith {
  GetChannelListDataChannels call({
    List<GetChannelListDataChannelsItems>? items,
    int? totalItems,
  });
}

final class _GetChannelListDataChannelsCopyWith
    implements GetChannelListDataChannelsCopyWith {
  const _GetChannelListDataChannelsCopyWith(this._value);

  final GetChannelListDataChannels _value;

  @override
  GetChannelListDataChannels call({Object? items, Object? totalItems}) {
    _value;
    return GetChannelListDataChannels.fromTrusted(
      items: items == null
          ? _value.items
          : items as List<GetChannelListDataChannelsItems>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class GetChannelListDataChannelsMockData {
  GetChannelListDataChannelsMockData._();

  static GetChannelListDataChannels single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetChannelListDataChannelsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetChannelListDataChannels.fromTrusted(
      items: [
        ?GetChannelListDataChannelsItemsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      totalItems: seed % 97 + 372,
    );
  }

  static GetChannelListDataChannels? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetChannelListDataChannels> list({int count = 10}) {
    return List<GetChannelListDataChannels>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetChannelListDataChannelsWireFixtures {
  GetChannelListDataChannelsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetChannelListDataChannelsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('items'));
    maps.add(Map<String, Object?>.of(base)..['items'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('totalItems'));
    maps.add(Map<String, Object?>.of(base)..['totalItems'] = 'not-an-int');
    return maps;
  }
}

final class GetChannelListDataChannelsItems
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetChannelListDataChannelsItems.fromTrusted({
    required this.id,
    required this.code,
    required this.token,
    required this.defaultLanguageCode,
    List<LanguageCode>? availableLanguageCodes,
    required this.defaultCurrencyCode,
    required List<CurrencyCode> availableCurrencyCodes,
    required this.pricesIncludeTax,
    this.defaultTaxZone,
    this.defaultShippingZone,
    this.seller,
  }) : availableLanguageCodes = availableLanguageCodes == null
           ? null
           : List<LanguageCode>.unmodifiable(availableLanguageCodes),
       availableCurrencyCodes = List<CurrencyCode>.unmodifiable(
         availableCurrencyCodes,
       );

  final String id;

  final String code;

  final String token;

  final LanguageCode defaultLanguageCode;

  final List<LanguageCode>? availableLanguageCodes;

  final CurrencyCode defaultCurrencyCode;

  final List<CurrencyCode> availableCurrencyCodes;

  final bool pricesIncludeTax;

  final GetChannelListDataChannelsItemsDefaultTaxZone? defaultTaxZone;

  final GetChannelListDataChannelsItemsDefaultShippingZone? defaultShippingZone;

  final GetChannelListDataChannelsItemsSeller? seller;

  static const GetChannelListDataChannelsItemsLenses lenses =
      GetChannelListDataChannelsItemsLenses();

  static const ZorphyValueDescriptor<GetChannelListDataChannelsItems>
  descriptor = _GetChannelListDataChannelsItemsDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  static const String tokenPointer = '/token';

  static const String defaultLanguageCodePointer = '/defaultLanguageCode';

  static const String availableLanguageCodesPointer = '/availableLanguageCodes';

  static const String defaultCurrencyCodePointer = '/defaultCurrencyCode';

  static const String availableCurrencyCodesPointer = '/availableCurrencyCodes';

  static const String pricesIncludeTaxPointer = '/pricesIncludeTax';

  static const String defaultTaxZonePointer = '/defaultTaxZone';

  static const String defaultShippingZonePointer = '/defaultShippingZone';

  static const String sellerPointer = '/seller';

  GetChannelListDataChannelsItemsCopyWith get copyWith =>
      _GetChannelListDataChannelsItemsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetChannelListDataChannelsItems &&
        this.id == other.id &&
        this.code == other.code &&
        this.token == other.token &&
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
        this.pricesIncludeTax == other.pricesIncludeTax &&
        this.defaultTaxZone == other.defaultTaxZone &&
        this.defaultShippingZone == other.defaultShippingZone &&
        this.seller == other.seller;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    code,
    token,
    defaultLanguageCode,
    ZorphyCollections.hash(availableLanguageCodes),
    defaultCurrencyCode,
    ZorphyCollections.hash(availableCurrencyCodes),
    pricesIncludeTax,
    defaultTaxZone,
    defaultShippingZone,
    seller,
  ]);

  @override
  String toString() =>
      'GetChannelListDataChannelsItems(id: ${id}, code: ${code}, token: ${token}, defaultLanguageCode: ${defaultLanguageCode}, availableLanguageCodes: ${availableLanguageCodes}, defaultCurrencyCode: ${defaultCurrencyCode}, availableCurrencyCodes: ${availableCurrencyCodes}, pricesIncludeTax: ${pricesIncludeTax}, defaultTaxZone: ${defaultTaxZone}, defaultShippingZone: ${defaultShippingZone}, seller: ${seller})';

  static ZorphyBoundaryResult<GetChannelListDataChannelsItems> fromWire(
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
      return BoundaryErr<GetChannelListDataChannelsItems>(
        targetType: 'GetChannelListDataChannelsItems',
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
          'code',
          'token',
          'defaultLanguageCode',
          'availableLanguageCodes',
          'defaultCurrencyCode',
          'availableCurrencyCodes',
          'pricesIncludeTax',
          'defaultTaxZone',
          'defaultShippingZone',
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
    final Object? raw_pricesIncludeTax = rawMap['pricesIncludeTax'];
    final bool? _pricesIncludeTax = _boundaryAs<bool>(
      raw_pricesIncludeTax,
      pricesIncludeTaxPointer,
      violations,
    );
    final Object? raw_defaultTaxZone = rawMap['defaultTaxZone'];
    GetChannelListDataChannelsItemsDefaultTaxZone? _defaultTaxZone;
    if (raw_defaultTaxZone != null) {
      final map_defaultTaxZone = _boundaryObject(
        raw_defaultTaxZone,
        defaultTaxZonePointer,
        violations,
      );
      if (map_defaultTaxZone != null) {
        GetChannelListDataChannelsItemsDefaultTaxZone.fromWire(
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
    GetChannelListDataChannelsItemsDefaultShippingZone? _defaultShippingZone;
    if (raw_defaultShippingZone != null) {
      final map_defaultShippingZone = _boundaryObject(
        raw_defaultShippingZone,
        defaultShippingZonePointer,
        violations,
      );
      if (map_defaultShippingZone != null) {
        GetChannelListDataChannelsItemsDefaultShippingZone.fromWire(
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
    final Object? raw_seller = rawMap['seller'];
    GetChannelListDataChannelsItemsSeller? _seller;
    if (raw_seller != null) {
      final map_seller = _boundaryObject(raw_seller, sellerPointer, violations);
      if (map_seller != null) {
        GetChannelListDataChannelsItemsSeller.fromWire(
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
      return BoundaryErr<GetChannelListDataChannelsItems>(
        targetType: 'GetChannelListDataChannelsItems',
        violations: violations,
      );
    }
    return BoundaryOk<GetChannelListDataChannelsItems>(
      GetChannelListDataChannelsItems.fromTrusted(
        id: _id!,
        code: _code!,
        token: _token!,
        defaultLanguageCode: _defaultLanguageCode!,
        availableLanguageCodes: _availableLanguageCodes,
        defaultCurrencyCode: _defaultCurrencyCode!,
        availableCurrencyCodes: _availableCurrencyCodes!,
        pricesIncludeTax: _pricesIncludeTax!,
        defaultTaxZone: _defaultTaxZone,
        defaultShippingZone: _defaultShippingZone,
        seller: _seller,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetChannelListDataChannelsItems',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    map['token'] = this.token;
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
    map['pricesIncludeTax'] = this.pricesIncludeTax;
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
    final _seller = this.seller;
    if (_seller != null) {
      map['seller'] = _seller.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<GetChannelListDataChannelsItems> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetChannelListDataChannelsItems.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetChannelListDataChannelsItems].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetChannelListDataChannelsItems, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/defaultTaxZone/')) {
        final nested =
            GetChannelListDataChannelsItemsDefaultTaxZone.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetChannelListDataChannelsItems, Object?>(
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
            GetChannelListDataChannelsItemsDefaultShippingZone.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetChannelListDataChannelsItems, Object?>(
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
        final nested = GetChannelListDataChannelsItemsSeller.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<GetChannelListDataChannelsItems, Object?>(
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
      idPointer => ZorphyLens<GetChannelListDataChannelsItems, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      codePointer => ZorphyLens<GetChannelListDataChannelsItems, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      tokenPointer => ZorphyLens<GetChannelListDataChannelsItems, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      defaultLanguageCodePointer =>
        ZorphyLens<GetChannelListDataChannelsItems, Object?>(
          path: defaultLanguageCodePointer,
          get: (root) => root.defaultLanguageCode,
          set: (root, value) =>
              root.copyWith(defaultLanguageCode: value as LanguageCode),
        ),
      availableLanguageCodesPointer =>
        ZorphyLens<GetChannelListDataChannelsItems, Object?>(
          path: availableLanguageCodesPointer,
          get: (root) => root.availableLanguageCodes,
          set: (root, value) => root.copyWith(
            availableLanguageCodes: value as List<LanguageCode>?,
          ),
        ),
      defaultCurrencyCodePointer =>
        ZorphyLens<GetChannelListDataChannelsItems, Object?>(
          path: defaultCurrencyCodePointer,
          get: (root) => root.defaultCurrencyCode,
          set: (root, value) =>
              root.copyWith(defaultCurrencyCode: value as CurrencyCode),
        ),
      availableCurrencyCodesPointer =>
        ZorphyLens<GetChannelListDataChannelsItems, Object?>(
          path: availableCurrencyCodesPointer,
          get: (root) => root.availableCurrencyCodes,
          set: (root, value) => root.copyWith(
            availableCurrencyCodes: value as List<CurrencyCode>,
          ),
        ),
      pricesIncludeTaxPointer =>
        ZorphyLens<GetChannelListDataChannelsItems, Object?>(
          path: pricesIncludeTaxPointer,
          get: (root) => root.pricesIncludeTax,
          set: (root, value) => root.copyWith(pricesIncludeTax: value as bool),
        ),
      defaultTaxZonePointer =>
        ZorphyLens<GetChannelListDataChannelsItems, Object?>(
          path: defaultTaxZonePointer,
          get: (root) => root.defaultTaxZone,
          set: (root, value) => root.copyWith(
            defaultTaxZone:
                value as GetChannelListDataChannelsItemsDefaultTaxZone?,
          ),
        ),
      defaultShippingZonePointer =>
        ZorphyLens<GetChannelListDataChannelsItems, Object?>(
          path: defaultShippingZonePointer,
          get: (root) => root.defaultShippingZone,
          set: (root, value) => root.copyWith(
            defaultShippingZone:
                value as GetChannelListDataChannelsItemsDefaultShippingZone?,
          ),
        ),
      sellerPointer => ZorphyLens<GetChannelListDataChannelsItems, Object?>(
        path: sellerPointer,
        get: (root) => root.seller,
        set: (root, value) => root.copyWith(
          seller: value as GetChannelListDataChannelsItemsSeller?,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetChannelListDataChannelsItemsCopyWith {
  GetChannelListDataChannelsItems call({
    String? id,
    String? code,
    String? token,
    LanguageCode? defaultLanguageCode,
    Object? availableLanguageCodes = _sentinel,
    CurrencyCode? defaultCurrencyCode,
    List<CurrencyCode>? availableCurrencyCodes,
    bool? pricesIncludeTax,
    Object? defaultTaxZone = _sentinel,
    Object? defaultShippingZone = _sentinel,
    Object? seller = _sentinel,
  });
}

final class _GetChannelListDataChannelsItemsCopyWith
    implements GetChannelListDataChannelsItemsCopyWith {
  const _GetChannelListDataChannelsItemsCopyWith(this._value);

  final GetChannelListDataChannelsItems _value;

  @override
  GetChannelListDataChannelsItems call({
    Object? id,
    Object? code,
    Object? token,
    Object? defaultLanguageCode,
    Object? availableLanguageCodes = _sentinel,
    Object? defaultCurrencyCode,
    Object? availableCurrencyCodes,
    Object? pricesIncludeTax,
    Object? defaultTaxZone = _sentinel,
    Object? defaultShippingZone = _sentinel,
    Object? seller = _sentinel,
  }) {
    _value;
    return GetChannelListDataChannelsItems.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
      token: token == null ? _value.token : token as String,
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
      pricesIncludeTax: pricesIncludeTax == null
          ? _value.pricesIncludeTax
          : pricesIncludeTax as bool,
      defaultTaxZone: _zorphyCopyWithIdentical(defaultTaxZone, _sentinel)
          ? _value.defaultTaxZone
          : defaultTaxZone as GetChannelListDataChannelsItemsDefaultTaxZone?,
      defaultShippingZone:
          _zorphyCopyWithIdentical(defaultShippingZone, _sentinel)
          ? _value.defaultShippingZone
          : defaultShippingZone
                as GetChannelListDataChannelsItemsDefaultShippingZone?,
      seller: _zorphyCopyWithIdentical(seller, _sentinel)
          ? _value.seller
          : seller as GetChannelListDataChannelsItemsSeller?,
    );
  }
}

class GetChannelListDataChannelsItemsMockData {
  GetChannelListDataChannelsItemsMockData._();

  static GetChannelListDataChannelsItems single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetChannelListDataChannelsItemsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetChannelListDataChannelsItems.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
      token: 'token-${seed}',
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
      pricesIncludeTax: (seed + 85) % 2 == 0,
      defaultTaxZone:
          GetChannelListDataChannelsItemsDefaultTaxZoneMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      defaultShippingZone:
          GetChannelListDataChannelsItemsDefaultShippingZoneMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      seller: GetChannelListDataChannelsItemsSellerMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetChannelListDataChannelsItems? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetChannelListDataChannelsItems> list({int count = 10}) {
    return List<GetChannelListDataChannelsItems>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetChannelListDataChannelsItemsWireFixtures {
  GetChannelListDataChannelsItemsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetChannelListDataChannelsItemsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('token'));
    maps.add(Map<String, Object?>.of(base)..['token'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('defaultLanguageCode'));
    maps.add(
      Map<String, Object?>.of(base)..['availableLanguageCodes'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..remove('defaultCurrencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('availableCurrencyCodes'));
    maps.add(
      Map<String, Object?>.of(base)..['availableCurrencyCodes'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..remove('pricesIncludeTax'));
    maps.add(
      Map<String, Object?>.of(base)..['pricesIncludeTax'] = 'not-a-bool',
    );
    return maps;
  }
}

final class GetChannelListDataChannelsItemsDefaultTaxZone
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetChannelListDataChannelsItemsDefaultTaxZone.fromTrusted({
    required this.id,
    required this.name,
  });

  final String id;

  final String name;

  static const GetChannelListDataChannelsItemsDefaultTaxZoneLenses lenses =
      GetChannelListDataChannelsItemsDefaultTaxZoneLenses();

  static const ZorphyValueDescriptor<
    GetChannelListDataChannelsItemsDefaultTaxZone
  >
  descriptor = _GetChannelListDataChannelsItemsDefaultTaxZoneDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  GetChannelListDataChannelsItemsDefaultTaxZoneCopyWith get copyWith =>
      _GetChannelListDataChannelsItemsDefaultTaxZoneCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetChannelListDataChannelsItemsDefaultTaxZone &&
        this.id == other.id &&
        this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([id, name]);

  @override
  String toString() =>
      'GetChannelListDataChannelsItemsDefaultTaxZone(id: ${id}, name: ${name})';

  static ZorphyBoundaryResult<GetChannelListDataChannelsItemsDefaultTaxZone>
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
      return BoundaryErr<GetChannelListDataChannelsItemsDefaultTaxZone>(
        targetType: 'GetChannelListDataChannelsItemsDefaultTaxZone',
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
        if (!<String>{'id', 'name'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetChannelListDataChannelsItemsDefaultTaxZone>(
        targetType: 'GetChannelListDataChannelsItemsDefaultTaxZone',
        violations: violations,
      );
    }
    return BoundaryOk<GetChannelListDataChannelsItemsDefaultTaxZone>(
      GetChannelListDataChannelsItemsDefaultTaxZone.fromTrusted(
        id: _id!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetChannelListDataChannelsItemsDefaultTaxZone',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<GetChannelListDataChannelsItemsDefaultTaxZone>
  fromJson(Map<String, dynamic> json) {
    return GetChannelListDataChannelsItemsDefaultTaxZone.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetChannelListDataChannelsItemsDefaultTaxZone].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetChannelListDataChannelsItemsDefaultTaxZone, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetChannelListDataChannelsItemsDefaultTaxZone, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetChannelListDataChannelsItemsDefaultTaxZone, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetChannelListDataChannelsItemsDefaultTaxZoneCopyWith {
  GetChannelListDataChannelsItemsDefaultTaxZone call({
    String? id,
    String? name,
  });
}

final class _GetChannelListDataChannelsItemsDefaultTaxZoneCopyWith
    implements GetChannelListDataChannelsItemsDefaultTaxZoneCopyWith {
  const _GetChannelListDataChannelsItemsDefaultTaxZoneCopyWith(this._value);

  final GetChannelListDataChannelsItemsDefaultTaxZone _value;

  @override
  GetChannelListDataChannelsItemsDefaultTaxZone call({
    Object? id,
    Object? name,
  }) {
    _value;
    return GetChannelListDataChannelsItemsDefaultTaxZone.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetChannelListDataChannelsItemsDefaultTaxZoneMockData {
  GetChannelListDataChannelsItemsDefaultTaxZoneMockData._();

  static GetChannelListDataChannelsItemsDefaultTaxZone single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetChannelListDataChannelsItemsDefaultTaxZone.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetChannelListDataChannelsItemsDefaultTaxZone? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetChannelListDataChannelsItemsDefaultTaxZone> list({
    int count = 10,
  }) {
    return List<GetChannelListDataChannelsItemsDefaultTaxZone>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetChannelListDataChannelsItemsDefaultTaxZoneWireFixtures {
  GetChannelListDataChannelsItemsDefaultTaxZoneWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetChannelListDataChannelsItemsDefaultTaxZoneMockData.single(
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
    return maps;
  }
}

final class GetChannelListDataChannelsItemsDefaultShippingZone
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetChannelListDataChannelsItemsDefaultShippingZone.fromTrusted({
    required this.id,
    required this.name,
  });

  final String id;

  final String name;

  static const GetChannelListDataChannelsItemsDefaultShippingZoneLenses lenses =
      GetChannelListDataChannelsItemsDefaultShippingZoneLenses();

  static const ZorphyValueDescriptor<
    GetChannelListDataChannelsItemsDefaultShippingZone
  >
  descriptor =
      _GetChannelListDataChannelsItemsDefaultShippingZoneDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  GetChannelListDataChannelsItemsDefaultShippingZoneCopyWith get copyWith =>
      _GetChannelListDataChannelsItemsDefaultShippingZoneCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetChannelListDataChannelsItemsDefaultShippingZone &&
        this.id == other.id &&
        this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([id, name]);

  @override
  String toString() =>
      'GetChannelListDataChannelsItemsDefaultShippingZone(id: ${id}, name: ${name})';

  static ZorphyBoundaryResult<
    GetChannelListDataChannelsItemsDefaultShippingZone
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
      return BoundaryErr<GetChannelListDataChannelsItemsDefaultShippingZone>(
        targetType: 'GetChannelListDataChannelsItemsDefaultShippingZone',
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
        if (!<String>{'id', 'name'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetChannelListDataChannelsItemsDefaultShippingZone>(
        targetType: 'GetChannelListDataChannelsItemsDefaultShippingZone',
        violations: violations,
      );
    }
    return BoundaryOk<GetChannelListDataChannelsItemsDefaultShippingZone>(
      GetChannelListDataChannelsItemsDefaultShippingZone.fromTrusted(
        id: _id!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetChannelListDataChannelsItemsDefaultShippingZone',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<
    GetChannelListDataChannelsItemsDefaultShippingZone
  >
  fromJson(Map<String, dynamic> json) {
    return GetChannelListDataChannelsItemsDefaultShippingZone.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetChannelListDataChannelsItemsDefaultShippingZone].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetChannelListDataChannelsItemsDefaultShippingZone,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetChannelListDataChannelsItemsDefaultShippingZone, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetChannelListDataChannelsItemsDefaultShippingZone, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetChannelListDataChannelsItemsDefaultShippingZoneCopyWith {
  GetChannelListDataChannelsItemsDefaultShippingZone call({
    String? id,
    String? name,
  });
}

final class _GetChannelListDataChannelsItemsDefaultShippingZoneCopyWith
    implements GetChannelListDataChannelsItemsDefaultShippingZoneCopyWith {
  const _GetChannelListDataChannelsItemsDefaultShippingZoneCopyWith(
    this._value,
  );

  final GetChannelListDataChannelsItemsDefaultShippingZone _value;

  @override
  GetChannelListDataChannelsItemsDefaultShippingZone call({
    Object? id,
    Object? name,
  }) {
    _value;
    return GetChannelListDataChannelsItemsDefaultShippingZone.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetChannelListDataChannelsItemsDefaultShippingZoneMockData {
  GetChannelListDataChannelsItemsDefaultShippingZoneMockData._();

  static GetChannelListDataChannelsItemsDefaultShippingZone single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetChannelListDataChannelsItemsDefaultShippingZone.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetChannelListDataChannelsItemsDefaultShippingZone? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetChannelListDataChannelsItemsDefaultShippingZone> list({
    int count = 10,
  }) {
    return List<GetChannelListDataChannelsItemsDefaultShippingZone>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetChannelListDataChannelsItemsDefaultShippingZoneWireFixtures {
  GetChannelListDataChannelsItemsDefaultShippingZoneWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetChannelListDataChannelsItemsDefaultShippingZoneMockData.single(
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
    return maps;
  }
}

final class GetChannelListDataChannelsItemsSeller
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetChannelListDataChannelsItemsSeller.fromTrusted({
    required this.id,
    required this.name,
  });

  final String id;

  final String name;

  static const GetChannelListDataChannelsItemsSellerLenses lenses =
      GetChannelListDataChannelsItemsSellerLenses();

  static const ZorphyValueDescriptor<GetChannelListDataChannelsItemsSeller>
  descriptor = _GetChannelListDataChannelsItemsSellerDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  GetChannelListDataChannelsItemsSellerCopyWith get copyWith =>
      _GetChannelListDataChannelsItemsSellerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetChannelListDataChannelsItemsSeller &&
        this.id == other.id &&
        this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([id, name]);

  @override
  String toString() =>
      'GetChannelListDataChannelsItemsSeller(id: ${id}, name: ${name})';

  static ZorphyBoundaryResult<GetChannelListDataChannelsItemsSeller> fromWire(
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
      return BoundaryErr<GetChannelListDataChannelsItemsSeller>(
        targetType: 'GetChannelListDataChannelsItemsSeller',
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
        if (!<String>{'id', 'name'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetChannelListDataChannelsItemsSeller>(
        targetType: 'GetChannelListDataChannelsItemsSeller',
        violations: violations,
      );
    }
    return BoundaryOk<GetChannelListDataChannelsItemsSeller>(
      GetChannelListDataChannelsItemsSeller.fromTrusted(id: _id!, name: _name!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetChannelListDataChannelsItemsSeller',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<GetChannelListDataChannelsItemsSeller> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetChannelListDataChannelsItemsSeller.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetChannelListDataChannelsItemsSeller].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetChannelListDataChannelsItemsSeller, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetChannelListDataChannelsItemsSeller, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<GetChannelListDataChannelsItemsSeller, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetChannelListDataChannelsItemsSellerCopyWith {
  GetChannelListDataChannelsItemsSeller call({String? id, String? name});
}

final class _GetChannelListDataChannelsItemsSellerCopyWith
    implements GetChannelListDataChannelsItemsSellerCopyWith {
  const _GetChannelListDataChannelsItemsSellerCopyWith(this._value);

  final GetChannelListDataChannelsItemsSeller _value;

  @override
  GetChannelListDataChannelsItemsSeller call({Object? id, Object? name}) {
    _value;
    return GetChannelListDataChannelsItemsSeller.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

class GetChannelListDataChannelsItemsSellerMockData {
  GetChannelListDataChannelsItemsSellerMockData._();

  static GetChannelListDataChannelsItemsSeller single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetChannelListDataChannelsItemsSeller.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetChannelListDataChannelsItemsSeller? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetChannelListDataChannelsItemsSeller> list({int count = 10}) {
    return List<GetChannelListDataChannelsItemsSeller>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetChannelListDataChannelsItemsSellerWireFixtures {
  GetChannelListDataChannelsItemsSellerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetChannelListDataChannelsItemsSellerMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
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

/// Typed lenses over [GetChannelListData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetChannelListData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetChannelListDataLenses {
  const GetChannelListDataLenses();

  ZorphyLens<GetChannelListData, GetChannelListDataChannels> get channels =>
      const ZorphyLens<GetChannelListData, GetChannelListDataChannels>(
        path: GetChannelListData.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static GetChannelListDataChannels _getChannels(GetChannelListData root) =>
      root.channels;

  static GetChannelListData _setChannels(
    GetChannelListData root,
    GetChannelListDataChannels value,
  ) => root.copyWith(channels: value);
}

/// Typed lenses over [GetChannelListDataChannels] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetChannelListDataChannels.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetChannelListDataChannelsLenses {
  const GetChannelListDataChannelsLenses();

  ZorphyLens<GetChannelListDataChannels, List<GetChannelListDataChannelsItems>>
  get items =>
      const ZorphyLens<
        GetChannelListDataChannels,
        List<GetChannelListDataChannelsItems>
      >(
        path: GetChannelListDataChannels.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<GetChannelListDataChannelsItems> _getItems(
    GetChannelListDataChannels root,
  ) => root.items;

  static GetChannelListDataChannels _setItems(
    GetChannelListDataChannels root,
    List<GetChannelListDataChannelsItems> value,
  ) => root.copyWith(items: value);

  ZorphyLens<GetChannelListDataChannels, int> get totalItems =>
      const ZorphyLens<GetChannelListDataChannels, int>(
        path: GetChannelListDataChannels.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(GetChannelListDataChannels root) => root.totalItems;

  static GetChannelListDataChannels _setTotalItems(
    GetChannelListDataChannels root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed lenses over [GetChannelListDataChannelsItems] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetChannelListDataChannelsItems.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetChannelListDataChannelsItemsLenses {
  const GetChannelListDataChannelsItemsLenses();

  ZorphyLens<GetChannelListDataChannelsItems, String> get id =>
      const ZorphyLens<GetChannelListDataChannelsItems, String>(
        path: GetChannelListDataChannelsItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetChannelListDataChannelsItems root) => root.id;

  static GetChannelListDataChannelsItems _setId(
    GetChannelListDataChannelsItems root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetChannelListDataChannelsItems, String> get code =>
      const ZorphyLens<GetChannelListDataChannelsItems, String>(
        path: GetChannelListDataChannelsItems.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetChannelListDataChannelsItems root) => root.code;

  static GetChannelListDataChannelsItems _setCode(
    GetChannelListDataChannelsItems root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetChannelListDataChannelsItems, String> get token =>
      const ZorphyLens<GetChannelListDataChannelsItems, String>(
        path: GetChannelListDataChannelsItems.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static String _getToken(GetChannelListDataChannelsItems root) => root.token;

  static GetChannelListDataChannelsItems _setToken(
    GetChannelListDataChannelsItems root,
    String value,
  ) => root.copyWith(token: value);

  ZorphyLens<GetChannelListDataChannelsItems, LanguageCode>
  get defaultLanguageCode =>
      const ZorphyLens<GetChannelListDataChannelsItems, LanguageCode>(
        path: GetChannelListDataChannelsItems.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static LanguageCode _getDefaultLanguageCode(
    GetChannelListDataChannelsItems root,
  ) => root.defaultLanguageCode;

  static GetChannelListDataChannelsItems _setDefaultLanguageCode(
    GetChannelListDataChannelsItems root,
    LanguageCode value,
  ) => root.copyWith(defaultLanguageCode: value);

  ZorphyLens<GetChannelListDataChannelsItems, List<LanguageCode>?>
  get availableLanguageCodes =>
      const ZorphyLens<GetChannelListDataChannelsItems, List<LanguageCode>?>(
        path: GetChannelListDataChannelsItems.availableLanguageCodesPointer,
        get: _getAvailableLanguageCodes,
        set: _setAvailableLanguageCodes,
      );

  static List<LanguageCode>? _getAvailableLanguageCodes(
    GetChannelListDataChannelsItems root,
  ) => root.availableLanguageCodes;

  static GetChannelListDataChannelsItems _setAvailableLanguageCodes(
    GetChannelListDataChannelsItems root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  ZorphyLens<GetChannelListDataChannelsItems, CurrencyCode>
  get defaultCurrencyCode =>
      const ZorphyLens<GetChannelListDataChannelsItems, CurrencyCode>(
        path: GetChannelListDataChannelsItems.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static CurrencyCode _getDefaultCurrencyCode(
    GetChannelListDataChannelsItems root,
  ) => root.defaultCurrencyCode;

  static GetChannelListDataChannelsItems _setDefaultCurrencyCode(
    GetChannelListDataChannelsItems root,
    CurrencyCode value,
  ) => root.copyWith(defaultCurrencyCode: value);

  ZorphyLens<GetChannelListDataChannelsItems, List<CurrencyCode>>
  get availableCurrencyCodes =>
      const ZorphyLens<GetChannelListDataChannelsItems, List<CurrencyCode>>(
        path: GetChannelListDataChannelsItems.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static List<CurrencyCode> _getAvailableCurrencyCodes(
    GetChannelListDataChannelsItems root,
  ) => root.availableCurrencyCodes;

  static GetChannelListDataChannelsItems _setAvailableCurrencyCodes(
    GetChannelListDataChannelsItems root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  ZorphyLens<GetChannelListDataChannelsItems, bool> get pricesIncludeTax =>
      const ZorphyLens<GetChannelListDataChannelsItems, bool>(
        path: GetChannelListDataChannelsItems.pricesIncludeTaxPointer,
        get: _getPricesIncludeTax,
        set: _setPricesIncludeTax,
      );

  static bool _getPricesIncludeTax(GetChannelListDataChannelsItems root) =>
      root.pricesIncludeTax;

  static GetChannelListDataChannelsItems _setPricesIncludeTax(
    GetChannelListDataChannelsItems root,
    bool value,
  ) => root.copyWith(pricesIncludeTax: value);

  ZorphyLens<
    GetChannelListDataChannelsItems,
    GetChannelListDataChannelsItemsDefaultTaxZone?
  >
  get defaultTaxZone =>
      const ZorphyLens<
        GetChannelListDataChannelsItems,
        GetChannelListDataChannelsItemsDefaultTaxZone?
      >(
        path: GetChannelListDataChannelsItems.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static GetChannelListDataChannelsItemsDefaultTaxZone? _getDefaultTaxZone(
    GetChannelListDataChannelsItems root,
  ) => root.defaultTaxZone;

  static GetChannelListDataChannelsItems _setDefaultTaxZone(
    GetChannelListDataChannelsItems root,
    GetChannelListDataChannelsItemsDefaultTaxZone? value,
  ) => root.copyWith(defaultTaxZone: value);

  ZorphyLens<
    GetChannelListDataChannelsItems,
    GetChannelListDataChannelsItemsDefaultShippingZone?
  >
  get defaultShippingZone =>
      const ZorphyLens<
        GetChannelListDataChannelsItems,
        GetChannelListDataChannelsItemsDefaultShippingZone?
      >(
        path: GetChannelListDataChannelsItems.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static GetChannelListDataChannelsItemsDefaultShippingZone?
  _getDefaultShippingZone(GetChannelListDataChannelsItems root) =>
      root.defaultShippingZone;

  static GetChannelListDataChannelsItems _setDefaultShippingZone(
    GetChannelListDataChannelsItems root,
    GetChannelListDataChannelsItemsDefaultShippingZone? value,
  ) => root.copyWith(defaultShippingZone: value);

  ZorphyLens<
    GetChannelListDataChannelsItems,
    GetChannelListDataChannelsItemsSeller?
  >
  get seller =>
      const ZorphyLens<
        GetChannelListDataChannelsItems,
        GetChannelListDataChannelsItemsSeller?
      >(
        path: GetChannelListDataChannelsItems.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static GetChannelListDataChannelsItemsSeller? _getSeller(
    GetChannelListDataChannelsItems root,
  ) => root.seller;

  static GetChannelListDataChannelsItems _setSeller(
    GetChannelListDataChannelsItems root,
    GetChannelListDataChannelsItemsSeller? value,
  ) => root.copyWith(seller: value);
}

/// Typed lenses over [GetChannelListDataChannelsItemsDefaultTaxZone] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetChannelListDataChannelsItemsDefaultTaxZone.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetChannelListDataChannelsItemsDefaultTaxZoneLenses {
  const GetChannelListDataChannelsItemsDefaultTaxZoneLenses();

  ZorphyLens<GetChannelListDataChannelsItemsDefaultTaxZone, String> get id =>
      const ZorphyLens<GetChannelListDataChannelsItemsDefaultTaxZone, String>(
        path: GetChannelListDataChannelsItemsDefaultTaxZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetChannelListDataChannelsItemsDefaultTaxZone root) =>
      root.id;

  static GetChannelListDataChannelsItemsDefaultTaxZone _setId(
    GetChannelListDataChannelsItemsDefaultTaxZone root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetChannelListDataChannelsItemsDefaultTaxZone, String> get name =>
      const ZorphyLens<GetChannelListDataChannelsItemsDefaultTaxZone, String>(
        path: GetChannelListDataChannelsItemsDefaultTaxZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetChannelListDataChannelsItemsDefaultTaxZone root) =>
      root.name;

  static GetChannelListDataChannelsItemsDefaultTaxZone _setName(
    GetChannelListDataChannelsItemsDefaultTaxZone root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [GetChannelListDataChannelsItemsDefaultShippingZone] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetChannelListDataChannelsItemsDefaultShippingZone.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetChannelListDataChannelsItemsDefaultShippingZoneLenses {
  const GetChannelListDataChannelsItemsDefaultShippingZoneLenses();

  ZorphyLens<GetChannelListDataChannelsItemsDefaultShippingZone, String>
  get id =>
      const ZorphyLens<
        GetChannelListDataChannelsItemsDefaultShippingZone,
        String
      >(
        path: GetChannelListDataChannelsItemsDefaultShippingZone.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
  ) => root.id;

  static GetChannelListDataChannelsItemsDefaultShippingZone _setId(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetChannelListDataChannelsItemsDefaultShippingZone, String>
  get name =>
      const ZorphyLens<
        GetChannelListDataChannelsItemsDefaultShippingZone,
        String
      >(
        path: GetChannelListDataChannelsItemsDefaultShippingZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
  ) => root.name;

  static GetChannelListDataChannelsItemsDefaultShippingZone _setName(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [GetChannelListDataChannelsItemsSeller] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetChannelListDataChannelsItemsSeller.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetChannelListDataChannelsItemsSellerLenses {
  const GetChannelListDataChannelsItemsSellerLenses();

  ZorphyLens<GetChannelListDataChannelsItemsSeller, String> get id =>
      const ZorphyLens<GetChannelListDataChannelsItemsSeller, String>(
        path: GetChannelListDataChannelsItemsSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetChannelListDataChannelsItemsSeller root) => root.id;

  static GetChannelListDataChannelsItemsSeller _setId(
    GetChannelListDataChannelsItemsSeller root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetChannelListDataChannelsItemsSeller, String> get name =>
      const ZorphyLens<GetChannelListDataChannelsItemsSeller, String>(
        path: GetChannelListDataChannelsItemsSeller.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetChannelListDataChannelsItemsSeller root) =>
      root.name;

  static GetChannelListDataChannelsItemsSeller _setName(
    GetChannelListDataChannelsItemsSeller root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetChannelListData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetChannelListDataFields.all`.
abstract final class GetChannelListDataFields {
  static const ZorphyField<GetChannelListData, GetChannelListDataChannels>
  channels = ZorphyField<GetChannelListData, GetChannelListDataChannels>(
    name: 'channels',
    jsonKey: 'channels',
    pointer: GetChannelListData.channelsPointer,
    get: _getChannels,
    set: _setChannels,
  );

  static final List<ZorphyField<GetChannelListData, Object?>> all =
      List.unmodifiable([channels.asObject]);

  static GetChannelListDataChannels _getChannels(GetChannelListData root) =>
      root.channels;

  static GetChannelListData _setChannels(
    GetChannelListData root,
    GetChannelListDataChannels value,
  ) => root.copyWith(channels: value);
}

/// Typed field descriptors over [GetChannelListDataChannels] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetChannelListDataChannelsFields.all`.
abstract final class GetChannelListDataChannelsFields {
  static const ZorphyField<
    GetChannelListDataChannels,
    List<GetChannelListDataChannelsItems>
  >
  items =
      ZorphyField<
        GetChannelListDataChannels,
        List<GetChannelListDataChannelsItems>
      >(
        name: 'items',
        jsonKey: 'items',
        pointer: GetChannelListDataChannels.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<GetChannelListDataChannels, int> totalItems =
      ZorphyField<GetChannelListDataChannels, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: GetChannelListDataChannels.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<GetChannelListDataChannels, Object?>> all =
      List.unmodifiable([items.asObject, totalItems.asObject]);

  static List<GetChannelListDataChannelsItems> _getItems(
    GetChannelListDataChannels root,
  ) => root.items;

  static GetChannelListDataChannels _setItems(
    GetChannelListDataChannels root,
    List<GetChannelListDataChannelsItems> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(GetChannelListDataChannels root) => root.totalItems;

  static GetChannelListDataChannels _setTotalItems(
    GetChannelListDataChannels root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed field descriptors over [GetChannelListDataChannelsItems] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetChannelListDataChannelsItemsFields.all`.
abstract final class GetChannelListDataChannelsItemsFields {
  static const ZorphyField<GetChannelListDataChannelsItems, String> id =
      ZorphyField<GetChannelListDataChannelsItems, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetChannelListDataChannelsItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetChannelListDataChannelsItems, String> code =
      ZorphyField<GetChannelListDataChannelsItems, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetChannelListDataChannelsItems.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetChannelListDataChannelsItems, String> token =
      ZorphyField<GetChannelListDataChannelsItems, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: GetChannelListDataChannelsItems.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static const ZorphyField<GetChannelListDataChannelsItems, LanguageCode>
  defaultLanguageCode =
      ZorphyField<GetChannelListDataChannelsItems, LanguageCode>(
        name: 'defaultLanguageCode',
        jsonKey: 'defaultLanguageCode',
        pointer: GetChannelListDataChannelsItems.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static const ZorphyField<GetChannelListDataChannelsItems, List<LanguageCode>?>
  availableLanguageCodes =
      ZorphyField<GetChannelListDataChannelsItems, List<LanguageCode>?>(
        name: 'availableLanguageCodes',
        jsonKey: 'availableLanguageCodes',
        pointer: GetChannelListDataChannelsItems.availableLanguageCodesPointer,
        get: _getAvailableLanguageCodes,
        set: _setAvailableLanguageCodes,
      );

  static const ZorphyField<GetChannelListDataChannelsItems, CurrencyCode>
  defaultCurrencyCode =
      ZorphyField<GetChannelListDataChannelsItems, CurrencyCode>(
        name: 'defaultCurrencyCode',
        jsonKey: 'defaultCurrencyCode',
        pointer: GetChannelListDataChannelsItems.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static const ZorphyField<GetChannelListDataChannelsItems, List<CurrencyCode>>
  availableCurrencyCodes =
      ZorphyField<GetChannelListDataChannelsItems, List<CurrencyCode>>(
        name: 'availableCurrencyCodes',
        jsonKey: 'availableCurrencyCodes',
        pointer: GetChannelListDataChannelsItems.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static const ZorphyField<GetChannelListDataChannelsItems, bool>
  pricesIncludeTax = ZorphyField<GetChannelListDataChannelsItems, bool>(
    name: 'pricesIncludeTax',
    jsonKey: 'pricesIncludeTax',
    pointer: GetChannelListDataChannelsItems.pricesIncludeTaxPointer,
    get: _getPricesIncludeTax,
    set: _setPricesIncludeTax,
  );

  static const ZorphyField<
    GetChannelListDataChannelsItems,
    GetChannelListDataChannelsItemsDefaultTaxZone?
  >
  defaultTaxZone =
      ZorphyField<
        GetChannelListDataChannelsItems,
        GetChannelListDataChannelsItemsDefaultTaxZone?
      >(
        name: 'defaultTaxZone',
        jsonKey: 'defaultTaxZone',
        pointer: GetChannelListDataChannelsItems.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static const ZorphyField<
    GetChannelListDataChannelsItems,
    GetChannelListDataChannelsItemsDefaultShippingZone?
  >
  defaultShippingZone =
      ZorphyField<
        GetChannelListDataChannelsItems,
        GetChannelListDataChannelsItemsDefaultShippingZone?
      >(
        name: 'defaultShippingZone',
        jsonKey: 'defaultShippingZone',
        pointer: GetChannelListDataChannelsItems.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static const ZorphyField<
    GetChannelListDataChannelsItems,
    GetChannelListDataChannelsItemsSeller?
  >
  seller =
      ZorphyField<
        GetChannelListDataChannelsItems,
        GetChannelListDataChannelsItemsSeller?
      >(
        name: 'seller',
        jsonKey: 'seller',
        pointer: GetChannelListDataChannelsItems.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static final List<ZorphyField<GetChannelListDataChannelsItems, Object?>> all =
      List.unmodifiable([
        id.asObject,
        code.asObject,
        token.asObject,
        defaultLanguageCode.asObject,
        availableLanguageCodes.asObject,
        defaultCurrencyCode.asObject,
        availableCurrencyCodes.asObject,
        pricesIncludeTax.asObject,
        defaultTaxZone.asObject,
        defaultShippingZone.asObject,
        seller.asObject,
      ]);

  static String _getId(GetChannelListDataChannelsItems root) => root.id;

  static GetChannelListDataChannelsItems _setId(
    GetChannelListDataChannelsItems root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(GetChannelListDataChannelsItems root) => root.code;

  static GetChannelListDataChannelsItems _setCode(
    GetChannelListDataChannelsItems root,
    String value,
  ) => root.copyWith(code: value);

  static String _getToken(GetChannelListDataChannelsItems root) => root.token;

  static GetChannelListDataChannelsItems _setToken(
    GetChannelListDataChannelsItems root,
    String value,
  ) => root.copyWith(token: value);

  static LanguageCode _getDefaultLanguageCode(
    GetChannelListDataChannelsItems root,
  ) => root.defaultLanguageCode;

  static GetChannelListDataChannelsItems _setDefaultLanguageCode(
    GetChannelListDataChannelsItems root,
    LanguageCode value,
  ) => root.copyWith(defaultLanguageCode: value);

  static List<LanguageCode>? _getAvailableLanguageCodes(
    GetChannelListDataChannelsItems root,
  ) => root.availableLanguageCodes;

  static GetChannelListDataChannelsItems _setAvailableLanguageCodes(
    GetChannelListDataChannelsItems root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  static CurrencyCode _getDefaultCurrencyCode(
    GetChannelListDataChannelsItems root,
  ) => root.defaultCurrencyCode;

  static GetChannelListDataChannelsItems _setDefaultCurrencyCode(
    GetChannelListDataChannelsItems root,
    CurrencyCode value,
  ) => root.copyWith(defaultCurrencyCode: value);

  static List<CurrencyCode> _getAvailableCurrencyCodes(
    GetChannelListDataChannelsItems root,
  ) => root.availableCurrencyCodes;

  static GetChannelListDataChannelsItems _setAvailableCurrencyCodes(
    GetChannelListDataChannelsItems root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  static bool _getPricesIncludeTax(GetChannelListDataChannelsItems root) =>
      root.pricesIncludeTax;

  static GetChannelListDataChannelsItems _setPricesIncludeTax(
    GetChannelListDataChannelsItems root,
    bool value,
  ) => root.copyWith(pricesIncludeTax: value);

  static GetChannelListDataChannelsItemsDefaultTaxZone? _getDefaultTaxZone(
    GetChannelListDataChannelsItems root,
  ) => root.defaultTaxZone;

  static GetChannelListDataChannelsItems _setDefaultTaxZone(
    GetChannelListDataChannelsItems root,
    GetChannelListDataChannelsItemsDefaultTaxZone? value,
  ) => root.copyWith(defaultTaxZone: value);

  static GetChannelListDataChannelsItemsDefaultShippingZone?
  _getDefaultShippingZone(GetChannelListDataChannelsItems root) =>
      root.defaultShippingZone;

  static GetChannelListDataChannelsItems _setDefaultShippingZone(
    GetChannelListDataChannelsItems root,
    GetChannelListDataChannelsItemsDefaultShippingZone? value,
  ) => root.copyWith(defaultShippingZone: value);

  static GetChannelListDataChannelsItemsSeller? _getSeller(
    GetChannelListDataChannelsItems root,
  ) => root.seller;

  static GetChannelListDataChannelsItems _setSeller(
    GetChannelListDataChannelsItems root,
    GetChannelListDataChannelsItemsSeller? value,
  ) => root.copyWith(seller: value);
}

/// Typed field descriptors over [GetChannelListDataChannelsItemsDefaultTaxZone] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetChannelListDataChannelsItemsDefaultTaxZoneFields.all`.
abstract final class GetChannelListDataChannelsItemsDefaultTaxZoneFields {
  static const ZorphyField<
    GetChannelListDataChannelsItemsDefaultTaxZone,
    String
  >
  id = ZorphyField<GetChannelListDataChannelsItemsDefaultTaxZone, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetChannelListDataChannelsItemsDefaultTaxZone.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetChannelListDataChannelsItemsDefaultTaxZone,
    String
  >
  name = ZorphyField<GetChannelListDataChannelsItemsDefaultTaxZone, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetChannelListDataChannelsItemsDefaultTaxZone.namePointer,
    get: _getName,
    set: _setName,
  );

  static final List<
    ZorphyField<GetChannelListDataChannelsItemsDefaultTaxZone, Object?>
  >
  all = List.unmodifiable([id.asObject, name.asObject]);

  static String _getId(GetChannelListDataChannelsItemsDefaultTaxZone root) =>
      root.id;

  static GetChannelListDataChannelsItemsDefaultTaxZone _setId(
    GetChannelListDataChannelsItemsDefaultTaxZone root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(GetChannelListDataChannelsItemsDefaultTaxZone root) =>
      root.name;

  static GetChannelListDataChannelsItemsDefaultTaxZone _setName(
    GetChannelListDataChannelsItemsDefaultTaxZone root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetChannelListDataChannelsItemsDefaultShippingZone] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetChannelListDataChannelsItemsDefaultShippingZoneFields.all`.
abstract final class GetChannelListDataChannelsItemsDefaultShippingZoneFields {
  static const ZorphyField<
    GetChannelListDataChannelsItemsDefaultShippingZone,
    String
  >
  id = ZorphyField<GetChannelListDataChannelsItemsDefaultShippingZone, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetChannelListDataChannelsItemsDefaultShippingZone.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetChannelListDataChannelsItemsDefaultShippingZone,
    String
  >
  name =
      ZorphyField<GetChannelListDataChannelsItemsDefaultShippingZone, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetChannelListDataChannelsItemsDefaultShippingZone.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<
    ZorphyField<GetChannelListDataChannelsItemsDefaultShippingZone, Object?>
  >
  all = List.unmodifiable([id.asObject, name.asObject]);

  static String _getId(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
  ) => root.id;

  static GetChannelListDataChannelsItemsDefaultShippingZone _setId(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
  ) => root.name;

  static GetChannelListDataChannelsItemsDefaultShippingZone _setName(
    GetChannelListDataChannelsItemsDefaultShippingZone root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetChannelListDataChannelsItemsSeller] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetChannelListDataChannelsItemsSellerFields.all`.
abstract final class GetChannelListDataChannelsItemsSellerFields {
  static const ZorphyField<GetChannelListDataChannelsItemsSeller, String> id =
      ZorphyField<GetChannelListDataChannelsItemsSeller, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetChannelListDataChannelsItemsSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetChannelListDataChannelsItemsSeller, String> name =
      ZorphyField<GetChannelListDataChannelsItemsSeller, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetChannelListDataChannelsItemsSeller.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<GetChannelListDataChannelsItemsSeller, Object?>>
  all = List.unmodifiable([id.asObject, name.asObject]);

  static String _getId(GetChannelListDataChannelsItemsSeller root) => root.id;

  static GetChannelListDataChannelsItemsSeller _setId(
    GetChannelListDataChannelsItemsSeller root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(GetChannelListDataChannelsItemsSeller root) =>
      root.name;

  static GetChannelListDataChannelsItemsSeller _setName(
    GetChannelListDataChannelsItemsSeller root,
    String value,
  ) => root.copyWith(name: value);
}

/// The reflection-free value descriptor for [GetChannelListData] (arrrrny/zorphy#1167).
final class _GetChannelListDataDescriptor
    implements ZorphyValueDescriptor<GetChannelListData> {
  const _GetChannelListDataDescriptor._();

  static final List<ZorphyDescriptorField<GetChannelListData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetChannelListData, Object?>(
      'items',
      (entity) => entity.channels.items,
      (entity, value) => entity.copyWith(
        channels: entity.channels.copyWith(
          items: value as List<GetChannelListDataChannelsItems>,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetChannelListData, Object?>(
      'totalItems',
      (entity) => entity.channels.totalItems,
      (entity, value) => entity.copyWith(
        channels: entity.channels.copyWith(totalItems: value as int),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/channels/items',
    '/channels/totalItems',
  ];

  static final List<String> _descriptorWirePointers = [
    '/channels/items',
    '/channels/totalItems',
  ];

  String get typeName {
    return 'GetChannelListData';
  }

  List<ZorphyDescriptorField<GetChannelListData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetChannelListData, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) =>
            entity.copyWith(channels: value as GetChannelListDataChannels),
      ),
    ];
  }

  Map<String, Object?> toWire(GetChannelListData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetChannelListData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetChannelListData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetChannelListData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetChannelListData, Object?>?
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

/// The reflection-free value descriptor for [GetChannelListDataChannels] (arrrrny/zorphy#1167).
final class _GetChannelListDataChannelsDescriptor
    implements ZorphyValueDescriptor<GetChannelListDataChannels> {
  const _GetChannelListDataChannelsDescriptor._();

  static final List<ZorphyDescriptorField<GetChannelListDataChannels, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetChannelListDataChannels, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(
        items: value as List<GetChannelListDataChannelsItems>,
      ),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannels, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetChannelListDataChannels.itemsPointer,
    GetChannelListDataChannels.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetChannelListDataChannels.itemsPointer,
    GetChannelListDataChannels.totalItemsPointer,
  ];

  String get typeName {
    return 'GetChannelListDataChannels';
  }

  List<ZorphyDescriptorField<GetChannelListDataChannels, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetChannelListDataChannels, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(
          items: value as List<GetChannelListDataChannelsItems>,
        ),
      ),
      ZorphyDescriptorField<GetChannelListDataChannels, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(GetChannelListDataChannels entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetChannelListDataChannels> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetChannelListDataChannels.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetChannelListDataChannels, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetChannelListDataChannels, Object?>?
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

/// The reflection-free value descriptor for [GetChannelListDataChannelsItems] (arrrrny/zorphy#1167).
final class _GetChannelListDataChannelsItemsDescriptor
    implements ZorphyValueDescriptor<GetChannelListDataChannelsItems> {
  const _GetChannelListDataChannelsItemsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'token',
      (entity) => entity.token,
      (entity, value) => entity.copyWith(token: value as String),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'defaultLanguageCode',
      (entity) => entity.defaultLanguageCode,
      (entity, value) =>
          entity.copyWith(defaultLanguageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'availableLanguageCodes',
      (entity) => entity.availableLanguageCodes,
      (entity, value) =>
          entity.copyWith(availableLanguageCodes: value as List<LanguageCode>?),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'defaultCurrencyCode',
      (entity) => entity.defaultCurrencyCode,
      (entity, value) =>
          entity.copyWith(defaultCurrencyCode: value as CurrencyCode),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'availableCurrencyCodes',
      (entity) => entity.availableCurrencyCodes,
      (entity, value) =>
          entity.copyWith(availableCurrencyCodes: value as List<CurrencyCode>),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'pricesIncludeTax',
      (entity) => entity.pricesIncludeTax,
      (entity, value) => entity.copyWith(pricesIncludeTax: value as bool),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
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
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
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
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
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
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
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
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
      'id',
      (entity) => entity.seller != null ? entity.seller!.id : null,
      (entity, value) => entity.seller != null
          ? entity.copyWith(
              seller: entity.seller!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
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
    GetChannelListDataChannelsItems.idPointer,
    GetChannelListDataChannelsItems.codePointer,
    GetChannelListDataChannelsItems.tokenPointer,
    GetChannelListDataChannelsItems.defaultLanguageCodePointer,
    GetChannelListDataChannelsItems.availableLanguageCodesPointer,
    GetChannelListDataChannelsItems.defaultCurrencyCodePointer,
    GetChannelListDataChannelsItems.availableCurrencyCodesPointer,
    GetChannelListDataChannelsItems.pricesIncludeTaxPointer,
    '/defaultTaxZone/id',
    '/defaultTaxZone/name',
    '/defaultShippingZone/id',
    '/defaultShippingZone/name',
    '/seller/id',
    '/seller/name',
  ];

  static final List<String> _descriptorWirePointers = [
    GetChannelListDataChannelsItems.idPointer,
    GetChannelListDataChannelsItems.codePointer,
    GetChannelListDataChannelsItems.tokenPointer,
    GetChannelListDataChannelsItems.defaultLanguageCodePointer,
    GetChannelListDataChannelsItems.availableLanguageCodesPointer,
    GetChannelListDataChannelsItems.defaultCurrencyCodePointer,
    GetChannelListDataChannelsItems.availableCurrencyCodesPointer,
    GetChannelListDataChannelsItems.pricesIncludeTaxPointer,
    '/defaultTaxZone/id',
    '/defaultTaxZone/name',
    '/defaultShippingZone/id',
    '/defaultShippingZone/name',
    '/seller/id',
    '/seller/name',
  ];

  String get typeName {
    return 'GetChannelListDataChannelsItems';
  }

  List<ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'defaultLanguageCode',
        (entity) => entity.defaultLanguageCode,
        (entity, value) =>
            entity.copyWith(defaultLanguageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'availableLanguageCodes',
        (entity) => entity.availableLanguageCodes,
        (entity, value) => entity.copyWith(
          availableLanguageCodes: value as List<LanguageCode>?,
        ),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'defaultCurrencyCode',
        (entity) => entity.defaultCurrencyCode,
        (entity, value) =>
            entity.copyWith(defaultCurrencyCode: value as CurrencyCode),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'availableCurrencyCodes',
        (entity) => entity.availableCurrencyCodes,
        (entity, value) => entity.copyWith(
          availableCurrencyCodes: value as List<CurrencyCode>,
        ),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'pricesIncludeTax',
        (entity) => entity.pricesIncludeTax,
        (entity, value) => entity.copyWith(pricesIncludeTax: value as bool),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'defaultTaxZone',
        (entity) => entity.defaultTaxZone,
        (entity, value) => entity.copyWith(
          defaultTaxZone:
              value as GetChannelListDataChannelsItemsDefaultTaxZone?,
        ),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'defaultShippingZone',
        (entity) => entity.defaultShippingZone,
        (entity, value) => entity.copyWith(
          defaultShippingZone:
              value as GetChannelListDataChannelsItemsDefaultShippingZone?,
        ),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>(
        'seller',
        (entity) => entity.seller,
        (entity, value) => entity.copyWith(
          seller: value as GetChannelListDataChannelsItemsSeller?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetChannelListDataChannelsItems entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetChannelListDataChannelsItems> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetChannelListDataChannelsItems.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetChannelListDataChannelsItems, Object?>?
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

/// The reflection-free value descriptor for [GetChannelListDataChannelsItemsDefaultTaxZone] (arrrrny/zorphy#1167).
final class _GetChannelListDataChannelsItemsDefaultTaxZoneDescriptor
    implements
        ZorphyValueDescriptor<GetChannelListDataChannelsItemsDefaultTaxZone> {
  const _GetChannelListDataChannelsItemsDefaultTaxZoneDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultTaxZone,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultTaxZone,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultTaxZone,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetChannelListDataChannelsItemsDefaultTaxZone.idPointer,
    GetChannelListDataChannelsItemsDefaultTaxZone.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetChannelListDataChannelsItemsDefaultTaxZone.idPointer,
    GetChannelListDataChannelsItemsDefaultTaxZone.namePointer,
  ];

  String get typeName {
    return 'GetChannelListDataChannelsItemsDefaultTaxZone';
  }

  List<
    ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultTaxZone,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetChannelListDataChannelsItemsDefaultTaxZone,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetChannelListDataChannelsItemsDefaultTaxZone,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetChannelListDataChannelsItemsDefaultTaxZone entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetChannelListDataChannelsItemsDefaultTaxZone> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetChannelListDataChannelsItemsDefaultTaxZone.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetChannelListDataChannelsItemsDefaultTaxZone, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetChannelListDataChannelsItemsDefaultTaxZone,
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

/// The reflection-free value descriptor for [GetChannelListDataChannelsItemsDefaultShippingZone] (arrrrny/zorphy#1167).
final class _GetChannelListDataChannelsItemsDefaultShippingZoneDescriptor
    implements
        ZorphyValueDescriptor<
          GetChannelListDataChannelsItemsDefaultShippingZone
        > {
  const _GetChannelListDataChannelsItemsDefaultShippingZoneDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultShippingZone,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultShippingZone,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultShippingZone,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetChannelListDataChannelsItemsDefaultShippingZone.idPointer,
    GetChannelListDataChannelsItemsDefaultShippingZone.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetChannelListDataChannelsItemsDefaultShippingZone.idPointer,
    GetChannelListDataChannelsItemsDefaultShippingZone.namePointer,
  ];

  String get typeName {
    return 'GetChannelListDataChannelsItemsDefaultShippingZone';
  }

  List<
    ZorphyDescriptorField<
      GetChannelListDataChannelsItemsDefaultShippingZone,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetChannelListDataChannelsItemsDefaultShippingZone,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetChannelListDataChannelsItemsDefaultShippingZone,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetChannelListDataChannelsItemsDefaultShippingZone entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetChannelListDataChannelsItemsDefaultShippingZone>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetChannelListDataChannelsItemsDefaultShippingZone.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetChannelListDataChannelsItemsDefaultShippingZone,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetChannelListDataChannelsItemsDefaultShippingZone,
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

/// The reflection-free value descriptor for [GetChannelListDataChannelsItemsSeller] (arrrrny/zorphy#1167).
final class _GetChannelListDataChannelsItemsSellerDescriptor
    implements ZorphyValueDescriptor<GetChannelListDataChannelsItemsSeller> {
  const _GetChannelListDataChannelsItemsSellerDescriptor._();

  static final List<
    ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetChannelListDataChannelsItemsSeller.idPointer,
    GetChannelListDataChannelsItemsSeller.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetChannelListDataChannelsItemsSeller.idPointer,
    GetChannelListDataChannelsItemsSeller.namePointer,
  ];

  String get typeName {
    return 'GetChannelListDataChannelsItemsSeller';
  }

  List<ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetChannelListDataChannelsItemsSeller entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetChannelListDataChannelsItemsSeller> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetChannelListDataChannelsItemsSeller.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetChannelListDataChannelsItemsSeller, Object?>?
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
