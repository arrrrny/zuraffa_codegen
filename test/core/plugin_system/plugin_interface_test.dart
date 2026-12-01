import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_lifecycle.dart';

/// A plugin with every hook overridden, so the interface's defaults can be
/// contrasted with an implementation that actually contributes work.
class RecordingPlugin extends ZuraffaCodegenPlugin {
  final List<String> calls = [];
  final List<String> diagnostics;

  RecordingPlugin({this.diagnostics = const ['note']});

  @override
  String get id => 'recording';

  @override
  String get name => 'Recording plugin';

  @override
  Set<Capability> get provides => {Capability.entity};

  @override
  Set<Capability> get dependsOn => {Capability.ui};

  @override
  Future<ValidationResult> validate(PluginContext context) async {
    calls.add('validate:${context.provides(Capability.entity)}');
    return ValidationResult.success();
  }

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    calls.add('plan');
    return GenerationPlan(diagnostics: diagnostics);
  }

  @override
  Future<void> generate(GenerationContext context) async =>
      calls.add('generate');

  @override
  Future<ValidationResult> verify(GenerationContext context) async {
    calls.add('verify');
    return ValidationResult.success();
  }
}

void main() {
  group('GenerationPlan', () {
    test('defaults to an empty operations/diagnostics pair', () {
      const plan = GenerationPlan();
      expect(plan.operations, isEmpty);
      expect(plan.diagnostics, isEmpty);
    });
  });

  group('ZuraffaCodegenPlugin defaults', () {
    test(
      'a plugin that overrides nothing validates, plans and verifies clean',
      () async {
        final plugin = _BarePlugin();
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final context = PluginContext(
          generation: generation,
          capabilities: const {},
        );

        expect((await plugin.validate(context)).isValid, isTrue);
        expect((await plugin.plan(generation)).operations, isEmpty);
        expect((await plugin.plan(generation)).diagnostics, isEmpty);
        await plugin.generate(generation);
        expect((await plugin.verify(generation)).isValid, isTrue);
        expect(plugin.dependsOn, isEmpty);
      },
    );
  });

  group('an implemented plugin', () {
    test('receives the resolved capability set during validation', () async {
      final plugin = RecordingPlugin();
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final context = PluginContext(
        generation: generation,
        capabilities: {Capability.entity},
      );

      await plugin.validate(context);

      expect(plugin.calls, ['validate:true']);
    });

    test('can report diagnostics from its plan', () async {
      final plugin = RecordingPlugin(diagnostics: const ['skipped cache']);
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );

      final plan = await plugin.plan(generation);

      expect(plan.diagnostics, ['skipped cache']);
      expect(plugin.calls, ['plan']);
    });

    test('reports each phase it ran', () async {
      final plugin = RecordingPlugin();
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );

      await plugin.generate(generation);
      await plugin.verify(generation);

      expect(plugin.calls, ['generate', 'verify']);
    });
  });
}

class _BarePlugin extends ZuraffaCodegenPlugin {
  @override
  String get id => 'bare';

  @override
  String get name => 'Bare';

  @override
  Set<Capability> get provides => {Capability.ui};
}
