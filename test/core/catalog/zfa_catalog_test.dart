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
}
