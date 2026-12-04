import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// The one seam behind `zfa make` (zuraffa_codegen#124).
///
/// A make is atomic and chainable: every step is planned first, the chain is
/// ordered by capability, and a single transaction commits it. These pin the
/// planner contract — capability closure with an explicit target diagnostic,
/// capability ordering over argument order, `--only` suppressing the closure,
/// and the fail-closed grammar for an under-specified use case.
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

  test(
    'plans one file for entity:Product with no spec, writing nothing',
    () async {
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
    },
  );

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

  test('throws when given no steps', () async {
    await expectLater(
      runMake(steps: const [], root: temp.path),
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
      final json = makeOutcomeJson(outcome);
      expect(json, contains('"success": true'));
      expect(json, contains('"exitCode": 0'));
      expect(json, contains('"note"'));
    });
  });
}
