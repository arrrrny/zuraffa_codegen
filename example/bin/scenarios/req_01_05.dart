/// Scenarios for REQ-01 through REQ-05: catalog, plugin system, pipeline/FS/
/// transactions, use-case AST emitters, and DI bootstrap/durable storage.
library;

import 'dart:async';
import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

import 'support.dart';

final class _SamplePlugin extends ZuraffaCodegenPlugin {
  _SamplePlugin({
    required this.id,
    required this.name,
    required this.provides,
    this.dependsOn = const {},
  });

  @override
  final String id;

  @override
  final String name;

  @override
  final Set<Capability> provides;

  @override
  final Set<Capability> dependsOn;

  @override
  Future<ValidationResult> validate(PluginContext context) async {
    if (!context.provides(Capability.entity) &&
        dependsOn.contains(Capability.entity)) {
      return ValidationResult.failure(['missing entity capability']);
    }
    return ValidationResult.success('validated $id');
  }

  @override
  Future<GenerationPlan> plan(GenerationContext context) async =>
      GenerationPlan(
        operations: [
          FileOperation.create(
            path: 'lib/$id.dart',
            content: 'const String pluginId = \'$id\';\n',
          ),
        ],
        diagnostics: ['planned $id'],
      );
}

final class _MemoryTransport implements PluginTransport {
  _MemoryTransport(this._reply);

  final Map<String, Object?> _reply;
  bool started = false;
  bool closed = false;
  String? lastMethod;

  @override
  Future<void> start(String command, List<String> arguments) async {
    started = true;
  }

  @override
  Future<Map<String, Object?>> request(
    String method,
    Map<String, Object?> params,
  ) async {
    lastMethod = method;
    return _reply;
  }

  @override
  Future<void> close() async {
    closed = true;
  }
}

final class _MemoryPipelineFs implements PipelineFileSystem {
  _MemoryPipelineFs();

  final Map<String, String> files = {};

  @override
  Future<String?> read(String path) async => files[path];

  @override
  Future<void> write(String path, String content) async {
    files[path] = content;
  }

  @override
  Future<void> delete(String path) async => files.remove(path);
}

final class _FakeArchetypeValidator implements ArchetypeValidator {
  const _FakeArchetypeValidator({this.diagnostics = const []});

  final List<ArchetypeDiagnostic> diagnostics;

  @override
  bool get available => true;

  @override
  List<ArchetypeDiagnostic> validate(String source, {required String path}) =>
      diagnostics;
}

