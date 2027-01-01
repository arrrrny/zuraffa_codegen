import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

String emit(Spec spec) => CodeBuilderFactory.emit(spec);

void main() {
  group('UseCaseFactory — shared orchestration layer', () {
    test('a use case extends the v8 kernel base and overrides execute', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
        ),
      );
      expect(
        out,
        contains('class AddToCart extends ZfaUseCase<AddToCartIntent, Cart>'),
      );
      expect(out, contains('Future<Cart> execute('));
      expect(out, contains('AddToCartIntent intent'));
      // The stub body touches every injected dependency — so the field is not
      // reported unused — and throws a stub named after the intent. An emptied
      // body still compiles into an `execute` that silently does nothing.
      expect(out, contains('final _ = _cartRepository;'));
      expect(
        out,
        contains(
          "throw UnimplementedError('wire the AddToCartIntent use case body')",
        ),
      );
    });

    test('a sync use case extends ZfaSyncUseCase', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'Validate',
          outputType: 'bool',
          intentType: 'ValidateIntent',
          kind: UseCaseKind.sync,
          dependencies: const [],
        ),
      );
      expect(
        out,
        contains('class Validate extends ZfaSyncUseCase<ValidateIntent, bool>'),
      );
    });

    test('a watch use case extends ZfaStreamUseCase', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'WatchCart',
          outputType: 'Cart',
          intentType: 'WatchCartIntent',
          kind: UseCaseKind.watch,
          dependencies: const [],
        ),
      );
      expect(
        out,
        contains(
          'class WatchCart extends ZfaStreamUseCase<WatchCartIntent, Cart>',
        ),
      );
      expect(out, contains('Stream<Cart> execute('));
      // The v8 stream base has no `read`; the emitter must not emit one.
      expect(out, isNot(contains('read(')));
    });

    test('a phase-wired ephemeral use case calls the declared phase', () {
      // zuraffa_codegen#574: the non-durable shape used to be an
      // UnimplementedError scaffold, so a generated-only consumer could not
      // use the ephemeral archetype at all.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'ReadNavigationState',
          outputType: 'NavigationState',
          intentType: 'ReadNavigationStateIntent',
          kind: UseCaseKind.use,
          dependencies: ['WebViewPlatformPort'],
          phases: const [
            DurablePhase(
              name: 'run',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_webViewPlatformPort',
              executeMethod: 'readNavigationState',
            ),
          ],
        ),
      );
      expect(out, contains('_webViewPlatformPort.readNavigationState('));
      expect(out, contains('intent'));
      // A non-repository dependency keeps the kernel request-id convention,
      // with the ephemeral context standing in for the phase runtime.
      expect(out, contains('requestId: ctx.traceId'));
      expect(out, contains('context: ctx'));
      expect(out, contains('.fold('));
      expect(out, isNot(contains('UnimplementedError')));
    });

    test(
      'a phase-wired ephemeral use case calls a repository context-last',
      () {
        final out = emit(
          UseCaseFactory.useCase(
            name: 'AddToCart',
            outputType: 'Cart',
            intentType: 'AddToCartIntent',
            kind: UseCaseKind.use,
            dependencies: ['CartRepository'],
            phases: const [
              DurablePhase(
                name: 'add',
                inputType: 'AddToCartIntent',
                outputType: 'Cart',
                serviceField: '_cartRepository',
                executeMethod: 'add',
              ),
            ],
          ),
        );
        expect(out, contains('_cartRepository.add(intent, ctx)'));
        expect(out, isNot(contains('requestId:')));
      },
    );

    test('a named-context phase passes the context by name', () {
      // zuraffa_codegen#1304: a hand-written consumer port takes the context
      // as a NAMED `context:` parameter, a convention no call variant could
      // express: the positional tail emitted `ctx` after the named arguments.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'FetchListing',
          outputType: 'Listing',
          intentType: 'FetchListingIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScraperPort'],
          phases: const [
            DurablePhase(
              name: 'fetch',
              inputType: 'FetchListingIntent',
              outputType: 'Listing',
              serviceField: '_scraperPort',
              executeMethod: 'fetchListing',
              arguments: [
                PhaseArgument('sku: intent.sku'),
                PhaseArgument('sellerWebsite: intent.sellerWebsite'),
              ],
              call: DurablePhaseCall.namedContext,
            ),
          ],
        ),
      );
      expect(
        out,
        matches(
          RegExp(
            r'_scraperPort\.fetchListing\(\s*'
            r'sku: intent\.sku,\s*'
            r'sellerWebsite: intent\.sellerWebsite,\s*'
            r'context: ctx,',
          ),
        ),
      );
      expect(out, isNot(contains('requestId:')));
    });

    test(
      'a phase-wired ephemeral use case touches the dependencies it does not '
      'call',
      () {
        // zuraffa_codegen#576: an unread injected field is `unused_field`, and
        // `dart analyze --fatal-infos` fails on it.
        final out = emit(
          UseCaseFactory.useCase(
            name: 'ReadNavigationState',
            outputType: 'NavigationState',
            intentType: 'ReadNavigationStateIntent',
            kind: UseCaseKind.use,
            dependencies: ['WebViewPlatformPort', 'AuditService'],
            phases: const [
              DurablePhase(
                name: 'run',
                inputType: 'ReadNavigationStateIntent',
                outputType: 'NavigationState',
                serviceField: '_webViewPlatformPort',
                executeMethod: 'readNavigationState',
              ),
            ],
          ),
        );
        expect(out, contains('final _ = _auditService;'));
        expect(out, isNot(contains('final _ = _webViewPlatformPort;')));
      },
    );

    test('explicit phase arguments are rewritten into the ephemeral scope', () {
      // zuraffa_codegen#576: `stepInput` is the durable phase scope's name for
      // the task input; the ephemeral body calls it `intent`.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'ReadNavigationState',
          outputType: 'NavigationState',
          intentType: 'ReadNavigationStateIntent',
          kind: UseCaseKind.use,
          dependencies: ['WebViewPlatformPort'],
          phases: const [
            DurablePhase(
              name: 'run',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_webViewPlatformPort',
              executeMethod: 'readNavigationState',
              arguments: [PhaseArgument('stepInput.url')],
            ),
          ],
        ),
      );
      expect(out, contains('intent.url'));
      expect(out, isNot(contains('stepInput')));
    });

    test('ephemeral rewrite preserves string literals and property accesses (#2285)', () {
      // zuraffa_codegen#2285: the ephemeral `stepInput` rewrite must be AST-aware.
      // A string literal `'stepInput'` and a property access
      // `_widgetService.stepInput` are preserved verbatim; only the bare
      // identifier rewrites to the first phase's scope input `intent`.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'ReadThing',
          outputType: 'Thing',
          intentType: 'ReadThingIntent',
          kind: UseCaseKind.sync,
          dependencies: ['WidgetService'],
          phases: const [
            DurablePhase(
              name: 'read',
              inputType: 'ReadThingIntent',
              outputType: 'Thing',
              serviceField: '_widgetService',
              executeMethod: 'read',
              arguments: [
                PhaseArgument('stepInput'), // bare -> intent
                PhaseArgument("'stepInput'"), // literal -> preserved
                PhaseArgument(
                  '_widgetService.stepInput',
                ), // property -> preserved
              ],
            ),
          ],
        ),
      );
      expect(
        out,
        matches(
          RegExp(
            r"_widgetService\.read\(\s*intent,\s*'stepInput',\s*"
            r'_widgetService\.stepInput,\s*',
          ),
        ),
      );
      expect(out, isNot(contains('_widgetService.intent')));
    });

    test('ephemeral rewrite pins right-to-left splice of two ids in one argument (#2285)', () {
      // zuraffa_codegen#2285: one PhaseArgument holding TWO unqualified
      // `stepInput` identifiers exercises the right-to-left replaceRange
      // splice in _rewriteEphemeralStepInput. A left-to-right (or unsorted)
      // splice would reuse the first span's offsets after the first replacement
      // changed the length and corrupt the argument; the sort keeps earlier
      // offsets valid. The mutant (sort dropped) must fail this test.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'ReadPair',
          outputType: 'Pair',
          intentType: 'ReadPairIntent',
          kind: UseCaseKind.sync,
          dependencies: ['WidgetService'],
          phases: const [
            DurablePhase(
              name: 'read',
              inputType: 'ReadPairIntent',
              outputType: 'Pair',
              serviceField: '_widgetService',
              executeMethod: 'read',
              arguments: [
                PhaseArgument(
                  '[stepInput, stepInput]',
                ), // two ids, one argument
              ],
            ),
          ],
        ),
      );
      expect(out, matches(RegExp(r'\[\s*intent\s*,\s*intent\s*\]')));
      expect(out, isNot(contains('stepInput')));
    });

    test('mapped phase arguments wire a repository by parameter name', () {
      // zuraffa_codegen#947: `{from, to}` names the callee's parameter, so the
      // generated contract's own parameter order decides the positional call.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'GetStoreProduct',
          outputType: 'StoreProduct',
          intentType: 'GetStoreProductIntent',
          kind: UseCaseKind.use,
          dependencies: ['StoreProductRepository'],
          phases: const [
            DurablePhase(
              name: 'get',
              inputType: 'GetStoreProductIntent',
              outputType: 'StoreProduct',
              serviceField: '_storeProductRepository',
              executeMethod: 'patch',
              arguments: [
                PhaseArgument.mapped(
                  expression: 'stepInput.delta',
                  parameter: 'delta',
                ),
                PhaseArgument.mapped(
                  expression: 'stepInput.id',
                  parameter: 'id',
                ),
              ],
            ),
          ],
        ),
      );
      expect(
        out,
        matches(
          RegExp(
            r'_storeProductRepository\.patch\(\s*intent\.id,\s*intent\.delta,',
          ),
        ),
      );
    });

    test('a multi-phase ephemeral use case chains the port calls', () {
      // zuraffa_codegen#1249: a consumer's real use case calls more than one
      // port (ScanBarcode scans and then persists). Each phase consumes the
      // previous phase's unwrapped output through `stepInput`.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'ScanBarcode',
          outputType: 'ScanResult',
          intentType: 'ScanBarcodeIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScannerPort', 'ScanStoreRepository'],
          phases: const [
            DurablePhase(
              name: 'scan',
              inputType: 'ScanBarcodeIntent',
              outputType: 'Barcode',
              serviceField: '_scannerPort',
              executeMethod: 'scan',
              arguments: [PhaseArgument('stepInput.raw')],
            ),
            DurablePhase(
              name: 'persist',
              inputType: 'Barcode',
              outputType: 'ScanResult',
              serviceField: '_scanStoreRepository',
              executeMethod: 'save',
              arguments: [PhaseArgument('stepInput.value')],
            ),
          ],
        ),
      );
      expect(out, contains('_scannerPort.scan('));
      expect(out, contains('intent.raw,'));
      expect(out, contains('_scanStoreRepository.save(step0.value, ctx)'));
      expect(
        out.indexOf('_scannerPort.scan'),
        lessThan(out.indexOf('_scanStoreRepository.save')),
      );
      // The boundary returns the last phase's Result as-is; the intermediate
      // one is unwrapped only after its `Err` has returned early.
      expect(out, contains('return outcome1;'));
      // The chain itself never folds; the only fold is the `execute` adapter
      // that keeps the kernel hook's `Future<O>` signature satisfiable.
      expect('fold((value) => value'.allMatches(out), hasLength(1));
      expect(out, contains('await call('));
      expect(out, contains('final Barcode step0;'));
      expect(out, contains('return Result.err(failure);'));
      expect(out, isNot(contains('stepInput')));
      // Both dependencies are called, so neither is touched as unused.
      expect(out, isNot(contains('final _ = _scannerPort;')));
      expect(out, isNot(contains('final _ = _scanStoreRepository;')));
    });

    test('an intermediate phase type is imported into the emitted library', () {
      // zuraffa_codegen#1343: the step declaration interpolated the type as
      // raw text, so code_builder never allocated its import and the generated
      // consumer file failed with `Undefined class`.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'ScanBarcode',
          outputType: 'ScanResult',
          intentType: 'ScanBarcodeIntent',
          kind: UseCaseKind.use,
          dependencies: ['ScannerPort'],
          typeImports: const {
            'Barcode': 'package:shop/src/domain/models/barcode.dart',
            'ScanResult': 'package:shop/src/domain/models/scan_result.dart',
          },
          phases: const [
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
              serviceField: '_scannerPort',
              executeMethod: 'persist',
            ),
          ],
        ),
      );
      expect(
        out,
        contains("import 'package:shop/src/domain/models/barcode.dart';"),
      );
      expect(out, contains('final Barcode step0;'));
    });

    test('a multi-phase sync ephemeral use case chains without await', () {
      // The pure-CPU shape (SmartFilter): synchronous scoring and ranking.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'SmartFilter',
          outputType: 'RankedOffers',
          intentType: 'SmartFilterIntent',
          kind: UseCaseKind.sync,
          dependencies: ['ScoringService'],
          phases: const [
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
      expect(out, contains('RankedOffers execute('));
      expect(out, isNot(contains('await')));
      expect(out, contains('_scoringService.score('));
      expect(out, contains('_scoringService.rank('));
      expect(out, contains('step0,'));
      expect(out, contains('return outcome1.fold('));
    });

    test('a body-extension use case delegates to the named function', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'VerifyReceipt',
          outputType: 'ReceiptVerdict',
          intentType: 'VerifyReceiptIntent',
          kind: UseCaseKind.use,
          dependencies: ['ReceiptJournal', 'ReceiptPort'],
          bodyExtension: true,
        ),
      );
      expect(out, contains('return verifyReceiptBody(this, intent, ctx);'));
      expect(out, isNot(contains('UnimplementedError')));
      // The body only delegates, so every injected dependency must be touched
      // or `dart analyze --fatal-infos` reports `unused_field` (rule 9).
      expect(out, contains('final _ = _receiptJournal;'));
      expect(out, contains('final _ = _receiptPort;'));
    });

    test('a sync body-extension use case keeps the sync signature', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'SmartFilter',
          outputType: 'RankedOffers',
          intentType: 'SmartFilterIntent',
          kind: UseCaseKind.sync,
          dependencies: [],
          bodyExtension: true,
        ),
      );
      expect(out, contains('RankedOffers execute('));
      expect(out, contains('return smartFilterBody(this, intent, ctx);'));
    });

    test('a phase naming a field that is not injected fails closed', () {
      expect(
        () => UseCaseFactory.useCase(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
          phases: const [
            DurablePhase(
              name: 'add',
              inputType: 'AddToCartIntent',
              outputType: 'Cart',
              serviceField: '_other',
              executeMethod: 'add',
            ),
          ],
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('phases cannot be combined with the streaming/storeFreshness templates', () {
      // zuraffa_codegen#2167: the factory let a spec declare phases alongside a
      // template; the template won and the phases were silently dropped (and
      // the AST emitter emitted an unused import).
      expect(
        () => UseCaseFactory.useCase(
          name: 'PhasedStream',
          outputType: 'Offer',
          intentType: 'StreamIntent',
          kind: UseCaseKind.watch,
          dependencies: const ['OfferService'],
          streaming: const UseCaseStreamingSpec(
            serviceField: '_offerService',
            sourceMethod: 'watchOffers',
            itemMethod: 'compare',
          ),
          phases: const [
            DurablePhase(
              name: 'extra',
              inputType: 'Offer',
              outputType: 'Offer',
              serviceField: '_offerService',
              executeMethod: 'compare',
            ),
          ],
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(
        () => UseCaseFactory.useCase(
          name: 'PhasedFreshness',
          outputType: 'Price',
          intentType: 'FreshIntent',
          kind: UseCaseKind.use,
          dependencies: const ['PricePort', 'ZfaStore'],
          storeFreshness: const UseCaseStoreFreshnessSpec(
            serviceField: '_pricePort',
            portMethod: 'fetch',
            keyExpression: 'intent.listingId',
            freshnessWindow: Duration(minutes: 5),
          ),
          phases: const [
            DurablePhase(
              name: 'extra',
              inputType: 'Price',
              outputType: 'Price',
              serviceField: '_pricePort',
              executeMethod: 'fetch',
            ),
          ],
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('constructor accepts only repository and service interfaces', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'Checkout',
          outputType: 'Receipt',
          intentType: 'CheckoutIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository', 'PaymentService'],
        ),
      );
      expect(out, contains('CartRepository'));
      expect(out, contains('PaymentService'));
      expect(out, contains('final CartRepository _cartRepository'));
      expect(out, contains('this._cartRepository'));
      expect(out, contains('async'));
      // A concrete DataSource/Provider implementation must never be a dependency.
      expect(out, isNot(contains('DataSource')));
      expect(out, isNot(contains('Provider')));
    });

    test('a use case imports each named type from its declaring library', () {
      // zuraffa_codegen#486: the ephemeral emitter resolved no imports, so the
      // emitted file named types it never imported.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'NavigateUrl',
          outputType: 'BrowserTabDocument',
          intentType: 'NavigateUrlIntent',
          kind: UseCaseKind.use,
          dependencies: ['BrowserEngineDriver'],
          typeImports: const {
            'NavigateUrlIntent': 'package:app/intents.dart',
            'BrowserTabDocument': 'package:app/models.dart',
            'BrowserEngineDriver': 'package:app/services.dart',
          },
        ),
      );
      expect(out, contains("import 'package:app/intents.dart';"));
      expect(out, contains("import 'package:app/models.dart';"));
      expect(out, contains("import 'package:app/services.dart';"));
      expect(
        out,
        contains('extends ZfaUseCase<NavigateUrlIntent, BrowserTabDocument>'),
      );
      expect(out, contains('final BrowserEngineDriver _browserEngineDriver;'));
    });

    test('emission is deterministic', () {
      String make() => emit(
        UseCaseFactory.useCase(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
        ),
      );
      expect(make(), equals(make()));
    });

    test('a durable use case forwards the runner to the kernel base', () {
      final out = CodeBuilderFactory.emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository'],
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'UpdateProductInput',
              outputType: 'Product',
              serviceField: '_productRepository',
              executeMethod: 'update',
            ),
          ],
        ),
      );
      expect(
        out,
        contains('class UpdateProductUseCase\n    extends ZfaDurableUseCase'),
      );
      // The runner is a super parameter (`..toSuper = true`), so the emitted
      // constructor reads `super.runner`, never a bare `runner` field.
      expect(out, contains('super.runner'));
      expect(out, isNot(contains('UpdateProductUseCase(runner')));

      // The task type carries both axes: a `ZfaTask` with no type arguments
      // erases the input and output at the scheduler boundary.
      expect(out, contains('ZfaTask<UpdateProductInput, Product>'));
    });

    test('a repository phase is called context-last', () {
      // zuraffa_codegen#504: the generated repository contract takes the
      // `ZfaContext` as its trailing positional parameter and knows no
      // `requestId`, so the phase must call it that way. A point read
      // addresses the entity by the task's single identity field.
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'ClaimTask',
          inputType: 'ClaimTaskIntent',
          outputType: 'PoolTask',
          version: 1,
          identityFields: const ['taskId'],
          dependencies: const ['PoolTaskRepository'],
          phases: const [
            DurablePhase(
              name: 'claim',
              inputType: 'ClaimTaskIntent',
              outputType: 'PoolTask',
              serviceField: 'repository',
              executeMethod: 'getById',
            ),
          ],
        ),
      );
      expect(out, contains('repository.getById('));
      expect(out, contains('stepInput.taskId,'));
      expect(out, contains('runtime.context,'));
      expect(out, isNot(contains('requestId:')));
    });

    test('a repository phase with an explicit call keeps it', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'ClaimTask',
          inputType: 'ClaimTaskIntent',
          outputType: 'PoolTask',
          version: 1,
          identityFields: const ['taskId'],
          dependencies: const ['PoolTaskRepository'],
          phases: const [
            DurablePhase(
              name: 'claim',
              inputType: 'ClaimTaskIntent',
              outputType: 'PoolTask',
              serviceField: 'repository',
              executeMethod: 'getById',
              call: DurablePhaseCall.requestIdContext,
            ),
          ],
        ),
      );
      expect(out, contains('repository.getById('));
      // The closure signature is always `(stepInput, runtime)`, so a bare
      // `stepInput,` assertion passes for any leading argument. Match the
      // call itself: the point read keeps its identity argument.
      expect(
        out,
        matches(RegExp(r'repository\.getById\(\s*stepInput\.taskId,')),
      );
      expect(out, contains('requestId: runtime.idempotencyKey(),'));
      expect(out, contains('context: runtime.context,'));
    });

    test('explicit phase arguments win over the resolved ones', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'ClaimTask',
          inputType: 'ClaimTaskIntent',
          outputType: 'PoolTask',
          version: 1,
          identityFields: const ['taskId'],
          dependencies: const ['PoolTaskRepository'],
          phases: const [
            DurablePhase(
              name: 'claim',
              inputType: 'ClaimTaskIntent',
              outputType: 'PoolTask',
              serviceField: 'repository',
              executeMethod: 'getById',
              arguments: [PhaseArgument('stepInput.ownerId')],
            ),
          ],
        ),
      );
      expect(out, contains('repository.getById('));
      expect(out, contains('stepInput.ownerId,'));
      expect(out, contains('runtime.context,'));
    });

    test('mapped phase arguments order a repository call by its contract', () {
      // zuraffa_codegen#947: the operator names parameters, the contract
      // orders them.
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'AdjustStock',
          inputType: 'AdjustStockIntent',
          outputType: 'Stock',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['InventoryRepository'],
          phases: const [
            DurablePhase(
              name: 'adjust',
              inputType: 'AdjustStockIntent',
              outputType: 'Stock',
              serviceField: 'inventoryRepository',
              executeMethod: 'patch',
              arguments: [
                PhaseArgument.mapped(
                  expression: 'stepInput.delta',
                  parameter: 'delta',
                ),
                PhaseArgument.mapped(
                  expression: 'stepInput.sku',
                  parameter: 'id',
                ),
              ],
            ),
          ],
        ),
      );
      expect(
        out,
        matches(
          RegExp(
            r'inventoryRepository\.patch\(\s*stepInput\.sku,\s*stepInput\.delta,',
          ),
        ),
      );
      expect(out, contains('runtime.context,'));
    });

    test('a composite identity point read fails closed', () {
      // Two identity fields name no single key: guessing one would call the
      // repository with the wrong id at runtime, so the emitter refuses.
      expect(
        () => UseCaseFactory.durableUseCase(
          name: 'ClaimTask',
          inputType: 'ClaimTaskIntent',
          outputType: 'PoolTask',
          version: 1,
          identityFields: const ['tenantId', 'taskId'],
          dependencies: const ['PoolTaskRepository'],
          phases: const [
            DurablePhase(
              name: 'claim',
              inputType: 'ClaimTaskIntent',
              outputType: 'PoolTask',
              serviceField: 'repository',
              executeMethod: 'getById',
            ),
          ],
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having((e) => e.message, 'message', contains('tenantId, taskId'))
              .having((e) => e.fixHint, 'fixHint', contains('"arguments"')),
        ),
      );
    });

    test('a composite key point read fails closed', () {
      // `getByKey` takes the `<Entity>Key` record typedef, and the record's
      // shape is not known here: `stepInput` is the task input, not the key,
      // so the emitter refuses instead of emitting uncompilable code.
      expect(
        () => UseCaseFactory.durableUseCase(
          name: 'ClaimTask',
          inputType: 'ClaimTaskIntent',
          outputType: 'PoolTask',
          version: 1,
          identityFields: const ['tenantId', 'taskId'],
          dependencies: const ['PoolTaskRepository'],
          phases: const [
            DurablePhase(
              name: 'claim',
              inputType: 'ClaimTaskIntent',
              outputType: 'PoolTask',
              serviceField: 'repository',
              executeMethod: 'getByKey',
            ),
          ],
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having((e) => e.message, 'message', contains('getByKey'))
              .having((e) => e.fixHint, 'fixHint', contains('"arguments"')),
        ),
      );
    });

    test('an explicit empty arguments list emits no leading argument', () {
      // A capability method that takes only the trailing context: `arguments:
      // []` is the intentional empty case, not an absent entry.
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'CountTasks',
          inputType: 'CountTasksIntent',
          outputType: 'TaskCount',
          version: 1,
          identityFields: const ['taskId'],
          dependencies: const ['PoolTaskRepository'],
          phases: const [
            DurablePhase(
              name: 'count',
              inputType: 'CountTasksIntent',
              outputType: 'TaskCount',
              serviceField: 'repository',
              executeMethod: 'count',
              arguments: [],
              call: DurablePhaseCall.context,
            ),
          ],
        ),
      );
      expect(out, contains('repository.count(runtime.context)'));
    });

    test('a non-repository dependency keeps the requestId convention', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'RefreshListing',
          inputType: 'RefreshListingIntent',
          outputType: 'RefreshReceipt',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ScrapePhaseService'],
          phases: const [
            DurablePhase(
              name: 'fetch',
              inputType: 'RefreshListingIntent',
              outputType: 'RefreshReceipt',
              serviceField: '_scraper',
              executeMethod: 'fetch',
            ),
          ],
        ),
      );
      expect(
        out,
        contains(
          '_scraper.fetch(\n'
          '                stepInput,\n'
          '                requestId: runtime.idempotencyKey(),\n'
          '                context: runtime.context,\n'
          '              )',
        ),
      );
    });

    test('a durable named-context phase keeps the context named', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'FetchListing',
          inputType: 'FetchListingIntent',
          outputType: 'Listing',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ScraperPort'],
          phases: const [
            DurablePhase(
              name: 'fetch',
              inputType: 'FetchListingIntent',
              outputType: 'Listing',
              serviceField: '_scraperPort',
              executeMethod: 'fetchListing',
              call: DurablePhaseCall.namedContext,
            ),
          ],
        ),
      );
      expect(out, contains('context: runtime.context'));
      expect(out, isNot(contains('requestId:')));
    });

    test('a renamed phase service field is the declared dependency field', () {
      // zuraffa_codegen#502: the field was declared from the dependency type
      // (`_webViewPlatformPort`) while the phase body called `serviceField`
      // (`_port`), so the emitted file did not compile.
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'ReadNavigationState',
          inputType: 'ReadNavigationStateIntent',
          outputType: 'NavigationState',
          version: 1,
          identityFields: const ['webViewId'],
          dependencies: const ['WebViewPlatformPort'],
          phases: const [
            DurablePhase(
              name: 'run',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_port',
              executeMethod: 'readNavigationState',
            ),
          ],
        ),
      );
      expect(out, contains('final WebViewPlatformPort _port;'));
      expect(out, contains('this._port'));
      expect(out, contains('_port.readNavigationState('));
      expect(out, isNot(contains('_webViewPlatformPort')));
    });

    test('an ambiguous renamed service field is a typed misuse error', () {
      // With several dependencies a renamed field names no type: guessing one
      // would silently inject the wrong dependency.
      expect(
        () => UseCaseFactory.durableUseCase(
          name: 'ReadNavigationState',
          inputType: 'ReadNavigationStateIntent',
          outputType: 'NavigationState',
          version: 1,
          identityFields: const ['webViewId'],
          dependencies: const ['WebViewPlatformPort', 'NavigationRepository'],
          phases: const [
            DurablePhase(
              name: 'run',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_port',
              executeMethod: 'readNavigationState',
            ),
          ],
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having((e) => e.message, 'message', contains('_port'))
              .having(
                (e) => e.fixHint,
                'fixHint',
                contains('_webViewPlatformPort'),
              ),
        ),
      );
    });

    test('a derived service field emits with several dependencies', () {
      // The multi-dependency branch keeps derived names: a phase naming one
      // of them is the happy path, not a misuse.
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'ReadNavigationState',
          inputType: 'ReadNavigationStateIntent',
          outputType: 'NavigationState',
          version: 1,
          identityFields: const ['webViewId'],
          dependencies: const ['WebViewPlatformPort', 'NavigationRepository'],
          phases: const [
            DurablePhase(
              name: 'run',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_webViewPlatformPort',
              executeMethod: 'readNavigationState',
            ),
          ],
        ),
      );
      expect(out, contains('final WebViewPlatformPort _webViewPlatformPort;'));
      expect(out, contains('_webViewPlatformPort.readNavigationState('));
    });

    test('a phase without a declared dependency is a typed misuse error', () {
      expect(
        () => UseCaseFactory.durableUseCase(
          name: 'ReadNavigationState',
          inputType: 'ReadNavigationStateIntent',
          outputType: 'NavigationState',
          version: 1,
          identityFields: const ['webViewId'],
          dependencies: const [],
          phases: const [
            DurablePhase(
              name: 'run',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_port',
              executeMethod: 'readNavigationState',
            ),
          ],
        ),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.fixHint,
            'fixHint',
            contains('declare the dependency'),
          ),
        ),
      );
    });

    test('one dependency named twice by phases is a typed misuse error', () {
      // Two names for one object would declare it twice as a required
      // parameter; the caller would have to pass the same object twice.
      expect(
        () => UseCaseFactory.durableUseCase(
          name: 'ReadNavigationState',
          inputType: 'ReadNavigationStateIntent',
          outputType: 'NavigationState',
          version: 1,
          identityFields: const ['webViewId'],
          dependencies: const ['WebViewPlatformPort'],
          phases: const [
            DurablePhase(
              name: 'read',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_port',
              executeMethod: 'readNavigationState',
            ),
            DurablePhase(
              name: 'write',
              inputType: 'ReadNavigationStateIntent',
              outputType: 'NavigationState',
              serviceField: '_scraper',
              executeMethod: 'writeNavigationState',
            ),
          ],
        ),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.message,
            'message',
            contains('several service fields'),
          ),
        ),
      );
    });

    test(
      'two dependencies deriving one field name is a typed misuse error',
      () {
        expect(
          () => UseCaseFactory.durableUseCase(
            name: 'ReadNavigationState',
            inputType: 'ReadNavigationStateIntent',
            outputType: 'NavigationState',
            version: 1,
            identityFields: const ['webViewId'],
            dependencies: const ['Port', 'port'],
            phases: const [
              DurablePhase(
                name: 'run',
                inputType: 'ReadNavigationStateIntent',
                outputType: 'NavigationState',
                serviceField: '_port',
                executeMethod: 'readNavigationState',
              ),
            ],
          ),
          throwsA(
            isA<ZfaMisuseError>().having(
              (e) => e.message,
              'message',
              contains('derived from both'),
            ),
          ),
        );
      },
    );

    test('a durable phase converts a thrown object into a typed failure', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository'],
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'UpdateProductInput',
              outputType: 'Product',
              serviceField: '_productRepository',
              executeMethod: 'update',
            ),
          ],
        ),
      );

      // A thrown object is a failed attempt the runner can retry, not an
      // escape: the phase returns the typed Result the kernel reads.
      expect(out, contains('on AppFailure catch (failure)'));
      expect(out, contains('Result<Product, AppFailure>.err(failure)'));
      expect(out, contains('on Object catch (error, stackTrace)'));
      expect(out, contains('AppFailure.from(error, stackTrace)'));
    });

    test('a memoized durable phase converts a thrown object too', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'Product',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository'],
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'Product',
              outputType: 'Product',
              serviceField: '_productRepository',
              executeMethod: 'update',
              memoized: true,
            ),
          ],
        ),
      );

      expect(out, contains('runtime.memoize<Product>('));
      expect(out, contains('on Object catch (error, stackTrace)'));
      expect(out, contains('AppFailure.from(error, stackTrace)'));
    });

    test('a declared retry policy is rendered with its arguments', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository'],
          retryPolicy: const DurableInvocation(
            type: 'ZfaTaskRetryPolicy',
            arguments: <String, Object?>{
              'maxAttempts': 3,
              'jitter': 0.5,
              'code': 'transient',
              'backoff': DurableIdentifier('retryBackoff'),
              'listeners': <Object?>['alpha', 2],
              'maxDelay': DurableInvocation(
                type: 'Duration',
                arguments: <String, Object?>{'seconds': 5},
              ),
            },
          ),
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'UpdateProductInput',
              outputType: 'Product',
              serviceField: '_productRepository',
              executeMethod: 'update',
            ),
          ],
        ),
      );

      expect(out, contains('retryPolicy: ZfaTaskRetryPolicy('));
      expect(out, contains('maxAttempts: 3'));
      expect(out, contains('jitter: 0.5'));
      expect(out, contains("code: 'transient'"));
      expect(out, contains('backoff: retryBackoff'));
      expect(out, contains("listeners: ['alpha', 2]"));
      expect(out, contains('maxDelay: Duration(seconds: 5)'));
    });

    test('a library-private identifier argument is refused', () {
      // `_retryBackoff` is library-private to the declaration: no import can
      // make it visible from the generated library, so the emitter must fail
      // closed instead of writing source that cannot compile.
      expect(
        () => emit(
          UseCaseFactory.durableUseCase(
            name: 'UpdateProduct',
            inputType: 'UpdateProductInput',
            outputType: 'Product',
            version: 1,
            identityFields: const ['id'],
            dependencies: const ['ProductRepository'],
            retryPolicy: const DurableInvocation(
              type: 'ZfaTaskRetryPolicy',
              arguments: <String, Object?>{
                'maxAttempts': 3,
                'backoff': DurableIdentifier('_retryBackoff'),
              },
            ),
            phases: const [
              DurablePhase(
                name: 'execute',
                inputType: 'UpdateProductInput',
                outputType: 'Product',
                serviceField: '_productRepository',
                executeMethod: 'update',
              ),
            ],
          ),
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('_retryBackoff'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('public top-level'),
              ),
        ),
      );
    });

    test('a qualified private identifier argument is refused', () {
      // Privacy is per library, not per name prefix: `Retry._backoff` is as
      // invisible from the generated library as a bare `_backoff`.
      expect(
        () => emit(
          UseCaseFactory.durableUseCase(
            name: 'UpdateProduct',
            inputType: 'UpdateProductInput',
            outputType: 'Product',
            version: 1,
            identityFields: const ['id'],
            dependencies: const ['ProductRepository'],
            retryPolicy: const DurableInvocation(
              type: 'ZfaTaskRetryPolicy',
              arguments: <String, Object?>{
                'maxAttempts': 3,
                'backoff': DurableIdentifier('Retry._backoff'),
              },
            ),
            phases: const [
              DurablePhase(
                name: 'execute',
                inputType: 'UpdateProductInput',
                outputType: 'Product',
                serviceField: '_productRepository',
                executeMethod: 'update',
              ),
            ],
          ),
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('Retry._backoff'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('public top-level'),
              ),
        ),
      );
    });

    test('a nested invocation outside the retry-policy surface is refused', () {
      // The policy's fields are typed for Duration only; DateTime and the
      // other dart:core types resolve without an import but are refused
      // because they are not type-correct here.
      expect(
        () => emit(
          UseCaseFactory.durableUseCase(
            name: 'UpdateProduct',
            inputType: 'UpdateProductInput',
            outputType: 'Product',
            version: 1,
            identityFields: const ['id'],
            dependencies: const ['ProductRepository'],
            retryPolicy: const DurableInvocation(
              type: 'ZfaTaskRetryPolicy',
              arguments: <String, Object?>{
                'maxAttempts': 3,
                'maxDelay': DurableInvocation(
                  type: 'RetryBackoff',
                  arguments: <String, Object?>{'seconds': 5},
                ),
              },
            ),
            phases: const [
              DurablePhase(
                name: 'execute',
                inputType: 'UpdateProductInput',
                outputType: 'Product',
                serviceField: '_productRepository',
                executeMethod: 'update',
              ),
            ],
          ),
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('RetryBackoff'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('Duration'),
              ),
        ),
      );
    });

    test('a retry policy named constructor is rendered', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository'],
          retryPolicy: const DurableInvocation(
            type: 'ZfaTaskRetryPolicy',
            constructor: 'noRetry',
          ),
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'UpdateProductInput',
              outputType: 'Product',
              serviceField: '_productRepository',
              executeMethod: 'update',
            ),
          ],
        ),
      );

      expect(out, contains('retryPolicy: ZfaTaskRetryPolicy.noRetry()'));
    });

    test('a durable name already ending in UseCase is not doubled', () {
      // zuraffa_codegen#171: the factory used to append the suffix blindly, so
      // a caller passing the class name got `UpdateProductUseCaseUseCase` and
      // `registerUpdateProductUseCaseDurableTask`.
      final out = CodeBuilderFactory.emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProductUseCase',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository'],
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'UpdateProductInput',
              outputType: 'Product',
              serviceField: '_productRepository',
              executeMethod: 'update',
            ),
          ],
        ),
      );
      expect(
        out,
        contains('class UpdateProductUseCase\n    extends ZfaDurableUseCase'),
      );
      expect(out, isNot(contains('UpdateProductUseCaseUseCase')));
      expect(out, contains('void registerUpdateProductDurableTask('));
      expect(out, isNot(contains('registerUpdateProductUseCaseDurableTask')));
      // The task id is the class name without its suffix, so both spellings of
      // the same use case resume the same task.
      expect(out, contains("taskName: 'UpdateProduct',"));
      expect(out, isNot(contains("taskName: 'UpdateProductUseCase'")));
    });
  });
  group('UseCaseFactory templates (zuraffa_codegen#1167)', () {
    test('a pooled stream emits the watch archetype body', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'CompareOffers',
          outputType: 'OfferComparison',
          intentType: 'CompareOffersIntent',
          kind: UseCaseKind.watch,
          dependencies: ['OfferService'],
          streaming: const UseCaseStreamingSpec(
            serviceField: '_offerService',
            sourceMethod: 'watchOffers',
            itemMethod: 'compare',
          ),
        ),
      );
      expect(
        out,
        contains(
          'extends ZfaStreamUseCase<CompareOffersIntent, OfferComparison>',
        ),
      );
      expect(out, contains('Stream<OfferComparison> execute('));
      expect(out, contains('final pool = ZfaPool(4);'));
      expect(
        out,
        contains('StreamBackpressurePolicy.dropOldest(capacity: 16)'),
      );
      expect(out, isNot(contains('catch (')));
    });

    test('a store-freshness use case injects ZfaStore', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'HydratePrice',
          outputType: 'Price',
          intentType: 'HydratePriceIntent',
          kind: UseCaseKind.use,
          dependencies: ['PricePort'],
          storeFreshness: const UseCaseStoreFreshnessSpec(
            serviceField: '_pricePort',
            portMethod: 'fetch',
            keyExpression: 'intent.listingId',
            freshnessWindow: Duration(minutes: 5),
          ),
        ),
      );
      expect(out, contains('this._zfaStore'));
      expect(out, contains('final ZfaStore _zfaStore;'));
      expect(out, contains('_zfaStore.read<Price>(Price.descriptor, key)'));
      expect(out, contains('_pricePort.fetch('));
      // The boundary owns the kernel's pre-flight checkpoint, so a cancelled
      // context never reaches the port or commits a value (#1343).
      expect(out, contains('final abort = ctx.abortFailure;'));
      expect(out, contains('if (abort != null) return Result.err(abort);'));
      // The store-freshness boundary deliberately does NOT contain port failures
      // (#2167/#1338/#1343): the outcome is a typed Result switch, so a
      // failure stays an `Err` and a programming error escapes — there is no
      // catch-all. (The general use-case boundary still uses the typed
      // try/catch; only the freshness path is switch-based.)
      expect(out, contains('switch (outcome)'));
      expect(out, contains('case Err(:final failure):'));
      expect(out, isNot(contains('on Object catch')));
    });

    test('a declared ZfaStore is not injected twice', () {
      // zuraffa_codegen#1171: the dependencies loop and the storeFreshness
      // injection both emitted `_zfaStore`, so the class declared the field
      // (and its constructor parameter) twice and did not compile.
      final out = emit(
        UseCaseFactory.useCase(
          name: 'HydratePrice',
          outputType: 'Price',
          intentType: 'HydratePriceIntent',
          kind: UseCaseKind.use,
          dependencies: ['PricePort', 'ZfaStore'],
          storeFreshness: const UseCaseStoreFreshnessSpec(
            serviceField: '_pricePort',
            portMethod: 'fetch',
            keyExpression: 'intent.listingId',
            freshnessWindow: Duration(minutes: 5),
          ),
        ),
      );
      expect(RegExp(r'final ZfaStore _zfaStore;').allMatches(out).length, 1);
      expect(RegExp(r'this\._zfaStore').allMatches(out).length, 1);
      expect(out, contains('_zfaStore.read<Price>(Price.descriptor, key)'));
    });

    test('a durable guard wraps the phase', () {
      final out = emit(
        UseCaseFactory.durableUseCase(
          name: 'VerifyReceipt',
          inputType: 'VerifyReceiptIntent',
          outputType: 'Receipt',
          version: 1,
          identityFields: ['receiptId'],
          dependencies: ['ReceiptService'],
          phases: [
            DurablePhase(
              name: 'verify',
              inputType: 'VerifyReceiptIntent',
              outputType: 'Receipt',
              serviceField: '_receiptService',
              executeMethod: 'verify',
            ),
          ],
          durableGuard: const UseCaseDurableGuardSpec(
            replayPolicy: UseCaseReplayPolicy.safe,
          ),
        ),
      );
      expect(out, contains('this._zfaWalJournal'));
      expect(out, contains('this._zfaIdempotencyStore'));
      expect(out, contains('_zfaWalJournal.appendWire('));
      expect(out, contains('_zfaIdempotencyStore.executeOnce<Receipt>('));
      expect(out, contains('ZfaReplayPolicy.safe'));
      expect(out, contains('_zfaWalJournal.markCommitted(journal.recordId)'));
      expect(
        out,
        contains('outcome.isOk || !(outcome.errorOrNull?.isRetryable ?? true)'),
      );
      // The acceptance criterion: no bare `catch (` in generated output.
      expect(out, isNot(contains('} catch (')));
    });

    group('shell extension', () {
      test('a shell field with a named parameter is injected', () {
        // zuraffa_codegen#1326: HydratePrice's collaborators are named
        // constructor parameters with private field names that differ from
        // their types.
        final out = emit(
          UseCaseFactory.useCase(
            name: 'HydratePrice',
            outputType: 'Offer',
            intentType: 'HydratePriceIntent',
            kind: UseCaseKind.use,
            dependencies: const [],
            bodyExtension: true,
            shell: const UseCaseShellSpec(
              fields: [
                UseCaseShellField(
                  name: '_store',
                  type: 'ShoppingStore',
                  parameter: UseCaseFieldParameter.requiredNamed,
                ),
                UseCaseShellField(
                  name: '_repair',
                  type: 'PriceRepairPort',
                  parameter: UseCaseFieldParameter.requiredNamed,
                ),
              ],
            ),
          ),
        );
        expect(out, contains('required ShoppingStore store'));
        expect(out, contains('required PriceRepairPort repair'));
        expect(out, contains('_store = store'));
        expect(out, contains('_repair = repair'));
        expect(out, contains('final ShoppingStore _store;'));
        // The delegate receives the instance, so the part can reach the
        // fields the shell injected.
        expect(out, contains('return hydratePriceBody(this, intent, ctx);'));
      });

      test('a shell field with a default is an optional named parameter', () {
        final out = emit(
          UseCaseFactory.useCase(
            name: 'CompareOffers',
            outputType: 'OfferQuote',
            intentType: 'CompareOffersIntent',
            kind: UseCaseKind.watch,
            dependencies: const [],
            bodyExtension: true,
            shell: const UseCaseShellSpec(
              fields: [
                UseCaseShellField(
                  name: 'maxConcurrentRetailers',
                  type: 'int',
                  parameter: UseCaseFieldParameter.optionalNamed,
                  defaultValue: '2',
                ),
              ],
            ),
          ),
        );
        expect(out, contains('this.maxConcurrentRetailers = 2'));
        expect(out, contains('final int maxConcurrentRetailers;'));
      });

      test('a static const shell field is emitted beside the class body', () {
        final out = emit(
          UseCaseFactory.useCase(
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
                  isConst: true,
                  initializer: '4',
                ),
              ],
            ),
          ),
        );
        expect(out, contains('static const int backpressureCapacity = 4;'));
      });

      test('a background use case extends ZfaBackgroundUseCase', () {
        // zuraffa_codegen#1326: the consumer's telemetry recorder extends the
        // background archetype, which no kind named.
        final out = emit(
          UseCaseFactory.useCase(
            name: 'RecordScanTelemetry',
            outputType: 'void',
            intentType: 'RecordScanTelemetryIntent',
            kind: UseCaseKind.background,
            dependencies: const [],
            bodyExtension: true,
            shell: const UseCaseShellSpec(
              fields: [
                UseCaseShellField(
                  name: '_sink',
                  type: 'void Function(RecordScanTelemetryIntent event)',
                  parameter: UseCaseFieldParameter.requiredNamed,
                ),
              ],
            ),
          ),
        );
        expect(
          out,
          contains(
            'extends ZfaBackgroundUseCase<RecordScanTelemetryIntent, void>',
          ),
        );
        expect(out, contains('Future<void> execute('));
        expect(
          out,
          contains('final void Function(RecordScanTelemetryIntent) _sink;'),
        );
      });

      test('a plain shell declares no base and its own entry', () {
        // zuraffa_codegen#1326: VerifyReceipt is not a Zfa archetype; its
        // entry is `call({receiptId, context})`.
        final out = emit(
          UseCaseFactory.useCase(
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
                UseCaseShellField(
                  name: 'replaySafe',
                  type: 'bool',
                  parameter: UseCaseFieldParameter.optionalNamed,
                  defaultValue: 'false',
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
        );
        expect(out, isNot(contains('extends ')));
        expect(
          out,
          contains('Future<Result<VerifiedReceipt, AppFailure>> call('),
        );
        expect(out, contains('required String receiptId'));
        expect(out, contains('required ZfaContext context'));
        expect(
          out,
          contains(
            'return verifyReceiptBody(this, receiptId: receiptId, '
            'context: context);',
          ),
        );
      });
    });

    test('a streaming template on a non-watch kind is refused', () {
      expect(
        () => UseCaseFactory.useCase(
          name: 'Bad',
          outputType: 'Out',
          intentType: 'BadIntent',
          kind: UseCaseKind.use,
          dependencies: ['Svc'],
          streaming: const UseCaseStreamingSpec(
            serviceField: '_svc',
            sourceMethod: 'watch',
            itemMethod: 'run',
          ),
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });
}
