// dart format width=80
part of 'channel_seller.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ChannelSeller
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ChannelSeller.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.code,
    required this.channelId,
    required this.sellerId,
    required this.isActive,
    this.commission,
    required this.channel,
    required this.seller,
    required List<Channel> channels,
    this.customFields,
  }) : channels = List<Channel>.unmodifiable(channels);

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final String code;

  final String channelId;

  final String sellerId;

  final bool isActive;

  final double? commission;

  final Channel channel;

  final Seller seller;

  final List<Channel> channels;

  final Object? customFields;

  static const ChannelSellerLenses lenses = ChannelSellerLenses();

  static const ZorphySingleKeyDescriptor<ChannelSeller> descriptor =
      _ChannelSellerDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String codePointer = '/code';

  static const String channelIdPointer = '/channelId';

  static const String sellerIdPointer = '/sellerId';

  static const String isActivePointer = '/isActive';

  static const String commissionPointer = '/commission';

  static const String channelPointer = '/channel';

  static const String sellerPointer = '/seller';

  static const String channelsPointer = '/channels';

  static const String customFieldsPointer = '/customFields';

  ChannelSellerCopyWith get copyWith => _ChannelSellerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChannelSeller &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.code == other.code &&
        this.channelId == other.channelId &&
        this.sellerId == other.sellerId &&
        this.isActive == other.isActive &&
        this.commission == other.commission &&
        this.channel == other.channel &&
        this.seller == other.seller &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        this.customFields == other.customFields;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    code,
    channelId,
    sellerId,
    isActive,
    commission,
    channel,
    seller,
    ZorphyCollections.hash(channels),
    customFields,
  ]);

  @override
  String toString() =>
      'ChannelSeller(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, code: ${code}, channelId: ${channelId}, sellerId: ${sellerId}, isActive: ${isActive}, commission: ${commission}, channel: ${channel}, seller: ${seller}, channels: ${channels}, customFields: ${customFields})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ChannelSeller> fromWire(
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
      return BoundaryErr<ChannelSeller>(
        targetType: 'ChannelSeller',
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
          'channelId',
          'sellerId',
          'isActive',
          'commission',
          'channel',
          'seller',
          'channels',
          'customFields',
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
    final Object? raw_channelId = rawMap['channelId'];
    final String? _channelId = _boundaryAs<String>(
      raw_channelId,
      channelIdPointer,
      violations,
    );
    final Object? raw_sellerId = rawMap['sellerId'];
    final String? _sellerId = _boundaryAs<String>(
      raw_sellerId,
      sellerIdPointer,
      violations,
    );
    final Object? raw_isActive = rawMap['isActive'];
    final bool? _isActive = _boundaryAs<bool>(
      raw_isActive,
      isActivePointer,
      violations,
    );
    final Object? raw_commission = rawMap['commission'];
    double? _commission;
    if (raw_commission != null) {
      _commission = _boundaryDouble(
        raw_commission,
        commissionPointer,
        violations,
      );
    }
    final Object? raw_channel = rawMap['channel'];
    Channel? _channel;
    final map_channel = _boundaryObject(
      raw_channel,
      channelPointer,
      violations,
    );
    if (map_channel != null) {
      Channel.fromWire(
        map_channel,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _channel = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, channelPointer),
        ),
      );
    }
    final Object? raw_seller = rawMap['seller'];
    Seller? _seller;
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
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, sellerPointer)),
      );
    }
    final Object? raw_channels = rawMap['channels'];
    List<Channel>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels = <Channel>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          Channel.fromWire(
            element_channels,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_channels.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_channels),
            ),
          );
        }
      }
      _channels = decoded_channels;
    }
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ChannelSeller>(
        targetType: 'ChannelSeller',
        violations: violations,
      );
    }
    return BoundaryOk<ChannelSeller>(
      ChannelSeller.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        code: _code!,
        channelId: _channelId!,
        sellerId: _sellerId!,
        isActive: _isActive!,
        commission: _commission,
        channel: _channel!,
        seller: _seller!,
        channels: _channels!,
        customFields: _customFields,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ChannelSeller',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['code'] = this.code;
    map['channelId'] = this.channelId;
    map['sellerId'] = this.sellerId;
    map['isActive'] = this.isActive;
    final _commission = this.commission;
    if (_commission != null) {
      map['commission'] = _commission;
    }
    map['channel'] = this.channel.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['seller'] = this.seller.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    return map;
  }

  static ZorphyBoundaryResult<ChannelSeller> fromJson(
    Map<String, dynamic> json,
  ) {
    return ChannelSeller.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ChannelSeller].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ChannelSeller, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<ChannelSeller, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<ChannelSeller, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<ChannelSeller, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      codePointer => ZorphyLens<ChannelSeller, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      channelIdPointer => ZorphyLens<ChannelSeller, Object?>(
        path: channelIdPointer,
        get: (root) => root.channelId,
        set: (root, value) => root.copyWith(channelId: value as String),
      ),
      sellerIdPointer => ZorphyLens<ChannelSeller, Object?>(
        path: sellerIdPointer,
        get: (root) => root.sellerId,
        set: (root, value) => root.copyWith(sellerId: value as String),
      ),
      isActivePointer => ZorphyLens<ChannelSeller, Object?>(
        path: isActivePointer,
        get: (root) => root.isActive,
        set: (root, value) => root.copyWith(isActive: value as bool),
      ),
      commissionPointer => ZorphyLens<ChannelSeller, Object?>(
        path: commissionPointer,
        get: (root) => root.commission,
        set: (root, value) => root.copyWith(commission: value as double?),
      ),
      channelPointer => ZorphyLens<ChannelSeller, Object?>(
        path: channelPointer,
        get: (root) => root.channel,
        set: (root, value) => root.copyWith(channel: value as Channel),
      ),
      sellerPointer => ZorphyLens<ChannelSeller, Object?>(
        path: sellerPointer,
        get: (root) => root.seller,
        set: (root, value) => root.copyWith(seller: value as Seller),
      ),
      channelsPointer => ZorphyLens<ChannelSeller, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(channels: value as List<Channel>),
      ),
      customFieldsPointer => ZorphyLens<ChannelSeller, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      _ => null,
    };
  }
}

