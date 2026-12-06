import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/commands/proof_command.dart';
import 'package:zuraffa_codegen/src/emitters/usecase_ast_emitter.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';

String _wrapDurableUseCaseSource({
  required String extractIdentityBody,
  String phaseExecuteBody = '(input, runtime) async => Result.ok(<String, Object?>{\'trace\': runtime.context.traceId})',
}) =>
    '''
import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class CheckoutOrderUseCase extends ZfaDurableUseCase<CheckoutIntent, String> {
  final ZfaContext context;

  const CheckoutOrderUseCase(super.runner, {required this.context});

  @override
  ZfaTask<CheckoutIntent, String> buildTask(CheckoutIntent input) {
    return ZfaTask<CheckoutIntent, String>(
      name: 'CheckoutOrder',
      version: 1,
      input: input,
      extractIdentity: $extractIdentityBody,
      encodeInitialInput: (input) => input.toWire(),
      decodeFinalOutput: (wire) => wire['id']! as String,
      phases: <ZfaTaskPhase<Object?, Object?>>[
        ZfaTaskPhase<Object?, Object?>(
          name: 'charge',
          decodeInput: (wire) => wire,
          encodeInput: (input) => input,
          decodeOutput: (wire) => wire,
          encodeOutput: (output) => output,
          execute: $phaseExecuteBody,
        ),
      ],
    );
  }
}
''';

