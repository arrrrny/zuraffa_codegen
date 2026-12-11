/// The resolved principal key of one entity, as the emitters see it.
///
/// One value type for both key shapes the v8 stack declares: a single-key
/// entity (`@ZorphyEntity(principalKey: #id)`) whose identity is one field, and
/// a composite one (`principalKey: [#sellerId, #sku]`) whose identity is the
/// zorphy-generated `<Entity>Key` record typedef. Emitters branch on
/// [composite] instead of re-deriving the shape from a step payload at every
/// call site.
library;

/// A principal key: its Dart type plus the field names it is built from.
class EntityKey {
  /// Creates a key of [type] over the identity [components], in declaration
  /// order.
  ///
  /// [components] is copied into an unmodifiable list: a key is a value, and
  /// a caller mutating the list after a plugin stored the key would change
  /// what that plugin addresses.
  EntityKey({required this.type, required List<String> components})
    : components = List.unmodifiable(components);

  /// The one-field default: a `String` field named `id`.
  const EntityKey.scalar([this.type = 'String']) : components = const ['id'];

  /// The Dart type a repository takes for this key.
  ///
  /// The scalar field's own type for a single key; the generated
  /// `<Entity>Key` record typedef for a composite one.
  final String type;

  /// The principal-key field names, in declaration order.
  final List<String> components;

  /// Whether the identity spans more than one field.
  bool get composite => components.length > 1;

  /// The accessor name of the point read.
  ///
  /// `getById` addresses one field; a composite key is carried whole, so the
  /// read is `getByKey` and the key type makes a partial argument a compile
  /// error.
  String get readName => composite ? 'getByKey' : 'getById';

  @override
  bool operator ==(Object other) =>
      other is EntityKey &&
      other.type == type &&
      _sameComponents(other.components, components);

  @override
  int get hashCode => Object.hash(type, Object.hashAll(components));
}

bool _sameComponents(List<String> first, List<String> second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}