/// REQ-01: Catalog, default registry & version constants.
void verifyReq01CatalogAndVersions({
  required PluginRegistry registry,
  required ZfaCatalog catalog,
  required ZfaEntitySymbol product,
}) {
  check(registry.plugins.isNotEmpty, 'default registry must not be empty');
  final ids = catalog.contractIds;
  check(
    ids.isNotEmpty && ids.toSet().length == ids.length,
    'contractIds must be non-empty and unique',
  );
  final sortedIds = [...ids]..sort();
  checkEq(ids.join(','), sortedIds.join(','), 'contractIds sorted');

  // Extend the tour with service and provider symbols and verify *Json helpers.
  final field = ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String');
  checkEq(field.toCatalogJson('Product')['entity'], 'Product', 'field entity');
  checkEq(product.toCatalogJson()['principalKey'], 'id', 'entity key');

  final service = ZfaServiceSymbol.fromTrusted(capability: 'Camera');
  final provider = ZfaProviderSymbol.fromTrusted(
    driver: 'AvFoundation',
    capability: 'Camera',
  );
  checkEq(provider.toCatalogJson()['driver'], 'AvFoundation', 'provider json');

  final route = ZfaRouteSymbol.fromTrusted(
    className: 'ProductDetailView',
    path: '/products/:id',
  );
  checkEq(route.toCatalogJson()['path'], '/products/:id', 'route json');

  final fullInput = ZfaCatalogInput(
    entities: [product],
    services: [service],
    providers: [provider],
    routes: [route],
  );
  final first = ZfaCatalog.fromSymbols(registry: registry, input: fullInput);
  final second = ZfaCatalog.fromSymbols(registry: registry, input: fullInput);
  checkEq(
    first.toJsonString(),
    second.toJsonString(),
    'catalog JSON determinism',
  );
  check(
    first.repositories.contains('ProductRepository'),
    'ProductRepository derived',
  );
  for (final ds in const [
    'LocalProductDataSource',
    'MockProductDataSource',
    'RemoteProductDataSource',
  ]) {
    check(first.datasources.contains(ds), '$ds derived');
  }
  check(first.services.contains('Camera'), 'Camera service included');
  checkEq(first.providers.single['driver'], 'AvFoundation', 'provider entry');

  // Zorphy wire round-trips for all 5 catalog symbol types.
  final decodedField = ZfaFieldSymbol.fromWire(
    field.toWire(),
    mode: ZorphyWireMode.strict,
  ).getOrThrow();
  checkEq(decodedField, field, 'ZfaFieldSymbol wire round-trip');
  final decodedEntity = ZfaEntitySymbol.fromWire(
    product.toWire(),
    mode: ZorphyWireMode.strict,
  ).getOrThrow();
  checkEq(decodedEntity, product, 'ZfaEntitySymbol wire round-trip');
  final decodedService = ZfaServiceSymbol.fromWire(
    service.toWire(),
    mode: ZorphyWireMode.strict,
  ).getOrThrow();
  checkEq(decodedService, service, 'ZfaServiceSymbol wire round-trip');
  final decodedProvider = ZfaProviderSymbol.fromWire(
    provider.toWire(),
    mode: ZorphyWireMode.strict,
  ).getOrThrow();
  checkEq(decodedProvider, provider, 'ZfaProviderSymbol wire round-trip');
  final decodedRoute = ZfaRouteSymbol.fromWire(
    route.toWire(),
    mode: ZorphyWireMode.strict,
  ).getOrThrow();
  checkEq(decodedRoute, route, 'ZfaRouteSymbol wire round-trip');

  // Version & constraint constants — packageVersion is parity-checked against
  // the package pubspec below rather than pinned to a literal, so a version
  // bump cannot turn the example red unrelated to behavior.
  checkEq(zfaToolVersion, packageVersion, 'zfaToolVersion parity');
  for (final entry in <String, String>{
    'packageSdkConstraint': packageSdkConstraint,
    'packageZorphyConstraint': packageZorphyConstraint,
    'packageZorphyAnnotationConstraint': packageZorphyAnnotationConstraint,
    'emittedSdkConstraint': emittedSdkConstraint,
    'emittedFlutterConstraint': emittedFlutterConstraint,
  }.entries) {
    final parsed = VersionConstraint.parse(entry.value);
    check(!parsed.isEmpty, '${entry.key} parses to non-empty constraint');
  }
  final langVersion = sdkLanguageVersion(emittedSdkConstraint);
  checkEq(langVersion.major, 3, 'sdkLanguageVersion major');
  check(langVersion.minor >= 14, 'sdkLanguageVersion minor >= 14');
  check(layerLine.startsWith('8.0.0-dev.'), 'layerLine on 8.0.0-dev line');

  // Battle-test: check pubspec.yaml parity for version / zorphy / sdk constraints.
  final pubspec = File(p.join('..', 'pubspec.yaml'));
  if (pubspec.existsSync()) {
    final text = pubspec.readAsStringSync();
    check(
      RegExp(
        r'^version:\s*' + RegExp.escape(packageVersion) + r'\s*$',
        multiLine: true,
      ).hasMatch(text),
      'pubspec version matches packageVersion',
    );
    check(
      text.contains('sdk: $packageSdkConstraint'),
      'pubspec sdk matches packageSdkConstraint',
    );
    check(
      text.contains('zorphy: $packageZorphyConstraint'),
      'pubspec zorphy matches packageZorphyConstraint',
    );
  }
}

