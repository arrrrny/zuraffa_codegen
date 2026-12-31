/// Scenarios for REQ-06 through REQ-10: route/VPC/UI/skin/theme/i18n specs,
/// app composition/manifests, domain/data/infra plugins, UI/DI/module/package/
/// skin/theme/TUI plugins & DSL helpers, and DDA scanner/pipeline/plugins.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

import 'support.dart';

/// REQ-06: Route, VPC, UI vocabulary, skin, theme, i18n & semantics core specs.
void verifyReq06RouteVpcSkinThemeI18n() {
  // RouteSpec / RouterSpec / RouteSpecNames / RouteFactory.
  const childTab = RouteSpec(className: 'FeedView', path: 'feed');
  const route = RouteSpec(
    className: 'HomeView',
    path: '/home/:id',
    pathParameters: {'id': 'String'},
    queryParameters: {'tab': 'int'},
    guards: ['AuthGuard'],
    guardImports: {'AuthGuard': 'package:demo/auth_guard.dart'},
    tabs: [childTab],
  );
  checkEq(route.paramsClass, 'HomeViewRouteParams', 'RouteSpec.paramsClass');
  checkEq(route.argsSchemaClass, 'HomeViewArgs', 'RouteSpec.argsSchemaClass');
  check(route.hasParameters && route.isTabShell, 'RouteSpec flags');
  checkEq(route.tabShellClass, 'HomeViewTabShell', 'RouteSpec.tabShellClass');

  const routerSpec = RouterSpec(
    functionName: 'createDemoRouter',
    routes: [route],
  );
  final routerLib = RouteFactory().routerLibrary(
    functionName: routerSpec.functionName,
    routeSpecs: routerSpec.routes,
    notFoundRoute: routerSpec.notFoundRoute,
  );
  final routerSrc = DartFormatterSeam().formatDart(
    routerLib.accept(DartEmitter(useNullSafetySyntax: true)).toString(),
  );
  check(routerSrc.contains('createDemoRouter'), 'router factory emitted');

  // VpcIntent / VpcFeature / VpcFactory.
  const intent = VpcIntent(
    name: 'LoadProduct',
    usecase: 'LoadProductUseCase',
    resultType: 'Product',
    slice: 'activeSlice',
  );
  const feature = VpcFeature(
    entity: 'Product',
    feature: 'product',
    intents: [intent],
  );
  final vpc = VpcFactory();
  final controllerSrc = vpc
      .controllerClass(
        className: feature.controllerClass,
        uiState: feature.uiStateClass,
      )
      .accept(DartEmitter())
      .toString();
  final presenterSrc = vpc
      .presenterClass(
        className: 'ProductPresenter',
        controllerType: feature.controllerClass,
      )
      .accept(DartEmitter())
      .toString();
  final viewSrc = vpc
      .viewClass(className: 'ProductView', uiState: feature.uiStateClass)
      .accept(DartEmitter())
      .toString();
  check(
    controllerSrc.contains('ZfaController') &&
        presenterSrc.contains('ProductController') &&
        viewSrc.contains('ZfaSignal'),
    'VPC factory emits controller, presenter, and view shells',
  );

  // UiNode / UiNodeKind / UiSemanticsRole / UiNodeSemantics / SemanticsAudit.
  const badButton = UiNode(
    name: 'submit',
    kind: UiNodeKind.button,
    semanticsRole: UiSemanticsRole.button,
  );
  const goodButton = UiNode(
    name: 'save',
    kind: UiNodeKind.button,
    semanticsLabel: 'Save product',
    semanticsRole: UiSemanticsRole.button,
  );
  const customNode = UiNode(
    name: 'chart',
    kind: UiNodeKind.custom,
    contractId: 'demo.chart',
  );
  const root = UiNode(
    name: 'form',
    kind: UiNodeKind.container,
    children: [badButton, goodButton, customNode],
  );
  check(badButton.isInteractive && badButton.needsSemanticsLabel, 'bad button');
  check(!goodButton.needsSemanticsLabel, 'good button labelled');
  final diags = SemanticsAudit.audit(root);
  checkEq(diags.length, 2, 'flags unlabelled button + unregistered custom');
  checkEq(diags.first.code, ZfaDiagnosticCode.zfa008, 'diagnostic code ZFA008');
  check(
    diags.first.reportLine.contains('--> fix:'),
    'ZfaDiagnosticReport.reportLine includes fix hint',
  );
  final diagsWithCustom = SemanticsAudit.audit(
    root,
    registeredContractIds: {'demo.chart'},
  );
  checkEq(diagsWithCustom.length, 1, 'registered custom passes ZFA008');

  // Skin naming & value models (including reserved keyword guard!).
  checkEq(
    skinAssetConstantName('assets/icons/arrow_left.svg'),
    'iconsArrowLeft',
    'skinAssetConstantName camelCase',
  );
  checkEq(
    skinAssetConstantName('assets/class.png'),
    'assetClass',
    'reserved word asset prefixed',
  );
  checkEq(
    skinFontFamilyConstantName('Open Sans'),
    'openSansFontFamily',
    'skinFontFamilyConstantName camelCase',
  );
  const skinDecl = SkinAssetDeclaration(
    path: 'assets/icons/arrow_left.svg',
    isDirectory: false,
  );
  const skinAsset = SkinAsset(
    name: 'iconsArrowLeft',
    path: 'assets/icons/arrow_left.svg',
  );
  const skinFont = SkinFont(
    name: 'openSansFontFamily',
    family: 'Open Sans',
    assets: ['assets/fonts/OpenSans.ttf'],
  );
  const skinSpec = SkinSpec(
    declared: [skinDecl],
    assets: [skinAsset],
    fonts: [skinFont],
  );
  checkEq(skinSpec.assets.single.name, 'iconsArrowLeft', 'SkinSpec asset');

  // ThemeSpec & I18nSpec (with ICU plural & gender).
  const themeSpec = ThemeSpec();
  checkEq(themeSpec.tokens.length, 0, 'ThemeSpec default tokens empty');
  const plural = IcuPlural(
    cases: {'one': '{count} item', 'other': '{count} items'},
  );
  const gender = IcuGender(
    cases: {'female': 'She', 'male': 'He', 'other': 'They'},
  );
  const i18nSpec = I18nSpec(
    className: 'AppStrings',
    defaultLocale: 'en',
    messages: [
      I18nMessage(key: 'greeting', value: 'Hello'),
      I18nMessage(key: 'items', plural: plural),
      I18nMessage(key: 'pronoun', gender: gender),
    ],
  );
  checkEq(i18nSpec.messages.length, 3, 'I18nSpec message count');
}

