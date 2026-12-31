// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
part of 'di_bootstrap_factory.dart';

extension DiBootstrapCoreEmitters on DiBootstrapFactory {
  /// The bootstrap SINGLE file for [spec] — the app-composition view
  /// (zuraffa_codegen#1866): the full `run` body inlined, headerless, no part
  /// directive. Byte-identical to the pre-#1878 single file (golden-pinned in
  /// the self-host suite). The package/self-host path uses
  /// [emitBootstrapFiles] for the root+part split under the proof.v2 header.
  String emitBootstrap(DiBootstrapSpec spec, {String? coreVersion}) => _format(
    _emitLibrary(_bootstrapSingleLibrary(spec, coreVersion ?? layerLine)),
  );

  /// Renders [library] to unformatted Dart source.
  String _emitLibrary(Library library) => library
      .accept(DartEmitter(orderDirectives: true, useNullSafetySyntax: true))
      .toString();

  /// The root library of the split bootstrap emission (zuraffa_codegen#1866,
  /// with the #2020 facade part): the proof.v2 header, the imports every part
  /// shares, the `part` directives, and the optional kernel-module and
  /// container classes and `ZfaStartupReport`. The `ZuraffaBootstrap` facade
  /// class — the root's largest cohesive chunk (~420 LOC for the real
  /// zuraffa_core target) — moved into its own `facade.dart` part (#2020) so
  /// the root stays under the 450-LOC cap; the composition body is in the
  /// `lifecycle.dart` part.
  Library _bootstrapLibrary(
    DiBootstrapSpec spec,
    String coreVersion, [
    String rootPath = _facadeRootPath,
  ]) => Library((lib) {
    lib.directives.addAll([
      ..._imports(spec, coreVersion),
      Directive.part(_partRelativeToRoot(rootPath)),
      Directive.part(_facadePartRelativeToRoot(rootPath)),
    ]);
    lib.body.addAll(<Spec>[
      // #2020: the facade class lives in `zuraffa_bootstrap/facade.dart`, not
      // the root, so the root stays <= 450 LOC.
      if (!kernelShipsModuleContract(coreVersion)) _moduleClass(),
      if (spec.includeContainer) _containerClass(),
      _startupReportClass(),
      // #2100: the policy enum lives in the root so the facade part (the
      // ZuraffaBootstrap class) and the lifecycle part see it; gated so an
      // old kernel's root is byte-identical.
      if (kernelShipsBackgroundSchedulerPort(coreVersion))
        _backgroundShutdownPolicyEnum(),
      // #2020 fix (#2556): the three private statics live in the ROOT as
      // top-level functions so the facade class stays under the 450-LOC cap
      // (zuraffa_core#575); the parts see them unqualified (same library).
      _sortModulesMethod(),
      _moduleFailureMethod(),
      _teardownModulesMethod(),
      _registerDescriptorsPhaseMethod(),
    ]);
  });

  /// The `zuraffa_bootstrap/facade.dart` part: the `ZuraffaBootstrap` facade
  /// class — constructor, fields, public entry points and `dispose` — the root's
  /// largest cohesive chunk (#2020). A part carries no imports (it sees the
  /// root's) and calls the private `_runBootstrap` in `lifecycle.dart`; the
  /// emitted public API is identical to the root the #1866 split replaced.
  Library _bootstrapFacadePartLibrary(
    DiBootstrapSpec spec,
    String coreVersion,
    String rootPath,
  ) => Library((lib) {
    lib.directives.add(Directive.partOf(_partOfFromPart(rootPath)));
    lib.body.addAll(<Spec>[_buildClass(spec, coreVersion)]);
  });

  /// The phase-1 (pre-store descriptor registration) as a root-level helper so
  /// the lifecycle stays under the 450-LOC cap (zuraffa_core#575). Returns a
  /// typed Err on failure (never a raw throw out of run — issue #2227); the
  /// registry is passed through on success for the caller to keep using.
  Method _registerDescriptorsPhaseMethod() => Method((m) {
    m
      ..name = '_registerDescriptorsPhase'
      ..returns = refer('Result<ZfaTypeRegistry, AppFailure>')
      ..requiredParameters.add(_param('registry', 'ZfaTypeRegistry'))
      ..requiredParameters.add(_param('orderedModules', 'List<ZfaModule>'))
      ..body = const Code(
        'try {\n'
        '  for (final module in orderedModules) {\n'
        '    module.registerDescriptors(registry);\n'
        '  }\n'
        '  return Ok<ZfaTypeRegistry, AppFailure>(registry);\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Err<ZfaTypeRegistry, AppFailure>(\n'
        '    AppFailure.from(error, stackTrace),\n'
        '  );\n'
        '}',
      );
  });

