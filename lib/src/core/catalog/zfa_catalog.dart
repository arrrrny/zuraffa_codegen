/// A deterministic, JSON-able inventory of a generation run's symbols.
///
/// `zfa catalog --json` is the discoverability surface an agent reads to learn
/// what a build can emit without reverse-engineering the plugin graph. The
/// catalog is derived from a [PluginRegistry] plus the resolved symbol inputs
/// ([ZfaCatalogInput]) and is fully ordered: every section is sorted, so the
/// same input always produces byte-identical JSON.
library;

import 'dart:convert';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';

part 'zfa_catalog.zorphy.dart';

/// One field of an entity, as the catalog surfaces it.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ZfaFieldSymbol`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $ZfaFieldSymbol {
  /// A field named [name] with value type [valueType].
  const $ZfaFieldSymbol({required this.name, required this.valueType});

  /// The field name, exactly as declared (e.g. `'id'`).
  final String name;

  /// The field's Dart value type (e.g. `'String'`).
  final String valueType;
}

/// One entity the build can emit, with its fields.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ZfaEntitySymbol`
/// owns equality, `hashCode`, `copyWith` and the wire codec. The archetype
/// carries no field defaults, so `fields` is passed explicitly at every call
/// site (`const []` where the old default applied).
@ZorphyValue()
@immutable
class $ZfaEntitySymbol {
  /// An entity named [name] keyed by [principalKey] with [fields].
  const $ZfaEntitySymbol({
    required this.name,
    required this.principalKey,
    required this.fields,
  });

  /// The clean entity name, e.g. `'Product'`.
  final String name;

  /// The principal-key field name, e.g. `'id'`.
  final String principalKey;

  /// The entity's fields, in declaration order.
  final List<ZfaFieldSymbol> fields;
}

/// One capability service the build can emit.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ZfaServiceSymbol`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $ZfaServiceSymbol {
  /// A service for the capability named [capability].
  const $ZfaServiceSymbol({required this.capability});

  /// The capability name, e.g. `'Camera'`.
  final String capability;
}

/// One provider the build can emit.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated
/// `ZfaProviderSymbol` owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $ZfaProviderSymbol {
  /// A provider named [driver] implementing [capability].
  const $ZfaProviderSymbol({required this.driver, required this.capability});

  /// The driver name, e.g. `'AvFoundation'`.
  final String driver;

  /// The capability the driver implements.
  final String capability;
}

/// One typed route the build can emit.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ZfaRouteSymbol`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $ZfaRouteSymbol {
  /// A route for the view named [className] at [path].
  const $ZfaRouteSymbol({required this.className, required this.path});

  /// The view's clean type name, e.g. `'ProductDetailView'`.
  final String className;

  /// The URL path pattern, e.g. `'/products/:id'`.
  final String path;
}

/// The catalog's JSON projections of the symbol archetypes.
///
/// The generated archetypes own `toString`, `==`, `hashCode` and the wire
/// codec, and every generated value carries a `toJson()` that IS its wire form.
/// These projections are a DIFFERENT, catalog-specific shape — a field is
/// tagged with its owning entity, and an entity lists its fields by name — so
/// they cannot reuse `toJson()` and are named for what they produce.
extension ZfaFieldSymbolJson on ZfaFieldSymbol {
  /// This field as a catalog JSON object, tagged with its owning [entity].
  Map<String, Object?> toCatalogJson(String entity) => {
    'entity': entity,
    'name': name,
    'valueType': valueType,
  };
}

/// The entity projection `zfa catalog --json` prints.
extension ZfaEntitySymbolJson on ZfaEntitySymbol {
  /// This entity as a catalog JSON object, its fields reduced to their names.
  Map<String, Object?> toCatalogJson() => {
    'name': name,
    'principalKey': principalKey,
    'fields': fields.map((f) => f.name).toList(),
  };
}

/// The provider projection `zfa catalog --json` prints.
extension ZfaProviderSymbolJson on ZfaProviderSymbol {
  /// This provider as a catalog JSON object.
  Map<String, Object?> toCatalogJson() => {
    'driver': driver,
    'capability': capability,
  };
}

/// The route projection `zfa catalog --json` prints.
extension ZfaRouteSymbolJson on ZfaRouteSymbol {
  /// This route as a catalog JSON object.
  Map<String, Object?> toCatalogJson() => {
    'className': className,
    'path': path,
  };
}

/// The resolved symbol inputs a catalog is built from.
///
/// Repositories and datasources are not listed here: they are derived from
/// each [ZfaEntitySymbol] name (`<Entity>Repository`,
/// `Remote/Local/Mock<Entity>DataSource`), exactly as the emitters derive them.
///
/// Hand-written, not a Zorphy archetype: its per-section `const []` defaults are
/// the parameter defaults every call site (and the CLI's default argument) rely
/// on, and the archetype drops field defaults.
class ZfaCatalogInput {
  /// A catalog input over the given entities, services, providers and routes.
  const ZfaCatalogInput({
    this.entities = const [],
    this.services = const [],
    this.providers = const [],
    this.routes = const [],
  });

  /// The entities the build can emit.
  final List<ZfaEntitySymbol> entities;

  /// The capability services the build can emit.
  final List<ZfaServiceSymbol> services;

  /// The providers the build can emit.
  final List<ZfaProviderSymbol> providers;