/// REQ-07: App composition & manifests.
void verifyReq07AppCompositionAndManifests() {
  checkEq(appManifestFileName, '.zfa.json', 'appManifestFileName');

  final rawManifest = <String, Object?>{
    'app': <String, Object?>{
      'name': 'demo_app',
      'persistence': 'inMemory',
      'capabilities': <String>['sync'],
      'syncTransport': 'memory',
      'cachePolicy': 'ttl',
      'tasks': <Map<String, Object?>>[
        {
          'name': 'SyncOrders',
          'useCase': 'SyncOrdersUseCase',
          'importUri': 'package:demo_app/sync_orders.dart',
        },
      ],
      'routes': <Map<String, Object?>>[
        {'name': 'Home', 'path': '/'},
        {'name': 'Settings', 'path': '/settings'},
      ],
      'plugins': <String>['entity'],
      'reactions': <Map<String, Object?>>[
        {
          'on': 'OrderCreated',
          'output': 'OrderReceipt',
          'importUri': 'package:demo_app/reactions.dart',
          'run': {
            'id': 'notify',
            'intent': 'NotifyOrder',
            'arguments': {'orderId': 'event.id'},
          },
          'retryKey': ['event.id', 'outcome.code'],
        },
      ],
    },
  };
  final manifest = AppManifest.parse(rawManifest, source: appManifestFileName);
  checkEq(
    manifest.tasks.single.resolvedFieldName,
    'syncOrders',
    'AppTaskSpecNames.resolvedFieldName',
  );
  checkEq(
    manifest.reactions.single.intentExpression,
    'NotifyOrder(orderId: event.id)',
    'AppReactionSpecExpressions.intentExpression',
  );
  checkEq(
    manifest.reactions.single.retryKeyExpression,
    '(event.id, outcome.code)',
    'AppReactionSpecExpressions.retryKeyExpression',
  );
  checkEq(manifest.routes.first.name, 'Home', 'AppRouteSpec preserved');

  // Wire round-trip on Zorphy manifest sub-specs.
  final task = manifest.tasks.single;
  final decodedTask = AppTaskSpec.fromWire(task.toWire()).getOrThrow();
  checkEq(decodedTask, task, 'AppTaskSpec wire round-trip');
  final reaction = manifest.reactions.single;
  final decodedReaction = AppReactionSpec.fromWire(reaction.toWire())
      .getOrThrow();
  checkEq(decodedReaction, reaction, 'AppReactionSpec wire round-trip');
  final routeSpec = manifest.routes.first;
  final decodedRoute = AppRouteSpec.fromWire(routeSpec.toWire()).getOrThrow();
  checkEq(decodedRoute, routeSpec, 'AppRouteSpec wire round-trip');

  // Deterministic AppComposition emission.
  const factory = AppCompositionFactory();
  final AppComposition c1 = factory.emit(manifest, coreVersion: layerLine);
  final AppComposition c2 = factory.emit(manifest, coreVersion: layerLine);
  checkEq(
    c1.operations.map((op) => '${op.path}:${op.content}').join('\n---\n'),
    c2.operations.map((op) => '${op.path}:${op.content}').join('\n---\n'),
    'AppCompositionFactory determinism',
  );
  final barrel = c1.operations
      .firstWhere((op) => op.path == 'lib/src/app/demo_app.dart')
      .content!;
  check(
    barrel.contains("path: '/settings'") && barrel.contains('demo_app'),
    'emitted barrel carries routes and app name',
  );
}