  /// The `lifecycle.dart` part: the composition root's `run` body and the
  /// private statics it shares with `dispose`, as library-level functions
  /// (zuraffa_codegen#1866). A part carries no imports — it sees the root's —
  /// and every function here is private, so the emitted public API is
  /// identical to the single-file bootstrap the split replaces.
  Library _bootstrapPartLibrary(
    DiBootstrapSpec spec,
    String coreVersion,
    String rootPath,
  ) => Library((lib) {
    lib.directives.add(Directive.partOf(_partOfFromPart(rootPath)));
    lib.body.addAll(<Spec>[_runBootstrapFunction(spec, coreVersion)]);
  });

  /// The `run` body as a top-level function: the static method's body, with
  /// the one class-static call qualified (`verifyTaskRegistryCompleteness`
  /// stays a member of the root class). The body reads no instance state
  /// (`_runBody` is the static body), so the move is a pure move.
  Method _runBootstrapFunction(DiBootstrapSpec spec, String coreVersion) {
    // The static `run` body, moved verbatim to a top-level function. It reads
    // no instance state; its three references to the class's private/public
    // statics are qualified so they resolve outside the class body
    // (zuraffa_codegen#1866).
    final body = _runBody(spec, coreVersion)
        .join('\n')
        .replaceAll(
          'verifyTaskRegistryCompleteness(',
          '${spec.className}.verifyTaskRegistryCompleteness(',
        );
    return Method(
      (m) => m
        ..name = '_runBootstrap'
        ..returns = refer('Future<Result<${spec.className}, AppFailure>>')
        ..modifier = MethodModifier.async
        ..optionalParameters.addAll(_runParameters(spec, coreVersion))
        ..body = Code(body)
        ..static = false,
    );
  }

  /// The facade root path the package emitter writes (`zuraffa_bootstrap.dart`
  /// under `lib/src/di/`).
  static const String _facadeRootPath = 'lib/src/di/zuraffa_bootstrap.dart';

  /// The `part` directive the root writes for [rootPath]'s part: the part
  /// sits in a subdirectory of the root's own directory, so the relative URI
  /// is `<stem>/lifecycle.dart`.
  static String _partRelativeToRoot(String rootPath) {
    final slash = rootPath.lastIndexOf('/');
    final file = rootPath.substring(slash + 1);
    final stem = file.substring(0, file.length - '.dart'.length);
    return '$stem/lifecycle.dart';
  }

  /// The `part of` URI the part writes for [rootPath]: one level up from the
  /// part's subdirectory to the root.
  static String _partOfFromPart(String rootPath) {
    final slash = rootPath.lastIndexOf('/');
    return '../${rootPath.substring(slash + 1)}';
  }

  /// The part path for [rootPath]: `<dir><stem>/lifecycle.dart`.
  static String _partPathFor(String rootPath) {
    final slash = rootPath.lastIndexOf('/');
    final dir = rootPath.substring(0, slash + 1);
    final file = rootPath.substring(slash + 1);
    final stem = file.substring(0, file.length - '.dart'.length);
    return '$dir$stem/lifecycle.dart';
  }

  /// The `part` directive the root writes for [rootPath]'s facade part (#2020):
  /// the facade sits in the same subdirectory as the lifecycle part.
  static String _facadePartRelativeToRoot(String rootPath) {
    final slash = rootPath.lastIndexOf('/');
    final file = rootPath.substring(slash + 1);
    final stem = file.substring(0, file.length - '.dart'.length);
    return '$stem/facade.dart';
  }

  /// The facade part path for [rootPath] (#2020): `<dir><stem>/facade.dart`.
  static String _facadePartPathFor(String rootPath) {
    final slash = rootPath.lastIndexOf('/');
    final dir = rootPath.substring(0, slash + 1);
    final file = rootPath.substring(slash + 1);
    final stem = file.substring(0, file.length - '.dart'.length);
    return '$dir$stem/facade.dart';
  }

