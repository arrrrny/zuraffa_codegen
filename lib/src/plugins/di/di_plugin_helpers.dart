part of 'di_plugin.dart';

extension _DiPluginCompositionHelpers on DiPlugin {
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
}

String _lowerFirst(String value) =>
    value.isEmpty ? value : '${value[0].toLowerCase()}${value.substring(1)}';

/// A final field of [type] named [name].
Field _finalField(String name, String type) => Field((f) {
  f
    ..name = name
    ..modifier = FieldModifier.final$
    ..type = refer(type);
});

/// A required named parameter of [type] named [name].
Parameter _requiredNamed(String name, String type) => Parameter((p) {
  p
    ..name = name
    ..named = true
    ..required = true
    ..type = refer(type);
});

/// A required named `this.` parameter initializing the field [name].
Parameter _namedThis(String name) => Parameter((p) {
  p
    ..name = name
    ..named = true
    ..required = true
    ..toThis = true;
});

/// A required positional parameter of [type].
Parameter _param(String name, String type) => Parameter(
  (p) => p
    ..name = name
    ..type = refer(type),
);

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
