/// The `provider` plugin: emits a concrete `<Driver><Capability>Provider`
/// implementation of a capability service for each requested driver.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/service_factory.dart';
import '../../core/builder/patterns/service_patterns.dart';
import '../../core/builder/shared/emitter_imports.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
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
    final root = context.fileSystem.projectRoot;
    final packageName = root == null
        ? null
        : GenerationContext.packageNameOf(context.pubspec);
    final useImports = root != null && packageName != null;
    final imports = useImports
        ? await resolveEmitterImports(
            root: root,
            packageName: packageName,
            emittingDirRelativeToLib: _providerDir,
            typeNames: _referencedTypes(providers),
            conventionalRelativeFiles: _conventional(providers),
          )
        : const <String, String>{};
    final operations = <FileOperation>[
      for (final spec in providers)
        FileOperation.create(
          path: _path(spec),
          content: useImports
              ? CodeBuilderFactory.emit(
                  _providerLibraryWithResolvedImports(
                    spec,
                    imports,
                    context.lockedCoreVersion,
                  ),
                  coreVersion: context.lockedCoreVersion,
                )
              : CodeBuilderFactory.emit(
                  ServiceFactory.provider(
                    spec.driver,
                    spec.capability,
                    spec.methods,
                  ),
                ),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  /// Builds a provider library with resolved imports merged in.
  Library _providerLibraryWithResolvedImports(
    ProviderSpec spec,
    Map<String, String> imports,
    String? coreVersion,
  ) {
    final factory = ServiceFactory.provider(
      spec.driver,
      spec.capability,
      spec.methods,
    );
    final directives = <Directive>[
      Directive.import(SpecUrls.zuraffaCore),
      if (spec.methods.any((m) => m.kind == ServiceReturnKind.stream))
        Directive.import('dart:async'),
      for (final name in _referencedTypesFor(spec))
        Directive.import(imports[name]!),
    ];
    return Library(
      (b) => b
        ..comments.addAll(factory.comments)
        ..directives.addAll(directives)
        ..body.addAll(factory.body),
    );
  }

  /// The lib-relative directory the providers emit to.
  static const _providerDir = 'src/data/providers';

  /// The file one provider emits to.
  static String _path(ProviderSpec spec) =>
      'lib/src/data/providers/'
      '${snakeCase('${spec.driver}${spec.capability}Provider')}.dart';

  /// The app-defined types one provider references: the capability contract,
  /// the injected driver backend, and every method payload.
  static List<String> _referencedTypesFor(ProviderSpec spec) => [
    '${spec.capability}Service',
    '${spec.driver}Backend',
    ..._payloadTypes(spec),
  ];

  /// The union of [specs]' referenced types.
  static Set<String> _referencedTypes(List<ProviderSpec> specs) => {
    for (final spec in specs) ..._referencedTypesFor(spec),
  };

  /// The method payload types a provider's calls pass through, deduplicated.
  static List<String> _payloadTypes(ProviderSpec spec) => spec.methods
      .expand(
        (method) => [
          for (final input in method.inputs) input.type,
          method.outputType,
        ],
      )
      .toSet()
      .toList();

  /// The conventional home of the contract the same run may still be
  /// generating: `<Capability>Service` under `domain/services`. The backend and
  /// the payloads are consumer types that are on disk, so they are resolved,
  /// never faked.
  static Map<String, String> _conventional(List<ProviderSpec> specs) => {
    for (final spec in specs)
      '${spec.capability}Service':
          'src/domain/services/'
          '${snakeCase(spec.capability)}_service.dart',
  };
}
