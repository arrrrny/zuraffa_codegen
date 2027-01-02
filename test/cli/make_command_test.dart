import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/make/check_sandbox.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/cli/make_command.dart';

import '../support/consumer_package.dart';
import '../support/fake_zfa_process_manager.dart';
import '../support/file_matchers.dart';

/// `zfa make` is the one atomic, chainable verb (zuraffa_codegen#124).
///
/// These cover the grammar and the planner: step tokens, step-scoped `--spec`
/// binding, capability closure, dry-run writes nothing, and `--json` is
/// machine-readable. Gate 5's own behaviour is covered in
/// `check_sandbox_test.dart` — deliberately not through the real analyzer here,
/// so the command tests stay fast and hermetic.
/// A durable use-case step: `make` now requires identity + phases, because a
/// use case is durable or nothing (zuraffa_codegen#123).
MakeStep useCaseStep({
  String target = 'UpdateProduct',
  String outputType = 'UpdateProduct',
}) => MakeStep(
  plugin: 'usecase',
  target: target,
  spec: {
    'intentType': '${target}Intent',
    'outputType': outputType,
    'identityFields': const ['id'],
    'phases': [
      {
        'name': 'run',
        'inputType': '${target}Intent',
        'outputType': outputType,
        'serviceField': '_service',
        'executeMethod': 'run',
      },
    ],
  },
);

