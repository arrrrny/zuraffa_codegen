// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
part of 'di_bootstrap_factory.dart';

extension DiBootstrapCoreEmitters on DiBootstrapFactory {
  String emitBootstrap(DiBootstrapSpec spec, {String? coreVersion}) =>
      _format(_emitLibrary(_bootstrapLibrary(spec, coreVersion ?? layerLine)));

  /// Renders [library] to unformatted Dart source.
  String _emitLibrary(Library library) => library
      .accept(DartEmitter(orderDirectives: true, useNullSafetySyntax: true))
      .toString();

  /// The one bootstrap library both emission paths share.
  ///
  /// The package emitter writes the container as its own artifact and imports
  /// it ([DiBootstrapSpec.includeContainer] is `false` there); an application
  /// receives one library, so the container class is declared beside the
  /// bootstrap.
  Library _bootstrapLibrary(
    DiBootstrapSpec spec,
    String coreVersion,
  ) => Library((lib) {
    lib.directives.addAll(_imports(spec));
    lib.body.addAll(<Spec>[
      _buildClass(spec, coreVersion),
      // The kernel owns this contract from 8.0.0-dev.34 on (zuraffa_core#291);
      // declaring it beside the kernel's is a name collision at every import
      // site that names both libraries, not a harmless local shadow.
      if (!kernelShipsModuleContract(coreVersion)) _moduleClass(),
      if (spec.includeContainer) _containerClass(),
      _startupReportClass(),
    ]);
  });

  /// Formats [source] with the configured formatter.
  String _format(String source) =>
      (formatter ??
              DartFormatter(
                languageVersion: DartFormatter.latestLanguageVersion,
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
        // The split root + part emission (#1878) on the package/self-host
        // path; the single-file view stays behind `emitBootstrap`.
        files.addAll(emitBootstrapFiles(bootstrapSpec, coreVersion));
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
          Directive.import(_coreUrl),
          // The adapter/outbox maps are bounded by `ZorphyEntityBase`, which
          // the kernel does not re-export.
          Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
        ]);
        lib.body.add(_containerClass());
      }),
      DiArtifact.zuraffaBootstrap => _bootstrapLibrary(spec, coreVersion),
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
  List<Directive> _imports(DiBootstrapSpec spec) {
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
    add('package:zorphy_annotation/zorphy_annotation.dart');
    add('package:zuraffa_core/durable.dart');
    add('package:zuraffa_core/runtime.dart');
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
    return <Directive>[
      for (final entry in shows.entries)
        Directive.import(entry.key, show: entry.value ?? const <String>[]),
    ];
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
      ];

  /// The instance fields of [ZuraffaBootstrap], in declaration order.
}