void main() {
  group(
    'BoundaryHygieneAuditor ZFA009 — deterministic durable task identity',
    () {
      late BoundaryHygieneAuditor auditor;

      setUp(() {
        auditor = BoundaryHygieneAuditor();
      });

      final ephemeralCases = <String, ({String body, String expectedToken})>{
        'context.traceId': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'traceId': context.traceId}",
          expectedToken: 'context.traceId',
        ),
        'context.spanId': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'spanId': context.spanId}",
          expectedToken: 'context.spanId',
        ),
        'context.deadline': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'deadline': context.deadline}",
          expectedToken: 'context.deadline',
        ),
        'context.clock': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'now': context.clock.nowMillis}",
          expectedToken: 'context.clock',
        ),
        'DateTime.now()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'ts': DateTime.now().millisecondsSinceEpoch}",
          expectedToken: 'DateTime.now',
        ),
        'DateTime.timestamp()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'ts': DateTime.timestamp().toIso8601String()}",
          expectedToken: 'DateTime.timestamp',
        ),
        'Uuid().v4()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'nonce': Uuid().v4()}",
          expectedToken: 'Uuid',
        ),
        'const Uuid().v7()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'nonce': const Uuid().v7()}",
          expectedToken: 'Uuid',
        ),
        'Random().nextInt()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'salt': Random().nextInt(1000)}",
          expectedToken: 'Random',
        ),
        'Random.secure()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'salt': Random.secure().nextInt(1000)}",
          expectedToken: 'Random',
        ),
        'Ulid().toStr()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'nonce': Ulid().toStr()}",
          expectedToken: 'Ulid',
        ),
        'Object.hash()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'hash': Object.hash(input.orderId, input.amountCents)}",
          expectedToken: 'Object.hash',
        ),
        'Object.hashAll()': (
          body: "(input) => <String, Object?>{'orderId': input.orderId, 'hash': Object.hashAll(<Object?>[input.orderId, input.amountCents])}",
          expectedToken: 'Object.hashAll',
        ),
      };

      for (final entry in ephemeralCases.entries) {
        test('flags ${entry.key} inside extractIdentity with ZFA009', () {
          final source = _wrapDurableUseCaseSource(
            extractIdentityBody: entry.value.body,
          );

          final violations = auditor.auditSource(
            source: source,
            filePath: 'lib/application/checkout_order_usecase.dart',
          );

          final zfa009 = violations.where((v) => v.ruleId == 'ZFA009').toList();
          expect(
            zfa009,
            hasLength(1),
            reason: 'Expected exactly one ZFA009 violation for ${entry.key}',
          );
          expect(
            zfa009.single.filePath,
            'lib/application/checkout_order_usecase.dart',
          );
          expect(zfa009.single.message, contains('extractIdentity'));
          expect(zfa009.single.message, contains(entry.value.expectedToken));
          expect(zfa009.single.line, greaterThan(0));
        });
      }

      test('flags ephemeral expressions inside block-bodied extractIdentity and standalone ZfaTask calls', () {
        const source = '''
import 'dart:math';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

ZfaTask<CheckoutIntent, String> buildStandaloneTask(
  CheckoutIntent intent,
  ZfaContext ctx,
) {
  return ZfaTask<CheckoutIntent, String>(
    name: 'StandaloneCheckout',
    version: 1,
    input: intent,
    extractIdentity: (item) {
      final generatedAt = DateTime.now().toUtc();
      final trace = ctx.traceId;
      return <String, Object?>{
        'orderId': item.orderId,
        'generatedAt': generatedAt.toIso8601String(),
        'trace': trace,
      };
    },
    encodeInitialInput: (i) => i.toWire(),
    decodeFinalOutput: (w) => w['id']! as String,
    phases: const <ZfaTaskPhase<Object?, Object?>>[],
  );
}
''';

        final violations = auditor
            .auditSource(
              source: source,
              filePath: 'lib/application/standalone_task.dart',
            )
            .where((v) => v.ruleId == 'ZFA009')
            .toList();

        expect(violations, hasLength(2));
        expect(
          violations.map((v) => v.message).join('\n'),
          allOf(contains('DateTime.now'), contains('ctx.traceId')),
        );
      });

      test('allows legitimate domain fields on input (including input.deadline, input.traceId, and input.uuid)', () {
        final source = _wrapDurableUseCaseSource(
          extractIdentityBody: '''
(input) => <String, Object?>{
  'tenantId': input.tenantId,
  'orderId': input.orderId,
  'deadline': input.deadline.toUtc().toIso8601String(),
  'traceId': input.traceId,
  'uuid': input.uuid,
  'clockWindow': input.clockWindow,
}''',
        );

        final violations = auditor
            .auditSource(
              source: source,
              filePath: 'lib/application/checkout_order_usecase.dart',
            )
            .where((v) => v.ruleId == 'ZFA009')
            .toList();

        expect(
          violations,
          isEmpty,
          reason: 'Domain properties accessed on the intent parameter (`input.deadline`, etc.) are deterministic and must not trigger ZFA009',
        );
      });

      test('allows ephemeral runtime access inside phase execute callbacks outside extractIdentity', () {
        final source = _wrapDurableUseCaseSource(
          extractIdentityBody: "(input) => <String, Object?>{'tenantId': input.tenantId, 'orderId': input.orderId}",
          phaseExecuteBody: '''
(input, runtime) async {
  final trace = runtime.context.traceId;
  final now = DateTime.now().millisecondsSinceEpoch;
  final nonce = const Uuid().v4();
  final jitter = Random().nextInt(50);
  return Result.ok(<String, Object?>{
    'trace': trace,
    'now': now,
    'nonce': nonce,
    'jitter': jitter,
  });
}''',
        );

        final violations = auditor
            .auditSource(
              source: source,
              filePath: 'lib/application/checkout_order_usecase.dart',
            )
            .where((v) => v.ruleId == 'ZFA009')
            .toList();

        expect(violations, isEmpty);
      });

      test('UseCaseAstEmitter output passes ZFA009 without violations', () {
        // The generator and the auditor must agree by construction: whatever
        // `UseCaseAstEmitter` emits for a valid durable spec is, by definition,
        // a task identity the proof chain accepts.
        const spec = UseCaseSpec(
          name: 'ProcessRefund',
          inputType: 'ProcessRefundIntent',
          outputType: 'RefundReceipt',
          isDurable: true,
          identityFields: <String>['tenantId', 'refundId', 'deadline'],
          phases: <DurablePhaseSpec>[
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'Map<String, Object?>',
              outputType: 'Map<String, Object?>',
              decodeInputExpression: 'wire',
              encodeInputExpression: 'input',
              decodeOutputExpression: 'wire',
              encodeOutputExpression: 'output',
              executeExpression: '(input, runtime) async => Result.ok(input)',
            ),
          ],
        );
        final emitter = UseCaseAstEmitter();
        final emitted = emitter.emit(spec);

        // Guard the premise: the spec is one the emitter accepts, and the
        // emitted source really builds a durable task identity, so an empty
        // ZFA009 result below is not vacuous.
        expect(emitter.validate(spec), isEmpty);
        expect(emitted, contains('extractIdentity'));
        expect(emitted, contains('ZfaTask<'));

        final violations = auditor
            .auditSource(
              source: emitted,
              filePath: 'lib/application/process_refund_usecase.dart',
            )
            .where((v) => v.ruleId == 'ZFA009')
            .toList();

        expect(violations, isEmpty);
      });
    },
  );

  group(
    'ProofChainRunner & `zfa proof check --strict` integration with ZFA009',
    () {
      late Directory tempProject;
      late File useCaseFile;

      setUp(() {
        tempProject = Directory.systemTemp.createTempSync(
          'zuraffa_proof_zfa009_',
        );
        useCaseFile = File(
          '${tempProject.path}/lib/application/checkout_order_usecase.dart',
        )..parent.createSync(recursive: true);
      });

      tearDown(() {
        if (tempProject.existsSync()) tempProject.deleteSync(recursive: true);
      });

      /// The report lines of every ZFA009 finding a strict chain run reports.
      ///
      /// The runner indents each violation under a heading, and every finding
      /// carries a continuation `--> fix:` line, so match on the trimmed code
      /// prefix and keep only the code-bearing lines.
      List<String> strictZfa009Lines() {
        final result = ProofChainRunner(
          root: tempProject.path,
          strict: true,
        ).run();
        return const LineSplitter()
            .convert(result.report)
            .where((line) => line.trimLeft().startsWith('ZFA009'))
            .toList();
      }

      test('fails `zfa proof check --strict` when extractIdentity references context.deadline or DateTime.now(), and passes once switched to input.deadline', () async {
        // 1. Write non-deterministic extractIdentity using context.deadline + DateTime.now().
        useCaseFile.writeAsStringSync(
          _wrapDurableUseCaseSource(
            extractIdentityBody: "(input) => <String, Object?>{'orderId': input.orderId, 'deadline': context.deadline, 'ts': DateTime.now()}",
          ),
        );

        final failed = ProofChainRunner(
          root: tempProject.path,
          strict: true,
        ).run();
        expect(failed.ok, isFalse);
        expect(failed.exitCode, ProofChainRunner.exitBoundary);
        final failedLines = strictZfa009Lines();
        expect(failedLines, hasLength(2));
        expect(failedLines.join('\n'), contains('context.deadline'));
        expect(failedLines.join('\n'), contains('DateTime.now'));

        final cliOutput = StringBuffer();
        final cli = CliRunner()..add(proofCommand());
        final cliExitCode = await cli.run(
          ['proof', 'check', '--strict', '-C', tempProject.path],
          out: cliOutput,
          err: cliOutput,
        );
        expect(cliExitCode, isNot(0));
        expect(cliOutput.toString(), contains('ZFA009'));
        expect(cliOutput.toString(), contains('context.deadline'));
        expect(cliOutput.toString(), contains('--> fix:'));

        // 2. Replace ephemeral expressions with deterministic domain field `input.deadline`.
        useCaseFile.writeAsStringSync(
          _wrapDurableUseCaseSource(
            extractIdentityBody: "(input) => <String, Object?>{'orderId': input.orderId, 'deadline': input.deadline}",
          ),
        );

        final passed = ProofChainRunner(
          root: tempProject.path,
          strict: true,
        ).run();
        expect(passed.ok, isTrue);
        expect(passed.warnings, isEmpty);
        expect(strictZfa009Lines(), isEmpty);

        final cleanCliOutput = StringBuffer();
        final cleanCli = CliRunner()..add(proofCommand());
        final cleanExitCode = await cleanCli.run(
          ['proof', 'check', '--strict', '-C', tempProject.path],
          out: cleanCliOutput,
          err: cleanCliOutput,
        );
        expect(cleanExitCode, 0);
      });

      test(
        'without --strict the same ZFA009 finding is a warning, not a failure',
        () async {
          useCaseFile.writeAsStringSync(
            _wrapDurableUseCaseSource(
              extractIdentityBody: "(input) => <String, Object?>{'orderId': input.orderId, 'ts': DateTime.now()}",
            ),
          );

          final lenient = ProofChainRunner(root: tempProject.path).run();
          expect(lenient.ok, isTrue);
          expect(lenient.warnings.map((w) => w.ruleId), ['ZFA009']);

          final cliOutput = StringBuffer();
          final cliErr = StringBuffer();
          final cli = CliRunner()..add(proofCommand());
          final exitCode = await cli.run(
            ['proof', 'check', '-C', tempProject.path],
            out: cliOutput,
            err: cliErr,
          );
          expect(exitCode, 0);
          expect(cliOutput.toString(), isNot(contains('ZFA009')));
          expect(cliErr.toString(), contains('ZFA009'));
          expect(cliErr.toString(), contains('--> fix:'));
        },
      );

      test(
        'every other boundary rule fails the chain with or without --strict',
        () async {
          useCaseFile.writeAsStringSync(
            _wrapDurableUseCaseSource(
              extractIdentityBody:
                  "(input) => <String, Object?>{'orderId': input.orderId}",
            ),
          );
          File('${tempProject.path}/lib/domain/repositories/order_store.dart')
            ..parent.createSync(recursive: true)
            ..writeAsStringSync('abstract class OrderStore {}\n');

          for (final strict in <bool>[false, true]) {
            final result = ProofChainRunner(
              root: tempProject.path,
              strict: strict,
            ).run();
            expect(result.ok, isFalse, reason: 'strict: $strict');
            expect(result.exitCode, ProofChainRunner.exitBoundary);
            expect(result.report, contains('ZFA001'));
            expect(result.warnings, isEmpty);
          }
        },
      );
    },
  );
}