void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zfa_make_'));
  tearDown(() => temp.deleteSync(recursive: true));

  storeAxisTests();
  argvWalkTests();

  group('parseStepToken', () {
    test('splits plugin and target', () {
      final step = parseStepToken('entity:Product');
      expect(step.plugin, 'entity');
      expect(step.target, 'Product');
      expect(step.label, 'entity:Product');
    });

    test('allows an untargeted plugin', () {
      expect(parseStepToken('di').target, isNull);
      expect(parseStepToken('di').label, 'di');
    });

    test('rejects a malformed token', () {
      expect(() => parseStepToken('a:b:c'), throwsFormatException);
      expect(() => parseStepToken(':Product'), throwsFormatException);
    });
  });

  group('runMake', () {
    test(
      'plans the entity and its paired test for entity:Product with no spec',
      () async {
        final outcome = await runMake(
          steps: [parseStepToken('entity:Product')],
          root: temp.path,
          dryRun: true,
        );
        expect(outcome.exitCode, ExitProtocol.success);
        expect(outcome.operations, hasLength(2));
        expect(
          outcome.operations.first.path,
          'lib/src/domain/entities/product/product.dart',
        );
        expect(
          outcome.operations.last.path,
          'test/domain/entities/product/product_test.dart',
        );
        expect(temp.listSync(), isEmpty, reason: 'a dry run writes nothing');
      },
    );

    test('binds --spec to the step before it', () async {
      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'entity',
            target: 'Product',
            spec: const {
              'fields': {'id': 'String', 'sku': 'String'},
            },
          ),
          parseStepToken('repository:Product'),
        ],
        root: temp.path,
        dryRun: true,
      );
      expect(
        outcome.operations.map((o) => o.path),
        containsAll(<String>[
          'lib/src/domain/entities/product/product.dart',
          'lib/src/domain/repositories/product_repository.dart',
        ]),
      );
    });

    test(
      'the capability closure reuses a declared entity and says where',
      () async {
        seedConsumerPackage(
          temp,
          types: [
            'UpdateProductIntent',
            'UpdateProduct',
            'UpdateProductRepository',
          ],
        );
        final outcome = await runMake(
          steps: [useCaseStep()],
          root: temp.path,
          dryRun: true,
        );
        // No `outputType` was given, so the use case's own target is the only
        // declared type; the diagnostic must say so rather than guess a verb.
        expect(
          outcome.diagnostics.join('\n'),
          contains('reused existing entity:UpdateProduct declared at'),
        );
      },
    );

    test('a use case names its entity through outputType', () async {
      seedConsumerPackage(
        temp,
        types: ['UpdateProductIntent', 'Product', 'UpdateProductRepository'],
      );
      final outcome = await runMake(
        steps: [useCaseStep(outputType: 'Product')],
        root: temp.path,
        dryRun: true,
      );
      expect(
        outcome.diagnostics.join('\n'),
        contains('reused existing entity:Product declared at'),
      );
      expect(
        outcome.operations.map((o) => o.path),
        isNot(contains('lib/src/domain/entities/product/product.dart')),
        reason: 'the consumer already declares the entity it consumes',
      );
    });

    test('--only does not expand the closure', () async {
      seedConsumerPackage(
        temp,
        types: [
          'UpdateProductIntent',
          'UpdateProduct',
          'UpdateProductRepository',
        ],
      );
      final outcome = await runMake(
        steps: [useCaseStep()],
        root: temp.path,
        dryRun: true,
        withDeps: false,
      );
      expect(outcome.diagnostics.join('\n'), isNot(contains('transitive')));
      expect(
        outcome.operations.map((o) => o.path),
        isNot(contains('lib/src/domain/entities/product/product.dart')),
      );
    });

    test(
      'refuses a durable use case step with no identityFields (exit 2 path)',
      () async {
        await expectLater(
          runMake(
            steps: [
              MakeStep(
                plugin: 'usecase',
                target: 'UpdateProduct',
                spec: const {'durable': true},
              ),
            ],
            root: temp.path,
            dryRun: true,
          ),
          throwsA(
            isA<CliUsageException>().having(
              (e) => e.message,
              'message',
              contains('identityFields'),
            ),
          ),
        );
      },
    );

    test('a chain is ordered by capability, not by argument order', () async {
      final outcome = await runMake(
        steps: [
          parseStepToken('repository:Product'),
          parseStepToken('entity:Product'),
        ],
        root: temp.path,
        dryRun: true,
      );
      expect(
        outcome.operations.first.path,
        'lib/src/domain/entities/product/product.dart',
        reason: 'the entity must be planned before the repository that uses it',
      );
    });

    test('a commit writes the planned files', () async {
      final outcome = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
      );
      expect(outcome.exitCode, ExitProtocol.success);
      expect(
        File('${temp.path}/lib/src/domain/entities/product/product.dart'),
        isFile,
      );
    });

    test('a default use case name is not double-suffixed', () async {
      seedConsumerPackage(
        temp,
        types: [
          'UpdateProductIntent',
          'UpdateProduct',
          'UpdateProductRepository',
        ],
      );
      final outcome = await runMake(steps: [useCaseStep()], root: temp.path);
      expect(outcome.exitCode, ExitProtocol.success);
      final emitted = outcome.operations
          .map((o) => File('${temp.path}/${o.path}').readAsStringSync())
          .join('\n');
      expect(emitted, isNot(contains('UpdateProductUseCaseUseCase')));
      expect(emitted, contains('UpdateProductUseCase'));
    });

    test(
      'a usecase --spec outputPath/testRoot/testRunner shapes the plan',
      () async {
        // zuraffa_codegen#1249: a flat v8 consumer declares its own source and
        // test layout (lib/src/usecases/, pure-Dart test/) and the make
        // grammar has to carry it.
        seedConsumerPackage(
          temp,
          types: ['FetchListingIntent', 'Listing', 'ScraperPort'],
        );
        final outcome = await runMake(
          steps: [
            MakeStep(
              plugin: 'usecase',
              target: 'FetchListing',
              spec: const {
                'intentType': 'FetchListingIntent',
                'outputType': 'Listing',
                'dependencies': ['ScraperPort'],
                'outputPath': 'lib/src/usecases/fetch_listing.dart',
                'testRoot': 'test/src',
                'testRunner': 'dart',
              },
            ),
          ],
          root: temp.path,
          dryRun: true,
        );
        expect(outcome.exitCode, ExitProtocol.success);
        final paths = outcome.operations.map((o) => o.path).toList();
        expect(paths, contains('lib/src/usecases/fetch_listing.dart'));
        expect(paths, contains('test/src/usecases/fetch_listing_test.dart'));
      },
    );

    test('a chained ephemeral usecase spec is accepted', () async {
      seedConsumerPackage(
        temp,
        types: [
          'ScanBarcodeIntent',
          'Barcode',
          'ScanResult',
          'ScannerPort',
          'ScanStoreRepository',
        ],
      );
      final outcome = await runMake(
        steps: [
          MakeStep(
            plugin: 'usecase',
            target: 'ScanBarcode',
            spec: const {
              'durable': false,
              'intentType': 'ScanBarcodeIntent',
              'outputType': 'ScanResult',
              'dependencies': ['ScannerPort', 'ScanStoreRepository'],
              'phases': [
                {
                  'name': 'scan',
                  'inputType': 'ScanBarcodeIntent',
                  'outputType': 'Barcode',
                  'serviceField': '_scannerPort',
                  'executeMethod': 'scan',
                },
                {
                  'name': 'persist',
                  'inputType': 'Barcode',
                  'outputType': 'ScanResult',
                  'serviceField': '_scanStoreRepository',
                  'executeMethod': 'save',
                },
              ],
            },
          ),
        ],
        root: temp.path,
        dryRun: true,
      );
      expect(outcome.exitCode, ExitProtocol.success);
      expect(
        outcome.operations.map((o) => o.path),
        contains('lib/src/domain/usecases/scan_barcode.dart'),
      );
    });

    test('a usecase outputPath that is not a .dart file is exit 2', () async {
      seedConsumerPackage(
        temp,
        types: ['FetchListingIntent', 'Listing', 'FetchListingRepository'],
      );
      await expectLater(
        runMake(
          steps: [
            MakeStep(
              plugin: 'usecase',
              target: 'FetchListing',
              spec: const {
                'intentType': 'FetchListingIntent',
                'outputType': 'Listing',
                'outputPath': 'lib/src/usecases/fetch_listing',
              },
            ),
          ],
          root: temp.path,
          dryRun: true,
        ),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('.dart'),
          ),
        ),
      );
    });

    test('an explicitly suffixed use case name is not double-suffixed', () async {
      // zuraffa_codegen#171: `--spec '{"name":"UpdateProductUseCase"}'` still
      // emitted `class UpdateProductUseCaseUseCase` and
      // `registerUpdateProductUseCaseDurableTask`, because the default-name fix
      // only covered the bare-target spelling.
      final suffixed = MakeStep(
        plugin: 'usecase',
        target: 'UpdateProduct',
        spec: {
          'name': 'UpdateProductUseCase',
          'intentType': 'UpdateProductIntent',
          'outputType': 'UpdateProduct',
          'identityFields': const ['id'],
          'phases': [
            {
              'name': 'run',
              'inputType': 'UpdateProductIntent',
              'outputType': 'UpdateProduct',
              'serviceField': '_service',
              'executeMethod': 'run',
            },
          ],
        },
      );
      seedConsumerPackage(
        temp,
        types: [
          'UpdateProductIntent',
          'UpdateProduct',
          'UpdateProductRepository',
        ],
      );
      final outcome = await runMake(steps: [suffixed], root: temp.path);

      expect(outcome.exitCode, ExitProtocol.success);
      // Both spellings write the same file, named after the durable task —
      // equality on the use-case operations, so a second stray operation (the
      // old `update_product_use_case.dart`) cannot pass as a `contains`. The
      // step's capability closure also plans the `entity` step, hence the
      // filter rather than `operations.single`.
      final useCasePaths = outcome.operations
          .map((o) => o.path)
          .where((p) => p.startsWith('lib/src/domain/usecases/'))
          .toList();
      expect(
        useCasePaths.single,
        'lib/src/domain/usecases/update_product.dart',
      );
      final emitted = outcome.operations
          .map((o) => File('${temp.path}/${o.path}').readAsStringSync())
          .join('\n');
      expect(emitted, contains('class UpdateProductUseCase\n'));
      expect(emitted, isNot(contains('UpdateProductUseCaseUseCase')));
      expect(emitted, contains('void registerUpdateProductDurableTask('));
      expect(
        emitted,
        isNot(contains('registerUpdateProductUseCaseDurableTask')),
      );
      expect(emitted, contains("taskName: 'UpdateProduct',"));
    });
  });

  group('--force', () {
    late StringBuffer out;
    late StringBuffer err;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
    });

    Future<int> invoke(List<String> args) =>
        makeCommand(root: temp.path)
            .run(args, CliRunContext(stdout: out, stderr: err, cwd: temp.path));

    test('re-emits an existing entity instead of conflicting', () async {
      // zuraffa_codegen#731: a second `zfa make entity:Product` is a conflict
      // with no route forward; `--force` is that route.
      expect(
        await invoke(<String>['entity:Product']),
        ExitProtocol.success,
        reason: err.toString(),
      );
      expect(
        await invoke(<String>['entity:Product']),
        isNot(ExitProtocol.success),
        reason: 'the unforced re-run is the conflict the issue reports',
      );

      out.clear();
      expect(
        await invoke(<String>['entity:Product', '--force']),
        ExitProtocol.success,
        reason: err.toString(),
      );
      expect(out.toString(), isNot(contains('conflict:')));
    });
  });

  group('makeOutcomeJson', () {
    test('is machine-readable', () {
      const outcome = MakeOutcome(
        exitCode: 0,
        lines: ['ok'],
        operations: [],
        diagnostics: ['note'],
      );
      final json = makeOutcomeJson(outcome, check: false);
      expect(json, contains('"success": true'));
      expect(json, contains('"exitCode": 0'));
      expect(json, contains('"note"'));
      expect(json, isNot(contains('"fix"')));
    });

    test('carries the fix hint on a failed --check', () {
      const outcome = MakeOutcome(
        exitCode: 2,
        lines: ['boom'],
        operations: [],
        diagnostics: [],
      );
      final json = makeOutcomeJson(outcome, check: true);
      expect(json, contains('"fix"'));
      expect(json, contains('fix the emitter'));
    });
  });

  group('runCheckSandbox', () {
    test('fails closed on an empty plan', () async {
      final outcome = await runCheckSandbox(
        root: temp.path,
        operations: const [],
      );
      expect(outcome.ok, isFalse);
      expect(outcome.report, contains('nothing was planned'));
    });

    test('explains a missing package_config instead of guessing', () async {
      final outcome = await runCheckSandbox(
        root: temp.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'class A {}'),
        ],
      );
      expect(outcome.ok, isFalse);
      expect(outcome.report, contains('dart pub get'));
    });

    test('tears the sandbox down unless asked to keep it', () async {
      Directory(packageConfigParent(temp.path)).createSync(recursive: true);
      File('${temp.path}/.dart_tool/package_config.json')
          .writeAsStringSync('{"configVersion":2,"packages":[]}');
      final outcome = await runCheckSandbox(
        root: temp.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'class A {}'),
        ],
        processManager: FakeZfaProcessManager(
          onRun: (_, _, _) async =>
              const ZfaProcessResult(exitCode: 0, stdout: 'clean'),
        ),
      );
      expect(outcome.ok, isTrue);
      expect(outcome.sandboxPath, isNull);
      final sandboxRoot = Directory(
        '${temp.path}/.dart_tool/zfa_check_sandbox',
      );
      expect(
        sandboxRoot.existsSync()
            ? sandboxRoot.listSync()
            : const <FileSystemEntity>[],
        isEmpty,
      );
    });

    test('surfaces analyzer output on failure', () async {
      File('${temp.path}/.dart_tool/package_config.json')
          .createSync(recursive: true);
      File('${temp.path}/.dart_tool/package_config.json')
          .writeAsStringSync('{"configVersion":2,"packages":[]}');
      final outcome = await runCheckSandbox(
        root: temp.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'class A { B b; }'),
        ],
        processManager: FakeZfaProcessManager(
          onRun: (_, _, _) async => const ZfaProcessResult(
            exitCode: 1,
            stderr: "error - 'B' isn't a type",
          ),
        ),
      );
      expect(outcome.ok, isFalse);
      expect(outcome.report, contains("'B' isn't a type"));
    });
  });
}

