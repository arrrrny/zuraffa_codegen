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
final class DiPlugin extends ZuraffaCodegenPlugin {
  /// Creates a DI plugin for [entities] and optional [capabilities].
  DiPlugin({
    required this.entities,
    this.capabilities = const [],
    this.mockFirst = false,
  });

  /// The entities to emit `<entity>_module.dart` for.
  final List<EntityDescriptor> entities;

  /// The capability services to bind to providers.
  final List<CapabilityBinding> capabilities;

  /// Bind capability services to their mock providers (the mock/test world).
  ///
  /// Entity modules are unaffected: their one binding takes the generated
  /// repository contract, so there is no data-source axis to swap.
  final bool mockFirst;

  @override
  String get id => 'di';

  @override
  String get name => 'v8 DI emitter';

  @override
  Set<Capability> get provides => {Capability.di};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    _rejectNameCollisions();

    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path: 'lib/src/di/${entity.snakeName}_module.dart',
          spec: _entityModule(entity),
        ),
      for (final capability in capabilities)
        generatedFile(
          path: 'lib/src/di/${capability.snakeName}_module.dart',
          spec: _capabilityModule(capability),
        ),
    ];

    // The shared composition is created the first time and updated after, so a
    // sequential re-run merges the earlier modules instead of re-creating the
    // path the transaction would reject; a composition already staged by a
    // sibling step in this same run is not re-staged (the transaction rejects
    // one path twice), and its merged content is carried in the store
    // (arrrrny/zuraffa_codegen#2207).
    final diskContent = context.fileSystem.existsSync(_compositionPath)
        ? context.fileSystem.readSync(_compositionPath)
        : null;
    final stagedInRun =
        context.store
            .getOrNull<Set<String>>(plannedOutputPathsKey)
            ?.contains(_compositionPath) ??
        false;
    // When the composition is already staged in this run the on-disk file is
    // still the pre-batch content (the run commits once), so the store — not
    // the stale disk copy — carries the merged-so-far composition a sibling
    // step builds on.
    final previous = stagedInRun
        ? (context.store.getOrNull<String>(_compositionContentKey) ??
              diskContent)
        : diskContent;
    final composition = CodeBuilderFactory.emit(
      _appComposition(context, previous),
    );
    if (stagedInRun) {
      // Supersede the staged composition operation with the fully merged
      // content: the batch commits once, so a second operation on the path
      // would be a duplicate the transaction rejects. The runner replaces the
      // staged operation with this content before it commits (arrrrny/
      // zuraffa_codegen#2207, review finding 1).
      final replacements = <String, String>{
        ...?context.store.getOrNull<Map<String, String>>(
          pendingPathReplacementsKey,
        ),
        _compositionPath: composition,
      };
      context.store.set(pendingPathReplacementsKey, replacements);
    } else if (diskContent != null) {
      operations.add(
        FileOperation.update(
          path: _compositionPath,
          content: composition,
          previousContent: diskContent,
        ),
      );
    } else {
      operations.add(
        FileOperation.create(path: _compositionPath, content: composition),
      );
    }
    // Carry the composed content forward so a sibling step in the same run
    // merges into it instead of staging a second operation on the shared path.
    context.store.set(_compositionContentKey, composition);

    return GenerationPlan(operations: operations);
  }

  static const String _compositionPath = 'lib/src/di/app_composition.dart';

  /// Store key carrying the composition content an earlier step of this run
  /// staged, so a sibling step merges into it instead of re-creating the path.
  static const String _compositionContentKey = 'di.appCompositionContent';

  /// Rejects an entity/capability name collision: two modules would share a
  /// path and a class name, emitting a duplicate file and a duplicate field in
  /// the composition (arrrrny/zuraffa_codegen#2207).
  void _rejectNameCollisions() {
    final owners = <String, String>{};
    void claim(String path, String owner) {
      final prior = owners[path];
      if (prior != null) {
        throw ZfaMisuseError(
          'DI module collision: "$prior" and "$owner" both emit $path',
          fixHint:
              'Rename one of the colliding entities/capabilities so their '
              'module stems differ, then re-run.',
        );
      }
      owners[path] = owner;
    }

    for (final entity in entities) {
      claim('lib/src/di/${entity.snakeName}_module.dart', entity.name);
    }
    for (final capability in capabilities) {
      claim('lib/src/di/${capability.snakeName}_module.dart', capability.name);
    }
  }

  Library _entityModule(EntityDescriptor entity) {
    final entityImport =
        '../domain/entities/${entity.snakeName}/${entity.snakeName}.dart';

    final registryBody = method(
      name: 'register${entity.name}Module',
      returns: refer('void'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'registry'
            ..type = core('ZfaTypeRegistry'),
        ),
      ],
      // `ZfaTypeRegistry.register` takes the descriptor itself; it declares no
      // type parameter (zuraffa_codegen#500).
      body: 'registry.register(${entity.descriptorName});',
    );

    return Library((b) {
      b.directives.add(Directive.import(entityImport));
      b.body.add(
        finalClass(
          name: '${entity.name}Module',
          methods: <Method>[registryBody],
        ),
      );
    });
  }

  /// Whether [path] exists on disk or was planned by an earlier step of this
  /// same make run (a plugin plans before the transaction commits).
  bool _artifactExists(GenerationContext context, String path) =>
      context.fileSystem.existsSync(path) ||
      (context.store
              .getOrNull<Set<String>>(plannedOutputPathsKey)
              ?.contains(path) ??
          false);

  /// The app-emitted bootstrap library's file name, or `null` when the tree
  /// carries none.
  ///
  /// `zfa app` emits `lib/src/app/<name>_bootstrap.dart`, whose app-local
  /// `ZuraffaBootstrap` is a `final` class unrelated to the kernel's
  /// same-named one: a composition typed against the kernel can never hold the
  /// application's boot (zuraffa_codegen#1314). The composition therefore
  /// names the app's declared type whenever that library exists, and only
  /// falls back to the kernel's in a tree with no application bootstrap.
  String? _appBootstrapFile(GenerationContext context) {
    final entries = context.fileSystem.listSync('lib/src/app').toList()..sort();
    final candidates = <String>[];
    for (final entry in entries) {
      final name = entry.split(RegExp(r'[/\\]')).last;
      if (name.endsWith('_bootstrap.dart')) candidates.add(name);
    }
    // `zfa app` writes exactly `<manifest.name>_bootstrap.dart`, and the
    // pubspec carries that name. Generation never deletes stale outputs, so
    // after an app rename the sorted glob can return a leftover bootstrap
    // whose `ZuraffaBootstrap` is the wrong type (or another class entirely).
    // Prefer the declared name; keep the glob as the fallback for trees whose
    // pubspec is absent or names no matching file.
    final packageName = GenerationContext.packageNameOf(context.pubspec);
    final own = packageName == null ? null : '${packageName}_bootstrap.dart';
    if (own != null && candidates.contains(own)) return own;
    return candidates.isEmpty ? null : candidates.first;
  }

  Library _capabilityModule(CapabilityBinding capability) {
    final provider = mockFirst
        ? capability.mockProviderName
        : capability.providerName;
    final bindMethod = method(
      name: 'bind${capability.name}Service',
      returns: refer(capability.serviceName),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'provider'
            ..type = refer(provider),
        ),
      ],
      body: 'return provider;',
    );

    /// The reaction wiring for the capability, emitted as a valid call to the
    /// kernel's real signature `onSuccess<I, O>(toIntent, {reactionId})`:
    /// two type arguments, the pass-through callback positional, and the stable
    /// id named. The previous emission passed three type arguments, a
    /// nonexistent `toIntent:` named parameter, no service/provider imports and
    /// an unused facade alias, so the generated module did not compile
    /// (arrrrny/zuraffa_codegen#2207).
    final reactionBody =
        'bus.onSuccess<${capability.name}Intent, ${capability.name}Result>('
        '(intent, result) => intent, '
        "reactionId: '${capability.snakeName}_then');";

    final reactionMethod = method(
      name: 'wire${capability.name}Reactions',
      returns: refer('void'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'bus'
            ..type = core('ZfaReactionBus'),
        ),
      ],
      body: reactionBody,
    );

    return Library((b) {
      // The kernel runtime comes from the Layer 3 facade, unaliased: the
      // generated body names `ZfaReactionBus` directly and the old `as zfa`
      // alias was unused (an analyzer failure under --fatal-infos).
      b.directives.add(Directive.import('package:zuraffa/zuraffa.dart'));
      // The service contract and the driver provider the binding and the
      // reaction reference, by the paths the provider/service plugins emit.
      b.directives.add(
        Directive.import(
          '../domain/services/${snakeCase('${capability.name}Service')}.dart',
        ),
      );
      b.directives.add(
        Directive.import(
          '../data/providers/'
          '${snakeCase('${capability.driver}${capability.name}Provider')}.dart',
        ),
      );
      b.body.add(
        finalClass(
          name: '${capability.name}Module',
          methods: [bindMethod, reactionMethod],
        ),
      );
    });
  }

  /// The compile-time composition root: every module the DI plugin planned,
  /// plus the repository ports the tree actually carries, as constructor
  /// parameters. Nothing here resolves by `Type` at runtime.
  ///
  /// This replaces the per-entity `bind<Entity>Repository(r) => r` identity
  /// method: a binding that returned its only argument wired nothing. The
  /// composition is a real object an application constructs once and reads
  /// typed fields from, and [compose] is the one place module instances are
  /// built.
  Library _appComposition(GenerationContext context, String? previousContent) {
    // Merged lists: the current step's entries first, then any module or port
    // an earlier run wired that this step does not know about, so a re-run or a
    // second `di:` step preserves the earlier composition instead of replacing
    // it (arrrrny/zuraffa_codegen#2207). Current entries win on a name clash.
    final modules = <_CompositionModule>[
      for (final entity in entities)
        _CompositionModule(
          '${entity.name}Module',
          '${_lowerFirst(entity.name)}Module',
          true,
          entity.snakeName,
        ),
      for (final capability in capabilities)
        _CompositionModule(
          '${capability.name}Module',
          '${_lowerFirst(capability.name)}Module',
          false,
          capability.snakeName,
        ),
    ];
    final repositories = <_CompositionRepository>[
      for (final entity in entities)
        if (_artifactExists(
          context,
          'lib/src/domain/repositories/${entity.snakeName}_repository.dart',
        ))
          _CompositionRepository(
            '${_lowerFirst(entity.name)}Repository',
            entity.repositoryName,
            '../domain/repositories/${entity.snakeName}_repository.dart',
          ),
    ];
    if (previousContent != null) {
      final registeredClasses = <String>{};
      for (final match in RegExp(
        r'(\w+)\.register(\w+Module)\(registry\);',
      ).allMatches(previousContent)) {
        registeredClasses.add(match.group(2)!);
      }
      final seenClasses = {for (final m in modules) m.className};
      final seenTypes = {for (final r in repositories) r.type};
      for (final match in RegExp(
        r'final (\w+Module) (\w+);',
      ).allMatches(previousContent)) {
        final className = match.group(1)!;
        if (seenClasses.contains(className)) continue;
        modules.add(
          _CompositionModule(
            className,
            match.group(2)!,
            registeredClasses.contains(className),
            _stemFromClassName(className),
          ),
        );
        seenClasses.add(className);
      }
      for (final match in RegExp(
        r'final (\w+Repository) (\w+);',
      ).allMatches(previousContent)) {
        final type = match.group(1)!;
        if (seenTypes.contains(type)) continue;
        repositories.add(
          _CompositionRepository(
            match.group(2)!,
            type,
            '../domain/repositories/'
            '${snakeCase(_entityNameFromRepository(type))}_repository.dart',
          ),
        );
        seenTypes.add(type);
      }
    }

    final moduleTypes = [for (final m in modules) m.className];
    final moduleFields = [for (final m in modules) m.field];
    final moduleStems = [for (final m in modules) m.stem];
    final registerCalls = [
      for (final m in modules)
        if (m.isEntity)
          '${m.field}.register${_entityName(m.className)}Module(registry);',
    ];

    final appBootstrap = _appBootstrapFile(context);

    return Library((b) {
      b.directives.addAll(<Directive>[
        // The Layer 3 facade: it re-exports the kernel's `runtime.dart` /
        // `durable.dart` barrels (zuraffa_codegen#591), so the
        // `ZuraffaBootstrap` / `ZfaTypeRegistry` this file names resolve here.
        // A `package:zuraffa_core/zuraffa_core.dart` import beside it is
        // redundant, and the compiles-clean gates run `dart analyze
        // --fatal-infos`, where an unused or unnecessary import is a failure.
        //
        // When the application emitted its own bootstrap, the composition
        // names THAT declaration: the kernel's same-named class is an
        // unrelated `final` type an application boot value can never be
        // (zuraffa_codegen#1314). The kernel import then narrows to what the
        // file still reads from it, and disappears when it reads nothing.
        if (appBootstrap == null)
          Directive.import('package:zuraffa/zuraffa.dart')
        else ...[
          if (registerCalls.isNotEmpty)
            Directive.import(
              'package:zuraffa/zuraffa.dart',
              show: const ['ZfaTypeRegistry'],
            ),
          Directive.import('../app/$appBootstrap'),
        ],
        for (final stem in moduleStems) Directive.import('${stem}_module.dart'),
        for (final repository in repositories)
          Directive.import(repository.importUri),
      ]);
      b.body.add(
        Class((c) {
          c
            ..docs.add(
              '/// The compile-time composition root: every DI module and every\n'
              '/// repository port the application was generated with, held as a\n'
              '/// typed final field. There is no service locator.',
            )
            ..name = 'AppComposition'
            ..modifier = ClassModifier.final$
            ..fields.addAll(<Field>[
              _finalField('bootstrap', 'ZuraffaBootstrap'),
              for (var i = 0; i < moduleTypes.length; i++)
                _finalField(moduleFields[i], moduleTypes[i]),
              for (final repository in repositories)
                _finalField(repository.field, repository.type),
            ])
            ..constructors.add(
              Constructor((constructor) {
                constructor
                  ..constant = true
                  ..optionalParameters.addAll(<Parameter>[
                    _namedThis('bootstrap'),
                    for (var i = 0; i < moduleTypes.length; i++)
                      _namedThis(moduleFields[i]),
                    for (final repository in repositories)
                      _namedThis(repository.field),
                  ]);
              }),
            )
            ..methods.addAll(<Method>[
              if (registerCalls.isNotEmpty)
                Method(
                  (m) => m
                    ..name = 'registerDescriptors'
                    ..returns = refer('void')
                    ..requiredParameters.add(
                      _param('registry', 'ZfaTypeRegistry'),
                    )
                    ..body = Code(registerCalls.join('\n')),
                ),
              Method(
                (m) => m
                  ..docs.add(
                    '/// Builds the composition: module instances here, ports\n'
                    '/// injected by the caller.',
                  )
                  ..name = 'compose'
                  ..static = true
                  ..returns = refer('AppComposition')
                  ..optionalParameters.addAll(<Parameter>[
                    _requiredNamed('bootstrap', 'ZuraffaBootstrap'),
                    for (final repository in repositories)
                      _requiredNamed(repository.field, repository.type),
                  ])
                  ..body = Code(
                    <String>[
                      'return AppComposition(',
                      '  bootstrap: bootstrap,',
                      for (var i = 0; i < moduleTypes.length; i++)
                        '  ${moduleFields[i]}: ${moduleTypes[i]}(),',
                      for (final repository in repositories)
                        '  ${repository.field}: ${repository.field},',
                      ');',
                    ].join('\n'),
                  ),
              ),
            ]);
        }),
      );
    });
  }

  /// [value] with its first letter lower-cased.
  static String _lowerFirst(String value) =>
      value.isEmpty ? value : '${value[0].toLowerCase()}${value.substring(1)}';

  /// A final field of [type] named [name].
  static Field _finalField(String name, String type) => Field((f) {
    f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type);
  });

  /// A required named parameter of [type] named [name].
  static Parameter _requiredNamed(String name, String type) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..required = true
      ..type = refer(type);
  });

  /// A required named `this.` parameter initializing the field [name].
  static Parameter _namedThis(String name) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..required = true
      ..toThis = true;
  });

  /// A required positional parameter of [type].
  static Parameter _param(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );
}

/// One module the composition wires, in field order: its generated class, the
/// field that holds it, whether it registers descriptors (an entity module) and
/// the file stem its sibling import uses.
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
