/// The `provider` plugin: emits a concrete `<Driver><Capability>Provider`
/// implementation of a capability service for each requested driver.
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

/// One provider to emit: a driver implementing a capability.
class ProviderSpec {
  /// The driver name (e.g. `AvFoundation`).
  final String driver;

  /// The capability the driver implements.
  final String capability;

  /// The capability's methods the provider implements.
  final List<ServiceMethodSpec> methods;

  /// The library declaring the driver's backend type (e.g.
  /// `StripeBackend`), imported by the emitted provider so its field and calls
  /// resolve (arrrrny/zuraffa_codegen#2563 review finding 2). Null: the backend
  /// is assumed resolvable from the existing imports (current behavior).
  final String? backendImportUri;

  /// Creates a provider spec.
  const ProviderSpec({
    required this.driver,
    required this.capability,
    required this.methods,
    this.backendImportUri,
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
          // The provider imports the driver's backend library when named, so
          // the backend field and calls resolve (review finding 2).
          content: _providerLibrary(spec),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  /// The emitted provider library for [spec], importing the driver backend
  /// library when [ProviderSpec.backendImportUri] is named.
  String _providerLibrary(ProviderSpec spec) {
    final base = ServiceFactory.provider(
      spec.driver,
      spec.capability,
      spec.methods,
    );
    final uri = spec.backendImportUri;
    if (uri == null) return CodeBuilderFactory.emit(base);
    // Rebuild with the driver backend imported so the backend field and calls
    // resolve — a derived Library, not a mutation of the built one.
    final library = Library(
      (b) => b
        ..directives.addAll([...base.directives, Directive.import(uri)])
        ..body.addAll(base.body),
    );
    return CodeBuilderFactory.emit(library);
  }
}