String packageConfigParent(String root) => '$root/.dart_tool';

/// The store axes on the command line (zuraffa_codegen#231).
///
/// `zfa make repository:Product --store --persistence=sqlite --sync` is the
/// issue's own spelling. The flags fold into the step's `--spec` payload, so the
/// grammar stays one surface: a flag run and an equivalent `--spec` run plan the
/// same files.
void storeAxisTests() {
  group('store axes', () {
    late Directory root;
    late StringBuffer err;

    setUp(() {
      root = Directory.systemTemp.createTempSync('zfa_make_store_');
      err = StringBuffer();
    });
    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    Future<int> invoke(List<String> args) => makeCommand(root: root.path).run(
      args,
      CliRunContext(stdout: StringBuffer(), stderr: err, cwd: root.path),
    );

    /// The same call through [CliRunner], which is what maps a thrown
    /// `CliUsageException` onto exit 2 with its `--> fix:` line — the grammar
    /// errors below are graded there, not by the command function alone.
    Future<int> invokeViaRunner(List<String> args) {
      final runner = CliRunner()..add(makeCommand(root: root.path));
      return runner.run(
        <String>['make', ...args, '-C', root.path],
        out: StringBuffer(),
        err: err,
      );
    }

    test('the flags write the contract, the data source and the registration', () async {
      final code = await invoke(<String>[
        'repository:Product',
        '--spec',
        '{"principalKey":"id","fields":{"id":"String"}}',
        '--store',
        '--persistence=sqlite',
        '--sync',
      ]);

      expect(code, ExitProtocol.success, reason: err.toString());
      for (final path in <String>[
        'lib/src/domain/repositories/product_repository.dart',
        'lib/src/data/datasources/store_product_data_source.dart',
        'lib/src/di/product_registration.dart',
      ]) {
        expect(File('${root.path}/$path').existsSync(), isTrue, reason: path);
      }
      expect(
        File(
          '${root.path}/lib/src/data/datasources/store_product_data_source.dart',
        ).readAsStringSync(),
        contains('ZfaSyncOutbox<Product, String>'),
      );
    });

    test('--spec after the axis flags keeps them', () async {
      // arrrrny/zuraffa_codegen#567: the spec must merge into the step, not
      // replace the folded store axes.
      final code = await invoke(<String>[
        'repository:Product',
        '--store',
        '--persistence=sqlite',
        '--sync',
        '--spec',
        '{"principalKey":"id","fields":{"id":"String"}}',
      ]);

      expect(code, ExitProtocol.success, reason: err.toString());
      for (final path in <String>[
        'lib/src/domain/repositories/product_repository.dart',
        'lib/src/data/datasources/store_product_data_source.dart',
        'lib/src/di/product_registration.dart',
        'lib/src/sync/product_outbox_codec.dart',
      ]) {
        expect(File('${root.path}/$path').existsSync(), isTrue, reason: path);
      }
      // The existence checks above would pass with `--sync` silently dropped
      // (the data source is written for `--store` alone), so pin the sync axis
      // by its content: the outbox field only `--sync` emits.
      expect(
        File(
          '${root.path}/lib/src/data/datasources/store_product_data_source.dart',
        ).readAsStringSync(),
        contains('ZfaSyncOutbox<Product, String>'),
      );
    });

    test('the principal key type flows from the spec into the outbox', () async {
      final code = await invoke(<String>[
        'repository:Product',
        '--spec',
        '{"principalKey":"sku","fields":{"sku":"int"}}',
        '--store',
        '--persistence=sqlite',
        '--sync',
      ]);

      expect(code, ExitProtocol.success, reason: err.toString());
      final dataSource = File(
        '${root.path}/lib/src/data/datasources/store_product_data_source.dart',
      ).readAsStringSync();
      expect(dataSource, contains('ZfaSyncOutbox<Product, int>'));
      expect(dataSource, contains('as int'));
      expect(
        File('${root.path}/lib/src/sync/product_outbox_codec.dart')
            .readAsStringSync(),
        contains('ZfaOutboxCodec<Product, int>'),
      );
    });

    test(
      '--sync without a key spec is a usage error, never a String guess',
      () async {
        final code = await invokeViaRunner(<String>[
          'repository:Product',
          '--store',
          '--sync',
        ]);

        expect(code, ExitProtocol.usage);
        expect(
          err.toString(),
          contains('the principal key type is unknown'),
          reason:
              'the diagnostic names what is missing (the fields a key type is '
              'read from) instead of guessing a String key',
        );
      },
    );

    test(
      '--sync with a key type the wire cannot round-trip is a usage error',
      () async {
        final code = await invokeViaRunner(<String>[
          'repository:Product',
          '--spec',
          '{"principalKey":"id","fields":{"id":"Sku"}}',
          '--store',
          '--sync',
        ]);

        expect(code, ExitProtocol.usage);
        expect(err.toString(), contains('cannot reconstruct from the wire'));
      },
    );

    test('an unknown persistence mechanism is a usage error', () async {
      final code = await invokeViaRunner(<String>[
        'repository:Product',
        '--persistence=hiveCe',
      ]);

      expect(code, ExitProtocol.usage);
      // ArgParser owns the allowed-value strictness now, so the message is
      // its own: it still names the rejected value and the option.
      expect(
        err.toString(),
        contains('"hiveCe" is not an allowed value for option "--persistence"'),
      );
    });

    test('an axis before its step is a usage error', () async {
      final code = await invokeViaRunner(<String>[
        '--store',
        'repository:Product',
      ]);

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('--store must follow a plugin step'));
    });

    test(
      'an axis binds to a repository step, not whatever came last',
      () async {
        final code = await invokeViaRunner(<String>[
          'repository:Product',
          '--then',
          'entity:Order',
          '--store',
        ]);

        expect(code, ExitProtocol.usage);
        expect(
          err.toString(),
          contains('--store must follow a repository step, not entity:Order'),
        );
      },
    );

    test('the spaced spelling plans the same registration', () async {
      final code = await invoke(<String>[
        'repository:Order',
        '--store',
        '--persistence',
        'fileWal',
      ]);

      expect(code, ExitProtocol.success, reason: err.toString());
      expect(
        File('${root.path}/lib/src/di/order_registration.dart')
            .readAsStringSync(),
        contains('FileWalStoreDataSource<Order>'),
      );
    });
  });
}

