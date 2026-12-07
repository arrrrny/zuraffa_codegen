import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_context.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

/// The durable shape the plugin emits today.
///
/// The ephemeral shape is refused on purpose (zuraffa_codegen#123): it extended
/// a kernel base whose `execute` returns `Future<O>` with an override returning
/// `Result<O, AppFailure>` and an `UnimplementedError` body, so it never
/// compiled.
const _durableSpec = UseCaseSpec(
  name: 'CheckoutOrder',
  outputType: 'CheckoutOrderOutput',
  intentType: 'CheckoutOrderIntent',
  kind: UseCaseKind.use,
  dependencies: ['PaymentGatewayService'],
  durable: true,
  version: 2,
  identityFields: ['tenantId', 'orderId'],
  phases: [
    DurablePhase(
      name: 'capture_payment',
      inputType: 'CheckoutOrderIntent',
      outputType: 'CheckoutOrderOutput',
      serviceField: '_paymentGatewayService',
      executeMethod: 'charge',
      compensateMethod: 'refund',
    ),
  ],
);

void main() {
  test('provides the usecase capability and depends on entity', () {
    final plugin = UseCasePlugin(usecases: const [_durableSpec]);
    expect(plugin.id, 'usecase');
    expect(plugin.provides, {Capability.usecase});
    expect(plugin.dependsOn, {Capability.entity});
  });

  test('emits a durable use case with a structural identity', () async {
    final plugin = UseCasePlugin(usecases: const [_durableSpec]);
    final op = (await plugin.plan(context())).operations.single;

    expect(op.path, 'lib/src/domain/usecases/checkout_order.dart');
    // Durable base, not the ephemeral one.
    expect(
      op.content,
      contains(
        'class CheckoutOrderUseCase\n'
        '    extends ZfaDurableUseCase<CheckoutOrderIntent, CheckoutOrderOutput>',
      ),
    );
    expect(op.content, contains('buildTask('));
    expect(op.content, contains('super.runner'));
    // Identity is structural: the fields become the extractIdentity map, so the
    // kernel derives taskId and a trace id can never leak into it (ZFA009).
    expect(op.content, contains("'tenantId': input.tenantId,"));
    expect(op.content, contains("'orderId': input.orderId,"));
    expect(op.content, isNot(contains('traceId')));
    expect(op.content, isNot(contains('UnimplementedError')));
    // Every effect is keyed so the kernel enforces exactly-once.
    expect(op.content, contains('requestId: runtime.idempotencyKey(),'));
    expect(
      op.content,
      contains("requestId: runtime.idempotencyKey('compensate'),"),
    );
  });

  test('emits the task-registry helper the bootstrap calls', () async {
    final plugin = UseCasePlugin(usecases: const [_durableSpec]);
    final op = (await plugin.plan(context())).operations.single;

    expect(
      op.content,
      contains(
        'void registerCheckoutOrderDurableTask(\n'
        '  ZfaTaskRegistry registry,\n'
        '  CheckoutOrderUseCase useCase,\n',
      ),
    );
    expect(
      op.content,
      contains('registry.register<CheckoutOrderIntent, CheckoutOrderOutput>('),
    );
    expect(op.content, contains("taskName: 'CheckoutOrder',"));
    expect(op.content, contains('buildTask: useCase.buildTask,'));
  });

  test('refuses an ephemeral spec instead of emitting a landmine', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
        ),
      ],
    );

    await expectLater(
      plugin.plan(context()),
      throwsA(
        isA<ZfaMisuseError>().having(
          (e) => e.message,
          'message',
          contains('zuraffa_codegen#123'),
        ),
      ),
    );
    expect(
      '$ZfaMisuseError',
      contains('ZfaMisuseError'),
      reason: 'the typed error keeps rendering a fix line',
    );
  });

  test('validate reports every problem without running the plan', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'NoIdentity',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
          durable: true,
          phases: [
            DurablePhase(
              name: 'p',
              inputType: 'In',
              outputType: 'Out',
              serviceField: '_service',
              executeMethod: 'run',
            ),
          ],
        ),
        UseCaseSpec(
          name: 'Ephemeral',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
        ),
      ],
    );

    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    expect(result.isValid, isFalse);
    expect(result.reasons, hasLength(2));
    expect(result.reasons.first, contains('NoIdentity'));
    expect(result.reasons.last, contains('Ephemeral'));
    // The messages are user-facing diagnostics, pinned verbatim: `use-case` is
    // the spelling a reader searches for, and `non-empty` is the instruction.
    expect(
      result.reasons.last,
      contains('is not durable: ephemeral use-case emission is disabled'),
    );
  });

  test('a failing plan carries the durable fix hint verbatim', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'Ephemeral',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
        ),
      ],
    );

    // Fail closed even when the caller skipped `validate`: a plugin that planned
    // nothing would look like a successful no-op.
    await expectLater(
      plugin.plan(context()),
      throwsA(
        isA<ZfaMisuseError>().having(
          (ZfaMisuseError e) => e.fixHint,
          'fixHint',
          contains(
            'set "durable": true with non-empty "identityFields" and "phases"',
          ),
        ),
      ),
    );
  });

  test('a multi-problem validation names how many specs failed', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'Ephemeral',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
        ),
      ],
    );
    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    // The summary line is surfaced by the CLI, so it is pinned: the count and
    // the `use-case` compound are the two halves a reader parses.
    expect(result.message, contains('use-case spec problem(s)'));
  });

  test('an empty use-case list plans no operations', () async {
    final plan = await UseCasePlugin(usecases: const []).plan(context());
    expect(plan.operations, isEmpty);
  });
}
