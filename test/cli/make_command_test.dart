import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/make/check_sandbox.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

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
    test('plans one file for entity:Product with no spec', () async {
      final outcome = await runMake(
        steps: [parseStepToken('entity:Product')],
        root: temp.path,
        dryRun: true,
      );
      expect(outcome.exitCode, ExitProtocol.success);
      expect(outcome.operations, hasLength(1));
      expect(
        outcome.operations.single.path,
        'lib/src/domain/entities/product/product.dart',
      );
      expect(temp.listSync(), isEmpty, reason: 'a dry run writes nothing');
    });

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
      'expands the capability closure and states the target it chose',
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
          contains(
            'added transitive dependency entity:UpdateProduct (--with-deps)',
          ),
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
        contains('added transitive dependency entity:Product (--with-deps)'),
      );
      expect(
        outcome.operations.map((o) => o.path),
        contains('lib/src/domain/entities/product/product.dart'),
        reason: 'the closure must build the entity the use case consumes',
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
      'refuses a use case step with no identityFields (exit 2 path)',
      () async {
        await expectLater(
          runMake(
            steps: [parseStepToken('usecase:UpdateProduct')],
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
        sandboxRoot.existsSync() ? sandboxRoot.listSync() : const [],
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