/// REQ-08: Built-in emitter plugins — domain, data & infrastructure.
Future<void> verifyReq08DomainDataInfraPlugins({
  required void Function(String issueRef, String summary) onWorkaround,
}) async {
  final ctx = GenerationContext.create(fileSystem: InMemoryFileSystem());
  const entitySpec = EntitySpec(
    name: 'Product',
    principalKey: ['id'],
    intents: [IntentSpec(name: 'SaveProduct', fields: [], replaySafe: true)],
    mockSeeds: {'email': MockSeed(preset: 'email')},
  );
  const descriptor = EntityDescriptor(
    name: 'Product',
    principalKey: 'id',
    fields: [],
  );

  final plugins = <ZuraffaCodegenPlugin>[
    EntityPlugin(entities: const [entitySpec]),
    MockPlugin(entities: const [descriptor], capabilities: const ['Pricing']),
    DataSourcePlugin(
      dataSources: const [
        DataSourceSpec(entityType: 'Product', mechanism: 'Remote'),
      ],
    ),
    RepositoryPlugin(entities: const ['Product'], store: true),
    CachePlugin(entities: const [descriptor]),
    SqlitePlugin(entities: const [descriptor]),
    StrategyPlugin(entities: const [descriptor]),
    ServicePlugin(
      services: const [ServiceSpec(capability: 'Camera', methods: [])],
    ),
    ProviderPlugin(
      providers: const [
        ProviderSpec(driver: 'AvFoundation', capability: 'Camera', methods: []),
      ],
    ),
    UseCasePlugin(
      usecases: const [
        UseCaseSpec(
          name: 'GetProduct',
          outputType: 'Product',
          intentType: 'GetProductIntent',
          kind: UseCaseKind.use,
          dependencies: ['ProductRepository'],
          testRunner: UseCaseTestRunner.dart,
        ),
      ],
    ),
  ];

  for (final plugin in plugins) {
    final p1 = await plugin.plan(ctx);
    final p2 = await plugin.plan(ctx);
    check(p1.operations.isNotEmpty, '${plugin.id} emits non-empty plan');
    for (var i = 0; i < p1.operations.length; i++) {
      final a = p1.operations[i].content ?? '';
      final b = p2.operations[i].content ?? '';
      checkEq(a, b, '${plugin.id} deterministic output #${i + 1}');
      check(!a.contains('StringBuffer'), '${plugin.id} zero StringBuffer');
    }
  }

  // #1960 is closed: `ResolvedField` is exported from the public barrel and
  // `SyncPlugin.plan()` raises a typed `ZfaMisuseError` (carrying a `fixHint`),
  // never a raw `StateError`. Build the descriptor through the public barrel
  // and assert deterministic plan output, then assert the empty-fields
  // descriptor raises the typed misuse error.
  const resolvedId = ResolvedField(
    name: 'id',
    valueType: 'String',
    pointer: '/id',
  );
  const fullDescriptor = EntityDescriptor(
    name: 'Product',
    principalKey: 'id',
    fields: [resolvedId],
  );
  final syncPlugin = SyncPlugin(entities: const [fullDescriptor]);
  final syncPlan1 = await syncPlugin.plan(ctx);
  final syncPlan2 = await syncPlugin.plan(ctx);
  check(syncPlan1.operations.isNotEmpty, 'SyncPlugin emits non-empty plan');
  for (var i = 0; i < syncPlan1.operations.length; i++) {
    final a = syncPlan1.operations[i].content ?? '';
    final b = syncPlan2.operations[i].content ?? '';
    checkEq(a, b, 'SyncPlugin deterministic output #${i + 1}');
    check(!a.contains('StringBuffer'), 'SyncPlugin zero StringBuffer');
  }

  // An empty field list has no principal-key field: a caller error, reported
  // as a typed ZfaMisuseError with its remediation (not a raw StateError).
  const emptyDescriptor = EntityDescriptor(
    name: 'Product',
    principalKey: 'id',
    fields: [],
  );
  final misuse = await checkThrowsAsync<ZfaMisuseError>(
    () => SyncPlugin(entities: const [emptyDescriptor]).plan(ctx),
    'SyncPlugin throws ZfaMisuseError on empty fields',
  );
  check(misuse.fixHint.isNotEmpty, 'ZfaMisuseError carries a fixHint');

  // Trigger UnresolvedTypeException on UseCasePlugin when root has no matching
  // type declaration.
  await withTempDir('zfa_req08_unresolved_', (dir) async {
    final unresolvedPlugin = UseCasePlugin(
      root: dir.path,
      usecases: const [
        UseCaseSpec(
          name: 'FetchMystery',
          outputType: 'MysteryOutput',
          intentType: 'MysteryIntent',
          kind: UseCaseKind.use,
          dependencies: ['MysteryRepository'],
        ),
      ],
    );
    await checkThrowsAsync<UnresolvedTypeException>(
      () => unresolvedPlugin.plan(ctx),
      'UseCasePlugin raises UnresolvedTypeException on missing types',
    );
  });
}

