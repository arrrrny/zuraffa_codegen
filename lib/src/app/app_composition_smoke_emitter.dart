part of 'app_composition_factory.dart';

extension _AppCompositionSmokeTest on AppCompositionFactory {
  /// The smoke test: boot under a virtual clock and in-memory persistence,
  /// then run one durable task end-to-end.
  ///
  /// The task is declared in the test itself rather than reaching for an app
  /// use case, so the smoke test compiles for any manifest: it proves the
  /// composition root boots and its runner executes a full phase. A manifest
  /// with durable tasks additionally has them registered by the bootstrap, and
  /// the boot's registry check proves that.
  String _smokeTest(AppManifest manifest, String coreVersion) {
    // The smoke test drives `ZfaVirtualClock`, which lives in the kernel's
    // testing barrel from 8.0.0-dev.34 on (kernel #294/#302). Importing only
    // the runtime barrel there leaves the symbol undefined, and importing the
    // testing barrel below there makes the import unused — both fatal.
    final kernelBarrels = kernelBarrelsFor(
      coreVersion: coreVersion,
      referencesProofMachinery: true,
    );
    // Every manifest fact gets an assertion, derived from the manifest itself
    // so the smoke test can never disagree with the barrel it imports.
    final firstRoute = manifest.routes.isEmpty ? null : manifest.routes.first;
    final firstPlugin = manifest.plugins.isEmpty
        ? null
        : manifest.plugins.first;
    final persistenceType = switch (manifest.persistence) {
      StorePersistence.sqlite => 'SqlitePersistenceDescriptor',
      StorePersistence.fileWal => 'FileWalPersistenceDescriptor',
      StorePersistence.inMemory => 'InMemoryPersistenceDescriptor',
    };
    final cacheType = AppCompositionFactory._cachePolicy(manifest.cachePolicy)
        .type;
    final facts = [
      "  test('the composition root carries every manifest fact', () {",
      '    expect(appName, ${AppCompositionFactory._dartString(manifest.name)});',
      '    expect(appCapabilities, '
          '<String>[${manifest.capabilities.map(AppCompositionFactory._dartString).join(', ')}]);',
      '    expect(appRoutes.map((route) => route.path).toList(), '
          '<String>[${manifest.routes.map((route) => AppCompositionFactory._dartString(route.path)).join(', ')}]);',
      '    expect(appRoutes.map((route) => route.name).toList(), '
          '<String>[${manifest.routes.map((route) => AppCompositionFactory._dartString(route.name)).join(', ')}]);',
      if (firstRoute != null)
        '    expect(routeAt(${AppCompositionFactory._dartString(firstRoute.path)})?.name, '
            '${AppCompositionFactory._dartString(firstRoute.name)});',
      "    expect(routeAt('/__missing__'), isNull);",
      '    expect(appPlugins, '
          '<String>[${manifest.plugins.map(AppCompositionFactory._dartString).join(', ')}]);',
      if (firstPlugin != null)
        '    expect(pluginEnabled(${AppCompositionFactory._dartString(firstPlugin)}), isTrue);',
      "    expect(pluginEnabled('__missing__'), isFalse);",
      '    expect(appSyncTransport, ${AppCompositionFactory._dartString(manifest.syncTransport)});',
      '    expect(appPersistence, isA<$persistenceType>());',
      '    expect(appCachePolicy, isA<$cacheType>());',
      '  });',
    ].join('\n');
    final library = Library((b) {
      b
        ..directives.addAll([
          Directive.import('package:test/test.dart'),
          for (final url in kernelBarrels) Directive.import(url),
          Directive.import(
            'package:${manifest.name}/src/app/${manifest.name}.dart',
          ),
        ])
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Code('''
$facts

  test('the app boots with a virtual clock and in-memory persistence', () async {
    final clock = ZfaVirtualClock(0);
    final booted = await boot(
      persistence: const ZfaPersistenceDescriptor.inMemory(),
      context: () => ZfaContext.root(clock: clock),
    );
    final bootFailure = booted.errorOrNull;
    expect(bootFailure, isNull, reason: '\$bootFailure');
    final app = booted.valueOrNull!;
    addTearDown(app.dispose);
  });

  test('one durable task runs end-to-end', () async {
    final clock = ZfaVirtualClock(0);
    final booted = await boot(
      persistence: const ZfaPersistenceDescriptor.inMemory(),
      context: () => ZfaContext.root(clock: clock),
    );
    final bootFailure = booted.errorOrNull;
    expect(bootFailure, isNull, reason: '\$bootFailure');
    final app = booted.valueOrNull!;
    addTearDown(app.dispose);

    final task = ZfaTask<int, int>(
      name: 'AppSmokePing',
      version: 1,
      input: 21,
      extractIdentity: (input) => <String, Object?>{'value': input},
      encodeInitialInput: (input) => <String, Object?>{'value': input},
      decodeFinalOutput: (wire) => wire['value']! as int,
      phases: <ZfaTaskPhase<Object?, Object?>>[
        ZfaTaskPhase<int, int>(
          name: 'double',
          decodeInput: (wire) => wire['value']! as int,
          encodeInput: (input) => <String, Object?>{'value': input},
          decodeOutput: (wire) => wire['value']! as int,
          encodeOutput: (output) => <String, Object?>{'value': output},
          execute: (input, runtime) async =>
              Result<int, AppFailure>.ok(input * 2),
        ).erased,
      ],
    );

    final outcome = await app.taskRunner.runOrResume(
      task,
      ZfaContext.root(clock: clock),
    );
    final failure = outcome.errorOrNull;
    expect(failure, isNull, reason: '\$failure');
    expect(outcome.valueOrNull, 42);
  });
'''),
          ),
        );
    });
    final source = AppCompositionFactory._format(
      library
          .accept(DartEmitter(orderDirectives: true, useNullSafetySyntax: true))
          .toString(),
    );
    return '${AppCompositionFactory.generatedHeader}\n\n$source';
  }
}
