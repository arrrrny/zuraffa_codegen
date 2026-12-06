import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/emitters/usecase_ast_emitter.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';

/// ZFA009 BEHAVIOR-CONTRACT MATRIX (issue #145 review finding).
///
/// `ZfaTask.extractIdentity` determinism is enforced on three paths — the
/// boundary auditor (`zfa proof check`), the proof-chain source seam, and the
/// usecase emitter's `validate` (`zfa_generate_usecase`). They must give the
/// SAME verdict for the SAME identity body, or the generator accepts an
/// identity the proof check rejects (and vice-versa). This test pins every path
/// to one shared corpus so the rule cannot drift per path again.
///
/// All three now scan through `scanIdentityDeterminism`
/// (`lib/src/proof/identity_determinism.dart`); this matrix is the guard that
/// keeps it that way.
void main() {
  // Each corpus entry is an `extractIdentity` body (a map-literal expression),
  // the source the auditor/emitter/runner all examine.
  final corpus = <({String name, String body, bool flagged})>[
    (
      name: 'canonical input fields only',
      body:
          "<String, Object?>{'orderId': input.orderId, 'tenantId': input.tenantId}",
      flagged: false,
    ),
    (
      name: 'input.deadline is canonical domain input',
      body:
          "<String, Object?>{'orderId': input.orderId, 'deadline': input.deadline}",
      flagged: false,
    ),
    (
      name: 'context.traceId receiver',
      body:
          "<String, Object?>{'orderId': input.orderId, 'traceId': context.traceId}",
      flagged: true,
    ),
    (
      name: 'ctx.spanId receiver',
      body: "<String, Object?>{'orderId': input.orderId, 'spanId': ctx.spanId}",
      flagged: true,
    ),
    (
      name: 'DateTime.now()',
      body:
          "<String, Object?>{'orderId': input.orderId, 'ts': DateTime.now().millisecondsSinceEpoch}",
      flagged: true,
    ),
    (
      name: 'Uuid().v4()',
      body: "<String, Object?>{'orderId': input.orderId, 'nonce': Uuid().v4()}",
      flagged: true,
    ),
    (
      name: 'Ulid().toStr()',
      body:
          "<String, Object?>{'orderId': input.orderId, 'nonce': Ulid().toStr()}",
      flagged: true,
    ),
    (
      name: 'Random().nextInt()',
      body:
          "<String, Object?>{'orderId': input.orderId, 'salt': Random().nextInt(1000)}",
      flagged: true,
    ),
    (
      name: 'Object.hash()',
      body:
          "<String, Object?>{'orderId': input.orderId, 'hash': Object.hash(input.orderId, input.amountCents)}",
      flagged: true,
    ),
  ];

  String auditorSource(String body) =>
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
      extractIdentity: (input) => $body,
      encodeInitialInput: (input) => input.toWire(),
      decodeFinalOutput: (wire) => wire['id']! as String,
      phases: const <ZfaTaskPhase<Object?, Object?>>[],
    );
  }
}
''';

  bool auditorFlags(String body) => BoundaryHygieneAuditor()
      .auditSource(
        source: auditorSource(body),
        filePath: 'lib/application/checkout_order_usecase.dart',
      )
      .any((v) => v.ruleId == 'ZFA009');

  bool emitterFlags(String body) => UseCaseAstEmitter()
      .validate(
        UseCaseSpec(
          name: 'CheckoutOrder',
          inputType: 'CheckoutIntent',
          outputType: 'String',
          isDurable: true,
          identityExpression: body,
        ),
      )
      .any((d) => d.code == 'ZFA009');

  bool runnerFlags(String body, Directory project) {
    File(
      '${project.path}/lib/application/checkout_order_usecase.dart',
    ).parent.createSync(recursive: true);
    File(
      '${project.path}/lib/application/checkout_order_usecase.dart',
    ).writeAsStringSync(auditorSource(body));
    final result = ProofChainRunner(root: project.path).run();
    return result.warnings.any((w) => w.ruleId == 'ZFA009') ||
        result.report.contains('ZFA009');
  }

  group(
    'ZFA009 behavior-contract matrix — auditor / source seam / emitter',
    () {
      late Directory project;

      setUp(() {
        project = Directory.systemTemp.createTempSync('zfa009_matrix_');
      });

      tearDown(() {
        if (project.existsSync()) project.deleteSync(recursive: true);
      });

      for (final entry in corpus) {
        test(
          '${entry.name}: all three paths agree (flagged=${entry.flagged})',
          () {
            final auditor = auditorFlags(entry.body);
            final emitter = emitterFlags(entry.body);
            final runner = runnerFlags(entry.body, project);

            expect(
              auditor,
              entry.flagged,
              reason: 'auditor verdict for "${entry.name}"',
            );
            expect(
              emitter,
              entry.flagged,
              reason: 'emitter validate verdict for "${entry.name}"',
            );
            expect(
              runner,
              entry.flagged,
              reason: 'proof-chain source seam verdict for "${entry.name}"',
            );
            expect(
              auditor == emitter && emitter == runner,
              isTrue,
              reason:
                  'the three ZFA009 paths must not drift for "${entry.name}" '
                  '(auditor=$auditor, emitter=$emitter, runner=$runner)',
            );
          },
        );
      }
    },
  );
}
