/// The `provider` plugin: emits a concrete `<Driver><Capability>Provider`
/// implementation of a capability service for each requested driver.
library;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/service_factory.dart';
import '../../core/builder/patterns/service_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One provider to emit: a driver implementing a capability.
class ProviderSpec {
  /// The driver name (e.g. `AvFoundation`).
  final String driver;

  /// The capability the driver implements.
  final String capability;

  /// The capability's methods the provider implements.
  final List<ServiceMethodSpec> methods;

  /// Creates a provider spec.
  const ProviderSpec({
    required this.driver,
    required this.capability,
    required this.methods,
  });
}

/// Emits concrete driver providers under `data/providers/`.
class ProviderPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [providers].
  ProviderPlugin({required this.providers});

  /// The providers to emit.
  final List<ProviderSpec> providers;

  @override
  String get id => 'provider';

  @override
  String get name => 'Provider Plugin';

  @override
  Set<Capability> get provides => const {};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final spec in providers)
        FileOperation.create(
          path:
              'lib/src/data/providers/'
              '${snakeCase('${spec.driver}${spec.capability}Provider')}.dart',
          content: CodeBuilderFactory.emit(
            ServiceFactory.provider(spec.driver, spec.capability, spec.methods),
          ),
        ),
    ];
    return GenerationPlan(operations: operations);
  }
}
