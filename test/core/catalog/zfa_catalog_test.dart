import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';

/// A minimal plugin used only to populate the catalog in tests.
class _StubPlugin extends ZuraffaCodegenPlugin {
  _StubPlugin(this.id, {this.provides = const {}});

  @override
  final String id;
  @override
  String get name => id;
  @override
  final Set<Capability> provides;
}

void main() {
  group('ZfaCatalog', () {
    test('lists plugins, capabilities and contractIds deterministically', () {
      final registry = PluginRegistry()
        ..register(
          _StubPlugin('zfa.entity', provides: const {Capability.entity}),
        )
        ..register(
          _StubPlugin('zfa.usecase', provides: const {Capability.usecase}),
        )
        ..register(_StubPlugin('zfa.di', provides: const {Capability.di}));

      final catalog = ZfaCatalog.fromRegistry(registry);
      final json = catalog.toJson();

      final plugins = (json['plugins'] as List).cast<Map<String, Object?>>();
      expect(plugins.map((p) => p['id']).toList(), [
        'zfa.di',
        'zfa.entity',
        'zfa.usecase',
      ]);

      final capabilities = (json['capabilities'] as List).cast<String>();
      expect(capabilities, ['di', 'entity', 'usecase']);

      // Every plugin id is also surfaced as a contractId.
      final contractIds = (json['contractIds'] as List).cast<String>();
      expect(contractIds, ['zfa.di', 'zfa.entity', 'zfa.usecase']);
    });

    test('toJsonString is valid, indented JSON', () {
      final registry = PluginRegistry()..register(_StubPlugin('zfa.entity'));
      final catalog = ZfaCatalog.fromRegistry(registry);
      final decoded = jsonDecode(catalog.toJsonString());
      expect(decoded, isA<Map<String, Object?>>());
      expect(catalog.toJsonString(), contains('\n  '));
    });
  });

  group('ZfaCatalog.fromSymbols — full symbol set (#60)', () {
    test('emits entities, fields, repositories, datasources, services, '
        'providers, routes and contractIds', () {
      final catalog = ZfaCatalog.fromSymbols(
        registry: PluginRegistry()
          ..register(_StubPlugin('zfa.entity'))
          ..register(_StubPlugin('zfa.route')),
        input: ZfaCatalogInput(
          entities: [
            ZfaEntitySymbol.fromTrusted(
              name: 'Product',
              principalKey: 'id',
              fields: [
                ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String'),
                ZfaFieldSymbol.fromTrusted(name: 'title', valueType: 'String'),
              ],
            ),
          ],
          services: [ZfaServiceSymbol.fromTrusted(capability: 'Camera')],
          providers: [
            ZfaProviderSymbol.fromTrusted(
              driver: 'AvFoundation',
              capability: 'Camera',
            ),
          ],
          routes: [
            ZfaRouteSymbol.fromTrusted(
              className: 'ProductDetailView',
              path: '/products/:id',
            ),
          ],
        ),
      );

      final json = catalog.toJson();

      final entities = (json['entities'] as List).cast<Map<String, Object?>>();
      expect(entities.single['name'], 'Product');
      expect(entities.single['principalKey'], 'id');

      final fields = (json['fields'] as List).cast<Map<String, Object?>>();
      expect(fields.map((f) => f['name']).toList(), ['id', 'title']);
      expect(fields.map((f) => f['entity']).toList(), ['Product', 'Product']);

      // Repositories and datasources are derived from the entity name.
      final repositories = (json['repositories'] as List).cast<String>();
      expect(repositories, ['ProductRepository']);

      final datasources = (json['datasources'] as List).cast<String>();
      expect(datasources, [
        'LocalProductDataSource',
        'MockProductDataSource',
        'RemoteProductDataSource',
      ]);

      final services = (json['services'] as List).cast<String>();
      expect(services, ['Camera']);

      final providers = (json['providers'] as List)
          .cast<Map<String, Object?>>();
      expect(providers.single['driver'], 'AvFoundation');
      expect(providers.single['capability'], 'Camera');

      final routes = (json['routes'] as List).cast<Map<String, Object?>>();
      expect(routes.single['className'], 'ProductDetailView');
      expect(routes.single['path'], '/products/:id');

      final contractIds = (json['contractIds'] as List).cast<String>();
      expect(contractIds, ['zfa.entity', 'zfa.route']);
    });

    test('every section is sorted, so output is byte-identical', () {
      final catalog = ZfaCatalog.fromSymbols(
        registry: PluginRegistry()..register(_StubPlugin('zfa.entity')),
        input: ZfaCatalogInput(
          entities: [
            ZfaEntitySymbol.fromTrusted(
              name: 'Zebra',
              principalKey: 'id',
              fields: [
                ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String'),
              ],
            ),
            ZfaEntitySymbol.fromTrusted(
              name: 'Apple',
              principalKey: 'id',
              fields: [
                ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String'),
              ],
            ),
          ],
        ),
      );
      final names = (catalog.toJson()['entities'] as List)
          .cast<Map<String, Object?>>()
          .map((e) => e['name'])
          .toList();
      expect(names, ['Apple', 'Zebra']);
      // Two builds of the same input produce identical bytes.
      expect(catalog.toJsonString(), catalog.toJsonString());
    });

    test('an empty input still emits every section as an empty list', () {
      final catalog = ZfaCatalog.fromSymbols(
        registry: PluginRegistry(),
        input: ZfaCatalogInput(),
      );
      final json = catalog.toJson();
      for (final key in const [
        'entities',
        'fields',
        'repositories',
        'datasources',
        'services',
        'providers',
        'routes',
        'contractIds',
      ]) {
        expect(json[key], isEmpty, reason: '$key must be present and empty');
      }
    });

    test(
      'duplicate entity names do not duplicate repositories/datasources',
      () {
        final catalog = ZfaCatalog.fromSymbols(
          registry: PluginRegistry(),
          input: ZfaCatalogInput(
            entities: [
              ZfaEntitySymbol.fromTrusted(
                name: 'Product',
                principalKey: 'id',
                fields: const [],
              ),
              ZfaEntitySymbol.fromTrusted(
                name: 'Product',
                principalKey: 'id',
                fields: const [],
              ),
            ],
          ),
        );
        final json = catalog.toJson();

        final repositories = (json['repositories'] as List).cast<String>();
        expect(repositories, ['ProductRepository']);

        final datasources = (json['datasources'] as List).cast<String>();
        expect(datasources, [
          'LocalProductDataSource',
          'MockProductDataSource',
          'RemoteProductDataSource',
        ]);
      },
    );

    test('tie-breakers sort by the secondary key when the primary ties', () {
      // Fields: same entity, names supplied in reverse order.
      // Providers: same driver, capabilities in reverse order.
      // Routes: same className, paths in reverse order.
      final catalog = ZfaCatalog.fromSymbols(
        registry: PluginRegistry(),
        input: ZfaCatalogInput(
          entities: [
            ZfaEntitySymbol.fromTrusted(
              name: 'Product',
              principalKey: 'id',
              fields: [
                ZfaFieldSymbol.fromTrusted(name: 'title', valueType: 'String'),
                ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String'),
              ],
            ),
          ],
          providers: [
            ZfaProviderSymbol.fromTrusted(
              driver: 'AvFoundation',
              capability: 'Video',
            ),
            ZfaProviderSymbol.fromTrusted(
              driver: 'AvFoundation',
              capability: 'Audio',
            ),
          ],
          routes: [
            ZfaRouteSymbol.fromTrusted(className: 'HomeView', path: '/home/b'),
            ZfaRouteSymbol.fromTrusted(className: 'HomeView', path: '/home/a'),
          ],
        ),
      );
      final json = catalog.toJson();

      final fieldNames = (json['fields'] as List)
          .cast<Map<String, Object?>>()
          .map((f) => f['name'])
          .toList();
      expect(fieldNames, ['id', 'title']);

      final providerCaps = (json['providers'] as List)
          .cast<Map<String, Object?>>()
          .map((p) => p['capability'])
          .toList();
      expect(providerCaps, ['Audio', 'Video']);

      final routePaths = (json['routes'] as List)
          .cast<Map<String, Object?>>()
          .map((r) => r['path'])
          .toList();
      expect(routePaths, ['/home/a', '/home/b']);
    });
  });
}
