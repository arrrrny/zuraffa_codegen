// dart format width=80
part of 'tag_list.dart';

// ignore_for_file: type=lint
final class TagList implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  TagList.fromTrusted({required List<Tag> items, required this.totalItems})
    : items = List<Tag>.unmodifiable(items);

  final List<Tag> items;

  final int totalItems;

  static const TagListLenses lenses = TagListLenses();

  static const ZorphyValueDescriptor<TagList> descriptor =
      _TagListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  TagListCopyWith get copyWith => _TagListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TagList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() => 'TagList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<TagList> fromWire(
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
      return BoundaryErr<TagList>(
        targetType: 'TagList',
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
    List<Tag>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <Tag>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          Tag.fromWire(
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
      return BoundaryErr<TagList>(
        targetType: 'TagList',
        violations: violations,
      );
    }
    return BoundaryOk<TagList>(
      TagList.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TagList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<TagList> fromJson(Map<String, dynamic> json) {
    return TagList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TagList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TagList, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<TagList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<Tag>),
      ),
      totalItemsPointer => ZorphyLens<TagList, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class TagListCopyWith {
  TagList call({List<Tag>? items, int? totalItems});
}

final class _TagListCopyWith implements TagListCopyWith {
  const _TagListCopyWith(this._value);

  final TagList _value;

  @override
  TagList call({Object? items, Object? totalItems}) {
    _value;
    return TagList.fromTrusted(
      items: items == null ? _value.items : items as List<Tag>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class TagListMockData {
  TagListMockData._();

  static TagList single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'TagListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TagList.fromTrusted(
      items: [?TagMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static TagList? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TagList> list({int count = 10}) {
    return List<TagList>.generate(count, (index) => single(seed: index));
  }
}

class TagListWireFixtures {
  TagListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TagListMockData.single(seed: seed).toWire();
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

/// Typed lenses over [TagList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TagList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TagListLenses {
  const TagListLenses();

  ZorphyLens<TagList, List<Tag>> get items =>
      const ZorphyLens<TagList, List<Tag>>(
        path: TagList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<Tag> _getItems(TagList root) => root.items;

  static TagList _setItems(TagList root, List<Tag> value) =>
      root.copyWith(items: value);

  ZorphyLens<TagList, int> get totalItems => const ZorphyLens<TagList, int>(
    path: TagList.totalItemsPointer,
    get: _getTotalItems,
    set: _setTotalItems,
  );

  static int _getTotalItems(TagList root) => root.totalItems;

  static TagList _setTotalItems(TagList root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [TagList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TagListFields.all`.
abstract final class TagListFields {
  static const ZorphyField<TagList, List<Tag>> items =
      ZorphyField<TagList, List<Tag>>(
        name: 'items',
        jsonKey: 'items',
        pointer: TagList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<TagList, int> totalItems = ZorphyField<TagList, int>(
    name: 'totalItems',
    jsonKey: 'totalItems',
    pointer: TagList.totalItemsPointer,
    get: _getTotalItems,
    set: _setTotalItems,
  );

  static final List<ZorphyField<TagList, Object?>> all = List.unmodifiable([
    items.asObject,
    totalItems.asObject,
  ]);

  static List<Tag> _getItems(TagList root) => root.items;

  static TagList _setItems(TagList root, List<Tag> value) =>
      root.copyWith(items: value);

  static int _getTotalItems(TagList root) => root.totalItems;

  static TagList _setTotalItems(TagList root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [TagList] (arrrrny/zorphy#1167).
final class _TagListDescriptor implements ZorphyValueDescriptor<TagList> {
  const _TagListDescriptor._();

  static final List<ZorphyDescriptorField<TagList, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TagList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<Tag>),
    )),
    (ZorphyDescriptorField<TagList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TagList.itemsPointer,
    TagList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TagList.itemsPointer,
    TagList.totalItemsPointer,
  ];

  String get typeName {
    return 'TagList';
  }

  List<ZorphyDescriptorField<TagList, Object?>> get fields {
    return [
      ZorphyDescriptorField<TagList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<Tag>),
      ),
      ZorphyDescriptorField<TagList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(TagList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TagList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TagList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TagList, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TagList, Object?>? _descriptorByPointer(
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