  /// The split bootstrap emission as root + part files, keyed by path
  /// (zuraffa_codegen#1866, extended by #2020 with the facade part). The app
  /// composition writes all of them; the package emitter adds the parts
  /// alongside the root.
  Map<String, String> emitBootstrapFiles(
    DiBootstrapSpec spec, {
    String? coreVersion,
    String rootPath = _facadeRootPath,
  }) {
    final version = coreVersion ?? layerLine;
    return {
      rootPath: _format(
        _emitLibrary(_bootstrapLibrary(spec, version, rootPath)),
      ),
      _partPathFor(rootPath): _format(
        CodeBuilderFactory.emit(_bootstrapPartLibrary(spec, version, rootPath)),
      ),
      _facadePartPathFor(rootPath): _format(
        CodeBuilderFactory.emit(
          _bootstrapFacadePartLibrary(spec, version, rootPath),
        ),
      ),
    };
  }

  /// Formats [source] with the configured formatter.
  String _format(String source) =>
      (formatter ??
              DartFormatter(
                languageVersion: sdkLanguageVersion(emittedSdkConstraint),
              ))
          .format(source);

  /// Where the durable runtime backends ship relative to the package root:
  /// beside the entity CRUD `*_store_datasource.dart` files, never merged with
  /// them (issue #76 row 8).
  static const String _durableDir = 'lib/src/infrastructure/durable';

  static const String _coreUrl = 'package:zuraffa_core/zuraffa_core.dart';

