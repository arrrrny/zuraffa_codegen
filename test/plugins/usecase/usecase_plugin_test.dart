import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_context.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

import '../../support/consumer_package.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

/// The durable shape: a task-driven use case with a structural identity.
///
/// The ephemeral archetype is the other shape (zuraffa_codegen#486), covered by
/// its own tests below.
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
    final op = (await plugin.plan(context())).operations.first;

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

  test('a spec named after its class emits one UseCase and one file', () async {
    // zuraffa_codegen#171: the make path fed the raw spec name to the factory,
    // which appended the suffix again — `CheckoutOrderUseCaseUseCase` in
    // `checkout_order_use_case.dart`.
    const suffixed = UseCaseSpec(
      name: 'CheckoutOrderUseCase',
      outputType: 'CheckoutOrderOutput',
      intentType: 'CheckoutOrderIntent',
      kind: UseCaseKind.use,
      dependencies: ['PaymentGatewayService'],
      durable: true,
      identityFields: ['token'],
      phases: [
        DurablePhase(
          name: 'capture_payment',
          inputType: 'CheckoutOrderIntent',
          outputType: 'CheckoutOrderOutput',
          serviceField: '_paymentGatewayService',
          executeMethod: 'charge',
        ),
      ],
    );
    final op = (await UseCasePlugin(usecases: const [suffixed]).plan(context()))
        .operations
        .first;

    // The stem is the task name, so both spellings write the same file.
    expect(op.path, 'lib/src/domain/usecases/checkout_order.dart');
    expect(op.content, contains('class CheckoutOrderUseCase\n'));
    expect(op.content, isNot(contains('CheckoutOrderUseCaseUseCase')));
    expect(op.content, contains('void registerCheckoutOrderDurableTask('));
  });

  test('emits the task-registry helper the bootstrap calls', () async {
    final plugin = UseCasePlugin(usecases: const [_durableSpec]);
    final op = (await plugin.plan(context())).operations.first;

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

  test(
    'emits the ephemeral archetype subclass for a non-durable spec',
    () async {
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

      final operations = (await plugin.plan(context())).operations;
      final useCase = operations.first;
      expect(useCase.path, 'lib/src/domain/usecases/add_to_cart.dart');
      expect(
        useCase.content,
        contains(
          'class AddToCartUseCase extends ZfaUseCase<AddToCartIntent, Cart>',
        ),
      );
      expect(useCase.content, contains('Future<Cart> execute('));
      expect(
        useCase.content,
        contains('final CartRepository _cartRepository;'),
      );
      expect(useCase.content, isNot(contains('buildTask(')));
      expect(useCase.content, isNot(contains('ZfaDurableUseCase')));
    },
  );

  test('emits the wired body for an ephemeral spec with a phase', () async {
    // zuraffa_codegen#574: a declared phase wires the ephemeral execute body
    // instead of the UnimplementedError scaffold.
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'ReadNavigationState',
          outputType: 'NavigationState',
          intentType: 'ReadNavigationStateIntent',
          kind: UseCaseKind.use,
          dependencies: ['WebViewPlatformPort'],
          phases: [
            DurablePhase(
              name: 'run',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_webViewPlatformPort',
              executeMethod: 'readNavigationState',
            ),
          ],
        ),
      ],
    );
    final op = (await plugin.plan(context())).operations.first;
    expect(
      op.content,
      contains(
        'class ReadNavigationStateUseCase\n'
        '    extends ZfaUseCase<ReadNavigationStateIntent, NavigationState>',
      ),
    );
    expect(op.content, contains('_webViewPlatformPort.readNavigationState('));
    expect(op.content, isNot(contains('UnimplementedError')));
  });

  test(
    'a direct two-phase ephemeral spec is a typed misuse, not a StateError',
    () async {
      // zuraffa_codegen#576: UseCaseSpec is public API, so the ephemeral
      // invariants cannot live only in the CLI grammar.
      const phase = DurablePhase(
        name: 'run',
        inputType: 'In',
        outputType: 'Out',
        serviceField: '_port',
        executeMethod: 'read',
      );
      final plugin = UseCasePlugin(
        usecases: const [
          UseCaseSpec(
            name: 'Ephemeral',
            outputType: 'Out',
            intentType: 'In',
            kind: UseCaseKind.use,
            dependencies: [],
            phases: [phase, phase],
          ),
        ],
      );
      final result = await plugin.validate(
        PluginContext(generation: context(), capabilities: const {}),
      );
      expect(result.isValid, isFalse);
      expect(result.reasons.join('\n'), contains('2 phases'));
      await expectLater(
        plugin.plan(context()),
        throwsA(
          isA<ZfaMisuseError>().having(
            (ZfaMisuseError e) => e.message,
            'message',
            contains('wires exactly one'),
          ),
        ),
      );
    },
  );

  test(
    'an ephemeral spec whose phase does not match the intent is invalid',
    () async {
      final plugin = UseCasePlugin(
        usecases: const [
          UseCaseSpec(
            name: 'Ephemeral',
            outputType: 'Out',
            intentType: 'In',
            kind: UseCaseKind.use,
            dependencies: [],
            phases: [
              DurablePhase(
                name: 'run',
                inputType: 'Other',
                outputType: 'Out',
                serviceField: '_port',
                executeMethod: 'read',
              ),
            ],
          ),
        ],
      );
      final result = await plugin.validate(
        PluginContext(generation: context(), capabilities: const {}),
      );
      expect(result.isValid, isFalse);
      expect(result.reasons.join('\n'), contains('inputType'));
    },
  );

  test('pairs every emitted use case with its test scaffold', () async {
    final plugin = UseCasePlugin(usecases: const [_durableSpec]);
    final operations = (await plugin.plan(context())).operations;

    expect(operations, hasLength(2));
    expect(
      operations.last.path,
      'test/domain/usecases/checkout_order_test.dart',
    );
    final scaffold = operations.last.content!;
    expect(scaffold, contains("group('CheckoutOrderUseCase'"));
    expect(
      scaffold,
      contains(
        'List<ZfaDurableUseCase<CheckoutOrderIntent, CheckoutOrderOutput>>',
      ),
    );
    expect(scaffold, contains('<CheckoutOrderUseCase>[];'));
    expect(
      scaffold,
      contains("skip: 'scaffold: wire the generated use-case body'"),
    );
  });

  test('emits flutter_test in the paired test of a Flutter package '
      '(issue #518)', () async {
    final fileSystem = InMemoryFileSystem()
      ..seed(
        'pubspec.yaml',
        'name: browser_core\n'
            'dependencies:\n'
            '  flutter:\n'
            '    sdk: flutter\n',
      );
    final operations = (await UseCasePlugin(
      usecases: const [_durableSpec],
    ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;
    final scaffold = operations.last.content!;
    expect(
      scaffold,
      contains("import 'package:flutter_test/flutter_test.dart';"),
    );
    expect(scaffold, isNot(contains("import 'package:test/test.dart';")));
  });

  test(
    'keeps package:test in the paired test of a pure Dart package',
    () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: browser_core\n');
      final operations = (await UseCasePlugin(
        usecases: const [_durableSpec],
      ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;
      final scaffold = operations.last.content!;
      expect(scaffold, contains("import 'package:test/test.dart';"));
      expect(scaffold, isNot(contains('package:flutter_test')));
    },
  );

  test('two spellings of one use case fail with a nameable misuse', () async {
    // zuraffa_codegen#171: both spellings now share one file stem, so the pair
    // used to abort the transaction with "duplicate operation in one batch" —
    // a message that named neither spec.
    const bare = UseCaseSpec(
      name: 'UpdateProduct',
      outputType: 'UpdateProduct',
      intentType: 'UpdateProductIntent',
      kind: UseCaseKind.use,
      dependencies: ['ProductRepository'],
      durable: true,
      identityFields: ['id'],
      phases: [
        DurablePhase(
          name: 'run',
          inputType: 'UpdateProductIntent',
          outputType: 'UpdateProduct',
          serviceField: '_productRepository',
          executeMethod: 'update',
        ),
      ],
    );
    const suffixed = UseCaseSpec(
      name: 'UpdateProductUseCase',
      outputType: 'UpdateProduct',
      intentType: 'UpdateProductIntent',
      kind: UseCaseKind.use,
      dependencies: ['ProductRepository'],
      durable: true,
      identityFields: ['id'],
      phases: [
        DurablePhase(
          name: 'run',
          inputType: 'UpdateProductIntent',
          outputType: 'UpdateProduct',
          serviceField: '_productRepository',
          executeMethod: 'update',
        ),
      ],
    );

    await expectLater(
      UseCasePlugin(usecases: const [bare, suffixed]).plan(context()),
      throwsA(
        isA<ZfaMisuseError>()
            .having((e) => e.message, 'message', contains('"UpdateProduct"'))
            .having(
              (e) => e.message,
              'message',
              contains('"UpdateProductUseCase"'),
            )
            .having(
              (e) => e.message,
              'message',
              contains('lib/src/domain/usecases/update_product.dart'),
            )
            .having(
              (e) => e.fixHint,
              'fixHint',
              contains('suffix is optional'),
            ),
      ),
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
          name: 'NoPhases',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
          durable: true,
          identityFields: ['id'],
        ),
      ],
    );

    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    expect(result.isValid, isFalse);
    expect(result.reasons, hasLength(2));
    expect(result.reasons.first, contains('NoIdentity'));
    expect(result.reasons.last, contains('NoPhases'));
    // The messages are user-facing diagnostics, pinned verbatim: `non-empty`
    // and `phases` are the two instructions.
    expect(result.reasons.first, contains('declares no identityFields'));
    expect(result.reasons.last, contains('declares no phases'));
  });

  test('a failing plan carries the durable fix hint verbatim', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'DurableWithoutStructure',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
          durable: true,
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
          contains('"identityFields" and "phases"'),
        ),
      ),
    );
  });

  test('validate accepts an ephemeral spec', () async {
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
    expect(result.isValid, isTrue);
  });

  test('a multi-problem validation names how many specs failed', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'NoIdentity',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
          durable: true,
        ),
        UseCaseSpec(
          name: 'NoPhases',
          outputType: 'Out',
          intentType: 'In',
          kind: UseCaseKind.use,
          dependencies: [],
          durable: true,
          identityFields: ['id'],
        ),
      ],
    );
    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    // The summary line is surfaced by the CLI, so it is pinned: the count and
    // the `use-case` compound are the two halves a reader parses.
    expect(result.message, contains('3 use-case spec problem(s)'));
  });

  test('an empty use-case list plans no operations', () async {
    final plan = await UseCasePlugin(usecases: const []).plan(context());
    expect(plan.operations, isEmpty);
  });

  test('imports every spec type from the library that declares it', () async {
    // zuraffa_codegen#349: the intent, each phase's wire types and each
    // injected interface were referenced with a bare `refer(name)`, so the
    // emitted file named types it never imported.
    final project = Directory.systemTemp.createTempSync('zfa_usecase_types_');
    addTearDown(() => project.deleteSync(recursive: true));
    seedConsumerPackage(
      project,
      types: [
        'CheckoutOrderIntent',
        'CheckoutOrderOutput',
        'PaymentGatewayService',
      ],
    );

    final plugin = UseCasePlugin(
      usecases: const [_durableSpec],
      root: project.path,
    );
    final content = (await plugin.plan(context())).operations.first.content!;

    // Three distinct types, one shared library: exactly one import, and it is
    // the package URI the analyzer resolved the declarations to.
    expect(
      RegExp("import 'package:consumer_app/src/domain/consumer_types.dart';")
          .allMatches(content),
      hasLength(1),
    );
    expect(
      content,
      contains('final PaymentGatewayService _paymentGatewayService;'),
    );
    expect(
      content,
      contains('ZfaTaskPhase<CheckoutOrderIntent, CheckoutOrderOutput>'),
    );
  });

  test('an unresolvable spec type is a named diagnostic, not a file', () async {
    final project = Directory.systemTemp.createTempSync('zfa_usecase_types_');
    addTearDown(() => project.deleteSync(recursive: true));
    seedConsumerPackage(project, types: ['CheckoutOrderIntent']);

    final plugin = UseCasePlugin(
      usecases: const [_durableSpec],
      root: project.path,
    );

    await expectLater(
      plugin.plan(context()),
      throwsA(
        isA<UnresolvedTypeException>()
            .having(
              (e) => e.message,
              'message',
              allOf(
                contains('CheckoutOrderOutput'),
                contains('PaymentGatewayService'),
              ),
            )
            .having((e) => e.fixHint, 'fixHint', contains('declare')),
      ),
    );
  });
}
