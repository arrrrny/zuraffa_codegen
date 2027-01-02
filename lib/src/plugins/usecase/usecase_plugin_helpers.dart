part of 'usecase_plugin.dart';

extension _UseCasePluginHelpers on UseCasePlugin {
  /// the factory references the token as written, so the map needs the token
  /// alongside its resolved named parts (zuraffa_codegen#2211).
  Iterable<String> _fullTypeTokens(UseCaseSpec spec) => [
    spec.intentType,
    spec.outputType,
    for (final phase in spec.phases) ...[phase.inputType, phase.outputType],
    if (spec.storeFreshness?.storeType case final String storeType) storeType,
    for (final field in spec.shell?.fields ?? const <UseCaseShellField>[])
      field.type,
    if (spec.shell?.entry case final UseCaseEntrySpec entry) ...[
      entry.returnType,
      for (final parameter in entry.parameters) parameter.type,
    ],
    ...(spec.inputIntentFields ?? const <({String name, String type})>[]).map(
      (f) => f.type,
    ),
  ];

  /// Every type name the specs reference: the named parts of intent, output,
  /// each phase's wire types and store type, plus each injected interface.
  /// Composites contribute their named parts, never the raw token
  /// (zuraffa_codegen#2211).
  Set<String> _referencedTypeNames() => <String>{
    for (final spec in usecases) ...[
      ...UseCasePatterns.namedTypesIn(spec.intentType),
      ...UseCasePatterns.namedTypesIn(spec.outputType),
      for (final phase in spec.phases) ...[
        ...UseCasePatterns.namedTypesIn(phase.inputType),
        ...UseCasePatterns.namedTypesIn(phase.outputType),
      ],
      ...spec.dependencies,
      if (spec.storeFreshness?.storeType case final String storeType)
        ...UseCasePatterns.namedTypesIn(storeType),
      for (final field in spec.shell?.fields ?? const <UseCaseShellField>[])
        ...UseCasePatterns.namedTypesIn(field.type),
      if (spec.shell?.entry case final UseCaseEntrySpec entry) ...[
        ...UseCasePatterns.namedTypesIn(entry.returnType),
        for (final parameter in entry.parameters)
          ...UseCasePatterns.namedTypesIn(parameter.type),
      ],
      ...(spec.inputIntentFields ?? const <({String name, String type})>[])
          .expand((f) => UseCasePatterns.namedTypesIn(f.type)),
    ],
  };

