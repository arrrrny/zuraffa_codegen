import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// `runMake` is the one seam behind the `zfa make` verb: atomic, chainable, and
/// capability-closed (zuraffa_codegen#124). These pin the dry-run planner, the
/// capability closure, and the JSON report without touching the disk.
MakeStep useCaseStep({String target = 'UpdateProduct', String? outputType}) {
  final resolvedOutput = outputType ?? target;
  return MakeStep(
    plugin: 'usecase',
    target: target,
    spec: {
      'outputType': resolvedOutput,
      'identityFields': const ['id'],
      'phases': [
        {
          'name': 'run',
          'inputType': '${target}Intent',
          'outputType': resolvedOutput,
          'serviceField': '_service',
          'executeMethod': 'run',
        },
      ],
    },
  );
}

void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zfa_make_runner_'));
  tearDown(() => temp.deleteSync(recursive: true));

  test('plans one entity file and writes nothing on a dry run', () async {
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

  test(
    'expands the capability closure and names the target it chose',
    () async {
      final outcome = await runMake(
        steps: [useCaseStep()],
        root: temp.path,
        dryRun: true,
      );
      expect(
        outcome.diagnostics.join('\n'),
        contains(
          'added transitive dependency entity:UpdateProduct (--with-deps)',
        ),
      );
    },
  );

  test('a use case names its entity through outputType', () async {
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
    );
  });

  test('--only (withDeps: false) does not expand the closure', () async {
    final outcome = await runMake(
      steps: [useCaseStep()],
      root: temp.path,
      dryRun: true,
      withDeps: false,
    );
    expect(outcome.diagnostics.join('\n'), isNot(contains('transitive')));
  });

  test('orders a chain by capability, not argument order', () async {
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

  test('refuses a use case step with no identityFields', () async {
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
  });

  test('throws when no steps are given', () async {
    await expectLater(
      runMake(steps: const [], root: temp.path, check: false),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('a commit writes the planned files', () async {
    final outcome = await runMake(
      steps: [parseStepToken('entity:Product')],
      root: temp.path,
    );
    expect(outcome.exitCode, ExitProtocol.success);
    expect(
      File(
        '${temp.path}/lib/src/domain/entities/product/product.dart',
      ).existsSync(),
      isTrue,
    );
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
    });
  });
}