  /// The typed routes the build can emit.
  final List<ZfaRouteSymbol> routes;
}

/// The full symbol set a registry can emit, in a stable order.
///
/// Hand-written, not a Zorphy archetype: its factories derive and sort every
/// section (`fromRegistry`, `fromSymbols`), so this is behavior over the symbol
/// archetypes, not a state record.
class ZfaCatalog {
  /// A catalog over [plugins], [capabilities] and [contractIds], each sorted.
  const ZfaCatalog({
    required this.plugins,
    required this.capabilities,
    required this.contractIds,
    this.entities = const [],
    this.fields = const [],
    this.repositories = const [],
    this.datasources = const [],
    this.services = const [],
    this.providers = const [],
    this.routes = const [],
  });

  /// Builds a catalog from [registry], sorting every section.
  factory ZfaCatalog.fromRegistry(PluginRegistry registry) {
    final plugins =
        registry.plugins
            .map(
              (p) => <String, Object?>{
                'id': p.id,
                'name': p.name,
                'provides': p.provides.map((c) => c.name).toList()..sort(),
                'dependsOn': p.dependsOn.map((c) => c.name).toList()..sort(),
              },
            )
            .toList()
          ..sort((a, b) => (a['id']! as String).compareTo(b['id']! as String));

    final capabilities = registry.capabilities.map((c) => c.name).toList()
      ..sort();

    final contractIds = registry.plugins.map((p) => p.id).toList()..sort();

    return ZfaCatalog(
      plugins: plugins,
      capabilities: capabilities,
      contractIds: contractIds,
    );
  }

  /// Builds the full symbol catalog from [registry] and [input].
  ///
  /// Every section is sorted so the same input always yields byte-identical
  /// JSON: entities by name, fields by (entity, name), repositories and
  /// datasources by name, services by capability, providers by (driver,
  /// capability) and routes by (className, path).
  factory ZfaCatalog.fromSymbols({
    required PluginRegistry registry,
    ZfaCatalogInput input = const ZfaCatalogInput(),
  }) {
    final base = ZfaCatalog.fromRegistry(registry);

    final entities = input.entities.map((e) => e.toCatalogJson()).toList()
      ..sort((a, b) => (a['name']! as String).compareTo(b['name']! as String));

    final fields =
        [
          for (final entity in input.entities)
            for (final field in entity.fields) field.toCatalogJson(entity.name),
        ]..sort((a, b) {
          final byEntity = (a['entity']! as String).compareTo(
            b['entity']! as String,
          );
          if (byEntity != 0) return byEntity;
          return (a['name']! as String).compareTo(b['name']! as String);
        });

    final repositories =
        input.entities.map((e) => '${e.name}Repository').toSet().toList()
          ..sort();

    final datasources =
        input.entities
            .expand(
              (e) => [
                'Remote${e.name}DataSource',
                'Local${e.name}DataSource',
                'Mock${e.name}DataSource',
              ],
            )
            .toSet()
            .toList()
          ..sort();

    final services = input.services.map((s) => s.capability).toList()..sort();

    final providers = input.providers.map((p) => p.toCatalogJson()).toList()
      ..sort((a, b) {
        final byDriver = (a['driver']! as String).compareTo(
          b['driver']! as String,
        );
        if (byDriver != 0) return byDriver;
        return (a['capability']! as String).compareTo(
          b['capability']! as String,
        );
      });

    final routes = input.routes.map((r) => r.toCatalogJson()).toList()
      ..sort((a, b) {
        final byClass = (a['className']! as String).compareTo(
          b['className']! as String,
        );
        if (byClass != 0) return byClass;
        return (a['path']! as String).compareTo(b['path']! as String);
      });

    return ZfaCatalog(
      plugins: base.plugins,
      capabilities: base.capabilities,
      contractIds: base.contractIds,
      entities: entities,
      fields: fields,
      repositories: repositories,
      datasources: datasources,
      services: services,
      providers: providers,
      routes: routes,
    );
  }

  /// One entry per plugin: its id, name, provided and required capabilities.
  final List<Map<String, Object?>> plugins;

  /// Every capability the registry's plugins provide, sorted.
  final List<String> capabilities;

  /// One stable contractId per plugin, sorted.
  final List<String> contractIds;

  /// One entry per entity (name, principalKey, field names), sorted by name.
  final List<Map<String, Object?>> entities;

  /// One entry per field (entity, name, valueType), sorted by (entity, name).
  final List<Map<String, Object?>> fields;

  /// The `<Entity>Repository` contract names, sorted.
  final List<String> repositories;

  /// The `Remote/Local/Mock<Entity>DataSource` names, sorted.
  final List<String> datasources;

  /// The capability service names, sorted.
  final List<String> services;

  /// One entry per provider (driver, capability), sorted.
  final List<Map<String, Object?>> providers;

  /// One entry per route (className, path), sorted.
  final List<Map<String, Object?>> routes;

  /// This catalog as a JSON object.
  Map<String, Object?> toJson() => {
    'plugins': plugins,
    'capabilities': capabilities,
    'contractIds': contractIds,
    'entities': entities,
    'fields': fields,
    'repositories': repositories,
    'datasources': datasources,
    'services': services,
    'providers': providers,
    'routes': routes,
  };

  /// This catalog as indented JSON text.
  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());
}
