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
import '../../core/context/file_system.dart';
import '../../core/errors/zfa_misuse_error.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import '../../make/type_library_resolver.dart';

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
    this.imports = const [],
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

  /// Import URIs emitted alongside the facade, e.g. the library of a descriptor
  /// receiver (`'package:app/product.dart'` for `Product.descriptor`). Direct
  /// callers of [ModulePlugin.emit] supply these; [ModulePlugin.plan] also
  /// resolves the receivers from its root when it is set.
  final List<String> imports;

  /// Whether the emitted facade is a v8 [ZfaModule] lifecycle unit.
  final bool lifecycle;

  /// The module id the emitted class declares.
  String get resolvedId => id ?? snakeCase(name);
}

/// Emits a micro-frontend module facade for one [ModuleSpec].
class ModulePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [module].
  ModulePlugin({required this.module, this.root});

  /// The module to emit.
  final ModuleSpec module;

  /// The package root descriptor receivers are resolved against, or null to
  /// rely on [ModuleSpec.imports] alone. [ModulePlugin.plan] falls back to the
  /// root of the session [GenerationContext] when this is null, which is how
  /// the CLI resolves a descriptor's receiver import.
  final String? root;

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
    final directives = <Directive>[
      for (final uri in module.imports) Directive.import(uri),
    ];
    final root = this.root ?? _rootFrom(context);
    if (root != null) {
      directives.addAll(await _resolveDescriptorDirectives(root));
    }
    return GenerationPlan(
      operations: [
        FileOperation.create(
          path: path,
          content: CodeBuilderFactory.emit(_library(directives)),
        ),
      ],
    );
  }

  /// The session root when the context's filesystem is a rooted disk
  /// filesystem, else null. The CLI builds a rooted context, so the plugin
  /// resolves descriptor receivers there without any wiring change; an
  /// in-memory context carries no root and relies on [ModuleSpec.imports].
  String? _rootFrom(GenerationContext context) {
    final fs = context.fileSystem;
    return fs is DefaultFileSystem ? fs.root : null;
  }

  /// Splits a descriptor expression into its optional import prefix and type:
  /// `'Product.descriptor'` → `(null, 'Product')`,
  /// `'z.Product.descriptor'` → `('z', 'Product')`.
  ({String? prefix, String type}) _splitDescriptor(String descriptor) {
    final match = RegExp(r'^(?:([\w$]+)\.)?([\w$]+)\.descriptor$')
        .firstMatch(descriptor.trim());
    if (match == null) return (prefix: null, type: descriptor.trim());
    return (prefix: match.group(1), type: match.group(2)!);
  }

  /// Resolves the import directive for every distinct descriptor receiver
  /// against [root], keeping each receiver's prefix as an import alias. A
  /// receiver no library declares is skipped rather than emitted broken; an
  /// ambiguous one is a hard error (which library to import is not guessable).
  Future<List<Directive>> _resolveDescriptorDirectives(String root) async {
    final receivers = <({String? prefix, String type})>{
      for (final descriptor in module.descriptors) _splitDescriptor(descriptor),
    };
    if (receivers.isEmpty) return const [];
    final types = receivers.map((r) => r.type).toSet().toList()..sort();
    final resolution = await TypeLibraryResolver(root: root).resolve(types);
    if (resolution.ambiguous.isNotEmpty) {
      throw ZfaMisuseError(
        'descriptor receiver(s) declared by multiple libraries: '
        '${resolution.ambiguous.entries.map((e) => '${e.key} (${e.value.join(', ')})').join(', ')}',
        fixHint:
            'keep one declaration of the receiver reachable from the app, '
            'or alias the import you mean',
      );
    }
    final directives = <Directive>[];
    for (final receiver in receivers) {
      final uri = resolution.imports[receiver.type];
      if (uri == null) continue;
      directives.add(
        receiver.prefix == null
            ? Directive.import(uri)
            : Directive.import(uri, as: receiver.prefix),
      );
    }
    return directives;
  }

  /// The module class inside a library carrying [directives].
  Library _library(List<Directive> directives) => Library((b) {
    b.directives.addAll(directives);
    b.body.add(moduleClass());
  });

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

  /// Emits the module as a standalone compilation unit carrying
  /// [ModuleSpec.imports]. Receiver resolution is asynchronous and lives in
  /// [plan]; a synchronous caller that needs receiver imports supplies them
  /// via [ModuleSpec.imports].
  String emit() => CodeBuilderFactory.emit(
    _library([for (final uri in module.imports) Directive.import(uri)]),
  );
}