/// REQ-09: Built-in emitter plugins — presentation, DI, module, package,
/// skeleton, UI/skin/theme/i18n/TUI & DSL helpers.
Future<void> verifyReq09UiDiModuleAndDsl() async {
  const feature = VpcFeature(
    entity: 'Product',
    feature: 'product',
    intents: [
      VpcIntent(
        name: 'LoadProduct',
        usecase: 'LoadProductUseCase',
        resultType: 'Product',
        slice: 'activeSlice',
      ),
    ],
  );
  const route = RouteSpec(
    className: 'ProductDetailView',
    path: '/products/:id',
    pathParameters: {'id': 'String'},
  );
  const binding = CapabilityBinding(name: 'Pricing', driver: 'Stripe');
  checkEq(binding.serviceName, 'PricingService', 'CapabilityBinding.service');
  checkEq(
    binding.providerName,
    'StripePricingProvider',
    'CapabilityBinding.provider',
  );

  final registry = UiNodeRegistry(
    nodes: const [
      UiNodeContract(
        contractId: 'zfa.button',
        kind: 'button',
        bindings: ['store:product.name'],
      ),
    ],
  );
  final validator = UiPayloadValidator(registry: registry);
  check(
    validator
        .validate(
          const UiPayload(
            contractId: 'zfa.button',
            binding: 'store:product.name',
            visibleWhen: '(a && b)',
          ),
        )
        .valid,
    'valid UiPayload passes',
  );
  final ValidationOutcome badOutcome = validator.validate(
    const UiPayload(
      contractId: 'zfa.unknown',
      binding: 'badscheme:x',
      visibleWhen: '(unbalanced',
    ),
  );
  check(
    !badOutcome.valid && badOutcome.errors.length == 3,
    'invalid UiPayload reports all 3 violations',
  );
  checkEq(
    uiVocabularySchemaPath,
    'lib/src/skin/ui_vocabulary_schema.dart',
    'uiVocabularySchemaPath',
  );

  final memFs = InMemoryFileSystem()
    ..seed('pubspec.yaml', '''
name: skin_demo
flutter:
  assets:
    - assets/logo.png
''')
    ..seed('assets/logo.png', 'png');
  final ctx = GenerationContext.create(fileSystem: memFs);

  final plugins = <ZuraffaCodegenPlugin>[
    StatePlugin(target: 'Product'),
    ControllerPlugin(feature: feature),
    PresenterPlugin(feature: feature),
    ViewPlugin(feature: feature),
    RoutePlugin(route: route),
    DiPlugin(
      entities: const [
        EntityDescriptor(name: 'Product', principalKey: 'id', fields: []),
      ],
      capabilities: const [binding],
    ),
    I18nPlugin(
      spec: const I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [I18nMessage(key: 'hello', value: 'Hello')],
      ),
    ),
    ModulePlugin(
      module: const ModuleSpec(
        name: 'Catalog',
        features: ['product'],
        lifecycle: true,
      ),
    ),
    PackagePlugin(
      package: const PackageSpec(name: 'ledger', mode: PackageSpec.defaultMode),
    ),
    SkeletonPlugin(
      skeleton: const SkeletonSpec(name: 'feature', bones: ['lib', 'test']),
    ),
    CompositeScaffolder(name: 'LoginSurface', children: const ['zfa.button']),
    VocabularySchemaExporter(registry: registry),
    SkinPlugin(),
    ThemePlugin(spec: const ThemeSpec()),
    TuiPlugin(
      screen: const TuiScreen(name: 'Dashboard', widgets: ['label']),
    ),
  ];

  for (final plugin in plugins) {
    final plan = await plugin.plan(ctx);
    check(plan.operations.isNotEmpty, '${plugin.id} emits non-empty plan');
  }

  // PubspecAssetScanner error path throws SkinScanException.
  await checkThrowsAsync<SkinScanException>(
    () => const PubspecAssetScanner(pubspecPath: 'missing.yaml').scan(memFs),
    'missing pubspec throws SkinScanException',
  );

  // Emitter DSL helpers.
  check(
    generatedFileHeader.contains('GENERATED BY zuraffa_codegen'),
    'generatedFileHeader marker present',
  );
  final dslOp = generatedFile(
    path: 'lib/dsl_demo.dart',
    spec: Library(
      (lib) => lib.body.add(
        finalClass(
          name: 'DslDemo',
          fields: [finalField(name: 'ref', type: core('ZfaContext'))],
          methods: [
            method(
              name: 'faRef',
              returns: zfa('ZfaContainer'),
              body: 'throw UnimplementedError();',
            ),
          ],
        ),
      ),
    ),
  );
  check(
    dslOp.content!.contains(generatedFileHeader) &&
        dslOp.content!.contains('class DslDemo'),
    'DSL helpers emit complete Dart file',
  );
}