/// REQ-02: Plugin system, external discovery, conflicts & contracts.
Future<void> verifyReq02PluginsAndConflicts() async {
  final entityPlugin = _SamplePlugin(
    id: 'sample.entity',
    name: 'Sample Entity',
    provides: {Capability.entity},
  );
  final repoPlugin = _SamplePlugin(
    id: 'sample.repo',
    name: 'Sample Repo',
    provides: {Capability.repository},
    dependsOn: {Capability.entity},
  );

  // Successful topological ordering + lifecycle stage enum coverage.
  final registry = PluginRegistry()..registerAll([repoPlugin, entityPlugin]);
  checkEq(
    registry.ordered().map((plugin) => plugin.id).toList().join(','),
    'sample.entity,sample.repo',
    'topological plugin ordering',
  );
  checkEq(
    PluginLifecycleStage.values.length,
    4,
    'PluginLifecycleStage has 4 stages',
  );

  final context = GenerationContext.create(fileSystem: InMemoryFileSystem());
  final validation = await registry.validateAll(context);
  check(validation.isValid, 'registry validateAll succeeds');

  // Duplicate plugin id.
  checkThrows<DuplicatePluginException>(
    () => PluginRegistry()
      ..register(entityPlugin)
      ..register(entityPlugin),
    'duplicate plugin id',
  );

  // Exclusive capability conflict.
  checkThrows<CapabilityConflictException>(
    () => PluginRegistry()
      ..register(entityPlugin)
      ..register(
        _SamplePlugin(
          id: 'sample.entity.other',
          name: 'Other Entity',
          provides: {Capability.entity},
        ),
      ),
    'capability conflict',
  );

  // Missing capability dependency.
  checkThrows<MissingCapabilityException>(
    () => (PluginRegistry()..register(repoPlugin)).ordered(),
    'missing capability',
  );

  // Dependency cycle.
  final cycleA = _SamplePlugin(
    id: 'cycle.a',
    name: 'Cycle A',
    provides: {Capability.entity},
    dependsOn: {Capability.repository},
  );
  final cycleB = _SamplePlugin(
    id: 'cycle.b',
    name: 'Cycle B',
    provides: {Capability.repository},
    dependsOn: {Capability.entity},
  );
  checkThrows<PluginCycleException>(
    () => (PluginRegistry()..registerAll([cycleA, cycleB])).ordered(),
    'plugin dependency cycle',
  );

  // Contract JSON round-trips.
  final fileSpec = generatedFileSpecFromJson(
    GeneratedFileSpec(
      path: 'lib/a.dart',
      contents: 'void f() {}\n',
    ).toPluginJson(),
  );
  checkEq(fileSpec.path, 'lib/a.dart', 'GeneratedFileSpec path');
  final contract = ZfaPluginContract(
    pluginId: 'zfa.forms',
    version: '1.0.0',
    generatedFiles: [fileSpec],
  );
  final contractJson = contract.toPluginJson();
  checkEq(
    contractJson['pluginApiVersion'],
    zfaPluginApiVersion,
    'pluginApiVersion stamped',
  );
  final decodedContract = zfaPluginContractFromJson(contractJson);
  checkEq(decodedContract, contract, 'ZfaPluginContract round-trip');

  // Unknown pluginApiVersion fails cleanly with ZfaMisuseError.
  checkThrows<ZfaMisuseError>(
    () => zfaPluginContractFromJson({...contractJson, 'pluginApiVersion': 99}),
    'unknown pluginApiVersion rejected',
  );

  // External plugin discovery & load via in-memory transport.
  const validYaml = '''
plugins:
  - id: zfa.forms
    command: zfa-forms
    arguments:
      - --stdio
''';
  final discovered = discoverExternalPlugins(validYaml);
  checkEq(discovered.length, 1, 'discovered 1 external plugin');
  final cfg = externalPluginConfigFromJson({
    'id': 'zfa.forms',
    'command': 'zfa-forms',
    'arguments': ['--stdio'],
  });
  checkEq(discovered.single, cfg, 'externalPluginConfigFromJson parity');
  // Malformed YAML surfaces ZfaMisuseError instead of raw YamlException.
  checkThrows<ZfaMisuseError>(
    () => discoverExternalPlugins('plugins: [unterminated'),
    'malformed zfa.yaml rejected with ZfaMisuseError',
  );
  final transport = _MemoryTransport(contractJson);
  final loaded = await loadExternalPlugin(cfg, transport: transport);
  check(transport.started && transport.closed, 'transport lifecycle completed');
  checkEq(
    transport.lastMethod,
    kZfaPluginContractMethod,
    'contract method requested',
  );
  checkEq(loaded, contract, 'loaded external plugin contract');

  // ConflictDetector across create/update/append/delete + ConflictPolicy.
  final memFs = InMemoryFileSystem();
  final createOp = FileOperation.create(path: 'lib/x.dart', content: 'int a;');
  checkEq(
    await ConflictDetector.detectConflict(createOp, memFs),
    null,
    'create on missing file allowed',
  );
  memFs.seed('lib/x.dart', 'int a;');
  check(
    await ConflictDetector.detectConflict(createOp, memFs) != null,
    'create on existing file conflicts',
  );
  checkEq(
    await ConflictDetector.detectConflict(
      FileOperation.update(
        path: 'lib/x.dart',
        previousContent: 'int a;',
        content: 'int b;',
      ),
      memFs,
    ),
    null,
    'update matching hash allowed',
  );
  check(
    await ConflictDetector.detectConflict(
          FileOperation.append(
            path: 'lib/x.dart',
            previousContent: 'stale',
            content: '\nint c;',
          ),
          memFs,
        ) !=
        null,
    'append with stale hash conflicts',
  );
  checkEq(
    await ConflictDetector.detectConflict(
      FileOperation.delete(path: 'lib/x.dart', previousContent: 'int a;'),
      memFs,
    ),
    null,
    'delete matching hash allowed',
  );
  check(
    FileOperationType.values.length == 4,
    'all FileOperationType values covered',
  );
  check(ConflictPolicy.values.length == 2, 'all ConflictPolicy values covered');

  // BatchExtensionPlanner rides the same GenerationTransaction rollback scope.
  var plannerCalled = false;
  final tx = GenerationTransaction(
    extensionPlanner: (fs, written) async {
      plannerCalled = true;
      return [
        FileOperation.create(
          path: 'lib/receipt.txt',
          content: '${written.length}',
        ),
      ];
    },
  )..add(FileOperation.create(path: 'lib/ext.dart', content: 'int e = 1;'));
  final txResult = await tx.commit(InMemoryFileSystem());
  check(txResult.success && plannerCalled, 'BatchExtensionPlanner executed');
}