abstract interface class ChannelSellerCopyWith {
  ChannelSeller call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? code,
    String? channelId,
    String? sellerId,
    bool? isActive,
    Object? commission = _sentinel,
    Channel? channel,
    Seller? seller,
    List<Channel>? channels,
    Object? customFields = _sentinel,
  });
}

final class _ChannelSellerCopyWith implements ChannelSellerCopyWith {
  const _ChannelSellerCopyWith(this._value);

  final ChannelSeller _value;

  @override
  ChannelSeller call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? code,
    Object? channelId,
    Object? sellerId,
    Object? isActive,
    Object? commission = _sentinel,
    Object? channel,
    Object? seller,
    Object? channels,
    Object? customFields = _sentinel,
  }) {
    _value;
    return ChannelSeller.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      code: code == null ? _value.code : code as String,
      channelId: channelId == null ? _value.channelId : channelId as String,
      sellerId: sellerId == null ? _value.sellerId : sellerId as String,
      isActive: isActive == null ? _value.isActive : isActive as bool,
      commission: _zorphyCopyWithIdentical(commission, _sentinel)
          ? _value.commission
          : commission as double?,
      channel: channel == null ? _value.channel : channel as Channel,
      seller: seller == null ? _value.seller : seller as Seller,
      channels: channels == null ? _value.channels : channels as List<Channel>,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
    );
  }
}

