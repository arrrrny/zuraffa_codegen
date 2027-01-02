/// Scenarios for REQ-11 through REQ-15: make chain engine & builder, boundary
/// hygiene auditor & proof chain, self-host manifest/verifier/emitters, MCP
/// server & X-Ray VM bridge, and mutation pairing helpers.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:build/build.dart';
import 'package:path/path.dart' as p;
import 'package:vm_service/vm_service.dart' as vm;
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/builder.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';

import 'support.dart';

final class _FakeXrayConnection implements XrayVmConnection {
  _FakeXrayConnection(this._libraries, this._answers);

  final List<XrayVmLibrary> _libraries;
  final Map<String, String> _answers;
  bool closed = false;

  @override
  Future<List<XrayVmLibrary>> libraries() async => _libraries;

  @override
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  }) async {
    for (final entry in _answers.entries) {
      if (expression.startsWith('${entry.key}(')) return entry.value;
    }
    throw ZfaMisuseError(
      'probe not defined in ${library.uri}',
      fixHint: 'define probe',
    );
  }

  @override
  Future<void> close() async {
    closed = true;
  }
}

/// REQ-11: `make` chain engine & `builder.dart`.
Future<void> verifyReq11MakeAndBuilder() async {
  // Step parsing & inline spec decoding.
  final step = parseStepToken('entity:Product');
  checkEq(step.plugin, 'entity', 'parseStepToken plugin');
  checkEq(step.target, 'Product', 'parseStepToken target');
  checkEq(step.label, 'entity:Product', 'MakeStep.label');
  final decodedSpec = decodeInlineSpec('{"fields":{"id":"String"}}');
  checkEq(
    (decodedSpec['fields'] as Map<String, Object?>)['id'],
    'String',
    'decodeInlineSpec',
  );
  checkThrows<FormatException>(
    () => decodeInlineSpec('[1,2,3]'),
    'non-object inline spec rejected',
  );

  // YAML chain round-trip idempotence.
  final steps = <MakeStep>[
    const MakeStep(plugin: 'entity', target: 'Widget'),
    const MakeStep(
      plugin: 'repository',
      target: 'Widget',
      spec: {'store': true},
    ),
  ];
  final yaml1 = chainToYaml(steps);
  final parsed = parseChainYaml(yaml1);
  final yaml2 = chainToYaml(parsed);
  checkEq(yaml1, yaml2, 'chain YAML round-trip idempotence');

  // pluginFromStep / defaultSpecFor / synthesizedSpecFor / dependencyTargetFor.
  final defaultEntitySpec = defaultSpecFor(step);
  check(defaultEntitySpec.containsKey('fields'), 'defaultSpecFor fields');
  final synthSpec = synthesizedSpecFor(step);
  check(synthSpec.isNotEmpty, 'synthesizedSpecFor non-empty');
  checkEq(
    dependencyTargetFor(
      providerId: 'entity',
      step: const MakeStep(
        plugin: 'usecase',
        target: 'GetWidget',
        spec: {'outputType': 'Widget'},
      ),
    ),
    'Widget',
    'dependencyTargetFor resolves outputType',
  );
  final plugin = pluginFromStep(step);
  checkEq(plugin.id, 'entity', 'pluginFromStep builds EntityPlugin');

  // Builder factory & MakeRunnerCall seam.
  await withTempDir('zfa_req11_', (dir) async {
    final chainFile = File(p.join(dir.path, 'widget.chain.yaml'))
      ..writeAsStringSync(yaml1);
    File(p.join(dir.path, 'pubspec.yaml')).writeAsStringSync('''
name: make_demo
environment:
  sdk: ^3.14.0
''');
    final builder = makeBuilder(
      BuilderOptions({'chainFile': chainFile.path, 'root': dir.path}),
    );
    check(builder is MakeBuilder, 'makeBuilder returns MakeBuilder');
    check(
      builder.buildExtensions.containsKey('.chain.yaml'),
      'MakeBuilder declares .chain.yaml extension',
    );
    // Keep MakeRunnerCall typedef referenced cleanly.
    const MakeRunnerCall runnerCall = runMake;
    final MakeOutcome outcome = await runnerCall(
      steps: [const MakeStep(plugin: 'entity', target: 'Widget')],
      root: dir.path,
      dryRun: true,
    );
    checkEq(outcome.exitCode, 0, 'dry-run make exits 0');
    check(outcome.operations.isNotEmpty, 'dry-run make planned files');
    final jsonText = makeOutcomeJson(outcome, check: false);
    final decodedOutcome = jsonDecode(jsonText) as Map<String, Object?>;
    checkEq(decodedOutcome['success'], true, 'makeOutcomeJson success');
    check(
      makeFixLine(check: true).contains('emitter'),
      'makeFixLine(check: true) mentions emitter',
    );
    check(
      declaredEntityPayload(
        dir.path,
        'package:make_demo/missing.dart',
        'None',
      ).isEmpty,
      'declaredEntityPayload returns empty for missing entity file',
    );

    // Gate 5 sandbox with empty operations returns ok=false without spawning.
    final CheckOutcome emptyCheck = await runCheckSandbox(
      root: dir.path,
      operations: const [],
    );
    check(!emptyCheck.ok, 'runCheckSandbox fails cleanly on empty ops');
  });
}