  /// Plans the `package:zuraffa` DI & bootstrap files in sorted path order.
  ///
  /// The bootstrap's exhaustive `switch (persistence)` always names every
  /// sealed descriptor leaf, but only the backends in [durableBackends] ship a
  /// storage class beside it: an omitted backend's arm throws a typed
  /// `AppFailure.storage` with an actionable `--> fix:` (zuraffa_codegen#619).
  List<FileOperation> emit({
    required ZfaLayerSpec spec,
    required String coreVersion,
    List<DiArtifact> artifacts = DiArtifact.values,
    Set<DurableStorageBackend> durableBackends = DurableStorageBackend.all,
  }) {
    final bootstrapSpec = const DiBootstrapSpec(
      includeContainer: false,
      processOwnerImport:
          '../data/providers/process_idempotency_owner_provider.dart',
      jsonlStorageImport:
          '../infrastructure/durable/jsonl_durable_storage.dart',
      sqliteStorageImport:
          '../infrastructure/durable/sqlite_durable_storage.dart',
    ).withContract(spec.diContract).copyWith(durableBackends: durableBackends);
    final files = <String, String>{};
    for (final artifact in artifacts) {
      if (artifact == DiArtifact.zuraffaBootstrap) {
        // The split root + part emission (#1866) on the package/self-host
        // path, each under the facade's proof.v2 header; the single-file view
        // stays behind `emitBootstrap`.
        final split = emitBootstrapFiles(
          bootstrapSpec,
          coreVersion: coreVersion,
        );
        final header =
            '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
            '// proof.v2 | package:zuraffa | layer:3 | '
            'source:zuraffa_core@$coreVersion';
        for (final entry in split.entries) {
          files[entry.key] = '$header\n\n${entry.value}';
        }
      } else {
        files['lib/src/di/${_moduleStem(artifact)}.dart'] = _emitArtifact(
          bootstrapSpec,
          coreVersion,
          artifact,
        );
      }
    }
    if (artifacts.contains(DiArtifact.zuraffaBootstrap)) {
      final storage = const DurableStorageFactory();
      if (bootstrapSpec.emitsJsonlStorage) {
        // The jsonl backend emits as a root + part files (#1871); spread the
        // split under the durable directory so the parts sit in their own
        // subdirectory and their `part of` resolves.
        files.addAll(
          storage
              .emitJsonlDurableStorageFiles(coreVersion: coreVersion)
              .map((key, value) => MapEntry('$_durableDir/$key', value)),
        );
      }
      if (bootstrapSpec.emitsSqliteStorage) {
        // The sqlite backend emits as a root + part files (#1864/#1868);
        // spread the split under the durable directory so the parts sit in
        // their own subdirectory and their `part of` resolves.
        files.addAll(
          storage
              .emitSqliteDurableStorageFiles(coreVersion: coreVersion)
              .map((key, value) => MapEntry('$_durableDir/$key', value)),
        );
      }
    }
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  String _moduleStem(DiArtifact artifact) => switch (artifact) {
    DiArtifact.zfaContainer => 'zfa_container',
    DiArtifact.zuraffaBootstrap => 'zuraffa_bootstrap',
  };

  /// Emits one DI artifact library with the `proof.v2` provenance header.
  String _emitArtifact(
    DiBootstrapSpec spec,
    String coreVersion,
    DiArtifact artifact,
  ) {
    final library = switch (artifact) {
      DiArtifact.zfaContainer => Library((lib) {
        lib.directives.addAll(<Directive>[
          // `ZorphyEntityBase` and the supervised-intent types are re-exported
          // by zuraffa_core on the 8.0.0-dev line (the kernel no longer needs
          // a separate zorphy_annotation import; under dev.68 the extra one is
          // an `unused_import`, cf. persistence_factory compiles-clean).
          Directive.import(_coreUrl),
          // The adapter/outbox maps are bounded by `ZorphyEntityBase`, which
          // pre-dev.68 kernels do not re-export; on dev.68+ the kernel does,
          // so the direct import is redundant (zuraffa#2621).
          if (!kernelReexportsZorphyAnnotation(coreVersion))
            Directive.import(
              'package:zorphy_annotation/zorphy_annotation.dart',
            ),
        ]);
        lib.body.add(_containerClass());
      }),
      // #2020/#2021: `emit()` routes `zuraffaBootstrap` to `emitBootstrapFiles`
      // (root + parts) and never reaches `_emitArtifact` with it. A
      // `_bootstrapLibrary` arm here would emit a root carrying the two part
      // directives with no part files — a library that cannot compile — so
      // fail loudly instead of emitting a broken root.
      DiArtifact.zuraffaBootstrap => throw StateError(
        'DiArtifact.zuraffaBootstrap is emitted by emitBootstrapFiles '
        '(root + parts), not by _emitArtifact; routing it here would emit a '
        'root with part directives and no part files (#2020/#2021).',
      ),
    };
    final header =
        '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
        '// proof.v2 | package:zuraffa | layer:3 | '
        'source:zuraffa_core@$coreVersion';
    return '$header\n\n${CodeBuilderFactory.emit(library)}';
  }

  /// The directives the emitted library imports: only what it names, so the
  /// output carries no `unused_import` under `--fatal-infos`.
  ///
  /// `durable.dart` is strictly isolated from the runtime kernel by contract,
  /// but the resume sweep and startup report name `Result`, `AppFailure`,
  /// `ZfaTaskRecoveryOutcome` and `ZfaContext`, so both are imported.
  /// `zorphy_annotation` supplies `ZorphyIntentBase` for the
  /// supervised-intent type arguments.
  ///
  /// One import per URI: a library imported twice is a finding, and the
  /// container's `show` combinator must not be shadowed by a later plain
  /// entry for the same URI.
  List<Directive> _imports(DiBootstrapSpec spec, String coreVersion) {
    final shows = <String, List<String>?>{};
    void add(String uri, {List<String>? show}) {
      if (show == null) {
        shows.putIfAbsent(uri, () => null);
        return;
      }
      // ONE import per URI: a later `show` unions with the earlier one instead
      // of shadowing it, so two types from the same library both stay in scope.
      shows[uri] = <String>{...?shows[uri], ...show}.toList();
    }

    add('dart:async');
    // `dart:io` is read only by the file-backed storage wiring (`File(...)`),
    // so an in-memory-only emission must not import it: `dart analyze
    // --fatal-infos` reports an unused import otherwise.
    if (spec.emitsJsonlStorage || spec.emitsSqliteStorage) add('dart:io');
    // Pre-dev.68 kernels do not re-export the zorphy annotation surface; from
    // dev.68 the core barrels carry it, so the direct import is redundant
    // (zuraffa_core#564).
    final aggregateReexportsZorphy = kernelReexportsZorphyAnnotation(
      coreVersion,
    );
    if (aggregateReexportsZorphy) {
      // The aggregate barrel (added below) re-exports runtime.dart and
      // durable.dart; one import per URI, not two.
    } else {
      add('package:zorphy_annotation/zorphy_annotation.dart');
      add('package:zuraffa_core/durable.dart');
      add('package:zuraffa_core/runtime.dart');
    }
    add(
      spec.processOwnerImport,
      show: <String>['ProcessIdempotencyOwnerProvider'],
    );
    if (spec.emitsJsonlStorage) add(spec.jsonlStorageImport);
    if (spec.emitsSqliteStorage) add(spec.sqliteStorageImport);
    // The host's ONE connection is passed through as a `Database`, so the
    // bootstrap names the driver type the storage already imports (#782).
    if (spec.emitsSqliteStorage) add('package:sqlite3/sqlite3.dart');
    for (final useCase in spec.durableUseCases) {
      add(useCase.importUri);
    }
    for (final intent in spec.supervisedIntents) {
      intent.importUris.forEach(add);
    }
    for (final reaction in spec.reactions) {
      add(reaction.importUri);
    }
    spec.extraImports.forEach(add);
    if (!spec.includeContainer) {
      // `show`: the container's library (the sibling artifact, or the kernel
      // barrel an app names) exports far more than the one type the bootstrap
      // consumes, and a name it shares with `zuraffa_core` would make every
      // bare use ambiguous.
      add(spec.containerImport, show: <String>['ZfaContainer']);
    }
    final directives = <Directive>[
      for (final entry in shows.entries)
        Directive.import(entry.key, show: entry.value ?? const <String>[]),
    ];
    // From dev.68 the kernel umbrella re-exports the zorphy annotation surface
    // and the DI classes, so a bootstrap that dropped the direct
    // `zorphy_annotation` import still resolves them through the aggregate
    // (zuraffa_core#564). The kernel's own `ZuraffaBootstrap`/`ZfaContainer`
    // are hidden: the bootstrap declares its own (or imports the app's from
    // the facade), and an un-hidden umbrella import would make both ambiguous.
    if (kernelReexportsZorphyAnnotation(coreVersion)) {
      directives.add(
        Directive.import(
          'package:zuraffa_core/zuraffa_core.dart',
          hide: const <String>[
            'ZuraffaBootstrap',
            'ZfaContainer',
            'ProcessIdempotencyOwnerProvider',
            'ZfaStartupReport',
          ],
        ),
      );
    }
    return directives;
  }

  /// The `expectedDurableTaskNames` constant: one entry per durable use case.
  Field _expectedTaskNamesField(DiBootstrapSpec spec) => Field((f) {
    f
      ..name = 'expectedDurableTaskNames'
      ..static = true
      ..modifier = FieldModifier.constant
      ..type = refer('List<String>')
      ..assignment = literalConstList(<Object?>[
        for (final useCase in spec.durableUseCases) useCase.taskName,
      ], refer('String')).code;
  });

  /// A final field of [type] named [name].
  Field _finalField(String name, String type) => Field((f) {
    f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type);
  });