final class ChannelSellerPatch implements ZorphyPatch<ChannelSeller> {
  ChannelSellerPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<String> code = const PatchValue.unchanged(),
    PatchValue<String> channelId = const PatchValue.unchanged(),
    PatchValue<String> sellerId = const PatchValue.unchanged(),
    PatchValue<bool> isActive = const PatchValue.unchanged(),
    PatchValue<double?> commission = const PatchValue.unchanged(),
    PatchValue<Channel> channel = const PatchValue.unchanged(),
    PatchValue<Seller> seller = const PatchValue.unchanged(),
    PatchValue<List<Channel>> channels = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
  }) : id = id,
       createdAt = createdAt,
       updatedAt = updatedAt,
       code = code,
       channelId = channelId,
       sellerId = sellerId,
       isActive = isActive,
       commission = commission,
       channel = channel,
       seller = seller,
       channels = channels,
       customFields = customFields;

  final PatchValue<String> id;

  final PatchValue<DateTime> createdAt;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<String> code;

  final PatchValue<String> channelId;

  final PatchValue<String> sellerId;

  final PatchValue<bool> isActive;

  final PatchValue<double?> commission;

  final PatchValue<Channel> channel;

  final PatchValue<Seller> seller;

  final PatchValue<List<Channel>> channels;

  final PatchValue<Object?> customFields;

  ChannelSellerPatch withId(String value) {
    return ChannelSellerPatch(
      id: PatchValue.set(value),
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withCreatedAt(DateTime value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: PatchValue.set(value),
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withUpdatedAt(DateTime value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: PatchValue.set(value),
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withCode(String value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: PatchValue.set(value),
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withChannelId(String value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: PatchValue.set(value),
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withSellerId(String value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: PatchValue.set(value),
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withIsActive(bool value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: PatchValue.set(value),
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withCommission(double? value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: PatchValue.set(value),
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withChannel(Channel value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: PatchValue.set(value),
      seller: this.seller,
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withSeller(Seller value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: PatchValue.set(value),
      channels: this.channels,
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withChannels(List<Channel> value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: PatchValue.set(value),
      customFields: this.customFields,
    );
  }

  ChannelSellerPatch withCustomFields(Object? value) {
    return ChannelSellerPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      code: this.code,
      channelId: this.channelId,
      sellerId: this.sellerId,
      isActive: this.isActive,
      commission: this.commission,
      channel: this.channel,
      seller: this.seller,
      channels: this.channels,
      customFields: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        createdAt.isUnchanged &&
        updatedAt.isUnchanged &&
        code.isUnchanged &&
        channelId.isUnchanged &&
        sellerId.isUnchanged &&
        isActive.isUnchanged &&
        commission.isUnchanged &&
        channel.isUnchanged &&
        seller.isUnchanged &&
        channels.isUnchanged &&
        customFields.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.idPointer
            : '${ChannelSeller.idPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.createdAtPointer
            : '${ChannelSeller.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.updatedAtPointer
            : '${ChannelSeller.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.code.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.codePointer
            : '${ChannelSeller.codePointer}$pointer',
      );
    }
    for (final pointer in this.channelId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.channelIdPointer
            : '${ChannelSeller.channelIdPointer}$pointer',
      );
    }
    for (final pointer in this.sellerId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.sellerIdPointer
            : '${ChannelSeller.sellerIdPointer}$pointer',
      );
    }
    for (final pointer in this.isActive.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.isActivePointer
            : '${ChannelSeller.isActivePointer}$pointer',
      );
    }
    for (final pointer in this.commission.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.commissionPointer
            : '${ChannelSeller.commissionPointer}$pointer',
      );
    }
    for (final pointer in this.channel.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.channelPointer
            : '${ChannelSeller.channelPointer}$pointer',
      );
    }
    for (final pointer in this.seller.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.sellerPointer
            : '${ChannelSeller.sellerPointer}$pointer',
      );
    }
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.channelsPointer
            : '${ChannelSeller.channelsPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelSeller.customFieldsPointer
            : '${ChannelSeller.customFieldsPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ChannelSeller apply(covariant ChannelSeller target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      code: this.code.isUnchanged ? target.code : this.code.valueOrNull,
      channelId: this.channelId.isUnchanged
          ? target.channelId
          : this.channelId.valueOrNull,
      sellerId: this.sellerId.isUnchanged
          ? target.sellerId
          : this.sellerId.valueOrNull,
      isActive: this.isActive.isUnchanged
          ? target.isActive
          : this.isActive.valueOrNull,
      commission: this.commission.isUnchanged
          ? target.commission
          : this.commission.valueOrNull,
      channel: this.channel.isUnchanged
          ? target.channel
          : this.channel.valueOrNull,
      seller: this.seller.isUnchanged ? target.seller : this.seller.valueOrNull,
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
    );
  }

  @override
  ChannelSellerPatch compose(ZorphyPatch<ChannelSeller> next) {
    if (next.isEmpty) return this;
    if (next is! ChannelSellerPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ChannelSellerPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ChannelSellerPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      code: next.code.isUnchanged ? this.code : next.code,
      channelId: next.channelId.isUnchanged ? this.channelId : next.channelId,
      sellerId: next.sellerId.isUnchanged ? this.sellerId : next.sellerId,
      isActive: next.isActive.isUnchanged ? this.isActive : next.isActive,
      commission: next.commission.isUnchanged
          ? this.commission
          : next.commission,
      channel: next.channel.isUnchanged ? this.channel : next.channel,
      seller: next.seller.isUnchanged ? this.seller : next.seller,
      channels: next.channels.isUnchanged ? this.channels : next.channels,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
    );
  }

  @override
  ChannelSellerPatch invert(ChannelSeller before) {
    return ChannelSellerPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      code: this.code.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.code),
      channelId: this.channelId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channelId),
      sellerId: this.sellerId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sellerId),
      isActive: this.isActive.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isActive),
      commission: this.commission.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.commission),
      channel: this.channel.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channel),
      seller: this.seller.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.seller),
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channels),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.code.isSet) wire['code'] = this.code.valueOrNull;
    if (this.channelId.isSet) wire['channelId'] = this.channelId.valueOrNull;
    if (this.sellerId.isSet) wire['sellerId'] = this.sellerId.valueOrNull;
    if (this.isActive.isSet) wire['isActive'] = this.isActive.valueOrNull;
    if (this.commission.isSet) wire['commission'] = this.commission.valueOrNull;
    if (this.channel.isSet)
      wire['channel'] = this.channel.valueOrNull?.toWire();
    if (this.seller.isSet) wire['seller'] = this.seller.valueOrNull?.toWire();
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ChannelSeller',
      'patchKind': 'ChannelSeller',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ChannelSellerPatch diff(ChannelSeller previous, ChannelSeller next) {
    if (identical(previous, next)) return ChannelSellerPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_code = previous.code != next.code
        ? PatchValue<String>.set(next.code)
        : const PatchValue<String>.unchanged();
    final patch_channelId = previous.channelId != next.channelId
        ? PatchValue<String>.set(next.channelId)
        : const PatchValue<String>.unchanged();
    final patch_sellerId = previous.sellerId != next.sellerId
        ? PatchValue<String>.set(next.sellerId)
        : const PatchValue<String>.unchanged();
    final patch_isActive = previous.isActive != next.isActive
        ? PatchValue<bool>.set(next.isActive)
        : const PatchValue<bool>.unchanged();
    final patch_commission = previous.commission != next.commission
        ? PatchValue<double?>.set(next.commission)
        : const PatchValue<double?>.unchanged();
    final patch_channel = previous.channel != next.channel
        ? PatchValue<Channel>.set(next.channel)
        : const PatchValue<Channel>.unchanged();
    final patch_seller = previous.seller != next.seller
        ? PatchValue<Seller>.set(next.seller)
        : const PatchValue<Seller>.unchanged();
    final patch_channels =
        !zorphyCollectionEquals(previous.channels, next.channels)
        ? PatchValue<List<Channel>>.set(next.channels)
        : const PatchValue<List<Channel>>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    return ChannelSellerPatch(
      id: patch_id,
      createdAt: patch_createdAt,
      updatedAt: patch_updatedAt,
      code: patch_code,
      channelId: patch_channelId,
      sellerId: patch_sellerId,
      isActive: patch_isActive,
      commission: patch_commission,
      channel: patch_channel,
      seller: patch_seller,
      channels: patch_channels,
      customFields: patch_customFields,
    );
  }

  static ZorphyBoundaryResult<ChannelSellerPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<String>? channelIdValue;
    if (ops != null && ops.containsKey('channelId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channelId'],
        '$prefix/channelId',
        violations,
      );
      channelIdValue = (() {
        final channelIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/channelId',
          violations,
        );
        return channelIdDecoded == null
            ? null
            : PatchValue<String>.set(channelIdDecoded);
      })();
    }
    PatchValue<String>? sellerIdValue;
    if (ops != null && ops.containsKey('sellerId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sellerId'],
        '$prefix/sellerId',
        violations,
      );
      sellerIdValue = (() {
        final sellerIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sellerId',
          violations,
        );
        return sellerIdDecoded == null
            ? null
            : PatchValue<String>.set(sellerIdDecoded);
      })();
    }
    PatchValue<bool>? isActiveValue;
    if (ops != null && ops.containsKey('isActive')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isActive'],
        '$prefix/isActive',
        violations,
      );
      isActiveValue = (() {
        final isActiveDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isActive',
          violations,
        );
        return isActiveDecoded == null
            ? null
            : PatchValue<bool>.set(isActiveDecoded);
      })();
    }
    PatchValue<double?>? commissionValue;
    if (ops != null && ops.containsKey('commission')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['commission'],
        '$prefix/commission',
        violations,
      );
      commissionValue = (() {
        if (rawValue == null) return PatchValue<double?>.set(null);
        final commissionDecoded = ZorphyPatchWire.asDouble(
          rawValue,
          '$prefix/commission',
          violations,
        );
        return commissionDecoded == null
            ? null
            : PatchValue<double?>.set(commissionDecoded);
      })();
    }
    PatchValue<Channel>? channelValue;
    if (ops != null && ops.containsKey('channel')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channel'],
        '$prefix/channel',
        violations,
      );
      channelValue = (() {
        final channelDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/channel',
            violations,
          );
          return map == null
              ? null
              : Channel.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Channel?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/channel'),
                  );
                  return null;
                });
        })();
        return channelDecoded == null
            ? null
            : PatchValue<Channel>.set(channelDecoded);
      })();
    }
    PatchValue<Seller>? sellerValue;
    if (ops != null && ops.containsKey('seller')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['seller'],
        '$prefix/seller',
        violations,
      );
      sellerValue = (() {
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
            : PatchValue<Seller>.set(sellerDecoded);
      })();
    }
    PatchValue<List<Channel>>? channelsValue;
    if (ops != null && ops.containsKey('channels')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channels'],
        '$prefix/channels',
        violations,
      );
      channelsValue = (() {
        final channelsDecoded = ZorphyPatchWire.listValue<Channel>(
          rawValue,
          '$prefix/channels',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Channel.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Channel?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return channelsDecoded == null
            ? null
            : PatchValue<List<Channel>>.set(channelsDecoded);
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
    if (violations.isNotEmpty) {
      return BoundaryErr<ChannelSellerPatch>(
        targetType: 'ChannelSellerPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ChannelSellerPatch>(
      ChannelSellerPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        code: codeValue ?? const PatchValue<String>.unchanged(),
        channelId: channelIdValue ?? const PatchValue<String>.unchanged(),
        sellerId: sellerIdValue ?? const PatchValue<String>.unchanged(),
        isActive: isActiveValue ?? const PatchValue<bool>.unchanged(),
        commission: commissionValue ?? const PatchValue<double?>.unchanged(),
        channel: channelValue ?? const PatchValue<Channel>.unchanged(),
        seller: sellerValue ?? const PatchValue<Seller>.unchanged(),
        channels: channelsValue ?? const PatchValue<List<Channel>>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
      ),
    );
  }
}

class ChannelSellerMockData {
  ChannelSellerMockData._();

  static ChannelSeller single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ChannelSellerMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ChannelSeller.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      code: 'code-${seed}',
      channelId: 'channelid-${seed}',
      sellerId: 'sellerid-${seed}',
      isActive: seed.isEven,
      commission: (seed % 97 + 899).toDouble() + 0.5,
      channel: ChannelMockData.single(seed: seed, depth: depth + 1),
      seller: SellerMockData.single(seed: seed, depth: depth + 1),
      channels: [?ChannelMockData.maybeSingle(seed: seed, depth: depth + 1)],
    );
  }

  static ChannelSeller? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ChannelSeller> list({int count = 10}) {
    return List<ChannelSeller>.generate(count, (index) => single(seed: index));
  }

  static ChannelSellerPatch samplePatch() {
    var patch = ChannelSellerPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withCode('code-${0}');
    patch = patch.withChannelId('channelid-${0}');
    patch = patch.withSellerId('sellerid-${0}');
    patch = patch.withIsActive(0.isEven);
    patch = patch.withCommission((0 % 97 + 899).toDouble() + 0.5);
    return patch;
  }
}