/// REQ-03: Generation pipeline, FS, formatting & transactions.
Future<void> verifyReq03PipelineAndTransactions() async {
  // ContextStore + VoidCallback + plannedOutputPathsKey.
  final store = ContextStore();
  var notifications = 0;
  void listener() => notifications++;
  store.addListener(plannedOutputPathsKey, listener);
  store.set<Set<String>>(plannedOutputPathsKey, {'lib/a.dart'});
  checkEq(notifications, 1, 'ContextStore listener fired');
  check(
    store.get<Set<String>>(plannedOutputPathsKey).contains('lib/a.dart'),
    'plannedOutputPathsKey stored',
  );
  store.removeListener(plannedOutputPathsKey, listener);
  store.remove(plannedOutputPathsKey);
  check(!store.has(plannedOutputPathsKey), 'ContextStore key removed');

  // Progress reporters.
  final sink = StringBuffer();
  final console = ConsoleProgressReporter(verbose: true, out: sink);
  const startReport = ProgressReport.started('gen', 2);
  console.report(startReport);
  console.report(startReport.nextStep('step-1'));
  console.warning('heads up');
  console.info('detail');
  console.failed('boom');
  console.completed();
  check(
    ProgressEvent.values.length == 5 && sink.toString().contains('[ok]'),
    'ConsoleProgressReporter emits all event types',
  );
  const NullProgressReporter().completed();

  // Mandate policy & exemption.
  const policy = CodegenMandatePolicy();
  checkEq(
    policy.exemptionFor('test/foo_test.dart'),
    CodegenMandateExemption.testFile,
    'test file exempt from mandate',
  );
  check(policy.isCovered('lib/src/foo.dart'), 'lib source covered by mandate');

  // SourceFormatter / DartFormatterSeam determinism.
  const SourceFormatter formatter = DartFormatterSeam();
  const unformatted = 'class   Foo{final int x;Foo(this.x);}';
  final formatted1 = formatter.formatDart(unformatted, path: 'lib/foo.dart');
  final formatted2 = formatter.formatDart(unformatted, path: 'lib/foo.dart');
  checkEq(formatted1, formatted2, 'SourceFormatter determinism');

  // UnavailableArchetypeValidator fails closed.
  const unavailable = UnavailableArchetypeValidator(reason: 'fixture');
  check(!unavailable.available, 'unavailable validator reports false');
  checkThrows<StateError>(
    () => unavailable.validate('class A {}', path: 'lib/a.dart'),
    'unavailable validator throws on direct validate',
  );

  // PreCommitPipeline: empty plan rejected with EmptyPlanException.
  final pipeline = PreCommitPipeline(
    formatter: formatter,
    archetypeValidator: const _FakeArchetypeValidator(),
  );
  await checkThrowsAsync<EmptyPlanException>(
    () => pipeline.run(
      plan: const PlanBatch(pluginLabel: 'demo', operations: []),
    ),
    'PreCommitPipeline rejects empty plan',
  );

  // Opt-in empty plan succeeds with recorded reason.
  final emptyOk = await pipeline.run(
    plan: const PlanBatch(
      pluginLabel: 'demo',
      operations: [],
      allowEmptyReason: 'nothing to emit',
    ),
  );
  check(
    emptyOk.success && emptyOk.emptyPlanReason == 'nothing to emit',
    'empty plan opt-in passes',
  );

  // Archetype diagnostic fails Gate 2.
  final badArchPipeline = PreCommitPipeline(
    archetypeValidator: const _FakeArchetypeValidator(
      diagnostics: [
        ArchetypeDiagnostic(
          code: 'ZOR001',
          message: 'missing annotation',
          fixHint: 'add @ZorphyValue()',
        ),
      ],
    ),
  );
  final archFail = await badArchPipeline.run(
    plan: const PlanBatch(
      pluginLabel: 'demo',
      operations: [PlannedFile(path: 'lib/a.dart', content: 'class A {}')],
    ),
  );
  check(!archFail.success && archFail.gate == 'archetype', 'Gate 2 fails');

  // Gate 4 commit writes artifact + receipt.
  final pipeFs = _MemoryPipelineFs();
  final pipeOk = await pipeline.run(
    plan: const PlanBatch(
      pluginLabel: 'demo',
      operations: [PlannedFile(path: 'lib/a.zfa.dart', content: 'class A {}')],
    ),
    fileSystem: pipeFs,
  );
  check(
    pipeOk.success &&
        pipeOk.receiptPath != null &&
        pipeFs.files.containsKey(pipeOk.receiptPath),
    'Gate 4 wrote proof receipt',
  );

  // DefaultFileSystem nested directory write + GenerationTransaction rollback.
  await withTempDir('zfa_req03_', (dir) async {
    final fs = DefaultFileSystem(root: dir.path);
    const options = GenerationOptions(outputDir: 'lib/src', verbose: false);
    final ctx = GenerationContext.create(fileSystem: fs, options: options);
    await ctx.fileSystem.write('nested/dir/keep.dart', 'const int k = 1;\n');
    check(ctx.fileSystem.existsSync('nested/dir/keep.dart'), 'nested write');

    // Format error aborts GenerationTransaction before writing anything.
    final badTx = GenerationTransaction()
      ..add(
        FileOperation.create(path: 'nested/never.dart', content: 'class {{{'),
      );
    final TransactionResult badResult = await badTx.commit(fs);
    check(!badResult.success, 'invalid Dart aborts transaction');
    check(
      !fs.existsSync('nested/never.dart'),
      'no partial file written on format failure',
    );

    // Extension failure rolls back the already-written file on disk.
    final rollbackTx =
        GenerationTransaction(
          extensionPlanner: (fileSystem, written) async =>
              throw StateError('extension boom'),
        )..add(
          FileOperation.create(
            path: 'nested/rolled_back.dart',
            content: 'const int r = 2;',
          ),
        );
    final rollbackResult = await rollbackTx.commit(fs);
    check(!rollbackResult.success, 'extension error triggers rollback');
    check(
      !fs.existsSync('nested/rolled_back.dart'),
      'rolled-back transaction leaves zero partial files',
    );

    // Successful commit.
    final goodTx = GenerationTransaction()
      ..add(
        FileOperation.create(
          path: 'nested/good.dart',
          content: 'const int g=3;',
        ),
      );
    final goodResult = await goodTx.commit(fs);
    check(
      goodResult.success && fs.existsSync('nested/good.dart'),
      'good transaction committed',
    );
  });
}

