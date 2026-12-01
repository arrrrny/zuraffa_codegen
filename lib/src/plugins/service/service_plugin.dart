/// The `service` plugin: emits a pure-Dart `<Capability>Service` contract for
/// each requested capability.
library;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/service_factory.dart';
import '../../core/builder/patterns/service_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One capability service to emit.
class ServiceSpec {
  /// The capability name (e.g. `Camera`).
  final String capability;

  /// The capability's methods.
  final List<ServiceMethodSpec> methods;

  /// Creates a service spec.
  const ServiceSpec({required this.capability, required this.methods});
}

/// Emits abstract capability-service contracts.
class ServicePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [services].
  ServicePlugin({required this.services});

  /// The services to emit.
  final List<ServiceSpec> services;

  @override
  String get id => 'service';

  @override
  String get name => 'Service Plugin';

  @override
  Set<Capability> get provides => const {};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final spec in services)
        FileOperation.create(
          path:
              'lib/src/domain/services/'
              '${snakeCase('${spec.capability}Service')}.dart',
          content: CodeBuilderFactory.emit(
            ServiceFactory.serviceInterface(spec.capability, spec.methods),
          ),
        ),
    ];
    return GenerationPlan(operations: operations);
  }
}