/// REQ-12: Boundary hygiene auditor, proof chain & receipt models.
Future<void> verifyReq12BoundaryAndProofChain() async {
  const auditor = BoundaryHygieneAuditor();

  // Clean source yields zero violations.
  const cleanSource = '''
final class Greeter {
  String greet(String name) => 'hi \$name';
}
''';
  final cleanFindings = auditor.auditSource(
    source: cleanSource,
    filePath: 'lib/src/greeter.dart',
  );
  check(cleanFindings.isEmpty, 'clean source has zero violations');

  // Dirty source triggers ZFA010 (hand-written toWire) & ZFA014 (// ignore:).
  const dirtySource = '''
// ignore: unused_local_variable
final class HandWire {
  Map<String, Object?> toWire() => const {};
}
''';
  final dirtyFindings = auditor.auditSource(
    source: dirtySource,
    filePath: 'lib/src/hand_wire.dart',
  );
  final codes = dirtyFindings.map((v) => v.rule).toSet();
  check(codes.contains(BoundaryRule.zorphyWire), 'ZFA010 detected');
  check(codes.contains(BoundaryRule.noLintSuppression), 'ZFA014 detected');
  check(
    dirtyFindings.first.reportLine.contains('--> fix:'),
    'BoundaryViolationReport.reportLine includes fix',
  );
  final diag = dirtyFindings.first.toDiagnostic(strict: true);
  checkEq(diag.severity, ProofSeverity.error, 'ProofSeverity.error');
  check(
    diag.reportLine.contains(diag.code),
    'ProofDiagnosticForms.reportLine includes code',
  );

  // ProofReport summary & ordering.
  final report = ProofReport(
    projectRoot: '/virtual/project',
    strict: true,
    passed: false,
    diagnostics: [diag],
    exitCode: ProofChainRunner.exitBoundary,
  );
  checkEq(report.errorCount, 1, 'ProofReport.errorCount');
  checkEq(report.warningCount, 0, 'ProofReport.warningCount');
  checkEq(report.byCode[diag.code], 1, 'ProofReport.byCode');
  checkEq(report.toJson()['status'], 'FAIL', 'ProofReport.toJson status');

  // ReceiptCheck & ProofReceipt JSON round-trip.
  const receiptCheck = ReceiptCheck(
    artifact: 'lib/src/a.zfa.dart',
    ok: true,
    reason: '',
  );
  check(receiptCheck.ok, 'ReceiptCheck ok');
  final receipt = proofReceiptFromJson({
    'artifact': 'lib/src/a.zfa.dart',
    'sha256': 'abc123',
    'version': packageVersion,
  }, '.zfa/receipts/a.json');
  checkEq(receipt.artifact, 'lib/src/a.zfa.dart', 'proofReceiptFromJson');

  // Battle-test: incomplete receipt JSON does not throw (returns empty fields).
  final emptyReceipt = proofReceiptFromJson(const {}, '.zfa/receipts/bad.json');
  check(
    emptyReceipt.artifact.isEmpty && emptyReceipt.sha256.isEmpty,
    'incomplete receipt yields empty artifact/sha256',
  );

  // Tree audit via BoundaryAuditEntryPoints.auditDirectory & ProofChainRunner.
  await withTempDir('zfa_req12_', (dir) async {
    final libFile = File(p.join(dir.path, 'lib', 'src', 'clean.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(cleanSource);
    check(libFile.existsSync(), 'fixture written');
    final dirDiags = await BoundaryHygieneAuditor(root: dir.path)
        .auditDirectory(Directory(p.join(dir.path, 'lib')));
    check(dirDiags.isEmpty, 'clean dir audit has zero diagnostics');
    final ProofChainResult chainResult = ProofChainRunner(root: dir.path).run();
    check(chainResult.ok, 'clean ProofChainRunner passes');
    checkEq(
      chainResult.exitCode,
      ProofChainRunner.exitClean,
      'ProofChainRunner exitClean',
    );
  });
}

/// REQ-13: Self-host manifest reader, verifier & Layer 3 emitters.
Future<void> verifyReq13SelfHost({
  required void Function(String issueRef, String summary) onWorkaround,
}) async {
  await withTempDir('zfa_req13_', (dir) async {
    final coreDir = Directory(p.join(dir.path, 'fake_core'))
      ..createSync(recursive: true);
    File(p.join(coreDir.path, 'pubspec.yaml')).writeAsStringSync('''
name: zuraffa_core
version: $layerLine
dependencies:
  zorphy_annotation: $packageZorphyAnnotationConstraint
''');
    final barrel = File(p.join(coreDir.path, 'lib', 'zuraffa_core.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
class ZfaContext {}
class Result<T, E> {}
''');

    final manifest = ManifestReader(coreBarrelPath: barrel.path).read();
    check(
      manifest.publicSurface.contains('ZfaContext'),
      'ManifestReader extracted ZfaContext',
    );
    checkEq(manifest.coreVersion, layerLine, 'ManifestReader coreVersion');
    check(manifest.collisions.isEmpty, 'ManifestSymbols zero collisions');
    const cap = CapabilityDescriptor(name: 'session');
    checkEq(cap.adapterClass, 'ZfaSessionAdapter', 'CapabilityDescriptorNames');
    const bridge = WidgetBridgeDescriptor(widgetClass: 'CleanView');
    checkEq(bridge.moduleStem, 'clean_view', 'WidgetBridgeDescriptorNames');

    // Emit both Layer 3 packages deterministically.
    final zuraffaOps1 = const ZuraffaPackageEmitter().emit(manifest);
    final zuraffaOps2 = const ZuraffaPackageEmitter().emit(manifest);
    checkEq(
      zuraffaOps1.map((op) => '${op.path}:${op.content}').join('\n'),
      zuraffaOps2.map((op) => '${op.path}:${op.content}').join('\n'),
      'ZuraffaPackageEmitter determinism',
    );
    final flutterOps1 = const ZuraffaFlutterPackageEmitter().emit(manifest);
    final flutterOps2 = const ZuraffaFlutterPackageEmitter().emit(manifest);
    checkEq(
      flutterOps1.map((op) => '${op.path}:${op.content}').join('\n'),
      flutterOps2.map((op) => '${op.path}:${op.content}').join('\n'),
      'ZuraffaFlutterPackageEmitter determinism',
    );

    // Check emitted zuraffa/pubspec.yaml for duplicate keys.
    // #1961 is closed: ZuraffaPackagePubspecEmitter emits `zuraffa_ci` once.
    // Parse strictly — a duplicate mapping key makes loadYaml throw
    // YamlException — and assert the single expected constraint is present.
    final emittedPubspec = zuraffaOps1
        .firstWhere((op) => op.path == 'pubspec.yaml')
        .content!;
    final parsed = loadYaml(emittedPubspec) as Map;
    final devDependencies = parsed['dev_dependencies'] as Map;
    final zuraffaCi = devDependencies['zuraffa_ci'];
    check(
      zuraffaCi != null,
      'emitted pubspec declares dev_dependencies[zuraffa_ci]',
    );
    checkEq(
      zuraffaCi as String,
      '^1.5.16',
      'emitted pubspec zuraffa_ci constraint',
    );

    // Write both emitted trees and verify with SelfHostVerifier (pass + drift).
    final zDir = Directory(p.join(dir.path, 'zuraffa'));
    final zfDir = Directory(p.join(dir.path, 'zuraffa_flutter'));
    for (final op in zuraffaOps1) {
      File(p.join(zDir.path, op.path))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(op.content!);
    }
    for (final op in flutterOps1) {
      File(p.join(zfDir.path, op.path))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(op.content!);
    }
    // Issue 2079 companion: the E2E drivers live in the dev-only
    // zuraffa_flutter_testing package, emitted beside the facade. Materialize
    // it before SelfHostVerifier runs, or the verifier reports the whole
    // companion package as drift (#2596).
    for (final op in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(
      manifest,
    )) {
      File(p.join(zfDir.path, 'zuraffa_flutter_testing', op.path))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(op.content!);
    }
    const verifier = SelfHostVerifier();
    final VerifyResult okResult = await verifier.verify(
      manifest: manifest,
      zuraffaDir: zDir.path,
      zuraffaFlutterDir: zfDir.path,
    );
    check(
      okResult.ok && okResult.outcome == VerifyOutcome.ok,
      'SelfHostVerifier passes on matching emission',
    );

    // Mutate one byte and confirm drift is detected.
    final mutated = File(p.join(zDir.path, 'lib', 'src', 'version.dart'));
    mutated.writeAsStringSync('${mutated.readAsStringSync()}\n');
    final driftResult = await verifier.verify(
      manifest: manifest,
      zuraffaDir: zDir.path,
      zuraffaFlutterDir: zfDir.path,
    );
    check(
      !driftResult.ok && driftResult.outcome == VerifyOutcome.drift,
      'SelfHostVerifier detects single-byte drift',
    );
  });
}

/// REQ-14: MCP server & VM-service X-Ray bridge.
Future<void> verifyReq14McpAndXray() async {
  // Pure X-Ray helpers.
  checkEq(
    xrayWebSocketUri(Uri.parse('http://127.0.0.1:8181/abc=/')).toString(),
    'ws://127.0.0.1:8181/abc=/ws',
    'xrayWebSocketUri upgrades http',
  );
  checkThrows<FormatException>(
    () => xrayWebSocketUri(Uri.parse('unix:///tmp/sock')),
    'xrayWebSocketUri rejects unsupported scheme',
  );
  final candidates = xrayLibraryCandidates([
    vm.LibraryRef(id: 'libraries/1', uri: 'package:demo/zfa_xray.dart'),
    vm.LibraryRef(id: null, uri: 'package:demo/missing_id.dart'),
  ]);
  checkEq(candidates.length, 1, 'xrayLibraryCandidates drops null-id refs');
  final strRef = vm.InstanceRef(
    id: 'objects/1',
    kind: vm.InstanceKind.kString,
    valueAsString: '{"ok":true}',
  );
  checkEq(xrayStringOf(strRef), '{"ok":true}', 'xrayStringOf');
  final errRef = vm.ErrorRef(
    id: 'err/1',
    kind: 'LanguageError',
    message: 'bad',
  );
  check(
    xrayEvaluateFailure(errRef).contains('bad'),
    'xrayEvaluateFailure formats ErrorRef',
  );
  checkEq(
    xrayDartUriFromArgs(['--vm-service=http://127.0.0.1:9000/']),
    'http://127.0.0.1:9000/',
    'xrayDartUriFromArgs parses flag',
  );
  checkEq(
    xrayDartUriFromArgs(const [], env: {'VM_SERVICE_URL': 'ws://127.0.0.1/ws'}),
    'ws://127.0.0.1/ws',
    'xrayDartUriFromArgs reads env',
  );
  // Lazy VmServiceXrayConnection does not open a socket on construction.
  final lazy = VmServiceXrayConnection(dartUri: 'http://127.0.0.1:1/tok=/');
  await lazy.close();

  // Constants & query/intent bridge over fake XrayVmConnection.
  check(kXrayFilterOps.contains('eq'), 'kXrayFilterOps includes eq');
  final fakeConn = _FakeXrayConnection(
    const [
      XrayVmLibrary(
        id: 'libraries/1',
        uri: 'package:demo/$kXraySeamLibrarySuffix',
      ),
    ],
    {
      kXrayQueryStoreProbe: jsonEncode({
        'store': 'Product',
        'total': 1,
        'records': [
          {
            'key': 'p1',
            'value': {'id': 'p1', 'price': 42},
          },
        ],
      }),
      kXrayDispatchIntentProbe: jsonEncode({
        'intent': 'AddToCart',
        'accepted': true,
        'data': {'count': 1},
      }),
    },
  );
  final bridge = XrayVmBridge(connection: fakeConn);
  final query = XrayStoreQuery(
    store: 'Product',
    where: const [
      {'field': '/price', 'op': 'lt', 'value': 100},
    ],
    limit: 10,
  );
  final XrayStoreQueryResult result = await bridge.queryStore(query);
  checkEq(result.total, 1, 'XrayStoreQueryResult total');
  checkEq(result.records.single.key, 'p1', 'XrayStoreRecord key');
  final XrayIntentOutcome outcome = await bridge.dispatchIntent(
    intent: 'AddToCart',
    arguments: const {'productId': 'p1'},
  );
  check(outcome.accepted, 'XrayIntentOutcome accepted');
  checkEq(outcome.toToolJson()['intent'], 'AddToCart', 'XrayIntentOutcomeJson');
  await bridge.close();
  check(fakeConn.closed, 'XrayVmBridge.close closes connection');

  // ZfaMcpServer protocol constants & in-memory JSON-RPC round-trip.
  check(
    kZfaMcpSupportedProtocolVersions.contains(kZfaMcpProtocolVersion),
    'kZfaMcpProtocolVersion in supported set',
  );
  final server = ZfaMcpServer(xray: bridge);
  final initReply = await server.handle({
    'jsonrpc': '2.0',
    'id': 1,
    'method': 'initialize',
    'params': {'protocolVersion': kZfaMcpProtocolVersion},
  });
  check(
    initReply != null && jsonEncode(initReply).contains(kZfaMcpProtocolVersion),
    'MCP init',
  );
  final listReply = await server.handle({
    'jsonrpc': '2.0',
    'id': 2,
    'method': 'tools/list',
  });
  check(
    listReply != null && jsonEncode(listReply).contains('zuraffa_catalog'),
    'MCP tools/list includes zuraffa_catalog',
  );
}

/// REQ-15: Mutation pairing helpers.
Future<void> verifyReq15MutationPairing() async {
  checkEq(
    normalizeSeparators(r'lib\src\foo\bar.dart'),
    'lib/src/foo/bar.dart',
    'normalizeSeparators converts backslashes',
  );
  check(isGeneratedPart('lib/src/foo.zorphy.dart'), 'zorphy part detected');
  check(isGeneratedPart('lib/src/foo.zfa.dart'), 'zfa part detected');
  check(isGeneratedPart('lib/src/foo.g.dart'), 'g part detected');
  check(!isGeneratedPart('lib/src/foo.dart'), 'hand-written source not part');
  checkEq(
    pairedTestPath('lib/src/foo.zorphy.dart'),
    null,
    'generated part has no paired test path',
  );
  checkEq(
    pairedTestPath('lib/src/nested/foo.dart'),
    'test/nested/foo_test.dart',
    'nested relative path preserves directory prefix',
  );

  await withTempDir('zfa_req15_', (dir) async {
    File(p.join(dir.path, 'lib', 'src', 'paired.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('int a = 1;');
    File(p.join(dir.path, 'test', 'paired_test.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('void main() {}');
    File(p.join(dir.path, 'lib', 'src', 'unpaired.dart'))
        .writeAsStringSync('int b = 2;');
    File(p.join(dir.path, 'lib', 'src', 'gen.zorphy.dart'))
        .writeAsStringSync('// gen');
    final unpaired = findUnpairedSources(dir.path, const ['lib/src']);
    checkEq(
      unpaired.join(','),
      'lib/src/unpaired.dart',
      'findUnpairedSources flags only unpaired hand-written source',
    );
  });
}