  /// A required named `this.` parameter initializing field [name].
  Parameter _namedThis(String name) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..required = true
      ..toThis = true;
  });

  /// A positional `this.` parameter initializing field [name].
  ///
  /// The private-field form: a named parameter may not start with `_`.
  Parameter _positionalThis(String name) => Parameter(
    (p) => p
      ..name = name
      ..toThis = true,
  );

  /// The runtime members every bootstrap exposes, in declaration order.
  ///
  /// The private name is the constructor parameter; the public name is what
  /// the application reads. `_closeStorage` has no public getter — it is only
  /// ever invoked by [DiBootstrapFactory]'s emitted `dispose`.
  static const List<({String name, String type})> _runtimeFields =
      <({String name, String type})>[
        (name: 'taskStorage', type: 'ZfaTaskStorage'),
        (name: 'idempotencyStorage', type: 'ZfaIdempotencyStorage'),
        (name: 'journalStorage', type: 'ZfaJournalStorage'),
        (name: 'outboxStorage', type: 'ZfaOutboxStorage'),
        (name: 'taskRegistry', type: 'ZfaTaskRegistry'),
        (name: 'taskRunner', type: 'ZfaTaskRunner'),
        (name: 'idempotencyStore', type: 'ZfaIdempotencyStore'),
        (name: 'intentRegistry', type: 'ZfaIntentRegistry'),
        (name: 'walJournal', type: 'ZfaWalJournal'),
        (name: 'supervisor', type: 'ZfaSupervisor'),
        // The supervisor's dead letter, exposed so a host can write or read
        // entries through the bootstrap without re-deriving them from the
        // journal (#1935). Null unless run() was given a reactionIntentCodec.
        (name: 'reactionDeadLetter', type: 'ZfaReactionDeadLetter?'),
      ];

  /// The instance fields of [ZuraffaBootstrap], in declaration order.
}