/// REQ-10: DDA AST scanner, build pipeline & built-in decorator plugins.
Future<void> verifyReq10DdaScannerAndPlugins() async {
  const sample = '''
import 'package:demo/models.dart' show Item;

@Repository()
@Cacheable(ttl: 30)
@Auth()
@ZfaRoute(path: '/items')
class ItemFeature {
  final String id;
  ItemFeature(this.id);

  @Retry()
  Future<void> refresh(String key) async {}
}
''';
  const scanner = AstScanner();
  final nodes = scanner.scan(sample, origin: 'lib/item_feature.dart');
  checkEq(nodes.length, 1, 'AstScanner found 1 annotated class');
  final node = nodes.single;
  checkEq(node.kind, DecoratorKind.classDeclaration, 'DecoratorKind');
  check(node.imports.single.exposes('Item'), 'DecoratorImport.exposes');
  check(node.hasAnnotation('Cacheable'), 'Cacheable scanned');
  checkEq(
    node.annotation('ZfaRoute')?.arguments['path'],
    '/items',
    'ZfaRoute path scanned',
  );
  checkEq(node.fields.single.name, 'id', 'DecoratorField scanned');
  checkEq(
    node.methods.single.parameters.single.name,
    'key',
    'DecoratorParameter scanned',
  );

  // Wire round-trip on DecoratorField / DecoratorParameter.
  final field = DecoratorField(name: 'count', type: 'int?');
  checkEq(
    DecoratorField.fromWire(field.toWire()).getOrThrow(),
    field,
    'DecoratorField wire round-trip',
  );
  final param = DecoratorParameter(
    name: 'flag',
    type: 'bool?',
    position: 0,
    isNamed: true,
    isOptional: true,
  );
  checkEq(
    DecoratorParameter.fromWire(param.toWire()).getOrThrow(),
    param,
    'DecoratorParameter wire round-trip',
  );

  // Construct remaining metadata AST nodes directly.
  const invocation = DecoratorInvocation(
    name: 'RetryPolicy',
    arguments: {'max': 3},
  );
  const identifier = DecoratorIdentifier('defaultBackoff');
  const symbol = DecoratorSymbol('id');
  check(
    invocation.toString().contains('RetryPolicy') &&
        identifier.toString() == 'defaultBackoff' &&
        symbol.toString() == '#id',
    'DecoratorInvocation / Identifier / Symbol formatting',
  );

  // Dispatch across the 4 built-in decorator plugins.
  final plugins = <DdaPlugin>[
    CacheDdaPlugin(),
    DIDdaPlugin(),
    MiddlewareDdaPlugin(),
    RouteDdaPlugin(),
  ];
  final DispatchResult dispatch = DecoratorDispatcher(plugins).dispatch(nodes);
  check(dispatch.results.length >= 4, '4 built-in DDA plugins emitted specs');
  for (final DdaEmitResult result in dispatch.results) {
    check(result.outputFile.endsWith('.zfa.dart'), 'DDA output is .zfa.dart');
  }

  // Run BuildPipeline + ZorphyDecoratorPlugin + PluginDiscovery in memory.
  final memFs = InMemoryFileSystem()..seed('lib/src/item_feature.dart', sample);
  final ctx = GenerationContext.create(fileSystem: memFs);
  final discovery = const PluginDiscovery(
    only: {'dda.cache', 'dda.di', 'dda.middleware', 'dda.route'},
  );
  checkEq(discovery.discover().length, 4, 'PluginDiscovery filtered to 4');
  final pipeline = BuildPipeline(discovery: discovery);
  final BuildPlan plan = await pipeline.plan(ctx);
  check(plan.outputs.isNotEmpty, 'BuildPlan emitted files');
  final PipelineResult runResult = await pipeline.run(ctx);
  check(runResult.success, 'BuildPipeline.run committed cleanly');
  final bridgePlan = await ZorphyDecoratorPlugin(pipeline: pipeline).plan(ctx);
  check(bridgePlan.operations.isNotEmpty, 'ZorphyDecoratorPlugin planned');
}
