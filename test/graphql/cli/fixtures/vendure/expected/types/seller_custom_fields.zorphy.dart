// dart format width=80
part of 'seller_custom_fields.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class SellerCustomFields
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SellerCustomFields.fromTrusted({
    this.isDealVendor,
    this.website,
    this.slug,
    this.sellerIcon,
    this.logo,
  });

  final bool? isDealVendor;

  final String? website;

  final String? slug;

  final String? sellerIcon;

  final String? logo;

  static const SellerCustomFieldsLenses lenses = SellerCustomFieldsLenses();

  static const ZorphyValueDescriptor<SellerCustomFields> descriptor =
      _SellerCustomFieldsDescriptor._();

  static const String isDealVendorPointer = '/isDealVendor';

  static const String websitePointer = '/website';

  static const String slugPointer = '/slug';

  static const String sellerIconPointer = '/sellerIcon';

  static const String logoPointer = '/logo';

  SellerCustomFieldsCopyWith get copyWith => _SellerCustomFieldsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SellerCustomFields &&
        this.isDealVendor == other.isDealVendor &&
        this.website == other.website &&
        this.slug == other.slug &&
        this.sellerIcon == other.sellerIcon &&
        this.logo == other.logo;
  }

  @override
  int get hashCode =>
      Object.hashAll([isDealVendor, website, slug, sellerIcon, logo]);

  @override
  String toString() =>
      'SellerCustomFields(isDealVendor: ${isDealVendor}, website: ${website}, slug: ${slug}, sellerIcon: ${sellerIcon}, logo: ${logo})';

  static ZorphyBoundaryResult<SellerCustomFields> fromWire(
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
      return BoundaryErr<SellerCustomFields>(
        targetType: 'SellerCustomFields',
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
          'isDealVendor',
          'website',
          'slug',
          'sellerIcon',
          'logo',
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
    final Object? raw_isDealVendor = rawMap['isDealVendor'];
    bool? _isDealVendor;
    if (raw_isDealVendor != null) {
      _isDealVendor = _boundaryAs<bool>(
        raw_isDealVendor,
        isDealVendorPointer,
        violations,
      );
    }
    final Object? raw_website = rawMap['website'];
    String? _website;
    if (raw_website != null) {
      _website = _boundaryAs<String>(raw_website, websitePointer, violations);
    }
    final Object? raw_slug = rawMap['slug'];
    String? _slug;
    if (raw_slug != null) {
      _slug = _boundaryAs<String>(raw_slug, slugPointer, violations);
    }
    final Object? raw_sellerIcon = rawMap['sellerIcon'];
    String? _sellerIcon;
    if (raw_sellerIcon != null) {
      _sellerIcon = _boundaryAs<String>(
        raw_sellerIcon,
        sellerIconPointer,
        violations,
      );
    }
    final Object? raw_logo = rawMap['logo'];
    String? _logo;
    if (raw_logo != null) {
      _logo = _boundaryAs<String>(raw_logo, logoPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SellerCustomFields>(
        targetType: 'SellerCustomFields',
        violations: violations,
      );
    }
    return BoundaryOk<SellerCustomFields>(
      SellerCustomFields.fromTrusted(
        isDealVendor: _isDealVendor,
        website: _website,
        slug: _slug,
        sellerIcon: _sellerIcon,
        logo: _logo,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SellerCustomFields',
      );
    }
    final map = <String, Object?>{};
    final _isDealVendor = this.isDealVendor;
    if (_isDealVendor != null) {
      map['isDealVendor'] = _isDealVendor;
    }
    final _website = this.website;
    if (_website != null) {
      map['website'] = _website;
    }
    final _slug = this.slug;
    if (_slug != null) {
      map['slug'] = _slug;
    }
    final _sellerIcon = this.sellerIcon;
    if (_sellerIcon != null) {
      map['sellerIcon'] = _sellerIcon;
    }
    final _logo = this.logo;
    if (_logo != null) {
      map['logo'] = _logo;
    }
    return map;
  }

  static ZorphyBoundaryResult<SellerCustomFields> fromJson(
    Map<String, dynamic> json,
  ) {
    return SellerCustomFields.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SellerCustomFields].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SellerCustomFields, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      isDealVendorPointer => ZorphyLens<SellerCustomFields, Object?>(
        path: isDealVendorPointer,
        get: (root) => root.isDealVendor,
        set: (root, value) => root.copyWith(isDealVendor: value as bool?),
      ),
      websitePointer => ZorphyLens<SellerCustomFields, Object?>(
        path: websitePointer,
        get: (root) => root.website,
        set: (root, value) => root.copyWith(website: value as String?),
      ),
      slugPointer => ZorphyLens<SellerCustomFields, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String?),
      ),
      sellerIconPointer => ZorphyLens<SellerCustomFields, Object?>(
        path: sellerIconPointer,
        get: (root) => root.sellerIcon,
        set: (root, value) => root.copyWith(sellerIcon: value as String?),
      ),
      logoPointer => ZorphyLens<SellerCustomFields, Object?>(
        path: logoPointer,
        get: (root) => root.logo,
        set: (root, value) => root.copyWith(logo: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SellerCustomFieldsCopyWith {
  SellerCustomFields call({
    Object? isDealVendor = _sentinel,
    Object? website = _sentinel,
    Object? slug = _sentinel,
    Object? sellerIcon = _sentinel,
    Object? logo = _sentinel,
  });
}

final class _SellerCustomFieldsCopyWith implements SellerCustomFieldsCopyWith {
  const _SellerCustomFieldsCopyWith(this._value);

  final SellerCustomFields _value;

  @override
  SellerCustomFields call({
    Object? isDealVendor = _sentinel,
    Object? website = _sentinel,
    Object? slug = _sentinel,
    Object? sellerIcon = _sentinel,
    Object? logo = _sentinel,
  }) {
    _value;
    return SellerCustomFields.fromTrusted(
      isDealVendor: _zorphyCopyWithIdentical(isDealVendor, _sentinel)
          ? _value.isDealVendor
          : isDealVendor as bool?,
      website: _zorphyCopyWithIdentical(website, _sentinel)
          ? _value.website
          : website as String?,
      slug: _zorphyCopyWithIdentical(slug, _sentinel)
          ? _value.slug
          : slug as String?,
      sellerIcon: _zorphyCopyWithIdentical(sellerIcon, _sentinel)
          ? _value.sellerIcon
          : sellerIcon as String?,
      logo: _zorphyCopyWithIdentical(logo, _sentinel)
          ? _value.logo
          : logo as String?,
    );
  }
}

class SellerCustomFieldsMockData {
  SellerCustomFieldsMockData._();

  static SellerCustomFields single({int seed = 0, int depth = 0}) {
    return SellerCustomFields.fromTrusted(
      isDealVendor: seed.isEven,
      website: 'website-${seed}',
      slug: 'slug-${seed}',
      sellerIcon: 'sellericon-${seed}',
      logo: 'logo-${seed}',
    );
  }

  static SellerCustomFields? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SellerCustomFields> list({int count = 10}) {
    return List<SellerCustomFields>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SellerCustomFieldsWireFixtures {
  SellerCustomFieldsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SellerCustomFieldsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['isDealVendor'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['website'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['sellerIcon'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['logo'] = 12345);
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

/// Typed lenses over [SellerCustomFields] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SellerCustomFields.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SellerCustomFieldsLenses {
  const SellerCustomFieldsLenses();

  ZorphyLens<SellerCustomFields, bool?> get isDealVendor =>
      const ZorphyLens<SellerCustomFields, bool?>(
        path: SellerCustomFields.isDealVendorPointer,
        get: _getIsDealVendor,
        set: _setIsDealVendor,
      );

  static bool? _getIsDealVendor(SellerCustomFields root) => root.isDealVendor;

  static SellerCustomFields _setIsDealVendor(
    SellerCustomFields root,
    bool? value,
  ) => root.copyWith(isDealVendor: value);

  ZorphyLens<SellerCustomFields, String?> get website =>
      const ZorphyLens<SellerCustomFields, String?>(
        path: SellerCustomFields.websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static String? _getWebsite(SellerCustomFields root) => root.website;

  static SellerCustomFields _setWebsite(
    SellerCustomFields root,
    String? value,
  ) => root.copyWith(website: value);

  ZorphyLens<SellerCustomFields, String?> get slug =>
      const ZorphyLens<SellerCustomFields, String?>(
        path: SellerCustomFields.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String? _getSlug(SellerCustomFields root) => root.slug;

  static SellerCustomFields _setSlug(SellerCustomFields root, String? value) =>
      root.copyWith(slug: value);

  ZorphyLens<SellerCustomFields, String?> get sellerIcon =>
      const ZorphyLens<SellerCustomFields, String?>(
        path: SellerCustomFields.sellerIconPointer,
        get: _getSellerIcon,
        set: _setSellerIcon,
      );

  static String? _getSellerIcon(SellerCustomFields root) => root.sellerIcon;

  static SellerCustomFields _setSellerIcon(
    SellerCustomFields root,
    String? value,
  ) => root.copyWith(sellerIcon: value);

  ZorphyLens<SellerCustomFields, String?> get logo =>
      const ZorphyLens<SellerCustomFields, String?>(
        path: SellerCustomFields.logoPointer,
        get: _getLogo,
        set: _setLogo,
      );

  static String? _getLogo(SellerCustomFields root) => root.logo;

  static SellerCustomFields _setLogo(SellerCustomFields root, String? value) =>
      root.copyWith(logo: value);
}

/// Typed field descriptors over [SellerCustomFields] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SellerCustomFieldsFields.all`.
abstract final class SellerCustomFieldsFields {
  static const ZorphyField<SellerCustomFields, bool?> isDealVendor =
      ZorphyField<SellerCustomFields, bool?>(
        name: 'isDealVendor',
        jsonKey: 'isDealVendor',
        pointer: SellerCustomFields.isDealVendorPointer,
        get: _getIsDealVendor,
        set: _setIsDealVendor,
      );

  static const ZorphyField<SellerCustomFields, String?> website =
      ZorphyField<SellerCustomFields, String?>(
        name: 'website',
        jsonKey: 'website',
        pointer: SellerCustomFields.websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static const ZorphyField<SellerCustomFields, String?> slug =
      ZorphyField<SellerCustomFields, String?>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: SellerCustomFields.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<SellerCustomFields, String?> sellerIcon =
      ZorphyField<SellerCustomFields, String?>(
        name: 'sellerIcon',
        jsonKey: 'sellerIcon',
        pointer: SellerCustomFields.sellerIconPointer,
        get: _getSellerIcon,
        set: _setSellerIcon,
      );

  static const ZorphyField<SellerCustomFields, String?> logo =
      ZorphyField<SellerCustomFields, String?>(
        name: 'logo',
        jsonKey: 'logo',
        pointer: SellerCustomFields.logoPointer,
        get: _getLogo,
        set: _setLogo,
      );

  static final List<ZorphyField<SellerCustomFields, Object?>> all =
      List.unmodifiable([
        isDealVendor.asObject,
        website.asObject,
        slug.asObject,
        sellerIcon.asObject,
        logo.asObject,
      ]);

  static bool? _getIsDealVendor(SellerCustomFields root) => root.isDealVendor;

  static SellerCustomFields _setIsDealVendor(
    SellerCustomFields root,
    bool? value,
  ) => root.copyWith(isDealVendor: value);

  static String? _getWebsite(SellerCustomFields root) => root.website;

  static SellerCustomFields _setWebsite(
    SellerCustomFields root,
    String? value,
  ) => root.copyWith(website: value);

  static String? _getSlug(SellerCustomFields root) => root.slug;

  static SellerCustomFields _setSlug(SellerCustomFields root, String? value) =>
      root.copyWith(slug: value);

  static String? _getSellerIcon(SellerCustomFields root) => root.sellerIcon;

  static SellerCustomFields _setSellerIcon(
    SellerCustomFields root,
    String? value,
  ) => root.copyWith(sellerIcon: value);

  static String? _getLogo(SellerCustomFields root) => root.logo;

  static SellerCustomFields _setLogo(SellerCustomFields root, String? value) =>
      root.copyWith(logo: value);
}

/// The reflection-free value descriptor for [SellerCustomFields] (arrrrny/zorphy#1167).
final class _SellerCustomFieldsDescriptor
    implements ZorphyValueDescriptor<SellerCustomFields> {
  const _SellerCustomFieldsDescriptor._();

  static final List<ZorphyDescriptorField<SellerCustomFields, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SellerCustomFields, Object?>(
      'isDealVendor',
      (entity) => entity.isDealVendor,
      (entity, value) => entity.copyWith(isDealVendor: value as bool?),
    )),
    (ZorphyDescriptorField<SellerCustomFields, Object?>(
      'website',
      (entity) => entity.website,
      (entity, value) => entity.copyWith(website: value as String?),
    )),
    (ZorphyDescriptorField<SellerCustomFields, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String?),
    )),
    (ZorphyDescriptorField<SellerCustomFields, Object?>(
      'sellerIcon',
      (entity) => entity.sellerIcon,
      (entity, value) => entity.copyWith(sellerIcon: value as String?),
    )),
    (ZorphyDescriptorField<SellerCustomFields, Object?>(
      'logo',
      (entity) => entity.logo,
      (entity, value) => entity.copyWith(logo: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SellerCustomFields.isDealVendorPointer,
    SellerCustomFields.websitePointer,
    SellerCustomFields.slugPointer,
    SellerCustomFields.sellerIconPointer,
    SellerCustomFields.logoPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SellerCustomFields.isDealVendorPointer,
    SellerCustomFields.websitePointer,
    SellerCustomFields.slugPointer,
    SellerCustomFields.sellerIconPointer,
    SellerCustomFields.logoPointer,
  ];

  String get typeName {
    return 'SellerCustomFields';
  }

  List<ZorphyDescriptorField<SellerCustomFields, Object?>> get fields {
    return [
      ZorphyDescriptorField<SellerCustomFields, Object?>(
        'isDealVendor',
        (entity) => entity.isDealVendor,
        (entity, value) => entity.copyWith(isDealVendor: value as bool?),
      ),
      ZorphyDescriptorField<SellerCustomFields, Object?>(
        'website',
        (entity) => entity.website,
        (entity, value) => entity.copyWith(website: value as String?),
      ),
      ZorphyDescriptorField<SellerCustomFields, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String?),
      ),
      ZorphyDescriptorField<SellerCustomFields, Object?>(
        'sellerIcon',
        (entity) => entity.sellerIcon,
        (entity, value) => entity.copyWith(sellerIcon: value as String?),
      ),
      ZorphyDescriptorField<SellerCustomFields, Object?>(
        'logo',
        (entity) => entity.logo,
        (entity, value) => entity.copyWith(logo: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(SellerCustomFields entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SellerCustomFields> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SellerCustomFields.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SellerCustomFields, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SellerCustomFields, Object?>?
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