/// REQ-04: UseCase AST & durable phase emitters.
void verifyReq04UseCaseEmitters() {
  String emitClass(Class cls) => DartFormatterSeam().formatDart(
    cls.accept(DartEmitter(useNullSafetySyntax: true)).toString(),
  );

  // Sync, async, background, plain, and streaming use cases via UseCaseFactory.
  final expectedBases = <UseCaseKind, String?>{
    UseCaseKind.use: 'ZfaUseCase',
    UseCaseKind.sync: 'ZfaSyncUseCase',
    UseCaseKind.watch: 'ZfaStreamUseCase',
    UseCaseKind.background: 'ZfaBackgroundUseCase',
    UseCaseKind.plain: null,
  };
  for (final entry in expectedBases.entries) {
    final base = UseCasePatterns.baseType('Product', 'GetProduct', entry.key);
    final baseSymbol = base is TypeReference ? base.symbol : null;
    checkEq(baseSymbol, entry.value, 'baseType for ${entry.key.name}');
    final cls = UseCaseFactory.useCase(
      name: 'Get${entry.key.name}ProductUseCase',
      outputType: 'Product',
      intentType: 'GetProduct',
      kind: entry.key,
      dependencies: const ['ProductRepository'],
    );
    final src = emitClass(cls);
    check(
      !src.contains('StringBuffer'),
      'emitted ${entry.key.name} usecase has no StringBuffer',
    );
  }

  // Streaming + backpressure + shell surface.
  checkEq(
    UseCaseBackpressure.dropOldest.factoryName,
    'dropOldest',
    'UseCaseBackpressure factoryName',
  );
  checkEq(
    UseCaseReplayPolicy.unsafe.kernelName,
    'unsafe',
    'UseCaseReplayPolicy kernelName',
  );
  const streaming = UseCaseStreamingSpec(
    serviceField: '_productService',
    sourceMethod: 'watchIds',
    itemMethod: 'fetchOne',
    poolSize: 2,
    perItemTimeoutMs: 500,
    backpressure: UseCaseBackpressure.dropOldest,
    capacity: 8,
  );
  final streamSrc = emitClass(
    UseCaseFactory.useCase(
      name: 'StreamProductsUseCase',
      outputType: 'Product',
      intentType: 'StreamProducts',
      kind: UseCaseKind.watch,
      dependencies: const ['ProductService'],
      streaming: streaming,
      shell: const UseCaseShellSpec(
        fields: [
          UseCaseShellField(
            name: '_tag',
            type: 'String',
            parameter: UseCaseFieldParameter.optionalNamed,
            defaultValue: "'default'",
          ),
        ],
        entry: UseCaseEntrySpec(
          name: 'execute',
          returnType: 'Stream<Product>',
          parameters: [
            UseCaseShellParameter(name: 'intent', type: 'StreamProducts'),
            UseCaseShellParameter(name: 'ctx', type: 'ZfaContext'),
          ],
        ),
      ),
    ),
  );
  check(
    streamSrc.contains('StreamProductsUseCase'),
    'streaming use case emitted',
  );

  // Store freshness spec.
  const freshness = UseCaseStoreFreshnessSpec(
    serviceField: '_productService',
    portMethod: 'fetch',
    keyExpression: 'intent.id',
    freshnessWindow: Duration(minutes: 5),
  );
  final freshSrc = emitClass(
    UseCaseFactory.useCase(
      name: 'LoadFreshProductUseCase',
      outputType: 'Product',
      intentType: 'LoadFreshProduct',
      kind: UseCaseKind.use,
      dependencies: const ['ProductService'],
      storeFreshness: freshness,
    ),
  );
  check(
    freshSrc.contains('LoadFreshProductUseCase'),
    'storeFreshness use case emitted',
  );

  // Durable library via UseCaseFactory.durableUseCase.
  const durablePhase = DurablePhase(
    name: 'charge',
    inputType: 'OrderInput',
    outputType: 'ChargeReceipt',
    serviceField: '_paymentService',
    executeMethod: 'charge',
    arguments: [PhaseArgument('stepInput')],
    call: DurablePhaseCall.requestIdContext,
    fanOut: DurableFanOut(
      childMapMethod: 'childrenOf',
      childInputType: 'LineItem',
      childOutputType: 'LineResult',
      concurrency: 2,
    ),
    decodeInput: DurableCodec('decodeOrderInput'),
    encodeInput: DurableCodec('encodeOrderInput'),
    decodeOutput: DurableCodec('decodeChargeReceipt'),
    encodeOutput: DurableCodec('encodeChargeReceipt'),
  );
  final durableLib = UseCaseFactory.durableUseCase(
    name: 'CheckoutOrder',
    inputType: 'OrderInput',
    outputType: 'ChargeReceipt',
    version: 1,
    identityFields: const ['orderId'],
    dependencies: const ['PaymentService'],
    phases: const [durablePhase],
    retryPolicy: const DurableInvocation(
      type: 'ZfaRetryPolicy',
      arguments: {'maxAttempts': '3'},
    ),
  );
  final guardedLib = UseCaseFactory.durableUseCase(
    name: 'GuardedOrder',
    inputType: 'OrderInput',
    outputType: 'ChargeReceipt',
    version: 1,
    identityFields: const ['orderId'],
    dependencies: const ['PaymentService'],
    phases: const [
      DurablePhase(
        name: 'charge',
        inputType: 'OrderInput',
        outputType: 'ChargeReceipt',
        serviceField: '_paymentService',
        executeMethod: 'charge',
        arguments: [PhaseArgument('stepInput')],
        call: DurablePhaseCall.requestIdContext,
      ),
    ],
    durableGuard: const UseCaseDurableGuardSpec(
      replayPolicy: UseCaseReplayPolicy.safe,
    ),
  );
  final guardedSrc = DartFormatterSeam().formatDart(
    guardedLib.accept(DartEmitter(useNullSafetySyntax: true)).toString(),
  );
  check(
    guardedSrc.contains('registerGuardedOrderDurableTask'),
    'guarded durable helper emitted',
  );
  const durableId = DurableIdentifier('orderId');
  checkEq(durableId.name, 'orderId', 'DurableIdentifier');
  final durableSrc = DartFormatterSeam().formatDart(
    durableLib.accept(DartEmitter(useNullSafetySyntax: true)).toString(),
  );
  check(
    durableSrc.contains('registerCheckoutOrderDurableTask'),
    'durable helper emitted',
  );

  // UseCaseAstEmitter determinism + ZFA009 refusal.
  final emitter = UseCaseAstEmitter();
  const emissionSpec = UseCaseEmissionSpec(
    name: 'ProcessRefund',
    inputType: 'RefundInput',
    outputType: 'RefundOutput',
    isDurable: true,
    dependencies: [
      UseCaseDependencySpec(type: 'RefundService', name: 'refundService'),
    ],
    identityFields: ['refundId'],
    phases: [
      DurablePhaseSpec(
        name: 'refund',
        inputType: 'RefundInput',
        outputType: 'RefundOutput',
        executeExpression:
            '(input, runtime) async => refundService.refund(input)',
      ),
    ],
  );
  final emitted1 = emitter.emit(emissionSpec);
  final emitted2 = emitter.emit(emissionSpec);
  checkEq(emitted1, emitted2, 'UseCaseAstEmitter determinism');
  check(!emitted1.contains('StringBuffer'), 'zero StringBuffer in AST emitter');

  const badIdentitySpec = UseCaseEmissionSpec(
    name: 'BadRefund',
    inputType: 'RefundInput',
    outputType: 'RefundOutput',
    isDurable: true,
    identityExpression: "{'at': DateTime.now().toIso8601String()}",
    phases: [
      DurablePhaseSpec(
        name: 'step',
        inputType: 'RefundInput',
        outputType: 'RefundOutput',
        executeExpression: '(input, runtime) async => throw StateError("nope")',
      ),
    ],
  );
  checkThrows<UseCaseEmissionException>(
    () => emitter.emit(badIdentitySpec),
    'ZFA009 identity violation throws UseCaseEmissionException',
  );
}