/// The `zfa make` argv walk (#2181): everything after `--` is positional, and
/// a dangling option value is a [CliUsageException], never an uncaught
/// [RangeError]. Pre-fix, `entity:Product -- --spec` crashed the process with
/// `RangeError (length): Invalid value: Not in inclusive range 0..2: 3` because
/// the manual walk re-read `results.arguments` (which still carries the `--`
/// terminator) and treated the post-`--` `--spec` as an option with no value.
void argvWalkTests() {
  group('double-dash terminator and dangling values (issue 2181)', () {
    late Directory root;
    late StringBuffer err;

    setUp(() {
      root = Directory.systemTemp.createTempSync('zfa_make_ddash_');
      err = StringBuffer();
    });
    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    Future<int> invokeViaRunner(List<String> args) {
      final runner = CliRunner()..add(makeCommand(root: root.path));
      return runner.run(
        <String>['make', ...args, '-C', root.path],
        out: StringBuffer(),
        err: err,
      );
    }

    test(
      'entity:Product -- --spec is a usage error, not a RangeError',
      () async {
        final code = await invokeViaRunner(['entity:Product', '--', '--spec']);

        expect(code, ExitProtocol.usage);
        expect(
          err.toString(),
          isNot(contains('RangeError')),
          reason:
              'a dangling option after -- must be a clean usage error, '
              'not an uncaught RangeError that kills the process',
        );
        expect(err.toString(), contains('--> fix:'));
      },
    );

    test(
      'a --spec with no value at the end is a usage error, not a RangeError',
      () async {
        final code = await invokeViaRunner(['entity:Product', '--spec']);

        expect(code, ExitProtocol.usage);
        expect(err.toString(), isNot(contains('RangeError')));
      },
    );

    test(
      'everything after -- stays positional: a step after it still chains',
      () async {
        // The terminator must not swallow or reinterpret a real step: a dry run
        // planning entity:Product then entity:Other after `--` succeeds and
        // writes nothing.
        final code = await invokeViaRunner([
          'entity:Product',
          '--dry-run',
          '--',
          'entity:Other',
        ]);

        expect(code, ExitProtocol.success, reason: err.toString());
        expect(err.toString(), isNot(contains('--> fix:')));
      },
    );
  });

  group('zfa make usecase --domain/--params/--returns (issue #2758)', () {
    late Directory temp;
    late StringBuffer out;
    late StringBuffer err;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('zfa_make_usecase_flags_');
      out = StringBuffer();
      err = StringBuffer();
    });
    tearDown(() => temp.deleteSync(recursive: true));

    CliRunner runner() => CliRunner()..add(makeCommand(root: temp.path));

    test(
      'the issue repro works: positional `Target usecase` step with '
      '--domain/--params/--returns (#2758)',
      () async {
        seedConsumerPackage(
          temp,
          types: ['PriceCheckScope', 'ResolveSellerForPriceCheckRepository'],
        );
        // The exact command from the issue, with the positional spelling the
        // ZikZak AGENTS.md documents (`Target usecase`, not `usecase:Target`).
        final code = await runner().run(
          [
            'make',
            'ResolveSellerForPriceCheck',
            'usecase',
            '--domain=price_check',
            '--params=String exactUrl',
            '--returns=PriceCheckScope',
            '-C',
            temp.path,
          ],
          out: out,
          err: err,
        );
        expect(code, ExitProtocol.success, reason: 'stderr: $err');
        expect(
          err.toString(),
          isNot(contains('Could not find an option --domain')),
          reason: 'the documented options must not be rejected as unknown',
        );
        final candidates = <File>[
          for (final e in Directory('${temp.path}/lib').listSync(recursive: true))
            if (e is File && e.path.endsWith('.dart')) e,
        ];
        final usecaseFile = candidates
            .where(
              (f) => f.readAsStringSync().contains(
                'ResolveSellerForPriceCheckUseCase',
              ),
            )
            .firstOrNull;
        expect(usecaseFile, isNotNull, reason: 'the use case was not emitted');
        expect(
          usecaseFile!.path,
          contains('price_check'),
          reason: '--domain must shape the output path',
        );
        final content = usecaseFile.readAsStringSync();
        expect(
          content,
          contains('class ResolveSellerForPriceCheckIntent'),
          reason: 'the field form must generate an input intent',
        );
        expect(
          content,
          contains('String exactUrl'),
          reason: 'the field must be on the input intent',
        );
        expect(
          content,
          contains('ResolveSellerForPriceCheckIntent'),
          reason:
              'the use case must take the input intent as its execute input',
        );
      },
    );

    test('accepts --domain/--params/--returns and generates the usecase (bug #2758)', () async {
      seedConsumerPackage(
        temp,
        types: ['SearchQuery', 'PriceCheckScope', 'SearchProductsRepository'],
      );
      final code = await runner().run(
        [
          'make',
          'usecase:SearchProducts',
          '--domain=search',
          '--params=SearchQuery',
          '--returns=PriceCheckScope',
          '-C',
          temp.path,
        ],
        out: out,
        err: err,
      );
      expect(code, ExitProtocol.success, reason: 'stderr: $err');
      expect(
        err.toString(),
        isNot(contains('Could not find an option --domain')),
        reason: 'the documented options must not be rejected as unknown',
      );
      final emitted = File(
        '${temp.path}/lib/src/domain/search/usecases/search_products.dart',
      );
      expect(
        emitted.existsSync(),
        isTrue,
        reason: '--domain must shape the output path',
      );
      final content = emitted.readAsStringSync();
      expect(
        content,
        contains('SearchQuery'),
        reason: '--params must be the input',
      );
      expect(
        content,
        contains('PriceCheckScope'),
        reason: '--returns must be the output',
      );
    });

    test(
      'folds --params/--domain into the generated usecase input and path',
      () async {
        seedConsumerPackage(
          temp,
          types: [
            'UpdateSearchProducts',
            'SearchProducts',
            'SearchProductsRepository',
            'PriceCheckScope',
            'SearchQuery',
          ],
        );
        final outcome = await runMake(
          steps: [
            MakeStep(
              plugin: 'usecase',
              target: 'SearchProducts',
              spec: {
                'outputType': 'PriceCheckScope',
                'params': 'SearchQuery',
                'domain': 'search',
              },
            ),
          ],
          root: temp.path,
          dryRun: false,
        );
        expect(
          outcome.exitCode,
          ExitProtocol.success,
          reason: outcome.diagnostics.join('\n'),
        );
        final usecaseOp = outcome.operations.firstWhere(
          (o) =>
              o.path.contains('usecases/') &&
              o.path.endsWith('.dart') &&
              !o.path.contains('_test'),
        );
        expect(
          usecaseOp.path,
          contains('search'),
          reason: '--domain must shape the output path',
        );
        final content = File('${temp.path}/${usecaseOp.path}')
            .readAsStringSync();
        expect(
          content,
          contains('SearchQuery'),
          reason: '--params must be the input',
        );
        expect(
          content,
          contains('PriceCheckScope'),
          reason: '--returns must be the output',
        );
      },
    );

    test(
      'generates an input intent for the --params field form (#2758 repro)',
      () async {
        seedConsumerPackage(
          temp,
          types: [
            'PriceCheckScope',
            'SearchProductsRepository',
            'ResolveSellerForPriceCheckRepository',
          ],
        );
        final code = await runner().run(
          [
            'make',
            'usecase:ResolveSellerForPriceCheck',
            '--domain=price_check',
            '--params=String exactUrl',
            '--returns=PriceCheckScope',
            '-C',
            temp.path,
          ],
          out: out,
          err: err,
        );
        expect(code, ExitProtocol.success, reason: 'stderr: $err');
        expect(
          err.toString(),
          isNot(contains('Could not find an option --domain')),
          reason: 'the documented options must not be rejected as unknown',
        );
        final candidates = <File>[
          for (final e in Directory(
            '${temp.path}/lib',
          ).listSync(recursive: true))
            if (e is File && e.path.endsWith('.dart')) e,
        ];
        final usecaseFile = candidates
            .where(
              (f) => f.readAsStringSync().contains(
                'ResolveSellerForPriceCheckUseCase',
              ),
            )
            .firstOrNull;
        expect(usecaseFile, isNotNull, reason: 'the use case was not emitted');
        expect(
          usecaseFile!.path,
          contains('price_check'),
          reason: '--domain must shape the output path',
        );
        final content = usecaseFile.readAsStringSync();
        expect(
          content,
          contains('class ResolveSellerForPriceCheckIntent'),
          reason: 'the field form must generate an input intent',
        );
        expect(
          content,
          contains('String exactUrl'),
          reason: 'the field must be on the input intent',
        );
        expect(
          content,
          contains('ResolveSellerForPriceCheckIntent'),
          reason:
              'the use case must take the input intent as its execute input',
        );
      },
    );
  });
}
