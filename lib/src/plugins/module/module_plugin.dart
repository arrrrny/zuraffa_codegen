/// The micro-frontend module plugin (ZCG-010 / issue #44).
///
/// Emits a module facade that composes feature contracts into one
/// micro-frontend surface. Emission is 100% `package:code_builder`,
/// deterministic, and free of any Flutter / `nocterm` import (AGENTS.md 2, 6).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';

/// One micro-frontend module the plugin emits.
class ModuleSpec {
  /// Creates a module named [name] composing [features].
  const ModuleSpec({required this.name, this.features = const []});

  /// The module name, e.g. `'Catalog'`; the class is `<name>Module`.
  final String name;

  /// The feature contract ids the module composes, e.g. `'product'`.
  final List<String> features;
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

  /// The `const features` list the module composes.
  Method featuresMethod() => Method(
    (m) => m
      ..name = 'features'
      ..returns = TypeReference(
        (t) => t
          ..symbol = 'List'
          ..types.add(refer('String')),
      )
      ..body = literalList(module.features.map(literalString).toList()).code,
  );

  /// The `<name>Module` class.
  Class moduleClass() => Class(
    (b) => b
      ..name = '${module.name}Module'
      ..modifier = ClassModifier.final$
      ..methods.add(featuresMethod()),
  );

  /// Emits the module as a standalone compilation unit.
  String emit() =>
      CodeBuilderFactory.emit(Library((b) => b..body.add(moduleClass())));
}
