/// The `service` plugin: emits a pure-Dart `<Capability>Service` contract for
/// each requested capability.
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
    final root = context.fileSystem.projectRoot;
    final packageName = root == null
        ? null
        : GenerationContext.packageNameOf(context.pubspec);
    final useImports = root != null && packageName != null;
    final imports = useImports
        ? await resolveEmitterImports(
            root: root,
            packageName: packageName,
            emittingDirRelativeToLib: _serviceDir,
            typeNames: _referencedTypes(services),
            conventionalRelativeFiles: const <String, String>{},
          )
        : const <String, String>{};
    final operations = <FileOperation>[
      for (final spec in services)
        FileOperation.create(
          path: _path(spec),
          content: useImports
              ? CodeBuilderFactory.emit(
                  _serviceLibraryWithResolvedImports(
                    spec,
                    imports,
                    context.lockedCoreVersion,
                  ),
                  coreVersion: context.lockedCoreVersion,
                )
              : CodeBuilderFactory.emit(
                  ServiceFactory.serviceInterface(
                    spec.capability,
                    spec.methods,
                  ),
                ),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  /// Builds a service interface library with resolved imports merged in.
  Library _serviceLibraryWithResolvedImports(
    ServiceSpec spec,
    Map<String, String> imports,
    String? coreVersion,
  ) {
    final factory = ServiceFactory.serviceInterface(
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

  /// The lib-relative directory the services emit to.
  static const _serviceDir = 'src/domain/services';

  /// The file one service emits to.
  static String _path(ServiceSpec spec) =>
      'lib/src/domain/services/'
      '${snakeCase('${spec.capability}Service')}.dart';

  /// The app-defined types one service contract references: its method
  /// payloads. The contract is the file being emitted, so it imports no
  /// self-reference; the payloads are consumer types that are on disk, so they
  /// are resolved, never faked.
  static List<String> _referencedTypesFor(ServiceSpec spec) =>
      _payloadTypes(spec);

  /// The union of [specs]' referenced types.
  static Set<String> _referencedTypes(List<ServiceSpec> specs) => {
    for (final spec in specs) ..._referencedTypesFor(spec),
  };

  /// The method payload types a service contract's signatures carry,
  /// deduplicated.
  static List<String> _payloadTypes(ServiceSpec spec) => spec.methods
      .expand(
        (method) => [
          for (final input in method.inputs) input.type,
          method.outputType,
        ],
      )
      .toSet()
      .toList();
}
