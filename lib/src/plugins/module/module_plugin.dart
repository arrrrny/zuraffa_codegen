/// The micro-frontend module plugin (ZCG-010 / issue #44, #589).
///
/// Emits a module facade that composes feature contracts into one
/// micro-frontend surface. With [ModuleSpec.lifecycle] the facade is a v8
/// [ZfaModule] composition unit: it carries a stable [ModuleSpec.id], its
/// [ModuleSpec.dependsOn] edges, the descriptor registration, the bootstrap
/// configuration and the async start/stop phases the kernel's bootstrap drives
/// (zuraffa_core#291).
///
/// Emission is 100% `package:code_builder`, deterministic, and free of any
/// Flutter / `nocterm` import (AGENTS.md 2, 6).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One micro-frontend module the plugin emits.
class ModuleSpec {
  /// Creates a module named [name] composing [features].
  const ModuleSpec({
    required this.name,
    this.features = const [],
    this.id,
    this.dependsOn = const [],
    this.descriptors = const [],
    this.lifecycle = false,
  });

  /// The module name, e.g. `'Catalog'`; the class is `<name>Module`.
  final String name;

  /// The feature contract ids the module composes, e.g. `'product'`.
  final List<String> features;

  /// The stable module id, defaulted to the snake-case [name].
  final String? id;

  /// The ids of modules that must start before this one and stop after it.
  final List<String> dependsOn;

  /// The descriptor expressions registered in `registerDescriptors`, e.g.
  /// `'Product.descriptor'`.
  final List<String> descriptors;

  /// Whether the emitted facade is a v8 [ZfaModule] lifecycle unit.
  final bool lifecycle;

  /// The module id the emitted class declares.
  String get resolvedId => id ?? snakeCase(name);
}

/// Emits a micro-frontend module facade for one [ModuleSpec].
class ModulePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [module].
  ModulePlugin({required this.module});

  /// The module to emit.
  final ModuleSpec module;

  @override
  String get id => 'module';

  @override
  String get name => 'Module plugin (micro-frontend feature facade)';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => const {};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final path = 'lib/src/modules/${snakeCase(module.name)}_module.dart';
    return GenerationPlan(
      operations: [FileOperation.create(path: path, content: emit())],
    );
  }

  /// The `const features` list the module composes.
  Method featuresMethod() => Method(
    (m) => m
      ..name = 'features'
      ..returns = TypeReference(
        (t) => t
          ..symbol = 'List'
          ..types.add(refer('String')),
      )
      ..body = literalList(
        module.features.map(SpecLibrary.dartStringLiteral).toList(),
      ).code,
  );

  /// `String get id` for the lifecycle facade.
  Method idGetter() => Method(
    (m) => m
      ..name = 'id'
      ..type = MethodType.getter
      ..annotations.add(refer('override'))
      ..returns = refer('String')
      ..body = SpecLibrary.dartStringLiteral(module.resolvedId).code,
  );

  /// `Set<String> get dependsOn` for the lifecycle facade.
  Method dependsOnGetter() => Method(
    (m) => m
      ..name = 'dependsOn'
      ..type = MethodType.getter
      ..annotations.add(refer('override'))
      ..returns = TypeReference(
        (t) => t
          ..symbol = 'Set'
          ..types.add(refer('String')),
      )
      ..body = literalConstSet(module.dependsOn.toSet()).code,
  );

  /// `void registerDescriptors(ZfaTypeRegistry registry)` for the lifecycle
  /// facade: one `registry.register(<descriptor>)` per declared descriptor.
  Method registerDescriptorsMethod() => Method(
    (m) => m
      ..name = 'registerDescriptors'
      ..annotations.add(refer('override'))
      ..returns = refer('void')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'registry'
            ..type = refer(
              'ZfaTypeRegistry',
              'package:zuraffa_core/zuraffa_core.dart',
            ),
        ),
      )
      ..body = Block.of([
        for (final descriptor in module.descriptors)
          Code('registry.register($descriptor);'),
      ]),
  );

  /// `void configure(ZfaBootstrapBuilder builder)` for the lifecycle facade.
  Method configureMethod() => Method(
    (m) => m
      ..name = 'configure'
      ..annotations.add(refer('override'))
      ..returns = refer('void')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'builder'
            ..type = refer(
              'ZfaBootstrapBuilder',
              'package:zuraffa_core/zuraffa_core.dart',
            ),
        ),
      )
      ..body = Block(),
  );

  /// `Future<Result<void, AppFailure>> start(ZfaContext context)` for the
  /// lifecycle facade.
  Method startMethod() => Method(
    (m) => m
      ..name = 'start'
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..returns = TypeReference(
        (t) => t
          ..symbol = 'Future'
          ..types.add(
            TypeReference(
              (r) => r
                ..symbol = 'Result'
                ..types.addAll([
                  refer('void'),
                  refer('AppFailure', 'package:zuraffa_core/zuraffa_core.dart'),
                ]),
            ),
          ),
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'context'
            ..type = refer(
              'ZfaContext',
              'package:zuraffa_core/zuraffa_core.dart',
            ),
        ),
      )
      ..body = const Code('return const Ok<void, AppFailure>(null);'),
  );

  /// `Future<void> stop()` for the lifecycle facade.
  Method stopMethod() => Method(
    (m) => m
      ..name = 'stop'
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..returns = refer('Future<void>')
      ..body = Block(),
  );

  /// The `<name>Module` class.
  Class moduleClass() => Class((b) {
    b
      ..name = '${module.name}Module'
      ..modifier = ClassModifier.final$;
    if (module.lifecycle) {
      b
        ..extend = refer('ZfaModule', 'package:zuraffa_core/zuraffa_core.dart')
        ..constructors.add(Constructor((c) => c..constant = true))
        ..methods.addAll([
          idGetter(),
          dependsOnGetter(),
          registerDescriptorsMethod(),
          configureMethod(),
          startMethod(),
          stopMethod(),
          featuresMethod(),
        ]);
    } else {
      b.methods.add(featuresMethod());
    }
  });

  /// Emits the module as a standalone compilation unit.
  String emit() =>
      CodeBuilderFactory.emit(Library((b) => b..body.add(moduleClass())));
}
