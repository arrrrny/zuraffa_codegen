import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// `runMake` is the one seam behind the `zfa make` verb: atomic, chainable, and
/// capability-closed (zuraffa_codegen#124). These pin the dry-run planner and
/// the JSON report without touching the disk.
void main() {
  late String root;

  setUp(
    () => root = Directory.systemTemp.createTempSync('zfa_make_runner_').path,
  );
  tearDown(() => Directory(root).deleteSync(recursive: true));

  test('throws when no steps are given', () {
    expect(
      () => runMake(steps: const [], root: root),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('dry-run plans an entity file and writes nothing', () async {
    final outcome = await runMake(
      steps: [MakeStep(plugin: 'entity', target: 'Product')],
      root: root,
      dryRun: true,
    );
    expect(outcome.exitCode, 0);
    expect(outcome.operations, isNotEmpty);
    expect(outcome.lines.any((l) => l.contains('would write')), isTrue);
  });

  test('with-deps synthesizes the entity a usecase depends on', () async {
    final outcome = await runMake(
      steps: [
        MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {
            'outputType': 'Product',
            'identityFields': ['id'],
            'phases': [
              {
                'name': 'execute',
                'inputType': 'UpdateProductInput',
                'outputType': 'Product',
                'serviceField': 'service',
                'executeMethod': 'run',
              },
            ],
          },
        ),
      ],
      root: root,
      withDeps: true,
      dryRun: true,
    );
    expect(
      outcome.diagnostics.any((d) => d.contains('transitive dependency')),
      isTrue,
    );
  });

  group('makeOutcomeJson', () {
    test('is machine-readable and marks success', () async {
      final outcome = await runMake(
        steps: [MakeStep(plugin: 'entity', target: 'Product')],
        root: root,
        dryRun: true,
      );
      final decoded = jsonDecode(makeOutcomeJson(outcome, check: false));
      expect(decoded['success'], isTrue);
      expect(decoded['operations'], isA<List>());
    });
  });

  test('makeFixLine differs between check and plan', () {
    expect(makeFixLine(check: true), contains('compiles'));
    expect(makeFixLine(check: false), contains('dry-run'));
  });
}
