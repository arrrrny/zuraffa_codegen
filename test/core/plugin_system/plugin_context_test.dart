import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_lifecycle.dart';

/// A plugin that records the capability set it was validated against.
class CapabilityProbePlugin extends ZuraffaCodegenPlugin {
  bool? sawEntity;

  @override
  String get id => 'probe';

  @override
  String get name => 'Capability probe';

  @override
  Set<Capability> get provides => {Capability.entity};

  @override
  Future<ValidationResult> validate(PluginContext context) async {
    sawEntity = context.provides(Capability.entity);
    return ValidationResult.success();
  }
}

void main() {
  group('PluginContext', () {
    test('reports a provided capability', () {
      final context = PluginContext(
        generation: GenerationContext.create(fileSystem: InMemoryFileSystem()),
        capabilities: {Capability.di},
      );
      expect(context.provides(Capability.di), isTrue);
      expect(context.provides(Capability.ui), isFalse);
    });

    test('exposes the generation session it decorates', () {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
        options: const GenerationOptions(dryRun: true),
      );
      final context = PluginContext(
        generation: generation,
        capabilities: const {},
      );
      expect(context.generation, same(generation));
      expect(context.generation.dryRun, isTrue);
    });

    test('is handed to a plugin during validation', () async {
      final plugin = CapabilityProbePlugin();
      final context = PluginContext(
        generation: GenerationContext.create(fileSystem: InMemoryFileSystem()),
        capabilities: {Capability.entity},
      );
      await plugin.validate(context);
      expect(plugin.sawEntity, isTrue);
    });
  });
}
