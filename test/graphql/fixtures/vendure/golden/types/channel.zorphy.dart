// dart format width=80
part of 'channel.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Channel
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Channel.fromTrusted({
    required List<CurrencyCode> availableCurrencyCodes,
    List<LanguageCode>? availableLanguageCodes,
    required this.code,
    required this.createdAt,
    this.customFields,
    required this.defaultCurrencyCode,
    required this.defaultLanguageCode,
    this.defaultShippingZone,
    this.defaultTaxZone,
    required this.id,
    this.outOfStockThreshold,
    required this.pricesIncludeTax,
    this.seller,
    required this.token,
    this.trackInventory,
    required this.updatedAt,
  }) : availableCurrencyCodes = List<CurrencyCode>.unmodifiable(
         availableCurrencyCodes,
       ),
       availableLanguageCodes = availableLanguageCodes == null
           ? null
           : List<LanguageCode>.unmodifiable(availableLanguageCodes);

  final List<CurrencyCode> availableCurrencyCodes;

  final List<LanguageCode>? availableLanguageCodes;

  final String code;

  final DateTime createdAt;

  final Object? customFields;

  final CurrencyCode defaultCurrencyCode;

  final LanguageCode defaultLanguageCode;

  final Zone? defaultShippingZone;

  final Zone? defaultTaxZone;

  final String id;

  final int? outOfStockThreshold;

  final bool pricesIncludeTax;

  final Seller? seller;

  final String token;

  final bool? trackInventory;

  final DateTime updatedAt;

  static const ChannelLenses lenses = ChannelLenses();

  static const ZorphySingleKeyDescriptor<Channel> descriptor =
      _ChannelDescriptor._();

  static const String availableCurrencyCodesPointer = '/availableCurrencyCodes';

  static const String availableLanguageCodesPointer = '/availableLanguageCodes';

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String defaultCurrencyCodePointer = '/defaultCurrencyCode';

  static const String defaultLanguageCodePointer = '/defaultLanguageCode';

  static const String defaultShippingZonePointer = '/defaultShippingZone';

  static const String defaultTaxZonePointer = '/defaultTaxZone';

  static const String idPointer = '/id';

  static const String outOfStockThresholdPointer = '/outOfStockThreshold';

  static const String pricesIncludeTaxPointer = '/pricesIncludeTax';

  static const String sellerPointer = '/seller';

  static const String tokenPointer = '/token';

  static const String trackInventoryPointer = '/trackInventory';

  static const String updatedAtPointer = '/updatedAt';

  ChannelCopyWith get copyWith => _ChannelCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Channel &&
        ZorphyCollections.equals(
          this.availableCurrencyCodes,
          other.availableCurrencyCodes,
        ) &&
        ZorphyCollections.equals(
          this.availableLanguageCodes,
          other.availableLanguageCodes,
        ) &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.defaultCurrencyCode == other.defaultCurrencyCode &&
        this.defaultLanguageCode == other.defaultLanguageCode &&
        this.defaultShippingZone == other.defaultShippingZone &&
        this.defaultTaxZone == other.defaultTaxZone &&
        this.id == other.id &&
        this.outOfStockThreshold == other.outOfStockThreshold &&
        this.pricesIncludeTax == other.pricesIncludeTax &&
        this.seller == other.seller &&
        this.token == other.token &&
        this.trackInventory == other.trackInventory &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(availableCurrencyCodes),
    ZorphyCollections.hash(availableLanguageCodes),
    code,
    createdAt,
    customFields,
    defaultCurrencyCode,
    defaultLanguageCode,
    defaultShippingZone,
    defaultTaxZone,
    id,
    outOfStockThreshold,
    pricesIncludeTax,
    seller,
    token,
    trackInventory,
    updatedAt,
  ]);

  @override
  String toString() =>
      'Channel(availableCurrencyCodes: ${availableCurrencyCodes}, availableLanguageCodes: ${availableLanguageCodes}, code: ${code}, createdAt: ${createdAt}, customFields: ${customFields}, defaultCurrencyCode: ${defaultCurrencyCode}, defaultLanguageCode: ${defaultLanguageCode}, defaultShippingZone: ${defaultShippingZone}, defaultTaxZone: ${defaultTaxZone}, id: ${id}, outOfStockThreshold: ${outOfStockThreshold}, pricesIncludeTax: ${pricesIncludeTax}, seller: ${seller}, token: ${token}, trackInventory: ${trackInventory}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Channel> fromWire(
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
      return BoundaryErr<Channel>(
        targetType: 'Channel',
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
          'availableCurrencyCodes',
          'availableLanguageCodes',
          'code',
          'createdAt',
          'customFields',
          'defaultCurrencyCode',
          'defaultLanguageCode',
          'defaultShippingZone',
          'defaultTaxZone',
          'id',
          'outOfStockThreshold',
          'pricesIncludeTax',
          'seller',
          'token',
          'trackInventory',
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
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
    final Object? raw_defaultShippingZone = rawMap['defaultShippingZone'];
    Zone? _defaultShippingZone;
    if (raw_defaultShippingZone != null) {
      final map_defaultShippingZone = _boundaryObject(
        raw_defaultShippingZone,
        defaultShippingZonePointer,
        violations,
      );
      if (map_defaultShippingZone != null) {
        Zone.fromWire(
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
    final Object? raw_defaultTaxZone = rawMap['defaultTaxZone'];
    Zone? _defaultTaxZone;
    if (raw_defaultTaxZone != null) {
      final map_defaultTaxZone = _boundaryObject(
        raw_defaultTaxZone,
        defaultTaxZonePointer,
        violations,
      );
      if (map_defaultTaxZone != null) {
        Zone.fromWire(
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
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
    Seller? _seller;
    if (raw_seller != null) {
      final map_seller = _boundaryObject(raw_seller, sellerPointer, violations);
      if (map_seller != null) {
        Seller.fromWire(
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
    final Object? raw_token = rawMap['token'];
    final String? _token = _boundaryAs<String>(
      raw_token,
      tokenPointer,
      violations,
    );
    final Object? raw_trackInventory = rawMap['trackInventory'];
    bool? _trackInventory;
    if (raw_trackInventory != null) {
      _trackInventory = _boundaryAs<bool>(
        raw_trackInventory,
        trackInventoryPointer,
        violations,
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Channel>(
        targetType: 'Channel',
        violations: violations,
      );
    }
    return BoundaryOk<Channel>(
      Channel.fromTrusted(
        availableCurrencyCodes: _availableCurrencyCodes!,
        availableLanguageCodes: _availableLanguageCodes,
        code: _code!,
        createdAt: _createdAt!,
        customFields: _customFields,
        defaultCurrencyCode: _defaultCurrencyCode!,
        defaultLanguageCode: _defaultLanguageCode!,
        defaultShippingZone: _defaultShippingZone,
        defaultTaxZone: _defaultTaxZone,
        id: _id!,
        outOfStockThreshold: _outOfStockThreshold,
        pricesIncludeTax: _pricesIncludeTax!,
        seller: _seller,
        token: _token!,
        trackInventory: _trackInventory,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Channel',
      );
    }
    final map = <String, Object?>{};
    map['availableCurrencyCodes'] = this.availableCurrencyCodes
        .map((e) => e.toWire())
        .toList();
    final _availableLanguageCodes = this.availableLanguageCodes;
    if (_availableLanguageCodes != null) {
      map['availableLanguageCodes'] = _availableLanguageCodes
          .map((e) => e.toWire())
          .toList();
    }
    map['code'] = this.code;
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['defaultCurrencyCode'] = this.defaultCurrencyCode.toWire();
    map['defaultLanguageCode'] = this.defaultLanguageCode.toWire();
    final _defaultShippingZone = this.defaultShippingZone;
    if (_defaultShippingZone != null) {
      map['defaultShippingZone'] = _defaultShippingZone.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _defaultTaxZone = this.defaultTaxZone;
    if (_defaultTaxZone != null) {
      map['defaultTaxZone'] = _defaultTaxZone.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['id'] = this.id;
    final _outOfStockThreshold = this.outOfStockThreshold;
    if (_outOfStockThreshold != null) {
      map['outOfStockThreshold'] = _outOfStockThreshold;
    }
    map['pricesIncludeTax'] = this.pricesIncludeTax;
    final _seller = this.seller;
    if (_seller != null) {
      map['seller'] = _seller.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    map['token'] = this.token;
    final _trackInventory = this.trackInventory;
    if (_trackInventory != null) {
      map['trackInventory'] = _trackInventory;
    }
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Channel> fromJson(Map<String, dynamic> json) {
    return Channel.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Channel].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Channel, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      availableCurrencyCodesPointer => ZorphyLens<Channel, Object?>(
        path: availableCurrencyCodesPointer,
        get: (root) => root.availableCurrencyCodes,
        set: (root, value) =>
            root.copyWith(availableCurrencyCodes: value as List<CurrencyCode>),
      ),
      availableLanguageCodesPointer => ZorphyLens<Channel, Object?>(
        path: availableLanguageCodesPointer,
        get: (root) => root.availableLanguageCodes,
        set: (root, value) =>
            root.copyWith(availableLanguageCodes: value as List<LanguageCode>?),
      ),
      codePointer => ZorphyLens<Channel, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      createdAtPointer => ZorphyLens<Channel, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Channel, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      defaultCurrencyCodePointer => ZorphyLens<Channel, Object?>(
        path: defaultCurrencyCodePointer,
        get: (root) => root.defaultCurrencyCode,
        set: (root, value) =>
            root.copyWith(defaultCurrencyCode: value as CurrencyCode),
      ),
      defaultLanguageCodePointer => ZorphyLens<Channel, Object?>(
        path: defaultLanguageCodePointer,
        get: (root) => root.defaultLanguageCode,
        set: (root, value) =>
            root.copyWith(defaultLanguageCode: value as LanguageCode),
      ),
      defaultShippingZonePointer => ZorphyLens<Channel, Object?>(
        path: defaultShippingZonePointer,
        get: (root) => root.defaultShippingZone,
        set: (root, value) =>
            root.copyWith(defaultShippingZone: value as Zone?),
      ),
      defaultTaxZonePointer => ZorphyLens<Channel, Object?>(
        path: defaultTaxZonePointer,
        get: (root) => root.defaultTaxZone,
        set: (root, value) => root.copyWith(defaultTaxZone: value as Zone?),
      ),
      idPointer => ZorphyLens<Channel, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      outOfStockThresholdPointer => ZorphyLens<Channel, Object?>(
        path: outOfStockThresholdPointer,
        get: (root) => root.outOfStockThreshold,
        set: (root, value) => root.copyWith(outOfStockThreshold: value as int?),
      ),
      pricesIncludeTaxPointer => ZorphyLens<Channel, Object?>(
        path: pricesIncludeTaxPointer,
        get: (root) => root.pricesIncludeTax,
        set: (root, value) => root.copyWith(pricesIncludeTax: value as bool),
      ),
      sellerPointer => ZorphyLens<Channel, Object?>(
        path: sellerPointer,
        get: (root) => root.seller,
        set: (root, value) => root.copyWith(seller: value as Seller?),
      ),
      tokenPointer => ZorphyLens<Channel, Object?>(
        path: tokenPointer,
        get: (root) => root.token,
        set: (root, value) => root.copyWith(token: value as String),
      ),
      trackInventoryPointer => ZorphyLens<Channel, Object?>(
        path: trackInventoryPointer,
        get: (root) => root.trackInventory,
        set: (root, value) => root.copyWith(trackInventory: value as bool?),
      ),
      updatedAtPointer => ZorphyLens<Channel, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ChannelCopyWith {
  Channel call({
    List<CurrencyCode>? availableCurrencyCodes,
    Object? availableLanguageCodes = _sentinel,
    String? code,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    CurrencyCode? defaultCurrencyCode,
    LanguageCode? defaultLanguageCode,
    Object? defaultShippingZone = _sentinel,
    Object? defaultTaxZone = _sentinel,
    String? id,
    Object? outOfStockThreshold = _sentinel,
    bool? pricesIncludeTax,
    Object? seller = _sentinel,
    String? token,
    Object? trackInventory = _sentinel,
    DateTime? updatedAt,
  });
}

final class _ChannelCopyWith implements ChannelCopyWith {
  const _ChannelCopyWith(this._value);

  final Channel _value;

  @override
  Channel call({
    Object? availableCurrencyCodes,
    Object? availableLanguageCodes = _sentinel,
    Object? code,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? defaultCurrencyCode,
    Object? defaultLanguageCode,
    Object? defaultShippingZone = _sentinel,
    Object? defaultTaxZone = _sentinel,
    Object? id,
    Object? outOfStockThreshold = _sentinel,
    Object? pricesIncludeTax,
    Object? seller = _sentinel,
    Object? token,
    Object? trackInventory = _sentinel,
    Object? updatedAt,
  }) {
    _value;
    return Channel.fromTrusted(
      availableCurrencyCodes: availableCurrencyCodes == null
          ? _value.availableCurrencyCodes
          : availableCurrencyCodes as List<CurrencyCode>,
      availableLanguageCodes:
          _zorphyCopyWithIdentical(availableLanguageCodes, _sentinel)
          ? _value.availableLanguageCodes
          : availableLanguageCodes as List<LanguageCode>?,
      code: code == null ? _value.code : code as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      defaultCurrencyCode: defaultCurrencyCode == null
          ? _value.defaultCurrencyCode
          : defaultCurrencyCode as CurrencyCode,
      defaultLanguageCode: defaultLanguageCode == null
          ? _value.defaultLanguageCode
          : defaultLanguageCode as LanguageCode,
      defaultShippingZone:
          _zorphyCopyWithIdentical(defaultShippingZone, _sentinel)
          ? _value.defaultShippingZone
          : defaultShippingZone as Zone?,
      defaultTaxZone: _zorphyCopyWithIdentical(defaultTaxZone, _sentinel)
          ? _value.defaultTaxZone
          : defaultTaxZone as Zone?,
      id: id == null ? _value.id : id as String,
      outOfStockThreshold:
          _zorphyCopyWithIdentical(outOfStockThreshold, _sentinel)
          ? _value.outOfStockThreshold
          : outOfStockThreshold as int?,
      pricesIncludeTax: pricesIncludeTax == null
          ? _value.pricesIncludeTax
          : pricesIncludeTax as bool,
      seller: _zorphyCopyWithIdentical(seller, _sentinel)
          ? _value.seller
          : seller as Seller?,
      token: token == null ? _value.token : token as String,
      trackInventory: _zorphyCopyWithIdentical(trackInventory, _sentinel)
          ? _value.trackInventory
          : trackInventory as bool?,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ChannelPatch implements ZorphyPatch<Channel> {
  ChannelPatch({
    PatchValue<List<CurrencyCode>> availableCurrencyCodes =
        const PatchValue.unchanged(),
    PatchValue<List<LanguageCode>?> availableLanguageCodes =
        const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<CurrencyCode> defaultCurrencyCode = const PatchValue.unchanged(),
    PatchValue<LanguageCode> defaultLanguageCode = const PatchValue.unchanged(),
    PatchValue<Zone?> defaultShippingZone = const PatchValue.unchanged(),
    PatchValue<Zone?> defaultTaxZone = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<int?> outOfStockThreshold = const PatchValue.unchanged(),
    PatchValue<bool> pricesIncludeTax = const PatchValue.unchanged(),
    PatchValue<Seller?> seller = const PatchValue.unchanged(),
    PatchValue<String> token = const PatchValue.unchanged(),
    PatchValue<bool?> trackInventory = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : availableCurrencyCodes = availableCurrencyCodes,
       availableLanguageCodes = availableLanguageCodes,
       code = code,
       createdAt = createdAt,
       customFields = customFields,
       defaultCurrencyCode = defaultCurrencyCode,
       defaultLanguageCode = defaultLanguageCode,
       defaultShippingZone = defaultShippingZone,
       defaultTaxZone = defaultTaxZone,
       id = id,
       outOfStockThreshold = outOfStockThreshold,
       pricesIncludeTax = pricesIncludeTax,
       seller = seller,
       token = token,
       trackInventory = trackInventory,
       updatedAt = updatedAt;

  final PatchValue<List<CurrencyCode>> availableCurrencyCodes;

  final PatchValue<List<LanguageCode>?> availableLanguageCodes;

  final PatchValue<String> code;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<CurrencyCode> defaultCurrencyCode;

  final PatchValue<LanguageCode> defaultLanguageCode;

  final PatchValue<Zone?> defaultShippingZone;

  final PatchValue<Zone?> defaultTaxZone;

  final PatchValue<String> id;

  final PatchValue<int?> outOfStockThreshold;

  final PatchValue<bool> pricesIncludeTax;

  final PatchValue<Seller?> seller;

  final PatchValue<String> token;

  final PatchValue<bool?> trackInventory;

  final PatchValue<DateTime> updatedAt;

  ChannelPatch withAvailableCurrencyCodes(List<CurrencyCode> value) {
    return ChannelPatch(
      availableCurrencyCodes: PatchValue.set(value),
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withAvailableLanguageCodes(List<LanguageCode>? value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: PatchValue.set(value),
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withCode(String value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withCreatedAt(DateTime value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withCustomFields(Object? value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withDefaultCurrencyCode(CurrencyCode value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: PatchValue.set(value),
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withDefaultLanguageCode(LanguageCode value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: PatchValue.set(value),
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withDefaultShippingZone(Zone? value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: PatchValue.set(value),
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withDefaultTaxZone(Zone? value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: PatchValue.set(value),
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withId(String value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: PatchValue.set(value),
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withOutOfStockThreshold(int? value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: PatchValue.set(value),
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withPricesIncludeTax(bool value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: PatchValue.set(value),
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withSeller(Seller? value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: PatchValue.set(value),
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withToken(String value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: PatchValue.set(value),
      trackInventory: this.trackInventory,
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withTrackInventory(bool? value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ChannelPatch withUpdatedAt(DateTime value) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes,
      availableLanguageCodes: this.availableLanguageCodes,
      code: this.code,
      createdAt: this.createdAt,
      customFields: this.customFields,
      defaultCurrencyCode: this.defaultCurrencyCode,
      defaultLanguageCode: this.defaultLanguageCode,
      defaultShippingZone: this.defaultShippingZone,
      defaultTaxZone: this.defaultTaxZone,
      id: this.id,
      outOfStockThreshold: this.outOfStockThreshold,
      pricesIncludeTax: this.pricesIncludeTax,
      seller: this.seller,
      token: this.token,
      trackInventory: this.trackInventory,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return availableCurrencyCodes.isUnchanged &&
        availableLanguageCodes.isUnchanged &&
        code.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        defaultCurrencyCode.isUnchanged &&
        defaultLanguageCode.isUnchanged &&
        defaultShippingZone.isUnchanged &&
        defaultTaxZone.isUnchanged &&
        id.isUnchanged &&
        outOfStockThreshold.isUnchanged &&
        pricesIncludeTax.isUnchanged &&
        seller.isUnchanged &&
        token.isUnchanged &&
        trackInventory.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.availableCurrencyCodes.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.availableCurrencyCodesPointer
            : '${Channel.availableCurrencyCodesPointer}$pointer',
      );
    }
    for (final pointer in this.availableLanguageCodes.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.availableLanguageCodesPointer
            : '${Channel.availableLanguageCodesPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.codePointer
            : '${Channel.codePointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.createdAtPointer
            : '${Channel.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.customFieldsPointer
            : '${Channel.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.defaultCurrencyCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.defaultCurrencyCodePointer
            : '${Channel.defaultCurrencyCodePointer}$pointer',
      );
    }
    for (final pointer in this.defaultLanguageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.defaultLanguageCodePointer
            : '${Channel.defaultLanguageCodePointer}$pointer',
      );
    }
    for (final pointer in this.defaultShippingZone.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.defaultShippingZonePointer
            : '${Channel.defaultShippingZonePointer}$pointer',
      );
    }
    for (final pointer in this.defaultTaxZone.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.defaultTaxZonePointer
            : '${Channel.defaultTaxZonePointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Channel.idPointer : '${Channel.idPointer}$pointer',
      );
    }
    for (final pointer in this.outOfStockThreshold.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.outOfStockThresholdPointer
            : '${Channel.outOfStockThresholdPointer}$pointer',
      );
    }
    for (final pointer in this.pricesIncludeTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.pricesIncludeTaxPointer
            : '${Channel.pricesIncludeTaxPointer}$pointer',
      );
    }
    for (final pointer in this.seller.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.sellerPointer
            : '${Channel.sellerPointer}$pointer',
      );
    }
    for (final pointer in this.token.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.tokenPointer
            : '${Channel.tokenPointer}$pointer',
      );
    }
    for (final pointer in this.trackInventory.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.trackInventoryPointer
            : '${Channel.trackInventoryPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Channel.updatedAtPointer
            : '${Channel.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Channel apply(covariant Channel target) {
    if (isEmpty) return target;
    return target.copyWith(
      availableCurrencyCodes: this.availableCurrencyCodes.isUnchanged
          ? target.availableCurrencyCodes
          : this.availableCurrencyCodes.valueOrNull,
      availableLanguageCodes: this.availableLanguageCodes.isUnchanged
          ? target.availableLanguageCodes
          : this.availableLanguageCodes.valueOrNull,
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      defaultCurrencyCode: this.defaultCurrencyCode.isUnchanged
          ? target.defaultCurrencyCode
          : this.defaultCurrencyCode.valueOrNull,
      defaultLanguageCode: this.defaultLanguageCode.isUnchanged
          ? target.defaultLanguageCode
          : this.defaultLanguageCode.valueOrNull,
      defaultShippingZone: this.defaultShippingZone.isUnchanged
          ? target.defaultShippingZone
          : this.defaultShippingZone.valueOrNull,
      defaultTaxZone: this.defaultTaxZone.isUnchanged
          ? target.defaultTaxZone
          : this.defaultTaxZone.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      outOfStockThreshold: this.outOfStockThreshold.isUnchanged
          ? target.outOfStockThreshold
          : this.outOfStockThreshold.valueOrNull,
      pricesIncludeTax: this.pricesIncludeTax.isUnchanged
          ? target.pricesIncludeTax
          : this.pricesIncludeTax.valueOrNull,
      seller: this.seller.isUnchanged ? target.seller : this.seller.valueOrNull,
      token: this.token.isUnchanged ? target.token : this.token.valueOrNull,
      trackInventory: this.trackInventory.isUnchanged
          ? target.trackInventory
          : this.trackInventory.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  ChannelPatch compose(ZorphyPatch<Channel> next) {
    if (next.isEmpty) return this;
    if (next is! ChannelPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ChannelPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ChannelPatch(
      availableCurrencyCodes: next.availableCurrencyCodes.isUnchanged
          ? this.availableCurrencyCodes
          : next.availableCurrencyCodes,
      availableLanguageCodes: next.availableLanguageCodes.isUnchanged
          ? this.availableLanguageCodes
          : next.availableLanguageCodes,
      code: next.code.isUnchanged ? this.code : next.code,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      defaultCurrencyCode: next.defaultCurrencyCode.isUnchanged
          ? this.defaultCurrencyCode
          : next.defaultCurrencyCode,
      defaultLanguageCode: next.defaultLanguageCode.isUnchanged
          ? this.defaultLanguageCode
          : next.defaultLanguageCode,
      defaultShippingZone: next.defaultShippingZone.isUnchanged
          ? this.defaultShippingZone
          : next.defaultShippingZone,
      defaultTaxZone: next.defaultTaxZone.isUnchanged
          ? this.defaultTaxZone
          : next.defaultTaxZone,
      id: next.id.isUnchanged ? this.id : next.id,
      outOfStockThreshold: next.outOfStockThreshold.isUnchanged
          ? this.outOfStockThreshold
          : next.outOfStockThreshold,
      pricesIncludeTax: next.pricesIncludeTax.isUnchanged
          ? this.pricesIncludeTax
          : next.pricesIncludeTax,
      seller: next.seller.isUnchanged ? this.seller : next.seller,
      token: next.token.isUnchanged ? this.token : next.token,
      trackInventory: next.trackInventory.isUnchanged
          ? this.trackInventory
          : next.trackInventory,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  ChannelPatch invert(Channel before) {
    return ChannelPatch(
      availableCurrencyCodes: this.availableCurrencyCodes.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.availableCurrencyCodes),
      availableLanguageCodes: this.availableLanguageCodes.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.availableLanguageCodes),
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      defaultCurrencyCode: this.defaultCurrencyCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultCurrencyCode),
      defaultLanguageCode: this.defaultLanguageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultLanguageCode),
      defaultShippingZone: this.defaultShippingZone.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultShippingZone),
      defaultTaxZone: this.defaultTaxZone.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.defaultTaxZone),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      outOfStockThreshold: this.outOfStockThreshold.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.outOfStockThreshold),
      pricesIncludeTax: this.pricesIncludeTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.pricesIncludeTax),
      seller: this.seller.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.seller),
      token: this.token.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.token),
      trackInventory: this.trackInventory.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.trackInventory),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.availableCurrencyCodes.isSet)
      wire['availableCurrencyCodes'] = this.availableCurrencyCodes.valueOrNull
          ?.map((element) => EnumName(element).name)
          .toList();
    if (this.availableLanguageCodes.isSet)
      wire['availableLanguageCodes'] = this.availableLanguageCodes.valueOrNull
          ?.map((element) => EnumName(element).name)
          .toList();
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.defaultCurrencyCode.isSet)
      wire['defaultCurrencyCode'] = this.defaultCurrencyCode.valueOrNull == null
          ? null
          : EnumName(this.defaultCurrencyCode.valueOrNull!).name;
    if (this.defaultLanguageCode.isSet)
      wire['defaultLanguageCode'] = this.defaultLanguageCode.valueOrNull == null
          ? null
          : EnumName(this.defaultLanguageCode.valueOrNull!).name;
    if (this.defaultShippingZone.isSet)
      wire['defaultShippingZone'] = this.defaultShippingZone.valueOrNull
          ?.toWire();
    if (this.defaultTaxZone.isSet)
      wire['defaultTaxZone'] = this.defaultTaxZone.valueOrNull?.toWire();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.outOfStockThreshold.isSet)
      wire['outOfStockThreshold'] = this.outOfStockThreshold.valueOrNull;
    if (this.pricesIncludeTax.isSet)
      wire['pricesIncludeTax'] = this.pricesIncludeTax.valueOrNull;
    if (this.seller.isSet) wire['seller'] = this.seller.valueOrNull?.toWire();
    if (this.token.isSet) wire['token'] = this.token.valueOrNull;
    if (this.trackInventory.isSet)
      wire['trackInventory'] = this.trackInventory.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Channel',
      'patchKind': 'Channel',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ChannelPatch diff(Channel previous, Channel next) {
    if (identical(previous, next)) return ChannelPatch();
    final patch_availableCurrencyCodes =
        !zorphyCollectionEquals(
          previous.availableCurrencyCodes,
          next.availableCurrencyCodes,
        )
        ? PatchValue<List<CurrencyCode>>.set(next.availableCurrencyCodes)
        : const PatchValue<List<CurrencyCode>>.unchanged();
    final patch_availableLanguageCodes =
        !zorphyCollectionEquals(
          previous.availableLanguageCodes,
          next.availableLanguageCodes,
        )
        ? PatchValue<List<LanguageCode>?>.set(next.availableLanguageCodes)
        : const PatchValue<List<LanguageCode>?>.unchanged();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_defaultCurrencyCode =
        previous.defaultCurrencyCode != next.defaultCurrencyCode
        ? PatchValue<CurrencyCode>.set(next.defaultCurrencyCode)
        : const PatchValue<CurrencyCode>.unchanged();
    final patch_defaultLanguageCode =
        previous.defaultLanguageCode != next.defaultLanguageCode
        ? PatchValue<LanguageCode>.set(next.defaultLanguageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_defaultShippingZone =
        previous.defaultShippingZone != next.defaultShippingZone
        ? PatchValue<Zone?>.set(next.defaultShippingZone)
        : const PatchValue<Zone?>.unchanged();
    final patch_defaultTaxZone = previous.defaultTaxZone != next.defaultTaxZone
        ? PatchValue<Zone?>.set(next.defaultTaxZone)
        : const PatchValue<Zone?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_outOfStockThreshold =
        previous.outOfStockThreshold != next.outOfStockThreshold
        ? PatchValue<int?>.set(next.outOfStockThreshold)
        : const PatchValue<int?>.unchanged();
    final patch_pricesIncludeTax =
        previous.pricesIncludeTax != next.pricesIncludeTax
        ? PatchValue<bool>.set(next.pricesIncludeTax)
        : const PatchValue<bool>.unchanged();
    final patch_seller = previous.seller != next.seller
        ? PatchValue<Seller?>.set(next.seller)
        : const PatchValue<Seller?>.unchanged();
    final patch_token = previous.token != next.token
        ? PatchValue<String>.set(next.token)
        : const PatchValue<String>.unchanged();
    final patch_trackInventory = previous.trackInventory != next.trackInventory
        ? PatchValue<bool?>.set(next.trackInventory)
        : const PatchValue<bool?>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ChannelPatch(
      availableCurrencyCodes: patch_availableCurrencyCodes,
      availableLanguageCodes: patch_availableLanguageCodes,
      code: patch_code,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      defaultCurrencyCode: patch_defaultCurrencyCode,
      defaultLanguageCode: patch_defaultLanguageCode,
      defaultShippingZone: patch_defaultShippingZone,
      defaultTaxZone: patch_defaultTaxZone,
      id: patch_id,
      outOfStockThreshold: patch_outOfStockThreshold,
      pricesIncludeTax: patch_pricesIncludeTax,
      seller: patch_seller,
      token: patch_token,
      trackInventory: patch_trackInventory,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ChannelPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<List<CurrencyCode>>? availableCurrencyCodesValue;
    if (ops != null && ops.containsKey('availableCurrencyCodes')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['availableCurrencyCodes'],
        '$prefix/availableCurrencyCodes',
        violations,
      );
      availableCurrencyCodesValue = (() {
        final availableCurrencyCodesDecoded =
            ZorphyPatchWire.listValue<CurrencyCode>(
              rawValue,
              '$prefix/availableCurrencyCodes',
              violations,
              (element, elementPath, violations) =>
                  ZorphyPatchWire.enumByName<CurrencyCode>(
                    CurrencyCode.values,
                    element,
                    elementPath,
                    violations,
                    mode: mode,
                  ),
            );
        return availableCurrencyCodesDecoded == null
            ? null
            : PatchValue<List<CurrencyCode>>.set(availableCurrencyCodesDecoded);
      })();
    }
    PatchValue<List<LanguageCode>?>? availableLanguageCodesValue;
    if (ops != null && ops.containsKey('availableLanguageCodes')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['availableLanguageCodes'],
        '$prefix/availableLanguageCodes',
        violations,
      );
      availableLanguageCodesValue = (() {
        if (rawValue == null) return PatchValue<List<LanguageCode>?>.set(null);
        final availableLanguageCodesDecoded =
            ZorphyPatchWire.listValue<LanguageCode>(
              rawValue,
              '$prefix/availableLanguageCodes',
              violations,
              (element, elementPath, violations) =>
                  ZorphyPatchWire.enumByName<LanguageCode>(
                    LanguageCode.values,
                    element,
                    elementPath,
                    violations,
                    mode: mode,
                  ),
            );
        return availableLanguageCodesDecoded == null
            ? null
            : PatchValue<List<LanguageCode>?>.set(
                availableLanguageCodesDecoded,
              );
      })();
    }
    PatchValue<String>? codeValue;
    if (ops != null && ops.containsKey('code')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['code'],
        '$prefix/code',
        violations,
      );
      codeValue = (() {
        final codeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/code',
          violations,
        );
        return codeDecoded == null ? null : PatchValue<String>.set(codeDecoded);
      })();
    }
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<Object?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/customFields',
          violations,
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Object?>.set(customFieldsDecoded);
      })();
    }
    PatchValue<CurrencyCode>? defaultCurrencyCodeValue;
    if (ops != null && ops.containsKey('defaultCurrencyCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultCurrencyCode'],
        '$prefix/defaultCurrencyCode',
        violations,
      );
      defaultCurrencyCodeValue = (() {
        final defaultCurrencyCodeDecoded =
            ZorphyPatchWire.enumByName<CurrencyCode>(
              CurrencyCode.values,
              rawValue,
              '$prefix/defaultCurrencyCode',
              violations,
              mode: mode,
            );
        return defaultCurrencyCodeDecoded == null
            ? null
            : PatchValue<CurrencyCode>.set(defaultCurrencyCodeDecoded);
      })();
    }
    PatchValue<LanguageCode>? defaultLanguageCodeValue;
    if (ops != null && ops.containsKey('defaultLanguageCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultLanguageCode'],
        '$prefix/defaultLanguageCode',
        violations,
      );
      defaultLanguageCodeValue = (() {
        final defaultLanguageCodeDecoded =
            ZorphyPatchWire.enumByName<LanguageCode>(
              LanguageCode.values,
              rawValue,
              '$prefix/defaultLanguageCode',
              violations,
              mode: mode,
            );
        return defaultLanguageCodeDecoded == null
            ? null
            : PatchValue<LanguageCode>.set(defaultLanguageCodeDecoded);
      })();
    }
    PatchValue<Zone?>? defaultShippingZoneValue;
    if (ops != null && ops.containsKey('defaultShippingZone')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultShippingZone'],
        '$prefix/defaultShippingZone',
        violations,
      );
      defaultShippingZoneValue = (() {
        if (rawValue == null) return PatchValue<Zone?>.set(null);
        final defaultShippingZoneDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/defaultShippingZone',
            violations,
          );
          return map == null
              ? null
              : Zone.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Zone?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/defaultShippingZone',
                    ),
                  );
                  return null;
                });
        })();
        return defaultShippingZoneDecoded == null
            ? null
            : PatchValue<Zone?>.set(defaultShippingZoneDecoded);
      })();
    }
    PatchValue<Zone?>? defaultTaxZoneValue;
    if (ops != null && ops.containsKey('defaultTaxZone')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['defaultTaxZone'],
        '$prefix/defaultTaxZone',
        violations,
      );
      defaultTaxZoneValue = (() {
        if (rawValue == null) return PatchValue<Zone?>.set(null);
        final defaultTaxZoneDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/defaultTaxZone',
            violations,
          );
          return map == null
              ? null
              : Zone.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Zone?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/defaultTaxZone',
                    ),
                  );
                  return null;
                });
        })();
        return defaultTaxZoneDecoded == null
            ? null
            : PatchValue<Zone?>.set(defaultTaxZoneDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<int?>? outOfStockThresholdValue;
    if (ops != null && ops.containsKey('outOfStockThreshold')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['outOfStockThreshold'],
        '$prefix/outOfStockThreshold',
        violations,
      );
      outOfStockThresholdValue = (() {
        if (rawValue == null) return PatchValue<int?>.set(null);
        final outOfStockThresholdDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/outOfStockThreshold',
          violations,
        );
        return outOfStockThresholdDecoded == null
            ? null
            : PatchValue<int?>.set(outOfStockThresholdDecoded);
      })();
    }
    PatchValue<bool>? pricesIncludeTaxValue;
    if (ops != null && ops.containsKey('pricesIncludeTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['pricesIncludeTax'],
        '$prefix/pricesIncludeTax',
        violations,
      );
      pricesIncludeTaxValue = (() {
        final pricesIncludeTaxDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/pricesIncludeTax',
          violations,
        );
        return pricesIncludeTaxDecoded == null
            ? null
            : PatchValue<bool>.set(pricesIncludeTaxDecoded);
      })();
    }
    PatchValue<Seller?>? sellerValue;
    if (ops != null && ops.containsKey('seller')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['seller'],
        '$prefix/seller',
        violations,
      );
      sellerValue = (() {
        if (rawValue == null) return PatchValue<Seller?>.set(null);
        final sellerDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/seller',
            violations,
          );
          return map == null
              ? null
              : Seller.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Seller?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/seller'),
                  );
                  return null;
                });
        })();
        return sellerDecoded == null
            ? null
            : PatchValue<Seller?>.set(sellerDecoded);
      })();
    }
    PatchValue<String>? tokenValue;
    if (ops != null && ops.containsKey('token')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['token'],
        '$prefix/token',
        violations,
      );
      tokenValue = (() {
        final tokenDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/token',
          violations,
        );
        return tokenDecoded == null
            ? null
            : PatchValue<String>.set(tokenDecoded);
      })();
    }
    PatchValue<bool?>? trackInventoryValue;
    if (ops != null && ops.containsKey('trackInventory')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['trackInventory'],
        '$prefix/trackInventory',
        violations,
      );
      trackInventoryValue = (() {
        if (rawValue == null) return PatchValue<bool?>.set(null);
        final trackInventoryDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/trackInventory',
          violations,
        );
        return trackInventoryDecoded == null
            ? null
            : PatchValue<bool?>.set(trackInventoryDecoded);
      })();
    }
    PatchValue<DateTime>? updatedAtValue;
    if (ops != null && ops.containsKey('updatedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['updatedAt'],
        '$prefix/updatedAt',
        violations,
      );
      updatedAtValue = (() {
        final updatedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/updatedAt',
          violations,
        );
        return updatedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(updatedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ChannelPatch>(
        targetType: 'ChannelPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ChannelPatch>(
      ChannelPatch(
        availableCurrencyCodes:
            availableCurrencyCodesValue ??
            const PatchValue<List<CurrencyCode>>.unchanged(),
        availableLanguageCodes:
            availableLanguageCodesValue ??
            const PatchValue<List<LanguageCode>?>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        defaultCurrencyCode:
            defaultCurrencyCodeValue ??
            const PatchValue<CurrencyCode>.unchanged(),
        defaultLanguageCode:
            defaultLanguageCodeValue ??
            const PatchValue<LanguageCode>.unchanged(),
        defaultShippingZone:
            defaultShippingZoneValue ?? const PatchValue<Zone?>.unchanged(),
        defaultTaxZone:
            defaultTaxZoneValue ?? const PatchValue<Zone?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        outOfStockThreshold:
            outOfStockThresholdValue ?? const PatchValue<int?>.unchanged(),
        pricesIncludeTax:
            pricesIncludeTaxValue ?? const PatchValue<bool>.unchanged(),
        seller: sellerValue ?? const PatchValue<Seller?>.unchanged(),
        token: tokenValue ?? const PatchValue<String>.unchanged(),
        trackInventory:
            trackInventoryValue ?? const PatchValue<bool?>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ChannelMockData {
  ChannelMockData._();

  static Channel single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ChannelMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Channel.fromTrusted(
      availableCurrencyCodes: [
        CurrencyCode.values[seed % CurrencyCode.values.length],
      ],
      availableLanguageCodes: [
        LanguageCode.values[seed % LanguageCode.values.length],
      ],
      code: 'code-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      defaultCurrencyCode:
          CurrencyCode.values[seed % CurrencyCode.values.length],
      defaultLanguageCode:
          LanguageCode.values[seed % LanguageCode.values.length],
      defaultShippingZone: ZoneMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      defaultTaxZone: ZoneMockData.maybeSingle(seed: seed, depth: depth + 1),
      id: 'id-${seed}',
      outOfStockThreshold: seed % 97 + 442,
      pricesIncludeTax: (seed + 85) % 2 == 0,
      seller: SellerMockData.maybeSingle(seed: seed, depth: depth + 1),
      token: 'token-${seed}',
      trackInventory: (seed + 417) % 2 == 0,
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Channel? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Channel> list({int count = 10}) {
    return List<Channel>.generate(count, (index) => single(seed: index));
  }

  static ChannelPatch samplePatch() {
    var patch = ChannelPatch();
    patch = patch.withAvailableCurrencyCodes([
      CurrencyCode.values[0 % CurrencyCode.values.length],
    ]);
    patch = patch.withAvailableLanguageCodes([
      LanguageCode.values[0 % LanguageCode.values.length],
    ]);
    patch = patch.withCode('code-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDefaultCurrencyCode(
      CurrencyCode.values[0 % CurrencyCode.values.length],
    );
    patch = patch.withDefaultLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withId('id-${0}');
    patch = patch.withOutOfStockThreshold(0 % 97 + 442);
    patch = patch.withPricesIncludeTax((0 + 85) % 2 == 0);
    patch = patch.withToken('token-${0}');
    patch = patch.withTrackInventory((0 + 417) % 2 == 0);
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class ChannelWireFixtures {
  ChannelWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ChannelMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('availableCurrencyCodes'));
    maps.add(
      Map<String, Object?>.of(base)..['availableCurrencyCodes'] = 'not-a-list',
    );
    maps.add(
      Map<String, Object?>.of(base)..['availableLanguageCodes'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('defaultCurrencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('defaultLanguageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['outOfStockThreshold'] = 'not-an-int',
    );
    maps.add(Map<String, Object?>.of(base)..remove('pricesIncludeTax'));
    maps.add(
      Map<String, Object?>.of(base)..['pricesIncludeTax'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..remove('token'));
    maps.add(Map<String, Object?>.of(base)..['token'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['trackInventory'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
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

/// Typed lenses over [Channel] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Channel.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ChannelLenses {
  const ChannelLenses();

  ZorphyLens<Channel, List<CurrencyCode>> get availableCurrencyCodes =>
      const ZorphyLens<Channel, List<CurrencyCode>>(
        path: Channel.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static List<CurrencyCode> _getAvailableCurrencyCodes(Channel root) =>
      root.availableCurrencyCodes;

  static Channel _setAvailableCurrencyCodes(
    Channel root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  ZorphyLens<Channel, List<LanguageCode>?> get availableLanguageCodes =>
      const ZorphyLens<Channel, List<LanguageCode>?>(
        path: Channel.availableLanguageCodesPointer,
        get: _getAvailableLanguageCodes,
        set: _setAvailableLanguageCodes,
      );

  static List<LanguageCode>? _getAvailableLanguageCodes(Channel root) =>
      root.availableLanguageCodes;

  static Channel _setAvailableLanguageCodes(
    Channel root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  ZorphyLens<Channel, String> get code => const ZorphyLens<Channel, String>(
    path: Channel.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static String _getCode(Channel root) => root.code;

  static Channel _setCode(Channel root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<Channel, DateTime> get createdAt =>
      const ZorphyLens<Channel, DateTime>(
        path: Channel.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Channel root) => root.createdAt;

  static Channel _setCreatedAt(Channel root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Channel, Object?> get customFields =>
      const ZorphyLens<Channel, Object?>(
        path: Channel.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Channel root) => root.customFields;

  static Channel _setCustomFields(Channel root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Channel, CurrencyCode> get defaultCurrencyCode =>
      const ZorphyLens<Channel, CurrencyCode>(
        path: Channel.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static CurrencyCode _getDefaultCurrencyCode(Channel root) =>
      root.defaultCurrencyCode;

  static Channel _setDefaultCurrencyCode(Channel root, CurrencyCode value) =>
      root.copyWith(defaultCurrencyCode: value);

  ZorphyLens<Channel, LanguageCode> get defaultLanguageCode =>
      const ZorphyLens<Channel, LanguageCode>(
        path: Channel.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static LanguageCode _getDefaultLanguageCode(Channel root) =>
      root.defaultLanguageCode;

  static Channel _setDefaultLanguageCode(Channel root, LanguageCode value) =>
      root.copyWith(defaultLanguageCode: value);

  ZorphyLens<Channel, Zone?> get defaultShippingZone =>
      const ZorphyLens<Channel, Zone?>(
        path: Channel.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static Zone? _getDefaultShippingZone(Channel root) =>
      root.defaultShippingZone;

  static Channel _setDefaultShippingZone(Channel root, Zone? value) =>
      root.copyWith(defaultShippingZone: value);

  ZorphyLens<Channel, Zone?> get defaultTaxZone =>
      const ZorphyLens<Channel, Zone?>(
        path: Channel.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static Zone? _getDefaultTaxZone(Channel root) => root.defaultTaxZone;

  static Channel _setDefaultTaxZone(Channel root, Zone? value) =>
      root.copyWith(defaultTaxZone: value);

  ZorphyLens<Channel, String> get id => const ZorphyLens<Channel, String>(
    path: Channel.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Channel root) => root.id;

  static Channel _setId(Channel root, String value) => root.copyWith(id: value);

  ZorphyLens<Channel, int?> get outOfStockThreshold =>
      const ZorphyLens<Channel, int?>(
        path: Channel.outOfStockThresholdPointer,
        get: _getOutOfStockThreshold,
        set: _setOutOfStockThreshold,
      );

  static int? _getOutOfStockThreshold(Channel root) => root.outOfStockThreshold;

  static Channel _setOutOfStockThreshold(Channel root, int? value) =>
      root.copyWith(outOfStockThreshold: value);

  ZorphyLens<Channel, bool> get pricesIncludeTax =>
      const ZorphyLens<Channel, bool>(
        path: Channel.pricesIncludeTaxPointer,
        get: _getPricesIncludeTax,
        set: _setPricesIncludeTax,
      );

  static bool _getPricesIncludeTax(Channel root) => root.pricesIncludeTax;

  static Channel _setPricesIncludeTax(Channel root, bool value) =>
      root.copyWith(pricesIncludeTax: value);

  ZorphyLens<Channel, Seller?> get seller => const ZorphyLens<Channel, Seller?>(
    path: Channel.sellerPointer,
    get: _getSeller,
    set: _setSeller,
  );

  static Seller? _getSeller(Channel root) => root.seller;

  static Channel _setSeller(Channel root, Seller? value) =>
      root.copyWith(seller: value);

  ZorphyLens<Channel, String> get token => const ZorphyLens<Channel, String>(
    path: Channel.tokenPointer,
    get: _getToken,
    set: _setToken,
  );

  static String _getToken(Channel root) => root.token;

  static Channel _setToken(Channel root, String value) =>
      root.copyWith(token: value);

  ZorphyLens<Channel, bool?> get trackInventory =>
      const ZorphyLens<Channel, bool?>(
        path: Channel.trackInventoryPointer,
        get: _getTrackInventory,
        set: _setTrackInventory,
      );

  static bool? _getTrackInventory(Channel root) => root.trackInventory;

  static Channel _setTrackInventory(Channel root, bool? value) =>
      root.copyWith(trackInventory: value);

  ZorphyLens<Channel, DateTime> get updatedAt =>
      const ZorphyLens<Channel, DateTime>(
        path: Channel.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Channel root) => root.updatedAt;

  static Channel _setUpdatedAt(Channel root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Channel] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ChannelFields.all`.
abstract final class ChannelFields {
  static const ZorphyField<Channel, List<CurrencyCode>> availableCurrencyCodes =
      ZorphyField<Channel, List<CurrencyCode>>(
        name: 'availableCurrencyCodes',
        jsonKey: 'availableCurrencyCodes',
        pointer: Channel.availableCurrencyCodesPointer,
        get: _getAvailableCurrencyCodes,
        set: _setAvailableCurrencyCodes,
      );

  static const ZorphyField<Channel, List<LanguageCode>?>
  availableLanguageCodes = ZorphyField<Channel, List<LanguageCode>?>(
    name: 'availableLanguageCodes',
    jsonKey: 'availableLanguageCodes',
    pointer: Channel.availableLanguageCodesPointer,
    get: _getAvailableLanguageCodes,
    set: _setAvailableLanguageCodes,
  );

  static const ZorphyField<Channel, String> code = ZorphyField<Channel, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: Channel.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<Channel, DateTime> createdAt =
      ZorphyField<Channel, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Channel.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Channel, Object?> customFields =
      ZorphyField<Channel, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Channel.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Channel, CurrencyCode> defaultCurrencyCode =
      ZorphyField<Channel, CurrencyCode>(
        name: 'defaultCurrencyCode',
        jsonKey: 'defaultCurrencyCode',
        pointer: Channel.defaultCurrencyCodePointer,
        get: _getDefaultCurrencyCode,
        set: _setDefaultCurrencyCode,
      );

  static const ZorphyField<Channel, LanguageCode> defaultLanguageCode =
      ZorphyField<Channel, LanguageCode>(
        name: 'defaultLanguageCode',
        jsonKey: 'defaultLanguageCode',
        pointer: Channel.defaultLanguageCodePointer,
        get: _getDefaultLanguageCode,
        set: _setDefaultLanguageCode,
      );

  static const ZorphyField<Channel, Zone?> defaultShippingZone =
      ZorphyField<Channel, Zone?>(
        name: 'defaultShippingZone',
        jsonKey: 'defaultShippingZone',
        pointer: Channel.defaultShippingZonePointer,
        get: _getDefaultShippingZone,
        set: _setDefaultShippingZone,
      );

  static const ZorphyField<Channel, Zone?> defaultTaxZone =
      ZorphyField<Channel, Zone?>(
        name: 'defaultTaxZone',
        jsonKey: 'defaultTaxZone',
        pointer: Channel.defaultTaxZonePointer,
        get: _getDefaultTaxZone,
        set: _setDefaultTaxZone,
      );

  static const ZorphyField<Channel, String> id = ZorphyField<Channel, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Channel.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Channel, int?> outOfStockThreshold =
      ZorphyField<Channel, int?>(
        name: 'outOfStockThreshold',
        jsonKey: 'outOfStockThreshold',
        pointer: Channel.outOfStockThresholdPointer,
        get: _getOutOfStockThreshold,
        set: _setOutOfStockThreshold,
      );

  static const ZorphyField<Channel, bool> pricesIncludeTax =
      ZorphyField<Channel, bool>(
        name: 'pricesIncludeTax',
        jsonKey: 'pricesIncludeTax',
        pointer: Channel.pricesIncludeTaxPointer,
        get: _getPricesIncludeTax,
        set: _setPricesIncludeTax,
      );

  static const ZorphyField<Channel, Seller?> seller =
      ZorphyField<Channel, Seller?>(
        name: 'seller',
        jsonKey: 'seller',
        pointer: Channel.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static const ZorphyField<Channel, String> token =
      ZorphyField<Channel, String>(
        name: 'token',
        jsonKey: 'token',
        pointer: Channel.tokenPointer,
        get: _getToken,
        set: _setToken,
      );

  static const ZorphyField<Channel, bool?> trackInventory =
      ZorphyField<Channel, bool?>(
        name: 'trackInventory',
        jsonKey: 'trackInventory',
        pointer: Channel.trackInventoryPointer,
        get: _getTrackInventory,
        set: _setTrackInventory,
      );

  static const ZorphyField<Channel, DateTime> updatedAt =
      ZorphyField<Channel, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Channel.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Channel, Object?>> all = List.unmodifiable([
    availableCurrencyCodes.asObject,
    availableLanguageCodes.asObject,
    code.asObject,
    createdAt.asObject,
    customFields.asObject,
    defaultCurrencyCode.asObject,
    defaultLanguageCode.asObject,
    defaultShippingZone.asObject,
    defaultTaxZone.asObject,
    id.asObject,
    outOfStockThreshold.asObject,
    pricesIncludeTax.asObject,
    seller.asObject,
    token.asObject,
    trackInventory.asObject,
    updatedAt.asObject,
  ]);

  static List<CurrencyCode> _getAvailableCurrencyCodes(Channel root) =>
      root.availableCurrencyCodes;

  static Channel _setAvailableCurrencyCodes(
    Channel root,
    List<CurrencyCode> value,
  ) => root.copyWith(availableCurrencyCodes: value);

  static List<LanguageCode>? _getAvailableLanguageCodes(Channel root) =>
      root.availableLanguageCodes;

  static Channel _setAvailableLanguageCodes(
    Channel root,
    List<LanguageCode>? value,
  ) => root.copyWith(availableLanguageCodes: value);

  static String _getCode(Channel root) => root.code;

  static Channel _setCode(Channel root, String value) =>
      root.copyWith(code: value);

  static DateTime _getCreatedAt(Channel root) => root.createdAt;

  static Channel _setCreatedAt(Channel root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Channel root) => root.customFields;

  static Channel _setCustomFields(Channel root, Object? value) =>
      root.copyWith(customFields: value);

  static CurrencyCode _getDefaultCurrencyCode(Channel root) =>
      root.defaultCurrencyCode;

  static Channel _setDefaultCurrencyCode(Channel root, CurrencyCode value) =>
      root.copyWith(defaultCurrencyCode: value);

  static LanguageCode _getDefaultLanguageCode(Channel root) =>
      root.defaultLanguageCode;

  static Channel _setDefaultLanguageCode(Channel root, LanguageCode value) =>
      root.copyWith(defaultLanguageCode: value);

  static Zone? _getDefaultShippingZone(Channel root) =>
      root.defaultShippingZone;

  static Channel _setDefaultShippingZone(Channel root, Zone? value) =>
      root.copyWith(defaultShippingZone: value);

  static Zone? _getDefaultTaxZone(Channel root) => root.defaultTaxZone;

  static Channel _setDefaultTaxZone(Channel root, Zone? value) =>
      root.copyWith(defaultTaxZone: value);

  static String _getId(Channel root) => root.id;

  static Channel _setId(Channel root, String value) => root.copyWith(id: value);

  static int? _getOutOfStockThreshold(Channel root) => root.outOfStockThreshold;

  static Channel _setOutOfStockThreshold(Channel root, int? value) =>
      root.copyWith(outOfStockThreshold: value);

  static bool _getPricesIncludeTax(Channel root) => root.pricesIncludeTax;

  static Channel _setPricesIncludeTax(Channel root, bool value) =>
      root.copyWith(pricesIncludeTax: value);

  static Seller? _getSeller(Channel root) => root.seller;

  static Channel _setSeller(Channel root, Seller? value) =>
      root.copyWith(seller: value);

  static String _getToken(Channel root) => root.token;

  static Channel _setToken(Channel root, String value) =>
      root.copyWith(token: value);

  static bool? _getTrackInventory(Channel root) => root.trackInventory;

  static Channel _setTrackInventory(Channel root, bool? value) =>
      root.copyWith(trackInventory: value);

  static DateTime _getUpdatedAt(Channel root) => root.updatedAt;

  static Channel _setUpdatedAt(Channel root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Channel] (issue #251).
final class _ChannelDescriptor
    implements
        ZorphySingleKeyDescriptor<Channel>,
        ZorphyPatchWireDecodable<Channel>,
        ZorphyKeyMapDigestible<Channel>,
        ZorphySingleKeyDigestible<Channel> {
  const _ChannelDescriptor._();

  static final List<ZorphyDescriptorField<Channel, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Channel, Object?>(
      'availableCurrencyCodes',
      (entity) => entity.availableCurrencyCodes,
      (entity, value) =>
          entity.copyWith(availableCurrencyCodes: value as List<CurrencyCode>),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'availableLanguageCodes',
      (entity) => entity.availableLanguageCodes,
      (entity, value) =>
          entity.copyWith(availableLanguageCodes: value as List<LanguageCode>?),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'defaultCurrencyCode',
      (entity) => entity.defaultCurrencyCode,
      (entity, value) =>
          entity.copyWith(defaultCurrencyCode: value as CurrencyCode),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'defaultLanguageCode',
      (entity) => entity.defaultLanguageCode,
      (entity, value) =>
          entity.copyWith(defaultLanguageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'defaultShippingZone',
      (entity) => entity.defaultShippingZone,
      (entity, value) => entity.copyWith(defaultShippingZone: value as Zone?),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'defaultTaxZone',
      (entity) => entity.defaultTaxZone,
      (entity, value) => entity.copyWith(defaultTaxZone: value as Zone?),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'outOfStockThreshold',
      (entity) => entity.outOfStockThreshold,
      (entity, value) => entity.copyWith(outOfStockThreshold: value as int?),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'pricesIncludeTax',
      (entity) => entity.pricesIncludeTax,
      (entity, value) => entity.copyWith(pricesIncludeTax: value as bool),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'seller',
      (entity) => entity.seller,
      (entity, value) => entity.copyWith(seller: value as Seller?),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'token',
      (entity) => entity.token,
      (entity, value) => entity.copyWith(token: value as String),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'trackInventory',
      (entity) => entity.trackInventory,
      (entity, value) => entity.copyWith(trackInventory: value as bool?),
    )),
    (ZorphyDescriptorField<Channel, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Channel.availableCurrencyCodesPointer,
    Channel.availableLanguageCodesPointer,
    Channel.codePointer,
    Channel.createdAtPointer,
    Channel.customFieldsPointer,
    Channel.defaultCurrencyCodePointer,
    Channel.defaultLanguageCodePointer,
    Channel.defaultShippingZonePointer,
    Channel.defaultTaxZonePointer,
    Channel.idPointer,
    Channel.outOfStockThresholdPointer,
    Channel.pricesIncludeTaxPointer,
    Channel.sellerPointer,
    Channel.tokenPointer,
    Channel.trackInventoryPointer,
    Channel.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Channel.availableCurrencyCodesPointer,
    Channel.availableLanguageCodesPointer,
    Channel.codePointer,
    Channel.createdAtPointer,
    Channel.customFieldsPointer,
    Channel.defaultCurrencyCodePointer,
    Channel.defaultLanguageCodePointer,
    Channel.defaultShippingZonePointer,
    Channel.defaultTaxZonePointer,
    Channel.idPointer,
    Channel.outOfStockThresholdPointer,
    Channel.pricesIncludeTaxPointer,
    Channel.sellerPointer,
    Channel.tokenPointer,
    Channel.trackInventoryPointer,
    Channel.updatedAtPointer,
  ];

  String get typeName {
    return 'Channel';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Channel, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Channel, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Channel, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Channel entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Channel entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Channel',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Channel entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(Channel entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Channel.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Channel',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Channel, Object?>> get fields {
    return [
      ZorphyDescriptorField<Channel, Object?>(
        'availableCurrencyCodes',
        (entity) => entity.availableCurrencyCodes,
        (entity, value) => entity.copyWith(
          availableCurrencyCodes: value as List<CurrencyCode>,
        ),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'availableLanguageCodes',
        (entity) => entity.availableLanguageCodes,
        (entity, value) => entity.copyWith(
          availableLanguageCodes: value as List<LanguageCode>?,
        ),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'defaultCurrencyCode',
        (entity) => entity.defaultCurrencyCode,
        (entity, value) =>
            entity.copyWith(defaultCurrencyCode: value as CurrencyCode),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'defaultLanguageCode',
        (entity) => entity.defaultLanguageCode,
        (entity, value) =>
            entity.copyWith(defaultLanguageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'defaultShippingZone',
        (entity) => entity.defaultShippingZone,
        (entity, value) => entity.copyWith(defaultShippingZone: value as Zone?),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'defaultTaxZone',
        (entity) => entity.defaultTaxZone,
        (entity, value) => entity.copyWith(defaultTaxZone: value as Zone?),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'outOfStockThreshold',
        (entity) => entity.outOfStockThreshold,
        (entity, value) => entity.copyWith(outOfStockThreshold: value as int?),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'pricesIncludeTax',
        (entity) => entity.pricesIncludeTax,
        (entity, value) => entity.copyWith(pricesIncludeTax: value as bool),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'seller',
        (entity) => entity.seller,
        (entity, value) => entity.copyWith(seller: value as Seller?),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'token',
        (entity) => entity.token,
        (entity, value) => entity.copyWith(token: value as String),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'trackInventory',
        (entity) => entity.trackInventory,
        (entity, value) => entity.copyWith(trackInventory: value as bool?),
      ),
      ZorphyDescriptorField<Channel, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Channel>> get indexes {
    return const <ZorphyIndex<Channel>>[];
  }

  ZorphyPatch<Channel> diff(Channel previous, Channel next) {
    return ChannelPatch.diff(previous, next);
  }

  Channel applyPatch(Channel entity, ZorphyPatch<Channel> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Channel entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Channel> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Channel.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Channel>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ChannelPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Channel>>>(
          (value) => BoundaryOk<ZorphyPatch<Channel>>(value),
          (error) => BoundaryErr<ZorphyPatch<Channel>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Channel entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Channel, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Channel> a, ZorphyPatch<Channel> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Channel> composePatches(
    ZorphyPatch<Channel> base,
    ZorphyPatch<Channel> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Channel, Object?>? _descriptorByPointer(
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
