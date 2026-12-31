/// `DiPlugin` — the v8 two-axis dependency-injection emitter.
///
/// For every [EntityDescriptor] it plans an `<entity>_module.dart` that
/// registers `<Entity>.descriptor` in a [ZfaTypeRegistry] (the AOT reflection
/// seam every generic container resolves metadata through), and one
/// `app_composition.dart` holding the compile-time composition root: the
/// `ZuraffaBootstrap`, every planned module and the repository ports the tree
/// actually carries, constructor-injected with no service locator.
///
/// A configured [capabilities] list additionally plans a `<capability>_module`
/// binding `<Capability>Service` to `<Driver><Capability>Provider`, and wires
/// declarative [ZfaReaction] rules onto a [ZfaReactionBus]. Emission is 100%
/// `package:code_builder` (zero `StringBuffer`) and deterministic.
///
/// The module never names an artifact no step generated: the `Remote` / `Local`
/// data-source axes are gone because no v8 emitter produces those types, and
/// the abstract repository contract cannot be constructed from data sources
/// (zuraffa_codegen#500).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/naming.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
part 'di_plugin_part.dart';

/// One capability service the DI module binds to a provider.
class CapabilityBinding {
  /// The clean capability name, e.g. `'Pricing'`.
  final String name;

  /// The driver prefix the provider is named after, e.g. `'Stripe'`.
  final String driver;

  /// Creates a capability binding.
  const CapabilityBinding({required this.name, this.driver = 'Default'});

  /// The `<Capability>Service` contract name.
  String get serviceName => '${name}Service';

  /// The `<Driver><Capability>Provider` implementation name.
  String get providerName => '$driver${name}Provider';

  /// The `Mock<Capability>Provider` the test/preview world binds.
  String get mockProviderName => 'Mock${name}Provider';

  /// The snake_case module stem.
  String get snakeName => snakeCase(name);
}

/// The two-axis DI emitter.
class _CompositionModule {
  const _CompositionModule(
    this.className,
    this.field,
    this.isEntity,
    this.stem,
  );

  final String className;

  final String field;

  final bool isEntity;

  final String stem;
}

/// One repository port the composition holds, with the import that resolves it.
class _CompositionRepository {
  const _CompositionRepository(this.field, this.type, this.importUri);

  final String field;

  final String type;

  final String importUri;
}

/// The module stem from a module class name: `ProductModule` → `product`.
String _stemFromClassName(String className) =>
    snakeCase(className.substring(0, className.length - 'Module'.length));

/// The entity name from a repository type: `ProductRepository` → `Product`.
String _entityNameFromRepository(String type) =>
    type.substring(0, type.length - 'Repository'.length);

/// The entity name from a module class name: `ProductModule` → `Product`.
String _entityName(String className) =>
    className.substring(0, className.length - 'Module'.length);
