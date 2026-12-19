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

  /// The headless worker entrypoint emitted beside the bootstrap.
  ///
  /// It boots the SAME composition root the app does and runs it without any
  /// UI: the durable runner (with the registered tasks and reactions) is
  /// alive, and the process waits for a stop signal before disposing it. It
  /// imports only `dart:async`, `dart:io` and the app barrel, so a pure-Dart
  /// app can host it in a background isolate or on a server, and no Flutter UI
  /// library ever enters its import graph.
  String _worker(AppManifest manifest) {
    final library = Library((b) {
      b
        ..directives.addAll([
          Directive.import('dart:async'),
          Directive.import('dart:io'),
          Directive.import('${manifest.name}.dart'),
        ])
        ..body.add(
          Method((m) {
            m
              ..name = 'main'
              ..modifier = MethodModifier.async
              ..returns = refer('Future<void>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'arguments'
                    ..type = refer('List<String>'),
                ),
              )
              ..docs.add(
                '/// The headless worker entrypoint: boots the durable runtime\n'
                '/// with no UI and keeps it alive until the process is asked\n'
                '/// to stop.\n'
                '///\n'
                '/// It loads the same `ZfaModule`s, durable runner and\n'
                '/// registered tasks the application bootstrap composes. Two\n'
                '/// signals end it: `SIGINT` and `SIGTERM`, each watched only\n'
                '/// where the platform exposes it.\n'
                '///\n'
                '/// The import graph is `dart:async`, `dart:io` and the app\n'
                '/// barrel: no Flutter UI library, so a pure-Dart app can run\n'
                '/// it in a background isolate or on a server host.',
              )
              ..body = const Code(
                'final booted = await boot();\n'
                'final failure = booted.errorOrNull;\n'
                'if (failure != null) {\n'
                "  stderr.writeln('worker: boot failed: \$failure');\n"
                '  exitCode = 1;\n'
                '  return;\n'
                '}\n'
                'final app = booted.valueOrNull!;\n'
                'final shutdown = Completer<void>();\n'
                'final subscriptions = '
                '<StreamSubscription<ProcessSignal>>[];\n'
                'for (final signal in <ProcessSignal>[\n'
                '  ProcessSignal.sigint,\n'
                '  ProcessSignal.sigterm,\n'
                ']) {\n'
                '  try {\n'
                '    subscriptions.add(\n'
                '      signal.watch().listen((_) {\n'
                '        if (!shutdown.isCompleted) {\n'
                '          shutdown.complete();\n'
                '        }\n'
                '      }),\n'
                '    );\n'
                '  } on SignalException {\n'
                '    // The platform does not expose this signal; the other\n'
                '    // one, or the host stopping the isolate, still ends it.\n'
                '  }\n'
                '}\n'
                'await shutdown.future;\n'
                'for (final subscription in subscriptions) {\n'
                '  await subscription.cancel();\n'
                '}\n'
                'await app.dispose();',
              );
          }),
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