  /// The generated input intent class for [spec]'s `--params` field list
  /// (issue #2758): one final field per `"Type name"` pair, constructed by
  /// name. The use case's execute input is this class.
  Class _inputIntentClass(UseCaseSpec spec) {
    final fields = spec.inputIntentFields!;
    return Class((b) {
      b.name = spec.inputIntentName!;
      b.fields.addAll([
        for (final f in fields)
          Field(
            (f2) => f2
              ..name = f.name
              ..type = refer(f.type)
              ..modifier = FieldModifier.final$,
          ),
      ]);
      b.constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.addAll([
              for (final f in fields)
                Parameter(
                  (p) => p
                    ..name = f.name
                    ..type = refer(f.type),
                ),
            ])
            ..initializers.addAll([
              for (final f in fields) Code('${f.name} = ${f.name}'),
            ]),
        ),
      );
    });
  }

  /// Wraps a Class in a Library carrying [shell]'s imports/parts/body part.
  Library _wrapShell(Spec generated, UseCaseShellSpec shell, UseCaseSpec spec) {
    return Library(
      (b) => b
        ..directives.addAll([
          for (final uri in shell.imports) Directive.import(uri),
        ])
        ..directives.addAll([
          if (spec.bodyExtension)
            Directive.part(
              '${UseCasePlugin._fileStem(spec.resolvedOutputPath)}.body.dart',
            ),
          for (final part in shell.parts) Directive.part(part),
        ])
        ..body.add(generated),
    );
  }

  /// The durable factory Library with [shell]'s imports/parts merged in
  /// (zuraffa_codegen#2211).
  ///
  /// The durable factory does not accept a shell and returns a directive-free
  /// Library, so the shell's directives are the only ones merged here; the body
  /// — the task class and its registry helper — passes through unchanged.
  /// Flattening into one Library is what fixes the nested-library duplicate
  /// imports and `import`-after-`part` errors. Shell FIELDS on a durable spec
  /// are rejected in [UseCaseSpec.problems] (the factory that would apply them
  /// is out of scope), so this never sees them — they are refused loudly, never
  /// silently dropped (zuraffa_codegen#2211).
  Library _durableShell(
    Library factory,
    UseCaseShellSpec shell,
    UseCaseSpec spec,
    Map<String, String> typeImports,
  ) {
    return Library(
      (b) => b
        ..directives.addAll(factory.directives)
        ..directives.addAll([
          for (final uri in shell.imports) Directive.import(uri),
          for (final part in shell.parts) Directive.part(part),
        ])
        ..body.addAll(factory.body),
    );
  }

  /// The consumer-owned scaffold for [spec]'s body part.
  ///
  /// Every type is referenced bare: a part file carries no imports of its
  /// own, it sees the owning library's. Allocating an import here would put an
  /// `import` directive in a part, which Dart rejects.
  String _bodyScaffold(UseCaseSpec spec) {
    final entry = spec.shell?.entry;
    final instance = Parameter(
      (p) => p
        ..name = 'useCase'
        ..type = refer(spec.resolvedClassName),
    );
    final method = Method((f) {
      f
        ..name = useCaseBodyFunctionName(spec.name)
        ..requiredParameters.add(instance)
        ..body = Code(
          "throw UnimplementedError('wire the ${spec.resolvedClassName} body');",
        );
      if (entry == null) {
        f
          ..returns = UseCasePatterns.returnType(spec.outputType, spec.kind)
          ..requiredParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'intent'
                ..type = refer(spec.intentType),
            ),
            Parameter(
              (p) => p
                ..name = 'ctx'
                ..type = refer('ZfaContext'),
            ),
          ]);
        return;
      }
      f.returns = UseCasePatterns.typeReference(
        entry.returnType,
        const <String, String>{},
      );
      for (final parameter in entry.parameters) {
        final built = Parameter((p) {
          p
            ..name = parameter.name
            ..type = UseCasePatterns.typeReference(
              parameter.type,
              const <String, String>{},
            );
          if (parameter.named) {
            p
              ..named = true
              ..required = parameter.required;
          }
          if (parameter.defaultValue != null) {
            p.defaultTo = Code(parameter.defaultValue!);
          }
        });
        if (parameter.named) {
          f.optionalParameters.add(built);
        } else {
          f.requiredParameters.add(built);
        }
      }
    });
    final library = Library(
      (b) => b
        ..directives.add(
          Directive.partOf(
            '${UseCasePlugin._fileStem(spec.resolvedOutputPath)}.dart',
          ),
        )
        ..body.add(method),
    );
    return '// Consumer-owned body for ${spec.resolvedClassName}.\n'
        '// zfa make creates this file once and never rewrites it.\n'
        '${CodeBuilderFactory.emit(library)}';
  }

  /// Resolves every type the specs name to its library's import URI.
  ///
  /// A name that resolves to no library (or to more than one) is a typed
  /// diagnostic, never a plausible-looking file: the emitted use case would
  /// name a type it cannot import (zuraffa_codegen#349).
  Future<Map<String, String>> _resolveTypeImports({
    required String? packageName,
  }) async {
    final projectRoot = root;
    // A shell names types declared outside the consumer package (kernel types
    // the analyzer cannot find under lib/) with their import URI; they are
    // taken as given and merged after the resolved ones.
    final declared = <String, String>{
      for (final spec in usecases) ...?spec.shell?.typeImports,
    };
    // Composite tokens (`List<Product>`, `String?`) resolve through their named
    // parts (zuraffa_codegen#2211): the resolver sees `Product`, never the whole
    // token as one unresolvable name.
    // A `--params` field list generates its input intent beside the use case
    // (#2758), so the generated name is not a consumer type to resolve or
    // import; its field types still are and stay in the set below.
    final generatedInputIntentNames = {
      for (final spec in usecases)
        if (spec.inputIntentFields != null) spec.inputIntentName!,
    };
    final names = _referencedTypeNames()
        .difference(declared.keys.toSet())
        .difference(generatedInputIntentNames);
    // A type the use case's own library declares (a zorphy part beside the
    // shell, a type the body part declares) needs no import: importing itself
    // is a cycle. The resolver answers the owning library for a part
    // declaration, so its URI is filtered here. Only a `lib/`-prefixed path is
    // a package-internal library; any other path is not one to filter
    // (zuraffa_codegen#2211).
    final ownLibraries = <String>{
      if (packageName != null)
        for (final spec in usecases)
          if (spec.resolvedOutputPath.startsWith('lib/'))
            'package:$packageName/${spec.resolvedOutputPath.substring('lib/'.length)}',
    };
    if (projectRoot == null) return declared;
    final resolution = await TypeLibraryResolver(root: projectRoot)
        .resolve(names);
    if (!resolution.isComplete) {
      throw UnresolvedTypeException(
        useCase: usecases.map((spec) => spec.resolvedClassName).join(', '),
        resolution: resolution,
      );
    }
    final resolved = <String, String>{
      for (final entry in resolution.imports.entries)
        if (!ownLibraries.contains(entry.value)) entry.key: entry.value,
    };
    // The emitter references the full token (`List<Product>`), so the map needs
    // the token too, pointing at the library that declares one of its named
    // parts (zuraffa_codegen#2211). A token whose named parts are all dart:core
    // needs no import and is left out.
    for (final spec in usecases) {
      for (final token in _fullTypeTokens(spec)) {
        if (resolved.containsKey(token) || declared.containsKey(token)) {
          continue;
        }
        for (final named in UseCasePatterns.namedTypesIn(token)) {
          final uri = resolved[named] ?? declared[named];
          if (uri != null) {
            resolved[token] = uri;
            break;
          }
        }
      }
    }
    return {...resolved, ...declared};
  }

  /// The intent-field problems of every spec, resolved from the consumer root.
  ///
  /// Empty without a root: the intent's declared fields are only knowable from
  /// its source, and a bare plugin test has no package to read.
  Future<List<String>> _intentFieldProblems() async {
    final projectRoot = root;
    if (projectRoot == null) return const [];
    // A `--params` field list generates its input intent beside the use case
    // (#2758), so there is no existing consumer intent to audit; those specs
    // are skipped here and their fields come from the spec.
    final audited = [
      for (final spec in usecases)
        if (spec.inputIntentFields == null) spec,
    ];
    final resolution = await TypeLibraryResolver(root: projectRoot)
        .resolve({for (final spec in audited) spec.intentType});
    return [
      for (final spec in audited)
        ...IntentFieldAudit.problemsFor(
          spec,
          typeImports: resolution.imports,
          projectRoot: projectRoot,
        ),
    ];
  }
}

/// A use-case spec names a type that does not resolve to exactly one library.
///
/// Extends [ZfaMisuseError], so the CLI funnel renders its `--> fix:` line and
/// no file is committed: planning aborts before the transaction.
final class UnresolvedTypeException extends ZfaMisuseError {
  /// Describes [resolution]'s unresolved and ambiguous names for [useCase].
  UnresolvedTypeException({
    required String useCase,
    required TypeImportResolution resolution,
  }) : this._(
         'usecase "$useCase" references type(s) that do not resolve to '
         'exactly one library: ${_problems(resolution)}',
         fixHint:
             'declare each named type in exactly one library under lib/, '
             'then re-run the make',
       );

  UnresolvedTypeException._(super.message, {required super.fixHint});

  static String _problems(TypeImportResolution resolution) => <String>[
    for (final name in resolution.unresolved)
      '"$name" is declared by no library',
    for (final entry in resolution.ambiguous.entries)
      '"${entry.key}" is declared by ${entry.value.join(' and ')}',
  ].join('; ');
}