/// REQ-05: DI bootstrap & durable storage emitters.
void verifyReq05DiBootstrapAndStorage() {
  const binding = DurableUseCaseBindingSpec(
    useCaseName: 'CheckoutOrder',
    fieldName: 'checkoutOrder',
    importUri: 'package:demo/checkout_order.dart',
  );
  checkEq(
    binding.useCaseClassName,
    'CheckoutOrderUseCase',
    'DurableUseCaseBindingNames.useCaseClassName',
  );
  checkEq(
    binding.registerFunctionName,
    'registerCheckoutOrderDurableTask',
    'DurableUseCaseBindingNames.registerFunctionName',
  );

  const intentBinding = SupervisedIntentBindingSpec(
    intentName: 'SubmitOrder',
    intentType: 'SubmitOrderIntent',
    outputType: 'OrderReceipt',
    useCaseParamName: 'submitOrder',
    useCaseType: 'SubmitOrderUseCase',
  );
  const reactionBinding = ReactionBindingSpec(
    inputType: 'OrderCreated',
    outputType: 'OrderReceipt',
    reactionId: 'notify-warehouse',
    toIntent: 'NotifyWarehouse(orderId: event.id)',
    importUri: 'package:demo/reactions.dart',
  );
  const diSpec = DiBootstrapSpec(
    durableUseCases: [binding],
    supervisedIntents: [intentBinding],
    reactions: [reactionBinding],
  );
  const diFactory = DiBootstrapFactory();
  final boot1 = diFactory.emitBootstrap(diSpec, coreVersion: layerLine);
  final boot2 = diFactory.emitBootstrap(diSpec, coreVersion: layerLine);
  checkEq(boot1, boot2, 'DiBootstrapFactory determinism');
  check(
    boot1.contains('registerCheckoutOrderDurableTask'),
    'bootstrap registers durable task',
  );
  check(boot1.contains('notify-warehouse'), 'bootstrap wires reaction binding');
  check(DiArtifact.values.length == 2, 'DiArtifact has 2 entries');

  // Core DI target emission. Measured 14 files with the scenario's own
  // coreVersion (layerLine = 8.0.0-dev.72): container + owner provider (2),
  // bootstrap root/facade/lifecycle split (#1866) (3), the shared durable
  // projection core (durable_shared.dart, #2282/#2098) (1), jsonl durable
  // storage split (4) and sqlite durable storage split (4) from #1958/#2009 —
  // the generator's current emit count, not the stale 3 the assertion
  // previously carried.
  final coreOps = diFactory.emitCoreDi(coreVersion: layerLine);
  check(coreOps.length == 14, 'emitCoreDi emits 14 files');

  // BootstrapAstEmitter across every BootstrapStorageBackend.
  const astEmitter = BootstrapAstEmitter();
  for (final backend in BootstrapStorageBackend.values) {
    final spec = BootstrapSpec(
      className: 'DemoBootstrap',
      backend: backend,
      tasks: const [
        BootstrapTaskRegistrationSpec(
          taskName: 'SyncOrder',
          useCaseType: 'SyncOrderUseCase',
        ),
      ],
    );
    final src1 = astEmitter.emit(spec);
    final src2 = astEmitter.emit(spec);
    checkEq(src1, src2, 'BootstrapAstEmitter determinism for ${backend.name}');
    check(
      src1.contains(spec.resolvedStorageClassName),
      'BootstrapAstEmitter names ${spec.resolvedStorageClassName}',
    );
  }

  // DurableStorageFactory across every DurableStorageBackend.
  const storageFactory = DurableStorageFactory();
  for (final backend in DurableStorageBackend.values) {
    final s1 = storageFactory.emit(backend, coreVersion: layerLine);
    final s2 = storageFactory.emit(backend, coreVersion: layerLine);
    checkEq(s1, s2, 'DurableStorageFactory determinism for ${backend.name}');
    check(
      s1.contains(storageFactory.className(backend)),
      'storage class emitted for ${backend.name}',
    );
  }
  check(
    storageFactory
        .emitJsonlDurableStorageFiles(coreVersion: layerLine)
        .isNotEmpty,
    'jsonl split files emitted',
  );
  check(
    storageFactory
        .emitSqliteDurableStorageFiles(coreVersion: layerLine)
        .isNotEmpty,
    'sqlite split files emitted',
  );
}
