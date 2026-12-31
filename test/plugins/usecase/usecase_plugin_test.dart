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
    expect(
      op.content,
      contains("'tenantId': _zfaIdentityWireValue(input.tenantId),"),
    );
    expect(
      op.content,
      contains("'orderId': _zfaIdentityWireValue(input.orderId),"),
    );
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
    // zuraffa_codegen#1338: the boundary returns the port's Result; execute
    // stays the kernel hook and only unwraps it.
    expect(
      op.content,
      contains('Future<Result<NavigationState, AppFailure>> call('),
    );
    expect(op.content, contains('return outcome0;'));
    expect(op.content, contains('await call('));
  });

  test('a chained ephemeral spec is valid and emits every call', () async {
    // zuraffa_codegen#1249: two sequential port calls in one ephemeral body.
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'ScanBarcode',
          outputType: 'ScanResult',
          intentType: 'ScanBarcodeIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScannerPort', 'ScanStoreRepository'],
          phases: [
            DurablePhase(
              name: 'scan',
              inputType: 'ScanBarcodeIntent',
              outputType: 'Barcode',
              serviceField: '_scannerPort',
              executeMethod: 'scan',
            ),
            DurablePhase(
              name: 'persist',
              inputType: 'Barcode',
              outputType: 'ScanResult',
              serviceField: '_scanStoreRepository',
              executeMethod: 'save',
            ),
          ],
        ),
      ],
    );
    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    expect(result.isValid, isTrue, reason: result.reasons.join('\n'));
    final op = (await plugin.plan(context())).operations.first;
    expect(op.content, contains('_scannerPort.scan('));
    expect(op.content, contains('_scanStoreRepository.save(step0'));
  });

  test(
    'a broken ephemeral chain is a typed problem, not a StateError',
    () async {
      // zuraffa_codegen#576, #1249: UseCaseSpec is public API, so the chain
      // invariant cannot live only in the CLI grammar. The second phase
      // consumes `In`, but the first one produced `Out`.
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
      expect(result.reasons.join('\n'), contains('In'));
      await expectLater(plugin.plan(context()), throwsA(isA<ZfaMisuseError>()));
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
      scaffold.replaceAll(RegExp(r'\s+'), ''),
      contains(
        'isA<List<ZfaDurableUseCase<CheckoutOrderIntent,'
        'CheckoutOrderOutput>>>()',
      ),
    );
    expect(scaffold, isNot(contains('skip:')));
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

  test('a spec outputPath moves the use case and its paired test', () async {
    // zuraffa_codegen#1249: a flat v8 consumer keeps every use case under
    // lib/src/usecases/, not the generator's lib/src/domain/usecases/ default.
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'FetchListing',
          outputType: 'Listing',
          intentType: 'FetchListingIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScraperPort'],
          outputPath: 'lib/src/usecases/fetch_listing.dart',
        ),
      ],
    );
    final operations = (await plugin.plan(context())).operations;
    expect(operations.first.path, 'lib/src/usecases/fetch_listing.dart');
    expect(operations.last.path, 'test/usecases/fetch_listing_test.dart');
  });

  test('a spec testRoot moves the paired test', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'FetchListing',
          outputType: 'Listing',
          intentType: 'FetchListingIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScraperPort'],
          outputPath: 'lib/src/usecases/fetch_listing.dart',
          testRoot: 'test/src/',
        ),
      ],
    );
    final operations = (await plugin.plan(context())).operations;
    expect(operations.last.path, 'test/src/usecases/fetch_listing_test.dart');
  });

  test(
    'testRunner forces the pure Dart harness in a Flutter package',
    () async {
      // zuraffa_codegen#1249: a consumer with a pure-Dart test/ gate cannot
      // commit a flutter_test import even though the app package is Flutter.
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: browser_core\n'
              'dependencies:\n'
              '  flutter:\n'
              '    sdk: flutter\n',
        );
      final operations = (await UseCasePlugin(
        usecases: const [
          UseCaseSpec(
            name: 'FetchListing',
            outputType: 'Listing',
            intentType: 'FetchListingIntent',
            kind: UseCaseKind.use,
            dependencies: ['ScraperPort'],
            testRunner: UseCaseTestRunner.dart,
          ),
        ],
      ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;
      final scaffold = operations.last.content!;
      expect(scaffold, contains("import 'package:test/test.dart';"));
      expect(scaffold, isNot(contains('package:flutter_test')));
    },
  );

  test(
    'testRunner forces the Flutter harness in a pure Dart package',
    () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: browser_core\n');
      final operations = (await UseCasePlugin(
        usecases: const [
          UseCaseSpec(
            name: 'FetchListing',
            outputType: 'Listing',
            intentType: 'FetchListingIntent',
            kind: UseCaseKind.use,
            dependencies: ['ScraperPort'],
            testRunner: UseCaseTestRunner.flutter,
          ),
        ],
      ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;
      final scaffold = operations.last.content!;
      expect(
        scaffold,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
    },
  );

  test('an outputPath that is not a .dart file is a typed problem', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'FetchListing',
          outputType: 'Listing',
          intentType: 'FetchListingIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScraperPort'],
          outputPath: 'lib/src/usecases/fetch_listing',
        ),
      ],
    );
    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    expect(result.isValid, isFalse);
    expect(result.reasons.join('\n'), contains('.dart'));
  });

  test('a bodyExtension spec delegates to a consumer-owned part', () async {
    // zuraffa_codegen#1249: the shapes the phase grammar cannot express get an
    // extension point, while the use case file itself stays generator-owned.
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'VerifyReceipt',
          outputType: 'ReceiptVerdict',
          intentType: 'VerifyReceiptIntent',
          kind: UseCaseKind.use,
          dependencies: ['ReceiptPort'],
          bodyExtension: true,
        ),
      ],
    );
    final operations = (await plugin.plan(context())).operations;
    final useCase = operations.firstWhere(
      (o) => o.path == 'lib/src/domain/usecases/verify_receipt.dart',
    );
    expect(useCase.content, contains("part 'verify_receipt.body.dart';"));
    expect(
      useCase.content,
      contains('return verifyReceiptBody(this, intent, ctx);'),
    );
    expect(useCase.content, isNot(contains('UnimplementedError')));
    final part = operations.firstWhere(
      (o) => o.path == 'lib/src/domain/usecases/verify_receipt.body.dart',
    );
    expect(part.content, contains("part of 'verify_receipt.dart';"));
    expect(part.content, contains('Future<ReceiptVerdict> verifyReceiptBody('));
    expect(part.content, contains('ZfaContext ctx'));
    expect(part.content, contains('throw UnimplementedError('));
  });

  test('a shell entry declares the consumer entry and its scaffold', () async {
    // zuraffa_codegen#1326: VerifyReceipt is a plain class whose entry is
    // `call({receiptId, context})`, not the archetype's `execute(intent, ctx)`.
    final plugin = UseCasePlugin(
      usecases: [
        UseCaseSpec(
          name: 'VerifyReceipt',
          outputType: 'VerifiedReceipt',
          intentType: 'VerifyReceiptIntent',
          kind: UseCaseKind.plain,
          dependencies: const [],
          bodyExtension: true,
          shell: UseCaseShellSpec(
            fields: const [
              UseCaseShellField(
                name: 'journal',
                type: 'ZfaWalJournal',
                parameter: UseCaseFieldParameter.requiredNamed,
              ),
            ],
            entry: const UseCaseEntrySpec(
              name: 'call',
              returnType: 'Future<Result<VerifiedReceipt, AppFailure>>',
              parameters: [
                UseCaseShellParameter(
                  name: 'receiptId',
                  type: 'String',
                  named: true,
                  required: true,
                ),
                UseCaseShellParameter(
                  name: 'context',
                  type: 'ZfaContext',
                  named: true,
                  required: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
    final operations = (await plugin.plan(context())).operations;
    final useCase = operations.firstWhere(
      (o) => o.path == 'lib/src/domain/usecases/verify_receipt.dart',
    );
    expect(
      useCase.content,
      contains('Future<Result<VerifiedReceipt, AppFailure>> call('),
    );
    expect(
      useCase.content,
      contains(
        'return verifyReceiptBody(this, receiptId: receiptId, '
        'context: context);',
      ),
    );
    expect(useCase.content, isNot(contains('extends ')));
    final part = operations.firstWhere(
      (o) => o.path == 'lib/src/domain/usecases/verify_receipt.body.dart',
    );
    expect(part.content, contains('verifyReceiptBody('));
    expect(part.content, contains('VerifyReceiptUseCase useCase'));
    expect(part.content, contains('required String receiptId'));
    expect(part.content, contains('required ZfaContext context'));
  });

  test('a shell declares its extra imports and parts', () async {
    final plugin = UseCasePlugin(
      usecases: [
        UseCaseSpec(
          name: 'CompareOffers',
          outputType: 'OfferQuote',
          intentType: 'CompareOffersIntent',
          kind: UseCaseKind.watch,
          dependencies: const [],
          bodyExtension: true,
          shell: const UseCaseShellSpec(
            imports: ['dart:async'],
            parts: ['compare_offers.zorphy.dart'],
          ),
        ),
      ],
    );
    final content = (await plugin.plan(context())).operations.first.content!;
    expect(content, contains("import 'dart:async';"));
    expect(content, contains("part 'compare_offers.zorphy.dart';"));
    expect(content, contains("part 'compare_offers.body.dart';"));
  });

  test('a shell field type is resolved through the consumer package', () async {
    final project = Directory.systemTemp.createTempSync('zfa_usecase_shell_');
    addTearDown(() => project.deleteSync(recursive: true));
    seedConsumerPackage(
      project,
      types: ['RecordScanTelemetryIntent', 'TelemetryEvent', 'TelemetrySink'],
    );

    final plugin = UseCasePlugin(
      usecases: [
        UseCaseSpec(
          name: 'RecordScanTelemetry',
          outputType: 'void',
          intentType: 'RecordScanTelemetryIntent',
          kind: UseCaseKind.background,
          dependencies: const ['TelemetrySink'],
          bodyExtension: true,
          shell: const UseCaseShellSpec(
            fields: [
              UseCaseShellField(
                name: '_onEvent',
                type: 'void Function(TelemetryEvent event)',
                parameter: UseCaseFieldParameter.requiredNamed,
              ),
            ],
          ),
        ),
      ],
      root: project.path,
    );
    final content = (await plugin.plan(context())).operations.first.content!;
    // One library declares every named type, so exactly one import and it is
    // the package URI the analyzer resolved them to.
    expect(
      RegExp("import 'package:consumer_app/src/domain/consumer_types.dart';")
          .allMatches(content),
      hasLength(1),
    );
    expect(content, contains('void Function(TelemetryEvent)'));
    expect(content, contains('final TelemetrySink _telemetrySink;'));
  });

  test('a static shell field without an initializer is a problem', () async {
    final plugin = UseCasePlugin(
      usecases: [
        UseCaseSpec(
          name: 'CompareOffers',
          outputType: 'OfferQuote',
          intentType: 'CompareOffersIntent',
          kind: UseCaseKind.watch,
          dependencies: const [],
          bodyExtension: true,
          shell: const UseCaseShellSpec(
            fields: [
              UseCaseShellField(
                name: 'backpressureCapacity',
                type: 'int',
                isStatic: true,
              ),
            ],
          ),
        ),
      ],
    );
    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    expect(result.isValid, isFalse);
    expect(result.reasons.join('\n'), contains('backpressureCapacity'));
  });

  test('every invalid shell declaration is a named problem', () async {
    UseCaseSpec specFor(
      UseCaseShellSpec shell, {
      UseCaseKind kind = UseCaseKind.use,
      bool bodyExtension = true,
      bool durable = false,
    }) => UseCaseSpec(
      name: 'Shape',
      outputType: 'Out',
      intentType: 'ShapeIntent',
      kind: kind,
      dependencies: const [],
      bodyExtension: bodyExtension,
      durable: durable,
      shell: shell,
    );
    final cases = <String, UseCaseSpec>{
      'const but not static': specFor(
        const UseCaseShellSpec(
          fields: [UseCaseShellField(name: 'x', type: 'int', isConst: true)],
        ),
      ),
      'with no initializer': specFor(
        const UseCaseShellSpec(
          fields: [UseCaseShellField(name: 'x', type: 'int', isStatic: true)],
        ),
      ),
      'with neither a constructor parameter nor an initializer': specFor(
        const UseCaseShellSpec(
          fields: [UseCaseShellField(name: 'x', type: 'int')],
        ),
      ),
      'with both a constructor parameter and an initializer': specFor(
        const UseCaseShellSpec(
          fields: [
            UseCaseShellField(
              name: 'x',
              type: 'int',
              parameter: UseCaseFieldParameter.requiredNamed,
              initializer: '1',
            ),
          ],
        ),
      ),
      'with a default but no optional named parameter': specFor(
        const UseCaseShellSpec(
          fields: [
            UseCaseShellField(
              name: 'x',
              type: 'int',
              parameter: UseCaseFieldParameter.requiredNamed,
              defaultValue: '1',
            ),
          ],
        ),
      ),
      'declares two fields named': specFor(
        const UseCaseShellSpec(
          fields: [
            UseCaseShellField(name: '_x', type: 'int', initializer: '1'),
            UseCaseShellField(name: '_x', type: 'int', initializer: '2'),
          ],
        ),
      ),
      'with no type': specFor(
        const UseCaseShellSpec(
          fields: [UseCaseShellField(name: 'x', type: ' ', initializer: '1')],
        ),
      ),
      '"shell.entry" without "bodyExtension"': specFor(
        const UseCaseShellSpec(entry: UseCaseEntrySpec(returnType: 'void')),
        bodyExtension: false,
      ),
      'with a default but no named parameter': specFor(
        const UseCaseShellSpec(
          entry: UseCaseEntrySpec(
            returnType: 'void',
            parameters: [
              UseCaseShellParameter(name: 'x', type: 'int', defaultValue: '1'),
            ],
          ),
        ),
      ),
      'is durable but kind "plain" names an ephemeral archetype': specFor(
        const UseCaseShellSpec(),
        kind: UseCaseKind.plain,
        durable: true,
      ),
    };
    for (final entry in cases.entries) {
      final plugin = UseCasePlugin(usecases: [entry.value]);
      final result = await plugin.validate(
        PluginContext(generation: context(), capabilities: const {}),
      );
      expect(result.isValid, isFalse, reason: entry.key);
      expect(result.reasons.join('\n'), contains(entry.key));
    }
  });

  test('an existing body part is never rewritten', () async {
    const partPath = 'lib/src/domain/usecases/verify_receipt.body.dart';
    final fileSystem = InMemoryFileSystem()..seed(partPath, '// mine');
    final operations = (await UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'VerifyReceipt',
          outputType: 'ReceiptVerdict',
          intentType: 'VerifyReceiptIntent',
          kind: UseCaseKind.use,
          dependencies: ['ReceiptPort'],
          bodyExtension: true,
        ),
      ],
    ).plan(GenerationContext.create(fileSystem: fileSystem))).operations;
    expect(operations.map((o) => o.path), isNot(contains(partPath)));
  });

  test('bodyExtension conflicts with a declared body', () async {
    final plugin = UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'VerifyReceipt',
          outputType: 'ReceiptVerdict',
          intentType: 'VerifyReceiptIntent',
          kind: UseCaseKind.use,
          dependencies: ['ReceiptPort'],
          bodyExtension: true,
          phases: [
            DurablePhase(
              name: 'run',
              inputType: 'VerifyReceiptIntent',
              outputType: 'ReceiptVerdict',
              serviceField: '_receiptPort',
              executeMethod: 'verify',
            ),
          ],
        ),
      ],
    );
    final result = await plugin.validate(
      PluginContext(generation: context(), capabilities: const {}),
    );
    expect(result.isValid, isFalse);
    expect(result.reasons.join('\n'), contains('bodyExtension'));
  });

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

  group('the seven Day-Zero consumer shapes are expressible', () {
    Future<Map<String, String>> plan(UseCaseSpec spec) async {
      final operations = (await UseCasePlugin(usecases: [spec]).plan(context()))
          .operations;
      return {
        for (final operation in operations)
          operation.path: operation.content ?? '',
      };
    }

    void expectDelegates(Map<String, String> files, String stem) {
      final library = files['lib/src/domain/usecases/$stem.dart']!;
      expect(library, contains("part '$stem.body.dart';"));
      expect(files, contains('lib/src/domain/usecases/$stem.body.dart'));
    }

    test('FetchListing: one port call', () async {
      final files = await plan(
        const UseCaseSpec(
          name: 'FetchListing',
          outputType: 'Listing',
          intentType: 'FetchListingIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScraperPort'],
          phases: [
            DurablePhase(
              name: 'fetch',
              inputType: 'FetchListingIntent',
              outputType: 'Listing',
              serviceField: '_scraperPort',
              executeMethod: 'fetchListing',
            ),
          ],
        ),
      );
      expect(
        files['lib/src/domain/usecases/fetch_listing.dart'],
        contains('_scraperPort.fetchListing('),
      );
    });

    test('ScanBarcode: two sequential port calls', () async {
      final files = await plan(
        const UseCaseSpec(
          name: 'ScanBarcode',
          outputType: 'ScanResult',
          intentType: 'ScanBarcodeIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScannerPort', 'ScanStoreRepository'],
          phases: [
            DurablePhase(
              name: 'scan',
              inputType: 'ScanBarcodeIntent',
              outputType: 'Barcode',
              serviceField: '_scannerPort',
              executeMethod: 'scan',
            ),
            DurablePhase(
              name: 'persist',
              inputType: 'Barcode',
              outputType: 'ScanResult',
              serviceField: '_scanStoreRepository',
              executeMethod: 'save',
            ),
          ],
        ),
      );
      final library = files['lib/src/domain/usecases/scan_barcode.dart']!;
      expect(library, contains('_scannerPort.scan('));
      expect(library, contains('_scanStoreRepository.save(step0'));
    });

    test('SmartFilter: synchronous scoring chain', () async {
      final files = await plan(
        const UseCaseSpec(
          name: 'SmartFilter',
          outputType: 'RankedOffers',
          intentType: 'SmartFilterIntent',
          kind: UseCaseKind.sync,
          dependencies: ['ScoringService'],
          phases: [
            DurablePhase(
              name: 'score',
              inputType: 'SmartFilterIntent',
              outputType: 'ScoredOffers',
              serviceField: '_scoringService',
              executeMethod: 'score',
            ),
            DurablePhase(
              name: 'rank',
              inputType: 'ScoredOffers',
              outputType: 'RankedOffers',
              serviceField: '_scoringService',
              executeMethod: 'rank',
            ),
          ],
        ),
      );
      final library = files['lib/src/domain/usecases/smart_filter.dart']!;
      expect(library, isNot(contains('await')));
      expect(library, contains('_scoringService.rank('));
    });

    for (final (shape, intent, output, dependencies) in [
      (
        'RecordScanTelemetry',
        'RecordScanTelemetryIntent',
        'TelemetryAck',
        ['TelemetryPort'],
      ),
      ('CompareOffers', 'CompareOffersIntent', 'OfferQuotes', ['RetailerPort']),
      (
        'HydratePrice',
        'HydratePriceIntent',
        'PriceSnapshot',
        ['PriceStore', 'RefreshPricePort'],
      ),
      (
        'VerifyReceipt',
        'VerifyReceiptIntent',
        'ReceiptVerdict',
        ['ReceiptJournal', 'ReceiptPort'],
      ),
    ]) {
      test('$shape: consumer extension point', () async {
        final files = await plan(
          UseCaseSpec(
            name: shape,
            outputType: output,
            intentType: intent,
            kind: UseCaseKind.use,
            dependencies: dependencies,
            bodyExtension: true,
          ),
        );
        final stem = shape
            .replaceAllMapped(
              RegExp(r'([a-z0-9])([A-Z])'),
              (m) => '${m[1]}_${m[2]}',
            )
            .toLowerCase();
        expectDelegates(files, stem);
        // The body is handed the instance, so the part can reach the fields
        // the shell injected (zuraffa_codegen#1326).
        expect(
          files['lib/src/domain/usecases/$stem.body.dart'],
          contains('${shape}UseCase useCase'),
        );
      });
    }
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

  group('intent fields (zuraffa_codegen#1338)', () {
    late Directory consumer;

    setUp(() {
      consumer = Directory.systemTemp.createTempSync('zfa_usecase_intent_');
      void write(String path, String content) => File('${consumer.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
      write('pubspec.yaml', 'name: shop_app\n');
      write(
        '.dart_tool/package_config.json',
        '{"configVersion":2,"packages":[{"name":"shop_app",'
            '"rootUri":"../","packageUri":"lib/","languageVersion":"3.9"}]}',
      );
      write(
        'lib/src/domain/intents/apply_promo_intent.dart',
        'class ApplyPromoIntent {\n'
            '  ApplyPromoIntent({required this.cartId, required this.promoCode});\n'
            '  final String cartId;\n'
            '  final String promoCode;\n'
            '}\n',
      );
      write(
        'lib/src/domain/models/promotion_rule.dart',
        'class PromotionRule {}\n',
      );
      write(
        'lib/src/domain/repositories/promotion_rule_repository.dart',
        'class PromotionRuleRepository {}\n',
      );
    });

    tearDown(() => consumer.deleteSync(recursive: true));

    UseCasePlugin plugin({
      List<PhaseArgument> arguments = const [PhaseArgument('intent.promoCode')],
    }) => UseCasePlugin(
      root: consumer.path,
      usecases: [
        UseCaseSpec(
          name: 'ApplyPromo',
          outputType: 'PromotionRule',
          intentType: 'ApplyPromoIntent',
          kind: UseCaseKind.use,
          dependencies: const ['PromotionRuleRepository'],
          phases: [
            DurablePhase(
              name: 'apply',
              inputType: 'ApplyPromoIntent',
              outputType: 'PromotionRule',
              serviceField: '_promotionRuleRepository',
              executeMethod: 'getById',
              arguments: arguments,
            ),
          ],
        ),
      ],
    );

    test('refuses a phase mapping that drops an intent field', () async {
      await expectLater(
        plugin().plan(context()),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.message,
            'message',
            allOf(contains('cartId'), isNot(contains('promoCode'))),
          ),
        ),
      );
    });

    test('validate reports the dropped field without planning', () async {
      final result = await plugin().validate(
        PluginContext(generation: context(), capabilities: const {}),
      );
      expect(result.isValid, isFalse);
      expect(result.reasons.join('\n'), contains('cartId'));
    });

    test('accepts a mapping that reads every field', () async {
      final operations = (await plugin(
        arguments: const [
          PhaseArgument('intent.cartId'),
          PhaseArgument('intent.promoCode'),
        ],
      ).plan(context())).operations;
      expect(operations, isNotEmpty);
    });
  });

  test(
    'a durable spec with a shell merges its imports and parts without nesting',
    () async {
      final plugin = UseCasePlugin(
        usecases: [
          UseCaseSpec(
            name: 'DurableShelled',
            outputType: 'DurableShellOutput',
            intentType: 'DurableShellIntent',
            kind: UseCaseKind.use,
            dependencies: const ['PaymentGatewayService'],
            durable: true,
            version: 1,
            identityFields: const ['orderId'],
            phases: [
              DurablePhase(
                name: 'capture',
                inputType: 'DurableShellIntent',
                outputType: 'DurableShellOutput',
                serviceField: '_paymentGatewayService',
                executeMethod: 'capture',
              ),
            ],
            shell: const UseCaseShellSpec(
              imports: ['dart:async'],
              parts: ['durable_shelled.zorphy.dart'],
            ),
          ),
        ],
      );
      final content = (await plugin.plan(context())).operations.first.content!;
      // The factory Library is flattened, not nested: the shell import and part
      // each appear exactly once, not duplicated by an inner library.
      expect(RegExp("import 'dart:async';").allMatches(content), hasLength(1));
      expect(
        RegExp("part 'durable_shelled.zorphy.dart';").allMatches(content),
        hasLength(1),
      );
      // The durable shape survives the merge.
      expect(content, contains('class DurableShelledUseCase'));
      expect(content, contains('extends ZfaDurableUseCase'));
    },
  );

  test(
    'a durable spec with shell fields is refused, not silently dropped',
    () async {
      final plugin = UseCasePlugin(
        usecases: [
          UseCaseSpec(
            name: 'DurableShelled',
            outputType: 'DurableShellOutput',
            intentType: 'DurableShellIntent',
            kind: UseCaseKind.use,
            dependencies: const ['PaymentGatewayService'],
            durable: true,
            version: 1,
            identityFields: const ['orderId'],
            phases: [
              DurablePhase(
                name: 'capture',
                inputType: 'DurableShellIntent',
                outputType: 'DurableShellOutput',
                serviceField: '_paymentGatewayService',
                executeMethod: 'capture',
              ),
            ],
            shell: const UseCaseShellSpec(
              fields: [
                UseCaseShellField(
                  name: '_retries',
                  type: 'int',
                  parameter: UseCaseFieldParameter.requiredNamed,
                ),
              ],
            ),
          ),
        ],
      );
      await expectLater(
        plugin.plan(context()),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.message,
            'message',
            contains('shell.fields'),
          ),
        ),
      );
    },
  );

  test(
    'unaffected specs with no shell still emit through the refactored library',
    () async {
      // Negative control: the shell-free paths the refactor touched still emit.
      // Durable with no shell: the factory Library passes through unwrapped.
      final durableContent = (await UseCasePlugin(
        usecases: [_durableSpec],
      ).plan(context())).operations.first.content!;
      expect(durableContent, contains('class CheckoutOrderUseCase'));
      expect(durableContent, contains('extends ZfaDurableUseCase'));
      expect(durableContent, contains('buildTask('));
      // Ephemeral with no shell: the factory Class passes through unwrapped.
      final ephemeralContent = (await UseCasePlugin(
        usecases: [
          UseCaseSpec(
            name: 'FetchListing',
            outputType: 'Listing',
            intentType: 'FetchListingIntent',
            kind: UseCaseKind.use,
            dependencies: const ['ListingRepository'],
            phases: [
              DurablePhase(
                name: 'fetch',
                inputType: 'FetchListingIntent',
                outputType: 'Listing',
                serviceField: '_listingRepository',
                executeMethod: 'fetch',
              ),
            ],
          ),
        ],
      ).plan(context())).operations.first.content!;
      expect(ephemeralContent, contains('class FetchListingUseCase'));
      expect(ephemeralContent, contains('extends ZfaUseCase'));
      expect(ephemeralContent, contains('Future<Listing>'));
    },
  );

  test(
    'a generic output type resolves to an import instead of throwing',
    () async {
      final project = Directory.systemTemp.createTempSync(
        'zfa_usecase_generic_',
      );
      addTearDown(() => project.deleteSync(recursive: true));
      seedConsumerPackage(
        project,
        types: ['RecordScanTelemetryIntent', 'TelemetryEvent', 'TelemetrySink'],
      );
      final plugin = UseCasePlugin(
        usecases: [
          UseCaseSpec(
            name: 'RecordScanTelemetry',
            outputType: 'List<TelemetryEvent>',
            intentType: 'RecordScanTelemetryIntent',
            kind: UseCaseKind.use,
            dependencies: const ['TelemetrySink'],
            phases: [
              DurablePhase(
                name: 'fetch',
                inputType: 'RecordScanTelemetryIntent',
                outputType: 'List<TelemetryEvent>',
                serviceField: '_telemetrySink',
                executeMethod: 'fetch',
              ),
            ],
          ),
        ],
        root: project.path,
      );
      final content = (await plugin.plan(context())).operations.first.content!;
      expect(content, contains('List<TelemetryEvent>'));
      expect(
        RegExp("import 'package:consumer_app/src/domain/consumer_types.dart';")
            .allMatches(content),
        hasLength(1),
      );
    },
  );

  test('a nullable output type resolves instead of throwing', () async {
    final project = Directory.systemTemp.createTempSync(
      'zfa_usecase_nullable_',
    );
    addTearDown(() => project.deleteSync(recursive: true));
    seedConsumerPackage(
      project,
      types: ['RecordScanTelemetryIntent', 'TelemetrySink'],
    );
    final plugin = UseCasePlugin(
      usecases: [
        UseCaseSpec(
          name: 'RecordScanTelemetry',
          outputType: 'String?',
          intentType: 'RecordScanTelemetryIntent',
          kind: UseCaseKind.use,
          dependencies: const ['TelemetrySink'],
          phases: [
            DurablePhase(
              name: 'fetch',
              inputType: 'RecordScanTelemetryIntent',
              outputType: 'String?',
              serviceField: '_telemetrySink',
              executeMethod: 'fetch',
            ),
          ],
        ),
      ],
      root: project.path,
    );
    final content = (await plugin.plan(context())).operations.first.content!;
    expect(content, contains('String?'));
  });
}
