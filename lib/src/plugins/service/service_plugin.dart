/// The `service` plugin: emits a pure-Dart `<Capability>Service` contract for
/// each requested capability.
library;

import 'package:code_builder/code_builder.dart';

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

  /// The library that declares the capability's intent/result contract types
  /// (e.g. `lib/src/domain/services/pricing_contract.dart`), re-exported by the
  /// emitted service so every module that imports the service — the DI module's
  /// reaction and the provider's overrides — resolves the contract types
  /// (arrrrny/zuraffa_codegen#2563 review finding 2). Null: no re-export
  /// (current behavior).
  final String? contractImportUri;

  /// Creates a service spec.
  const ServiceSpec({
    required this.capability,
    required this.methods,
    this.contractImportUri,
  });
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
          // The service is the contract's public face: when the spec names the
          // intent/result contract library, the emitted service imports it (its
          // method signatures resolve) AND re-exports it, so the DI module's
          // reaction and the provider's overrides — both of which import the
          // service — resolve the contract types without a second import
          // (arrrrny/zuraffa_codegen#2563 review finding 2).
          content: _serviceLibrary(spec),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  /// The emitted service library for [spec], with the capability contract
  /// re-exported when [ServiceSpec.contractImportUri] is named: the service
  /// imports the contract (its method signatures resolve) and re-exports it,
  /// so the DI module's reaction and the provider's overrides resolve the
  /// contract types through their service import.
  String _serviceLibrary(ServiceSpec spec) {
    final base = ServiceFactory.serviceInterface(spec.capability, spec.methods);
    final uri = spec.contractImportUri;
    if (uri == null) return CodeBuilderFactory.emit(base);
    // Rebuild with the contract imported (the method signatures resolve) and
    // re-exported (the DI module and provider resolve it through the service
    // import) — a derived Library, not a mutation of the built one.
    final library = Library(
      (b) => b
        ..directives.addAll([
          ...base.directives,
          Directive.import(uri),
          Directive.export(uri),
        ])
        ..body.addAll(base.body),
    );
    return CodeBuilderFactory.emit(library);
  }
}
