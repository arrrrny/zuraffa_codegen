/// The resolved, generator-facing shape of one `@ZorphyEntity`.
///
/// Every v8 emitter ([DiPlugin], [MockPlugin], [CachePlugin], [SyncPlugin],
/// [StrategyPlugin], [SqlitePlugin]) consumes this value object instead of
/// reaching for the analyzer: the [EntityFieldResolver] turns a parsed
/// archetype into a [EntityDescriptor] once, and the plugins build their
/// `code_builder` specs from it. That keeps the input contract in one place
/// (AGENTS.md rule 1) and makes each plugin a pure function of its input.
library;

import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';

/// One entity a v8 plugin emits wiring for.
class EntityDescriptor {
  /// Creates a descriptor from a resolved archetype.
  const EntityDescriptor({
    required this.name,
    required this.principalKey,
    required this.fields,
    this.principalKeyComponents = const [],
  });

  /// Rebuilds a descriptor from the analyzer's [EntityIntrospection].
  ///
  /// Only `@ZorphyEntity` archetypes produce a descriptor; the other four
  /// archetypes return `null` so a caller can filter a mixed library.
  static EntityDescriptor? fromIntrospection(EntityIntrospection info) {
    if (info.archetype != ZorphyArchetype.entity) return null;
    return EntityDescriptor(
      name: info.entityName,
      principalKey: info.principalKey ?? 'id',
      // The full component list, not just the first: a composite key is
      // preserved here so downstream plugins (SyncPlugin) can reject it
      // instead of collapsing it to a single key type (zuraffa_codegen#2164).
      principalKeyComponents: List<String>.unmodifiable(
        info.principalKeyComponents,
      ),
      fields: List<ResolvedField>.unmodifiable(info.fields),
    );
  }

  /// The clean entity name, e.g. `'Product'`.
  final String name;

  /// The principal-key field name, e.g. `'id'`.
  final String principalKey;

  /// The principal-key field names in declaration order.
  ///
  /// One name is a scalar identity; several are the composite key zorphy
  /// describes as a record typedef. Preserved on the descriptor so downstream
  /// plugins can reject a composite instead of collapsing it to its first
  /// component (zuraffa_codegen#2164).
  final List<String> principalKeyComponents;

  /// The fields recovered from `<Entity>Fields`, in declaration order.
  final List<ResolvedField> fields;

  /// The `<Entity>Repository` contract name this entity binds in DI.
  String get repositoryName => '${name}Repository';

  /// The `<Entity>.descriptor` static the DI module registers.
  String get descriptorName => '$name.descriptor';

  /// The `Remote<Entity>DataSource` the repository binds to by default.
  String get remoteDataSourceName => 'Remote${name}DataSource';

  /// The `Local<Entity>DataSource` the repository binds to offline-first.
  String get localDataSourceName => 'Local${name}DataSource';

  /// The deterministic `Mock<Entity>DataSource` the mock world binds.
  String get mockDataSourceName => 'Mock${name}DataSource';

  /// The generated `<Entity>MockData` seed the mock data source reads.
  String get mockDataName => '${name}MockData';

  /// The snake_case module/part stem, e.g. `'product'`.
  String get snakeName => _snake(name);

  static String _snake(String pascal) {
    final chars = <String>[];
    for (var i = 0; i < pascal.length; i++) {
      final char = pascal[i];
      final code = char.codeUnitAt(0);
      final isUpper = code >= 0x41 && code <= 0x5A;
      if (i > 0 && isUpper) chars.add('_');
      chars.add(char.toLowerCase());
    }
    return chars.join();
  }
}