class ChannelSellerWireFixtures {
  ChannelSellerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ChannelSellerMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('channelId'));
    maps.add(Map<String, Object?>.of(base)..['channelId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sellerId'));
    maps.add(Map<String, Object?>.of(base)..['sellerId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('isActive'));
    maps.add(Map<String, Object?>.of(base)..['isActive'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['commission'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('channel'));
    maps.add(Map<String, Object?>.of(base)..remove('seller'));
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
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

/// Typed lenses over [ChannelSeller] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ChannelSeller.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ChannelSellerLenses {
  const ChannelSellerLenses();

  ZorphyLens<ChannelSeller, String> get id =>
      const ZorphyLens<ChannelSeller, String>(
        path: ChannelSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ChannelSeller root) => root.id;

  static ChannelSeller _setId(ChannelSeller root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ChannelSeller, DateTime> get createdAt =>
      const ZorphyLens<ChannelSeller, DateTime>(
        path: ChannelSeller.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ChannelSeller root) => root.createdAt;

  static ChannelSeller _setCreatedAt(ChannelSeller root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<ChannelSeller, DateTime> get updatedAt =>
      const ZorphyLens<ChannelSeller, DateTime>(
        path: ChannelSeller.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ChannelSeller root) => root.updatedAt;

  static ChannelSeller _setUpdatedAt(ChannelSeller root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<ChannelSeller, String> get code =>
      const ZorphyLens<ChannelSeller, String>(
        path: ChannelSeller.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(ChannelSeller root) => root.code;

  static ChannelSeller _setCode(ChannelSeller root, String value) =>
      root.copyWith(code: value);

  ZorphyLens<ChannelSeller, String> get channelId =>
      const ZorphyLens<ChannelSeller, String>(
        path: ChannelSeller.channelIdPointer,
        get: _getChannelId,
        set: _setChannelId,
      );

  static String _getChannelId(ChannelSeller root) => root.channelId;

  static ChannelSeller _setChannelId(ChannelSeller root, String value) =>
      root.copyWith(channelId: value);

  ZorphyLens<ChannelSeller, String> get sellerId =>
      const ZorphyLens<ChannelSeller, String>(
        path: ChannelSeller.sellerIdPointer,
        get: _getSellerId,
        set: _setSellerId,
      );

  static String _getSellerId(ChannelSeller root) => root.sellerId;

  static ChannelSeller _setSellerId(ChannelSeller root, String value) =>
      root.copyWith(sellerId: value);

  ZorphyLens<ChannelSeller, bool> get isActive =>
      const ZorphyLens<ChannelSeller, bool>(
        path: ChannelSeller.isActivePointer,
        get: _getIsActive,
        set: _setIsActive,
      );

  static bool _getIsActive(ChannelSeller root) => root.isActive;

  static ChannelSeller _setIsActive(ChannelSeller root, bool value) =>
      root.copyWith(isActive: value);

  ZorphyLens<ChannelSeller, double?> get commission =>
      const ZorphyLens<ChannelSeller, double?>(
        path: ChannelSeller.commissionPointer,
        get: _getCommission,
        set: _setCommission,
      );

  static double? _getCommission(ChannelSeller root) => root.commission;

  static ChannelSeller _setCommission(ChannelSeller root, double? value) =>
      root.copyWith(commission: value);

  ZorphyLens<ChannelSeller, Channel> get channel =>
      const ZorphyLens<ChannelSeller, Channel>(
        path: ChannelSeller.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static Channel _getChannel(ChannelSeller root) => root.channel;

  static ChannelSeller _setChannel(ChannelSeller root, Channel value) =>
      root.copyWith(channel: value);

  ZorphyLens<ChannelSeller, Seller> get seller =>
      const ZorphyLens<ChannelSeller, Seller>(
        path: ChannelSeller.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static Seller _getSeller(ChannelSeller root) => root.seller;

  static ChannelSeller _setSeller(ChannelSeller root, Seller value) =>
      root.copyWith(seller: value);

  ZorphyLens<ChannelSeller, List<Channel>> get channels =>
      const ZorphyLens<ChannelSeller, List<Channel>>(
        path: ChannelSeller.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<Channel> _getChannels(ChannelSeller root) => root.channels;

  static ChannelSeller _setChannels(ChannelSeller root, List<Channel> value) =>
      root.copyWith(channels: value);

  ZorphyLens<ChannelSeller, Object?> get customFields =>
      const ZorphyLens<ChannelSeller, Object?>(
        path: ChannelSeller.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(ChannelSeller root) => root.customFields;

  static ChannelSeller _setCustomFields(ChannelSeller root, Object? value) =>
      root.copyWith(customFields: value);
}

/// Typed field descriptors over [ChannelSeller] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ChannelSellerFields.all`.
abstract final class ChannelSellerFields {
  static const ZorphyField<ChannelSeller, String> id =
      ZorphyField<ChannelSeller, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ChannelSeller.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ChannelSeller, DateTime> createdAt =
      ZorphyField<ChannelSeller, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ChannelSeller.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ChannelSeller, DateTime> updatedAt =
      ZorphyField<ChannelSeller, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ChannelSeller.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<ChannelSeller, String> code =
      ZorphyField<ChannelSeller, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: ChannelSeller.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<ChannelSeller, String> channelId =
      ZorphyField<ChannelSeller, String>(
        name: 'channelId',
        jsonKey: 'channelId',
        pointer: ChannelSeller.channelIdPointer,
        get: _getChannelId,
        set: _setChannelId,
      );

  static const ZorphyField<ChannelSeller, String> sellerId =
      ZorphyField<ChannelSeller, String>(
        name: 'sellerId',
        jsonKey: 'sellerId',
        pointer: ChannelSeller.sellerIdPointer,
        get: _getSellerId,
        set: _setSellerId,
      );

  static const ZorphyField<ChannelSeller, bool> isActive =
      ZorphyField<ChannelSeller, bool>(
        name: 'isActive',
        jsonKey: 'isActive',
        pointer: ChannelSeller.isActivePointer,
        get: _getIsActive,
        set: _setIsActive,
      );

  static const ZorphyField<ChannelSeller, double?> commission =
      ZorphyField<ChannelSeller, double?>(
        name: 'commission',
        jsonKey: 'commission',
        pointer: ChannelSeller.commissionPointer,
        get: _getCommission,
        set: _setCommission,
      );

  static const ZorphyField<ChannelSeller, Channel> channel =
      ZorphyField<ChannelSeller, Channel>(
        name: 'channel',
        jsonKey: 'channel',
        pointer: ChannelSeller.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static const ZorphyField<ChannelSeller, Seller> seller =
      ZorphyField<ChannelSeller, Seller>(
        name: 'seller',
        jsonKey: 'seller',
        pointer: ChannelSeller.sellerPointer,
        get: _getSeller,
        set: _setSeller,
      );

  static const ZorphyField<ChannelSeller, List<Channel>> channels =
      ZorphyField<ChannelSeller, List<Channel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: ChannelSeller.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<ChannelSeller, Object?> customFields =
      ZorphyField<ChannelSeller, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: ChannelSeller.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static final List<ZorphyField<ChannelSeller, Object?>> all =
      List.unmodifiable([
        id.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        code.asObject,
        channelId.asObject,
        sellerId.asObject,
        isActive.asObject,
        commission.asObject,
        channel.asObject,
        seller.asObject,
        channels.asObject,
        customFields.asObject,
      ]);

  static String _getId(ChannelSeller root) => root.id;

  static ChannelSeller _setId(ChannelSeller root, String value) =>
      root.copyWith(id: value);

  static DateTime _getCreatedAt(ChannelSeller root) => root.createdAt;

  static ChannelSeller _setCreatedAt(ChannelSeller root, DateTime value) =>
      root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(ChannelSeller root) => root.updatedAt;

  static ChannelSeller _setUpdatedAt(ChannelSeller root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static String _getCode(ChannelSeller root) => root.code;

  static ChannelSeller _setCode(ChannelSeller root, String value) =>
      root.copyWith(code: value);

  static String _getChannelId(ChannelSeller root) => root.channelId;

  static ChannelSeller _setChannelId(ChannelSeller root, String value) =>
      root.copyWith(channelId: value);

  static String _getSellerId(ChannelSeller root) => root.sellerId;

  static ChannelSeller _setSellerId(ChannelSeller root, String value) =>
      root.copyWith(sellerId: value);

  static bool _getIsActive(ChannelSeller root) => root.isActive;

  static ChannelSeller _setIsActive(ChannelSeller root, bool value) =>
      root.copyWith(isActive: value);

  static double? _getCommission(ChannelSeller root) => root.commission;

  static ChannelSeller _setCommission(ChannelSeller root, double? value) =>
      root.copyWith(commission: value);

  static Channel _getChannel(ChannelSeller root) => root.channel;

  static ChannelSeller _setChannel(ChannelSeller root, Channel value) =>
      root.copyWith(channel: value);

  static Seller _getSeller(ChannelSeller root) => root.seller;

  static ChannelSeller _setSeller(ChannelSeller root, Seller value) =>
      root.copyWith(seller: value);

  static List<Channel> _getChannels(ChannelSeller root) => root.channels;

  static ChannelSeller _setChannels(ChannelSeller root, List<Channel> value) =>
      root.copyWith(channels: value);

  static Object? _getCustomFields(ChannelSeller root) => root.customFields;

  static ChannelSeller _setCustomFields(ChannelSeller root, Object? value) =>
      root.copyWith(customFields: value);
}

/// The reflection-free descriptor for [ChannelSeller] (issue #251).
final class _ChannelSellerDescriptor
    implements
        ZorphySingleKeyDescriptor<ChannelSeller>,
        ZorphyPatchWireDecodable<ChannelSeller>,
        ZorphyKeyMapDigestible<ChannelSeller>,
        ZorphySingleKeyDigestible<ChannelSeller> {
  const _ChannelSellerDescriptor._();

  static final List<ZorphyDescriptorField<ChannelSeller, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'channelId',
      (entity) => entity.channelId,
      (entity, value) => entity.copyWith(channelId: value as String),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'sellerId',
      (entity) => entity.sellerId,
      (entity, value) => entity.copyWith(sellerId: value as String),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'isActive',
      (entity) => entity.isActive,
      (entity, value) => entity.copyWith(isActive: value as bool),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'commission',
      (entity) => entity.commission,
      (entity, value) => entity.copyWith(commission: value as double?),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'channel',
      (entity) => entity.channel,
      (entity, value) => entity.copyWith(channel: value as Channel),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'seller',
      (entity) => entity.seller,
      (entity, value) => entity.copyWith(seller: value as Seller),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(channels: value as List<Channel>),
    )),
    (ZorphyDescriptorField<ChannelSeller, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ChannelSeller.idPointer,
    ChannelSeller.createdAtPointer,
    ChannelSeller.updatedAtPointer,
    ChannelSeller.codePointer,
    ChannelSeller.channelIdPointer,
    ChannelSeller.sellerIdPointer,
    ChannelSeller.isActivePointer,
    ChannelSeller.commissionPointer,
    ChannelSeller.channelPointer,
    ChannelSeller.sellerPointer,
    ChannelSeller.channelsPointer,
    ChannelSeller.customFieldsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ChannelSeller.idPointer,
    ChannelSeller.createdAtPointer,
    ChannelSeller.updatedAtPointer,
    ChannelSeller.codePointer,
    ChannelSeller.channelIdPointer,
    ChannelSeller.sellerIdPointer,
    ChannelSeller.isActivePointer,
    ChannelSeller.commissionPointer,
    ChannelSeller.channelPointer,
    ChannelSeller.sellerPointer,
    ChannelSeller.channelsPointer,
    ChannelSeller.customFieldsPointer,
  ];

  String get typeName {
    return 'ChannelSeller';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ChannelSeller, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ChannelSeller, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ChannelSeller entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ChannelSeller entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ChannelSeller',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ChannelSeller entity) {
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

  Object? keyComponent(ChannelSeller entity, String field) {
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
          path: ChannelSeller.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ChannelSeller',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ChannelSeller, Object?>> get fields {
    return [
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'channelId',
        (entity) => entity.channelId,
        (entity, value) => entity.copyWith(channelId: value as String),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'sellerId',
        (entity) => entity.sellerId,
        (entity, value) => entity.copyWith(sellerId: value as String),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'isActive',
        (entity) => entity.isActive,
        (entity, value) => entity.copyWith(isActive: value as bool),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'commission',
        (entity) => entity.commission,
        (entity, value) => entity.copyWith(commission: value as double?),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'channel',
        (entity) => entity.channel,
        (entity, value) => entity.copyWith(channel: value as Channel),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'seller',
        (entity) => entity.seller,
        (entity, value) => entity.copyWith(seller: value as Seller),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(channels: value as List<Channel>),
      ),
      ZorphyDescriptorField<ChannelSeller, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
    ];
  }

  List<ZorphyIndex<ChannelSeller>> get indexes {
    return const <ZorphyIndex<ChannelSeller>>[];
  }

  ZorphyPatch<ChannelSeller> diff(ChannelSeller previous, ChannelSeller next) {
    return ChannelSellerPatch.diff(previous, next);
  }

  ChannelSeller applyPatch(
    ChannelSeller entity,
    ZorphyPatch<ChannelSeller> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ChannelSeller entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ChannelSeller> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ChannelSeller.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ChannelSeller>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ChannelSellerPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ChannelSeller>>>(
          (value) => BoundaryOk<ZorphyPatch<ChannelSeller>>(value),
          (error) => BoundaryErr<ZorphyPatch<ChannelSeller>>(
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

  Object principalKeyOf(ChannelSeller entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ChannelSeller, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ChannelSeller> a,
    ZorphyPatch<ChannelSeller> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ChannelSeller> composePatches(
    ZorphyPatch<ChannelSeller> base,
    ZorphyPatch<ChannelSeller> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ChannelSeller, Object?>? _descriptorByPointer(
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
