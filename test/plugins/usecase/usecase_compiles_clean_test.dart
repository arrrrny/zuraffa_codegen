import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/make_command.dart';
import 'package:zuraffa_codegen/src/proof/app_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

import '../../core/builder/factories/locked_zorphy_annotation.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the use-case emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#349).
///
/// The per-plugin suite asserts strings and `parseString(...).errors.isEmpty`
/// — syntax, never semantics. That is exactly how `zfa make usecase` shipped a
/// file naming `RefreshListingIntent`, `FetchedDocument`, `ParsedDocument`,
/// `RefreshReceipt` and `ScrapePhaseService` while importing none of them: the
/// fixture tree resolved them by accident, and no consumer package could
/// compile the output.
///
/// This gate is the falsifiable version: it builds a real consumer package
/// declaring one intent, two phase wire types, one receipt and one service
/// interface, runs the real `zfa make usecase --spec <file>` CLI against it,
/// and requires `dart analyze --fatal-infos` to accept the emitted file
/// unchanged. It also pins the import set: one import per declaring library,
/// no duplicates (an unused one fails the analyze).
void main() {
  test(
    'zfa make usecase emits a file dart analyze --fatal-infos accepts',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json — '
          'the compiles-clean gate needs the resolved kernel dependency',
        );
        return;
      }

      final app = _consumerPackage(coreRoot);
      _pubGet(app);
      _write(
        app,
        'spec.refresh.json',
        const JsonEncoder.withIndent('  ').convert(_refreshListingSpec),
      );

      final make = await _runMake(app, const ['--spec', 'spec.refresh.json']);
      expect(
        make.exit,
        0,
        reason:
            'zfa make usecase:RefreshListing failed:\n'
            '${make.stdout}\n${make.stderr}',
      );

      final emitted = File(
        p.join(app.path, 'lib/src/domain/usecases/refresh_listing.dart'),
      ).readAsStringSync();

      final imports = RegExp(
        r"^import '([^']+)';$",
        multiLine: true,
      ).allMatches(emitted).map((match) => match.group(1)!).toList();
      expect(
        imports.toSet(),
        hasLength(imports.length),
        reason: 'a URI is imported twice:\n$emitted',
      );
      expect(
        imports.where((uri) => uri.startsWith('package:refresh_app/')).toSet(),
        {
          'package:refresh_app/src/domain/intents/refresh_listing_intent.dart',
          'package:refresh_app/src/domain/models/fetched_document.dart',
          'package:refresh_app/src/domain/models/parsed_document.dart',
          'package:refresh_app/src/domain/models/refresh_receipt.dart',
          'package:refresh_app/src/domain/services/scrape_phase_service.dart',
        },
        reason: 'every named type is imported from its declaring library',
      );

      // The paired scaffold is generated too, and it is analyzed with the app:
      // it pins the durable archetype at compile time.
      final scaffold = File(
        p.join(app.path, 'test/domain/usecases/refresh_listing_test.dart'),
      ).readAsStringSync();
      expect(
        scaffold,
        contains(
          'List<ZfaDurableUseCase<RefreshListingIntent, RefreshReceipt>>',
        ),
      );

      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: app.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'the emitted use case does not compile unchanged:\n'
            '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  test('a multi-phase chain imports its intermediate output type', () async {
    // zuraffa_codegen#1343: `final <IntermediateType> step0;` interpolated
    // the type as raw text, so its import was never emitted and the generated
    // consumer file failed with `Undefined class`.
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final app = _consumerPackage(coreRoot, only: const []);
    _pubGet(app);
    _write(
      app,
      'lib/src/domain/intents/scan_barcode_intent.dart',
      "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
          '\n'
          '/// The command the generated use case is driven by.\n'
          'final class ScanBarcodeIntent\n'
          '    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {\n'
          '  const ScanBarcodeIntent({required this.raw});\n'
          '\n'
          '  final String raw;\n'
          '\n'
          '  @override\n'
          '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
          "      <String, Object?>{'raw': raw};\n"
          '\n'
          '  @override\n'
          '  String intentDigest() =>\n'
          "      ZorphyIntentDigest.compute('ScanBarcodeIntent', toWire());\n"
          '\n'
          '  static ZorphyBoundaryResult<ScanBarcodeIntent> fromWire(\n'
          '    Map<String, Object?> wire, {\n'
          '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
          '  }) => BoundaryOk(ScanBarcodeIntent(raw: \'\${wire[\'raw\']}\'));\n'
          '}\n',
    );
    for (final type in const ['Barcode', 'ScanResult']) {
      _write(
        app,
        'lib/src/domain/models/${_snake(type)}.dart',
        '/// A phase value declared in its own library.\n'
            'final class $type {\n'
            '  const $type({required this.body});\n'
            '\n'
            '  final String body;\n'
            '}\n',
      );
    }
    _write(
      app,
      'lib/src/domain/services/scanner_port.dart',
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
          '\n'
          "import '../models/barcode.dart';\n"
          "import '../models/scan_result.dart';\n"
          '\n'
          '/// The engine capability the generated phases delegate to.\n'
          'abstract interface class ScannerPort {\n'
          '  Future<Result<Barcode, AppFailure>> scan(\n'
          '    String raw, {\n'
          '    required String requestId,\n'
          '    required ZfaContext context,\n'
          '  });\n'
          '\n'
          '  Future<Result<ScanResult, AppFailure>> persist(\n'
          '    Barcode input, {\n'
          '    required String requestId,\n'
          '    required ZfaContext context,\n'
          '  });\n'
          '}\n',
    );
    _write(
      app,
      'spec.scan.json',
      const JsonEncoder.withIndent('  ').convert(_scanBarcodeSpec),
    );
    final make = await _runMake(app, const [
      '--spec',
      'spec.scan.json',
    ], target: 'ScanBarcode');
    expect(
      make.exit,
      0,
      reason:
          'zfa make usecase:ScanBarcode failed:\n'
          '${make.stdout}\n${make.stderr}',
    );

    final emitted = File(
      p.join(app.path, 'lib/src/domain/usecases/scan_barcode.dart'),
    ).readAsStringSync();
    expect(
      emitted,
      contains("import 'package:refresh_app/src/domain/models/barcode.dart';"),
      reason:
          'the intermediate step type must be imported into the library:\n'
          '$emitted',
    );
    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted chain does not compile unchanged:\n'
          '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test(
    'a durable use case compiles against the generated repository',
    () async {
      // zuraffa_codegen#504: the phase call convention and the repository
      // method shapes disagreed, so a durable use case emitted against a
      // `zfa make repository:<Entity>` contract could not compile.
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json',
        );
        return;
      }

      final app = _consumerPackage(coreRoot, only: const []);
      _pubGet(app);
      _writeClaimTaskTypes(app);

      final repository = await _runCli(app, const [
        'repository:PoolTask',
        '--only',
      ]);
      expect(
        repository.exit,
        0,
        reason:
            'zfa make repository:PoolTask failed:\n'
            '${repository.stdout}\n${repository.stderr}',
      );

      _write(
        app,
        'spec.claim.json',
        const JsonEncoder.withIndent('  ').convert(_claimTaskSpec),
      );
      final make = await _runMake(app, const [
        '--spec',
        'spec.claim.json',
      ], target: 'ClaimTask');
      expect(
        make.exit,
        0,
        reason:
            'zfa make usecase:ClaimTask failed:\n'
            '${make.stdout}\n${make.stderr}',
      );

      final emitted = File(
        p.join(app.path, 'lib/src/domain/usecases/claim_task.dart'),
      ).readAsStringSync();
      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: app.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'the emitted durable use case does not compile against the '
            'generated repository:\n'
            '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  test('zfa make usecase emits a compiling ephemeral archetype', () async {
    // zuraffa_codegen#486: the ephemeral shape is emitted again, so it is
    // proven against the real kernel exactly like the durable one.
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final app = _consumerPackage(
      coreRoot,
      only: const [
        'NavigateUrlIntent',
        'BrowserTabDocument',
        'BrowserEngineDriver',
      ],
    );
    _pubGet(app);
    _write(
      app,
      'spec.navigate.json',
      const JsonEncoder.withIndent('  ').convert(_navigateUrlSpec),
    );

    final make = await _runMake(app, const [
      '--spec',
      'spec.navigate.json',
    ], target: 'NavigateUrl');
    expect(
      make.exit,
      0,
      reason:
          'zfa make usecase:NavigateUrl failed:\n'
          '${make.stdout}\n${make.stderr}',
    );

    final emitted = File(
      p.join(app.path, 'lib/src/domain/usecases/navigate_url.dart'),
    ).readAsStringSync();
    expect(
      emitted,
      contains('extends ZfaUseCase<NavigateUrlIntent, BrowserTabDocument>'),
    );
    expect(emitted, isNot(contains('ZfaDurableUseCase')));
    expect(emitted, contains('Future<BrowserTabDocument> execute('));

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted ephemeral use case does not compile unchanged:\n'
          '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test(
    'zfa make usecase emits a compiling wired ephemeral archetype',
    () async {
      // zuraffa_codegen#574: a declared phase must wire the ephemeral execute
      // body to the port, and the result must compile against the real kernel.
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json',
        );
        return;
      }
      final app = _consumerPackage(
        coreRoot,
        only: const [
          'NavigateUrlIntent',
          'BrowserTabDocument',
          'BrowserEngineDriver',
          'NavigationAuditService',
        ],
      );
      _pubGet(app);
      _write(
        app,
        'spec.navigate_wired.json',
        const JsonEncoder.withIndent('  ').convert(_navigateUrlWiredSpec),
      );

      final make = await _runMake(app, const [
        '--spec',
        'spec.navigate_wired.json',
      ], target: 'NavigateUrl');
      expect(
        make.exit,
        0,
        reason:
            'zfa make usecase:NavigateUrl failed:\n'
            '${make.stdout}\n${make.stderr}',
      );

      final emitted = File(
        p.join(app.path, 'lib/src/domain/usecases/navigate_url.dart'),
      ).readAsStringSync();
      expect(emitted, contains('_browserEngineDriver.navigate('));
      expect(emitted, isNot(contains('UnimplementedError')));

      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: app.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'the wired ephemeral use case does not compile unchanged:\n'
            '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  test('a body-extension use case compiles against the real kernel', () async {
    // zuraffa_codegen#1249: the extension point delegates to the consumer-owned
    // part, and the generator-owned library still injects the dependency, so
    // the emitted body must touch it: an unread private field is an
    // `unused_field` warning and `dart analyze --fatal-infos` fails on it.
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final app = _consumerPackage(
      coreRoot,
      only: const [
        'NavigateUrlIntent',
        'BrowserTabDocument',
        'BrowserEngineDriver',
      ],
    );
    _pubGet(app);
    _write(
      app,
      'spec.navigate_body.json',
      const JsonEncoder.withIndent('  ').convert(_navigateUrlBodySpec),
    );

    final make = await _runMake(app, const [
      '--spec',
      'spec.navigate_body.json',
    ], target: 'NavigateUrl');
    expect(
      make.exit,
      0,
      reason:
          'zfa make usecase:NavigateUrl failed:\n'
          '${make.stdout}\n${make.stderr}',
    );

    final emitted = File(
      p.join(app.path, 'lib/src/domain/usecases/navigate_url.dart'),
    ).readAsStringSync();
    expect(emitted, contains('return navigateUrlBody(this, intent, ctx);'));
    expect(emitted, contains('final _ = _browserEngineDriver;'));

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted body-extension use case does not compile unchanged:\n'
          '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('zfa make usecase --check accepts the planned slice', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final app = _consumerPackage(coreRoot);
    _pubGet(app);
    _write(
      app,
      'spec.refresh.json',
      const JsonEncoder.withIndent('  ').convert(_refreshListingSpec),
    );

    final make = await _runMake(app, const [
      '--spec',
      'spec.refresh.json',
      '--check',
    ]);
    expect(make.exit, 0, reason: '${make.stdout}\n${make.stderr}');
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('an unresolvable spec type exits non-zero and writes no file', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }

    final app = _consumerPackage(
      coreRoot,
      // Declared on purpose: the intent resolves, the phase's output does not.
      only: const ['RefreshListingIntent'],
    );
    _pubGet(app);
    _write(
      app,
      'spec.refresh.json',
      const JsonEncoder.withIndent('  ').convert(_refreshListingSpec),
    );

    final make = await _runMake(app, const ['--spec', 'spec.refresh.json']);

    expect(make.exit, isNot(0));
    expect(make.stderr, contains('FetchedDocument'));
    expect(make.stderr, contains('--> fix:'));
    expect(
      File(p.join(app.path, 'lib/src/domain/usecases/refresh_listing.dart'))
          .existsSync(),
      isFalse,
      reason: 'a spec that cannot resolve must write no file',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test(
    'a pooled streaming use case compiles against the real kernel',
    () async {
      // zuraffa_codegen#1167: ZfaPool + StreamBackpressurePolicy + a child
      // context per item, proven against the real kernel.
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json',
        );
        return;
      }
      final app = _consumerPackage(coreRoot);
      _pubGet(app);
      _writeStreamingTypes(app);
      _write(
        app,
        'spec.streaming.json',
        const JsonEncoder.withIndent('  ').convert(_compareOffersSpec),
      );

      final make = await _runMake(app, const [
        '--spec',
        'spec.streaming.json',
      ], target: 'CompareOffers');
      expect(
        make.exit,
        0,
        reason:
            'zfa make usecase:CompareOffers failed:\n'
            '${make.stdout}\n${make.stderr}',
      );

      final emitted = File(
        p.join(app.path, 'lib/src/domain/usecases/compare_offers.dart'),
      ).readAsStringSync();
      expect(
        emitted,
        contains(
          'extends ZfaStreamUseCase<CompareOffersIntent, OfferComparison>',
        ),
      );
      expect(emitted, contains('ZfaPool(2)'));

      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
      ], workingDirectory: app.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'the emitted streaming use case does not compile unchanged:\n'
            '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
      );
      _expectProofClean(app);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  test('a store-freshness use case compiles against the real kernel', () async {
    // zuraffa_codegen#1167: ZfaStore short-circuit + patch commit.
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final app = _consumerPackage(coreRoot);
    _pubGet(app);
    _writeFreshnessTypes(app);
    _write(
      app,
      'spec.freshness.json',
      const JsonEncoder.withIndent('  ').convert(_hydratePriceSpec),
    );

    final make = await _runMake(app, const [
      '--spec',
      'spec.freshness.json',
    ], target: 'HydratePrice');
    expect(
      make.exit,
      0,
      reason:
          'zfa make usecase:HydratePrice failed:\n'
          '${make.stdout}\n${make.stderr}',
    );

    final emitted = File(
      p.join(app.path, 'lib/src/domain/usecases/hydrate_price.dart'),
    ).readAsStringSync();
    expect(emitted, contains('_zfaStore.read<Price>('));

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted store-freshness use case does not compile unchanged:\n'
          '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
    );
    _expectProofClean(app);
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('a WAL + idempotency guarded use case compiles', () async {
    // zuraffa_codegen#1167: the pre-call journal and the exactly-once barrier
    // around a checkpointed phase.
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final app = _consumerPackage(coreRoot, only: const []);
    _pubGet(app);
    _writeClaimTaskTypes(app);

    final repository = await _runCli(app, const [
      'repository:PoolTask',
      '--only',
    ]);
    expect(
      repository.exit,
      0,
      reason:
          'zfa make repository:PoolTask failed:\n'
          '${repository.stdout}\n${repository.stderr}',
    );
    _write(
      app,
      'spec.guard.json',
      const JsonEncoder.withIndent('  ').convert(_claimTaskGuardedSpec),
    );

    final make = await _runMake(app, const [
      '--spec',
      'spec.guard.json',
    ], target: 'ClaimTask');
    expect(
      make.exit,
      0,
      reason:
          'zfa make usecase:ClaimTask failed:\n'
          '${make.stdout}\n${make.stderr}',
    );

    final emitted = File(
      p.join(app.path, 'lib/src/domain/usecases/claim_task.dart'),
    ).readAsStringSync();
    expect(emitted, contains('_zfaWalJournal.appendWire('));
    expect(emitted, contains('_zfaIdempotencyStore.executeOnce<PoolTask>('));
    expect(emitted, contains('_zfaWalJournal.markCommitted(journal.recordId)'));

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted guarded use case does not compile unchanged:\n'
          '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n$emitted',
    );
    _expectProofClean(app);
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('the four Day-Zero shell shapes compile against the real kernel', () async {
    // zuraffa_codegen#1326: the four consumer shapes #1323 could not express.
    // Each one is generated as a spec, the consumer-owned body part is written
    // BEFORE the make (exactly as a real consumer has it), and the whole
    // package must pass `dart analyze --fatal-infos`: the shell's declared
    // surface, the instance-aware delegate and the consumer body all have to
    // agree.
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final app = _consumerPackage(coreRoot, only: const []);
    _pubGet(app);
    _writeShellShapeTypes(app);
    _writeShellShapeBodies(app);

    for (final entry in _shellShapeSpecs.entries) {
      _write(
        app,
        'spec.${entry.key}.json',
        const JsonEncoder.withIndent('  ').convert(entry.value),
      );
      final make = await _runMake(app, [
        '--spec',
        'spec.${entry.key}.json',
      ], target: entry.key);
      expect(
        make.exit,
        0,
        reason:
            'zfa make usecase:${entry.key} failed:\n'
            '${make.stdout}\n${make.stderr}',
      );
    }

    final emitted = {
      for (final stem in const [
        'hydrate_price',
        'record_scan_telemetry',
        'compare_offers',
        'verify_receipt',
      ])
        stem: File(p.join(app.path, 'lib/src/domain/usecases/$stem.dart'))
            .readAsStringSync(),
    };
    // The shell hands the part its instance, so the body reaches the fields.
    expect(emitted['hydrate_price'], contains('hydratePriceBody(this,'));
    expect(emitted['hydrate_price'], contains('final _ = _store;'));
    // The background archetype and a function-typed dependency.
    expect(
      emitted['record_scan_telemetry'],
      contains('extends ZfaBackgroundUseCase<RecordScanTelemetryIntent, void>'),
    );
    expect(
      emitted['record_scan_telemetry'],
      contains('final void Function(RecordScanTelemetryIntent) _sink;'),
    );
    // The consumer surface the shell declares.
    expect(
      emitted['compare_offers'],
      contains("part 'compare_offers.zorphy.dart';"),
    );
    expect(
      emitted['compare_offers'],
      contains('this.maxConcurrentRetailers = 2'),
    );
    expect(
      emitted['compare_offers'],
      contains('static const int backpressureCapacity = 4;'),
    );
    // A plain class with its own entry signature.
    expect(emitted['verify_receipt'], isNot(contains('extends ')));
    expect(emitted['verify_receipt'], contains('call('));

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'a shell shape does not compile unchanged:\n'
          '${analyze.stdout}\n${analyze.stderr}\n--- emitted ---\n'
          '${emitted.entries.map((entry) => '== ${entry.key} ==\n${entry.value}').join('\n')}',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

/// The four shell-shape specs, keyed by their target name.
const Map<String, Map<String, Object?>> _shellShapeSpecs = {
  'HydratePrice': {
    'name': 'HydratePrice',
    'dependencies': [],
    'kind': 'use',
    'intentType': 'HydratePriceIntent',
    'outputType': 'Offer',
    'bodyExtension': true,
    'shell': {
      'fields': [
        {
          'name': '_store',
          'type': 'ShoppingStore',
          'parameter': 'requiredNamed',
        },
        {
          'name': '_repair',
          'type': 'PriceRepairPort',
          'parameter': 'requiredNamed',
        },
      ],
    },
  },
  'RecordScanTelemetry': {
    'name': 'RecordScanTelemetry',
    'dependencies': [],
    'kind': 'background',
    'intentType': 'RecordScanTelemetryIntent',
    'outputType': 'void',
    'bodyExtension': true,
    'shell': {
      'fields': [
        {
          'name': '_sink',
          'type': 'void Function(RecordScanTelemetryIntent event)',
          'parameter': 'requiredNamed',
        },
      ],
    },
  },
  'CompareOffers': {
    'name': 'CompareOffers',
    'dependencies': [],
    'kind': 'watch',
    'intentType': 'CompareOffersIntent',
    'outputType': 'OfferQuote',
    'bodyExtension': true,
    'shell': {
      'parts': ['compare_offers.zorphy.dart'],
      'fields': [
        {
          'name': 'maxConcurrentRetailers',
          'type': 'int',
          'parameter': 'optionalNamed',
          'default': '2',
        },
        {
          'name': 'backpressureCapacity',
          'type': 'int',
          'static': true,
          'const': true,
          'value': '4',
        },
      ],
    },
  },
  'VerifyReceipt': {
    'name': 'VerifyReceipt',
    'dependencies': [],
    'kind': 'plain',
    'intentType': 'VerifyReceiptIntent',
    'outputType': 'VerifiedReceipt',
    'bodyExtension': true,
    'shell': {
      'typeImports': {
        'ZfaWalJournal': 'package:zuraffa_core/zuraffa_core.dart',
        'ZfaIdempotencyStore': 'package:zuraffa_core/zuraffa_core.dart',
        'ZfaReplayPolicy': 'package:zuraffa_core/zuraffa_core.dart',
        'Result': 'package:zuraffa_core/zuraffa_core.dart',
        'AppFailure': 'package:zuraffa_core/zuraffa_core.dart',
        'ZfaContext': 'package:zuraffa_core/zuraffa_core.dart',
      },
      'fields': [
        {
          'name': 'journal',
          'type': 'ZfaWalJournal',
          'parameter': 'requiredNamed',
        },
        {
          'name': 'idempotency',
          'type': 'ZfaIdempotencyStore',
          'parameter': 'requiredNamed',
        },
        {
          'name': 'verifier',
          'type': 'ReceiptPort',
          'parameter': 'requiredNamed',
        },
        {
          'name': 'replayPolicy',
          'type': 'ZfaReplayPolicy',
          'parameter': 'optionalNamed',
          'default': 'ZfaReplayPolicy.unsafe',
        },
        {
          'name': 'replaySafe',
          'type': 'bool',
          'parameter': 'optionalNamed',
          'default': 'false',
        },
      ],
      'entry': {
        'name': 'call',
        'returnType': 'Future<Result<VerifiedReceipt, AppFailure>>',
        'parameters': [
          {
            'name': 'receiptId',
            'type': 'String',
            'named': true,
            'required': true,
          },
          {
            'name': 'context',
            'type': 'ZfaContext',
            'named': true,
            'required': true,
          },
        ],
      },
    },
  },
};

/// Every type the four shell-shape specs name, declared in one library.
void _writeShellShapeTypes(Directory app) {
  _write(
    app,
    'lib/src/domain/shapes.dart',
    "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        "import 'package:zuraffa_core/zuraffa_core.dart';\n"
        '\n'
        '/// The intent the hydrate shell is driven by.\n'
        'final class HydratePriceIntent implements ZorphyIntentBase {\n'
        '  const HydratePriceIntent({required this.sku});\n'
        '\n'
        '  final String sku;\n'
        '}\n'
        '\n'
        '/// The value HydratePrice answers.\n'
        'final class Offer {\n'
        '  const Offer({required this.priceMinor});\n'
        '\n'
        '  final int priceMinor;\n'
        '}\n'
        '\n'
        '/// The store the hydrate shell injects under a private field name.\n'
        'final class ShoppingStore {\n'
        '  Offer? read() => null;\n'
        '}\n'
        '\n'
        '/// The repair capability the hydrate shell injects.\n'
        'abstract interface class PriceRepairPort {\n'
        '  Future<Offer> repair(Offer offer);\n'
        '}\n'
        '\n'
        '/// The intent the telemetry shell is driven by.\n'
        'final class RecordScanTelemetryIntent implements ZorphyIntentBase {\n'
        '  const RecordScanTelemetryIntent();\n'
        '}\n'
        '\n'
        '/// The intent the compare shell is driven by.\n'
        'final class CompareOffersIntent implements ZorphyIntentBase {\n'
        '  const CompareOffersIntent();\n'
        '}\n'
        '\n'
        '/// The stream item CompareOffers emits.\n'
        'final class OfferQuote {\n'
        '  const OfferQuote();\n'
        '}\n'
        '\n'
        '/// The intent the plain shell names.\n'
        'final class VerifyReceiptIntent implements ZorphyIntentBase {\n'
        '  const VerifyReceiptIntent();\n'
        '}\n'
        '\n'
        '/// The value the plain shell answers.\n'
        'final class VerifiedReceipt {\n'
        '  const VerifiedReceipt({required this.receiptId});\n'
        '\n'
        '  final String receiptId;\n'
        '}\n'
        '\n'
        '/// The remote verifier the plain shell injects.\n'
        'abstract interface class ReceiptPort {\n'
        '  Future<Result<VerifiedReceipt, AppFailure>> verify({\n'
        '    required String receiptId,\n'
        '    required ZfaContext context,\n'
        '  });\n'
        '}\n',
  );
}

/// The consumer-owned body parts, written before the make runs: the generator
/// creates them only when absent and never rewrites them.
void _writeShellShapeBodies(Directory app) {
  _write(
    app,
    'lib/src/domain/usecases/hydrate_price.body.dart',
    "part of 'hydrate_price.dart';\n"
        '\n'
        '/// The consumer-owned body: it reaches the shell\'s private fields\n'
        '/// through the instance it is handed.\n'
        'Future<Offer> hydratePriceBody(\n'
        '  HydratePriceUseCase useCase,\n'
        '  HydratePriceIntent intent,\n'
        '  ZfaContext ctx,\n'
        ') async {\n'
        '  final observed = useCase._store.read();\n'
        '  if (observed == null) {\n'
        "    throw AppFailure.notFound(message: 'no offer for \${intent.sku}');\n"
        '  }\n'
        '  return useCase._repair.repair(observed);\n'
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/usecases/record_scan_telemetry.body.dart',
    "part of 'record_scan_telemetry.dart';\n"
        '\n'
        '/// The consumer-owned body: the function-typed sink is a shell field.\n'
        'Future<void> recordScanTelemetryBody(\n'
        '  RecordScanTelemetryUseCase useCase,\n'
        '  RecordScanTelemetryIntent intent,\n'
        '  ZfaContext ctx,\n'
        ') async {\n'
        '  ctx.throwIfCancelled();\n'
        '  useCase._sink(intent);\n'
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/usecases/compare_offers.body.dart',
    "part of 'compare_offers.dart';\n"
        '\n'
        '/// The consumer-owned body of the stream.\n'
        'Stream<OfferQuote> compareOffersBody(\n'
        '  CompareOffersUseCase useCase,\n'
        '  CompareOffersIntent intent,\n'
        '  ZfaContext ctx,\n'
        ') async* {\n'
        '  yield const OfferQuote();\n'
        '}\n'
        '\n'
        '/// The consumer surface the shell cannot own as a member: an\n'
        '/// extension reads the instance and its static capacity.\n'
        'extension CompareOffersEntry on CompareOffersUseCase {\n'
        '  int get capacity => CompareOffersUseCase.backpressureCapacity;\n'
        '\n'
        '  Stream<OfferQuote> compare(CompareOffersIntent intent, ZfaContext ctx) =>\n'
        '      call(intent, ctx);\n'
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/usecases/compare_offers.zorphy.dart',
    "part of 'compare_offers.dart';\n",
  );
  _write(
    app,
    'lib/src/domain/usecases/verify_receipt.body.dart',
    "part of 'verify_receipt.dart';\n"
        '\n'
        '/// The consumer-owned entry body: it reads the shell fields and keeps\n'
        '/// the consumer\'s own call signature.\n'
        'Future<Result<VerifiedReceipt, AppFailure>> verifyReceiptBody(\n'
        '  VerifyReceiptUseCase useCase, {\n'
        '  required String receiptId,\n'
        '  required ZfaContext context,\n'
        '}) async {\n'
        '  await useCase.journal.readUncommitted();\n'
        '  final verified = await useCase.verifier.verify(\n'
        '    receiptId: receiptId,\n'
        '    context: context,\n'
        '  );\n'
        '  if (verified.isErr && !useCase.replaySafe) {\n'
        '    return verified;\n'
        '  }\n'
        '  return verified;\n'
        '}\n',
  );
}

/// The spec the gate runs: one intent, two phase wire types, one receipt and
/// one injected service interface.
const Map<String, Object?> _refreshListingSpec = {
  'name': 'RefreshListing',
  'intentType': 'RefreshListingIntent',
  'outputType': 'RefreshReceipt',
  'dependencies': ['ScrapePhaseService'],
  'identityFields': ['id'],
  'phases': [
    {
      'name': 'fetch',
      'inputType': 'RefreshListingIntent',
      'outputType': 'FetchedDocument',
      'serviceField': '_scraper',
      'executeMethod': 'fetch',
    },
    {
      'name': 'parse',
      'inputType': 'FetchedDocument',
      'outputType': 'ParsedDocument',
      'serviceField': '_scraper',
      'executeMethod': 'parse',
    },
  ],
};

/// The ephemeral spec the gate runs: exactly the shape issue #486 asked for.
const Map<String, Object?> _navigateUrlSpec = {
  'name': 'NavigateUrl',
  'intentType': 'NavigateUrlIntent',
  'outputType': 'BrowserTabDocument',
  'kind': 'use',
  'dependencies': ['BrowserEngineDriver'],
};

/// The ephemeral spec issue #574 reproduces: a declared phase wires the body.
///
/// Two dependencies prove the untouched one is read (no `unused_field`) on top
/// of the wired call (zuraffa_codegen#576).
const Map<String, Object?> _navigateUrlWiredSpec = {
  'name': 'NavigateUrl',
  'intentType': 'NavigateUrlIntent',
  'outputType': 'BrowserTabDocument',
  'kind': 'use',
  'durable': false,
  'dependencies': ['BrowserEngineDriver', 'NavigationAuditService'],
  'phases': [
    {
      'name': 'navigate',
      'inputType': 'NavigateUrlIntent',
      'outputType': 'BrowserTabDocument',
      'serviceField': '_browserEngineDriver',
      'executeMethod': 'navigate',
    },
  ],
};

/// The multi-phase ephemeral spec: the intermediate type is neither the
/// intent nor the output, so only the step declaration names it.
const Map<String, Object?> _scanBarcodeSpec = {
  'name': 'ScanBarcode',
  'intentType': 'ScanBarcodeIntent',
  'outputType': 'ScanResult',
  'kind': 'use',
  'durable': false,
  'dependencies': ['ScannerPort'],
  'phases': [
    {
      'name': 'scan',
      'inputType': 'ScanBarcodeIntent',
      'outputType': 'Barcode',
      'serviceField': '_scannerPort',
      'executeMethod': 'scan',
      'arguments': ['intent.raw'],
    },
    {
      'name': 'persist',
      'inputType': 'Barcode',
      'outputType': 'ScanResult',
      'serviceField': '_scannerPort',
      'executeMethod': 'persist',
      'arguments': ['stepInput'],
    },
  ],
};

/// The body-extension spec: the generator-owned class injects a dependency
/// while the consumer-owned part owns the body (zuraffa_codegen#1249).
const Map<String, Object?> _navigateUrlBodySpec = {
  'name': 'NavigateUrl',
  'intentType': 'NavigateUrlIntent',
  'outputType': 'BrowserTabDocument',
  'kind': 'use',
  'dependencies': ['BrowserEngineDriver'],
  'bodyExtension': true,
};

/// The spec issue #504 reproduced: a durable use case whose phase calls the
/// generated repository's point read.
const Map<String, Object?> _claimTaskSpec = {
  'name': 'ClaimTask',
  'outputType': 'PoolTask',
  'intentType': 'ClaimTaskIntent',
  'identityFields': ['taskId'],
  'dependencies': ['PoolTaskRepository'],
  'phases': [
    {
      'name': 'claim',
      'inputType': 'ClaimTaskIntent',
      'outputType': 'PoolTask',
      'serviceField': 'repository',
      'executeMethod': 'getById',
    },
  ],
};

/// The intent and entity `_claimTaskSpec` names, declared as the durable task
/// consumes them: wire codecs for the phase checkpoints.
void _writeClaimTaskTypes(Directory app) {
  _write(
    app,
    'lib/src/domain/intents/claim_task_intent.dart',
    "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        '\n'
        '/// The command the generated durable use case is driven by.\n'
        'final class ClaimTaskIntent\n'
        '    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {\n'
        '  const ClaimTaskIntent({required this.taskId, required this.ownerId});\n'
        '\n'
        '  final String taskId;\n'
        '  final String ownerId;\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
        "      <String, Object?>{'taskId': taskId, 'ownerId': ownerId};\n"
        '\n'
        '  @override\n'
        '  String intentDigest() =>\n'
        "      ZorphyIntentDigest.compute('ClaimTaskIntent', toWire());\n"
        '\n'
        '  static ZorphyBoundaryResult<ClaimTaskIntent> fromWire(\n'
        '    Map<String, Object?> wire, {\n'
        '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
        '  }) => BoundaryOk(ClaimTaskIntent(\n'
        "        taskId: '\${wire['taskId']}',\n"
        "        ownerId: '\${wire['ownerId']}',\n"
        '      ));\n'
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/entities/pool_task/pool_task.dart',
    "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        '\n'
        '/// The entity the generated repository persists.\n'
        'final class PoolTask\n'
        '    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {\n'
        '  const PoolTask({required this.id, required this.title});\n'
        '\n'
        '  final String id;\n'
        '  final String title;\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
        "      <String, Object?>{'id': id, 'title': title};\n"
        '\n'
        '  static ZorphyBoundaryResult<PoolTask> fromWire(\n'
        '    Map<String, Object?> wire, {\n'
        '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
        '  }) => BoundaryOk(PoolTask(\n'
        "        id: '\${wire['id']}',\n"
        "        title: '\${wire['title']}',\n"
        '      ));\n'
        '}\n',
  );
}

/// Runs the real `zfa make` command over [app], capturing its streams.
Future<({int exit, String stdout, String stderr})> _runMake(
  Directory app,
  List<String> args, {
  String target = 'RefreshListing',
}) => _runCli(app, ['usecase:$target', '--only', ...args]);

/// Runs one real `zfa make` invocation over [app], capturing its streams.
Future<({int exit, String stdout, String stderr})> _runCli(
  Directory app,
  List<String> args,
) async {
  final out = StringBuffer();
  final err = StringBuffer();
  final runner = CliRunner()..add(makeCommand(root: app.path));
  final exit = await runner.run(['make', ...args], out: out, err: err);
  return (exit: exit, stdout: '$out', stderr: '$err');
}

/// A consumer package declaring the types the spec names.
Directory _consumerPackage(Directory coreRoot, {List<String>? only}) {
  final app = Directory.systemTemp.createTempSync('zfa_usecase_gate_');
  addTearDown(() {
    if (app.existsSync()) app.deleteSync(recursive: true);
  });
  final testRoot = resolvedPackageRoot('test');
  _write(
    app,
    'pubspec.yaml',
    'name: refresh_app\n'
        'publish_to: none\n'
        'environment:\n'
        '  sdk: ^3.13.0\n'
        'dependencies:\n'
        // The annotation the fixture source is written against is the one this
        // checkout locks: a caret admits every later 3.x and lets a new
        // annotation release drift this gate red without a repo line changing.
        '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
        '  zuraffa_core: ^8.0.0-dev.16\n'
        'dev_dependencies:\n'
        '  test:\n'
        '${testRoot == null ? '    any\n' : '    path: ${testRoot.path}\n'}'
        'dependency_overrides:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n',
  );

  bool wanted(String type) => only == null || only.contains(type);

  if (wanted('RefreshListingIntent')) {
    _write(
      app,
      'lib/src/domain/intents/refresh_listing_intent.dart',
      "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
          '\n'
          '/// The command the generated use case is driven by.\n'
          'final class RefreshListingIntent\n'
          '    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {\n'
          '  const RefreshListingIntent({required this.id});\n'
          '\n'
          '  final String id;\n'
          '\n'
          '  @override\n'
          '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
          "      <String, Object?>{'id': id};\n"
          '\n'
          '  @override\n'
          '  String intentDigest() =>\n'
          "      ZorphyIntentDigest.compute('RefreshListingIntent', toWire());\n"
          '\n'
          '  static ZorphyBoundaryResult<RefreshListingIntent> fromWire(\n'
          '    Map<String, Object?> wire, {\n'
          '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
          '  }) => BoundaryOk(RefreshListingIntent(id: \'\${wire[\'id\']}\'));\n'
          '}\n',
    );
  }
  for (final type in const [
    'FetchedDocument',
    'ParsedDocument',
    'RefreshReceipt',
  ]) {
    if (!wanted(type)) continue;
    _write(
      app,
      'lib/src/domain/models/${_snake(type)}.dart',
      "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
          '\n'
          '/// A wire value the generated phases decode and encode.\n'
          'final class $type {\n'
          '  const $type({required this.body});\n'
          '\n'
          '  final String body;\n'
          '\n'
          '  Map<String, Object?> toWire() => <String, Object?>{\'body\': body};\n'
          '\n'
          '  static ZorphyBoundaryResult<$type> fromWire(\n'
          '    Map<String, Object?> wire, {\n'
          '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
          '  }) => BoundaryOk($type(body: \'\${wire[\'body\']}\'));\n'
          '}\n',
    );
  }
  if (wanted('ScrapePhaseService')) {
    _write(
      app,
      'lib/src/domain/services/scrape_phase_service.dart',
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
          '\n'
          "import '../intents/refresh_listing_intent.dart';\n"
          "import '../models/fetched_document.dart';\n"
          "import '../models/parsed_document.dart';\n"
          '\n'
          '/// The engine capability the generated phases delegate to.\n'
          'abstract interface class ScrapePhaseService {\n'
          '  Future<Result<FetchedDocument, AppFailure>> fetch(\n'
          '    RefreshListingIntent input, {\n'
          '    required String requestId,\n'
          '    required ZfaContext context,\n'
          '  });\n'
          '\n'
          '  Future<Result<ParsedDocument, AppFailure>> parse(\n'
          '    FetchedDocument input, {\n'
          '    required String requestId,\n'
          '    required ZfaContext context,\n'
          '  });\n'
          '}\n',
    );
  }
  if (wanted('NavigateUrlIntent')) {
    _write(
      app,
      'lib/src/domain/intents/navigate_url_intent.dart',
      "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
          '\n'
          '/// The command the ephemeral use case is driven by.\n'
          'final class NavigateUrlIntent\n'
          '    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {\n'
          '  const NavigateUrlIntent({required this.url});\n'
          '\n'
          '  final String url;\n'
          '\n'
          '  @override\n'
          '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
          "      <String, Object?>{'url': url};\n"
          '\n'
          '  @override\n'
          '  String intentDigest() =>\n'
          "      ZorphyIntentDigest.compute('NavigateUrlIntent', toWire());\n"
          '\n'
          '  static ZorphyBoundaryResult<NavigateUrlIntent> fromWire(\n'
          '    Map<String, Object?> wire, {\n'
          '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
          '  }) => BoundaryOk(NavigateUrlIntent(url: \'\${wire[\'url\']}\'));\n'
          '}\n',
    );
  }
  if (wanted('BrowserTabDocument')) {
    _write(
      app,
      'lib/src/domain/models/browser_tab_document.dart',
      "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
          '\n'
          '/// The document an ephemeral use case returns.\n'
          'final class BrowserTabDocument {\n'
          '  const BrowserTabDocument({required this.html});\n'
          '\n'
          '  final String html;\n'
          '\n'
          '  Map<String, Object?> toWire() => <String, Object?>{\'html\': html};\n'
          '\n'
          '  static ZorphyBoundaryResult<BrowserTabDocument> fromWire(\n'
          '    Map<String, Object?> wire, {\n'
          '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
          '  }) => BoundaryOk(BrowserTabDocument(html: \'\${wire[\'html\']}\'));\n'
          '}\n',
    );
  }
  if (wanted('NavigationAuditService')) {
    _write(
      app,
      'lib/src/domain/services/navigation_audit_service.dart',
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
          '\n'
          "import '../intents/navigate_url_intent.dart';\n"
          '\n'
          '/// The audit capability the ephemeral use case injects but does not '
          'call.\n'
          'abstract interface class NavigationAuditService {\n'
          '  Future<Result<void, AppFailure>> record(\n'
          '    NavigateUrlIntent intent, {\n'
          '    required String requestId,\n'
          '    required ZfaContext context,\n'
          '  });\n'
          '}\n',
    );
  }
  if (wanted('BrowserEngineDriver')) {
    _write(
      app,
      'lib/src/domain/services/browser_engine_driver.dart',
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
          '\n'
          "import '../intents/navigate_url_intent.dart';\n"
          "import '../models/browser_tab_document.dart';\n"
          '\n'
          '/// The engine capability an ephemeral use case depends on.\n'
          'abstract interface class BrowserEngineDriver {\n'
          '  Future<Result<BrowserTabDocument, AppFailure>> navigate(\n'
          '    NavigateUrlIntent intent, {\n'
          '    required String requestId,\n'
          '    required ZfaContext context,\n'
          '  });\n'
          '}\n',
    );
  }
  return app;
}

/// The `zfa proof check --app` phase for [app]: the same auditor the command
/// runs, so a generated tree that leaks v7 glue fails here.
void _expectProofClean(Directory app) {
  final findings = AppHygieneAuditor(root: app.path).audit();
  expect(
    findings,
    isEmpty,
    reason:
        'zfa proof check --app reports:\n'
        '${findings.map((finding) => finding.reportLine).join('\n')}',
  );
}

void _pubGet(Directory app) {
  final pubCache = Platform.environment['PUB_CACHE'];
  final get = Process.runSync(
    Platform.resolvedExecutable,
    const ['pub', 'get'],
    workingDirectory: app.path,
    environment: {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    },
  );
  expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
}

void _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

String _snake(String type) =>
    type.replaceAllMapped(RegExp(r'(?<!^)(?=[A-Z])'), (_) => '_').toLowerCase();

/// The pooled-stream spec: one source stream, one per-item call.
const Map<String, Object?> _compareOffersSpec = {
  'name': 'CompareOffers',
  'kind': 'watch',
  'intentType': 'CompareOffersIntent',
  'outputType': 'OfferComparison',
  'dependencies': ['OfferService'],
  'streaming': {
    'serviceField': '_offerService',
    'sourceMethod': 'watchOffers',
    'itemMethod': 'compare',
    'poolSize': 2,
    'capacity': 4,
    'perItemTimeoutMs': 1000,
    'backpressure': 'dropOldest',
  },
};

/// The store-freshness spec: the port refreshes, the store short-circuits.
const Map<String, Object?> _hydratePriceSpec = {
  'name': 'HydratePrice',
  'kind': 'use',
  'intentType': 'HydratePriceIntent',
  'outputType': 'Price',
  'dependencies': ['PricePort'],
  'storeFreshness': {
    'serviceField': '_pricePort',
    'portMethod': 'fetch',
    'keyExpression': 'intent.listingId',
    'freshnessWindow': '5m',
  },
};

/// The guarded durable spec: the phase's effect runs behind the WAL and the
/// idempotency store.
const Map<String, Object?> _claimTaskGuardedSpec = {
  'name': 'ClaimTask',
  'outputType': 'PoolTask',
  'intentType': 'ClaimTaskIntent',
  'identityFields': ['taskId'],
  'dependencies': ['PoolTaskRepository'],
  'phases': [
    {
      'name': 'claim',
      'inputType': 'ClaimTaskIntent',
      'outputType': 'PoolTask',
      'serviceField': 'repository',
      'executeMethod': 'getById',
    },
  ],
  'durableGuard': {
    'replayPolicy': 'safe',
    'idempotencyKeyTemplate': "runtime.idempotencyKey('claim')",
  },
};

/// The types the streaming spec names.
void _writeStreamingTypes(Directory app) {
  _write(
    app,
    'lib/src/domain/intents/compare_offers_intent.dart',
    "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        '\n'
        '/// The command the pooled stream is driven by.\n'
        'final class CompareOffersIntent\n'
        '    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {\n'
        '  const CompareOffersIntent({required this.listingId});\n'
        '\n'
        '  final String listingId;\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
        "      <String, Object?>{'listingId': listingId};\n"
        '\n'
        '  @override\n'
        '  String intentDigest() =>\n'
        "      ZorphyIntentDigest.compute('CompareOffersIntent', toWire());\n"
        '\n'
        '  static ZorphyBoundaryResult<CompareOffersIntent> fromWire(\n'
        '    Map<String, Object?> wire, {\n'
        '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
        "  }) => BoundaryOk(CompareOffersIntent(listingId: '\${wire['listingId']}'));\n"
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/models/offer.dart',
    '/// One source item of the pooled stream.\n'
        'final class Offer {\n'
        '  const Offer({required this.amount});\n'
        '\n'
        '  final int amount;\n'
        '\n'
        '  Map<String, Object?> toWire() => <String, Object?>{\'amount\': amount};\n'
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/models/offer_comparison.dart',
    '/// The per-item result the stream emits.\n'
        'final class OfferComparison {\n'
        '  const OfferComparison({required this.best});\n'
        '\n'
        '  final int best;\n'
        '\n'
        '  Map<String, Object?> toWire() => <String, Object?>{\'best\': best};\n'
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/services/offer_service.dart',
    "import 'package:zuraffa_core/zuraffa_core.dart';\n"
        '\n'
        "import '../intents/compare_offers_intent.dart';\n"
        "import '../models/offer.dart';\n"
        "import '../models/offer_comparison.dart';\n"
        '\n'
        '/// The source and per-item capability the pooled stream calls.\n'
        'abstract interface class OfferService {\n'
        '  Stream<Offer> watchOffers(\n'
        '    CompareOffersIntent input, {\n'
        '    required String requestId,\n'
        '    required ZfaContext context,\n'
        '  });\n'
        '\n'
        '  Future<Result<OfferComparison, AppFailure>> compare(\n'
        '    Offer item, {\n'
        '    required String requestId,\n'
        '    required ZfaContext context,\n'
        '  });\n'
        '}\n',
  );
}

/// The types the store-freshness spec names: an intent, a refresh port and a
/// hand-written entity with a real descriptor (the store is generic over it).
void _writeFreshnessTypes(Directory app) {
  _write(
    app,
    'lib/src/domain/intents/hydrate_price_intent.dart',
    "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        '\n'
        '/// The command the freshness short-circuit is driven by.\n'
        'final class HydratePriceIntent\n'
        '    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {\n'
        '  const HydratePriceIntent({required this.listingId});\n'
        '\n'
        '  final String listingId;\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
        "      <String, Object?>{'listingId': listingId};\n"
        '\n'
        '  @override\n'
        '  String intentDigest() =>\n'
        "      ZorphyIntentDigest.compute('HydratePriceIntent', toWire());\n"
        '\n'
        '  static ZorphyBoundaryResult<HydratePriceIntent> fromWire(\n'
        '    Map<String, Object?> wire, {\n'
        '    ZorphyWireMode mode = ZorphyWireMode.strict,\n'
        "  }) => BoundaryOk(HydratePriceIntent(listingId: '\${wire['listingId']}'));\n"
        '}\n',
  );
  _write(
    app,
    'lib/src/domain/services/price_port.dart',
    "import 'package:zuraffa_core/zuraffa_core.dart';\n"
        '\n'
        "import '../intents/hydrate_price_intent.dart';\n"
        "import '../models/price.dart';\n"
        '\n'
        '/// The refresh capability the freshness short-circuit falls back to.\n'
        'abstract interface class PricePort {\n'
        '  Future<Result<Price, AppFailure>> fetch(\n'
        '    HydratePriceIntent input, {\n'
        '    required String requestId,\n'
        '    required ZfaContext context,\n'
        '  });\n'
        '}\n',
  );
  // A hand-written entity with a real descriptor: the store is generic over
  // ZorphyEntityDescriptor, so this is the seam that proves the emitted calls
  // type-check, without a build_runner step in the gate.
  _write(
    app,
    'lib/src/domain/models/price.dart',
    "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
        '\n'
        'final class Price implements ZorphyEntityBase<String>, ZorphyWireEncodable {\n'
        '  const Price({required this.id, required this.amount, required this.updatedAt});\n'
        '\n'
        '  final String id;\n'
        '  final int amount;\n'
        '  final DateTime updatedAt;\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> toWire() => <String, Object?>{\n'
        '        \'id\': id,\n'
        '        \'amount\': amount,\n'
        '        \'updatedAt\': updatedAt.toIso8601String(),\n'
        '      };\n'
        '\n'
        '  static ZorphyBoundaryResult<Price> fromWire(\n'
        '    Map<String, Object?> wire, {\n'
        '    ZorphyWireMode mode = ZorphyWireMode.tolerant,\n'
        '  }) => BoundaryOk(Price(\n'
        "        id: '\${wire['id']}',\n"
        "        amount: wire['amount'] as int? ?? 0,\n"
        "        updatedAt: DateTime.parse('\${wire['updatedAt']}'),\n"
        '      ));\n'
        '\n'
        '  static const ZorphyEntityDescriptor<Price> descriptor = _PriceDescriptor();\n'
        '}\n'
        '\n'
        'final class _PricePatch implements ZorphyPatch<Price> {\n'
        '  const _PricePatch(this.next);\n'
        '\n'
        '  final Price next;\n'
        '\n'
        '  @override\n'
        '  bool get isEmpty => false;\n'
        '\n'
        '  @override\n'
        '  bool get isNotEmpty => true;\n'
        '\n'
        '  @override\n'
        '  Price apply(Price target) => next;\n'
        '\n'
        '  @override\n'
        '  ZorphyPatch<Price> compose(covariant ZorphyPatch<Price> nextPatch) =>\n'
        '      _PricePatch(nextPatch.apply(next));\n'
        '\n'
        '  @override\n'
        '  ZorphyPatch<Price> invert(Price before) => _PricePatch(before);\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> toWire() => next.toWire();\n'
        '\n'
        '  @override\n'
        '  Set<String> get changedPaths => const {\'/amount\', \'/updatedAt\'};\n'
        '}\n'
        '\n'
        'final class _PriceDescriptor implements ZorphyEntityDescriptor<Price> {\n'
        '  const _PriceDescriptor();\n'
        '\n'
        '  @override\n'
        "  String get typeName => 'Price';\n"
        '\n'
        '  @override\n'
        '  List<Field<Price, Object?>> get fields => const [];\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> toWire(Price entity) => entity.toWire();\n'
        '\n'
        '  @override\n'
        '  ZorphyBoundaryResult<Price> fromWire(\n'
        '    Map<String, Object?> raw, {\n'
        '    ZorphyWireMode mode = ZorphyWireMode.tolerant,\n'
        '  }) => Price.fromWire(raw, mode: mode);\n'
        '\n'
        '  @override\n'
        '  Field<Price, Object?>? fieldByPath(String jsonPointer) => null;\n'
        '\n'
        '  @override\n'
        '  int get schemaVersion => 1;\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> Function(Map<String, Object?>, int)? get migrateWire =>\n'
        '      null;\n'
        '\n'
        '  @override\n'
        '  List<Field<Price, Object?>> get principalKeyFields => const [];\n'
        '\n'
        '  @override\n'
        '  List<ZorphyIndex<Price>> get indexes => const [];\n'
        '\n'
        '  @override\n'
        '  ZorphyPatch<Price> diff(Price previous, Price next) => _PricePatch(next);\n'
        '\n'
        '  @override\n'
        '  Price applyPatch(Price entity, ZorphyPatch<Price> patch) => patch.apply(entity);\n'
        '\n'
        '  @override\n'
        '  Set<String> conflictingPaths(ZorphyPatch<Price> a, ZorphyPatch<Price> b) =>\n'
        '      a.changedPaths.intersection(b.changedPaths);\n'
        '\n'
        '  @override\n'
        '  ZorphyPatch<Price> composePatches(ZorphyPatch<Price> base, ZorphyPatch<Price> next) =>\n'
        '      base.compose(next);\n'
        '\n'
        '  @override\n'
        '  Map<String, Object?> encodeKey(Price entity) => <String, Object?>{\'id\': entity.id};\n'
        '\n'
        '  @override\n'
        '  ZorphyBoundaryResult<void> validateKey(Price entity) =>\n'
        '      const BoundaryOk<void>(null);\n'
        '\n'
        '  @override\n'
        '  String keyDigest(Price entity) => \'Price:\${entity.id}\';\n'
        '\n'
        '  @override\n'
        '  Object? keyComponent(Price entity, String field) =>\n'
        '      field == \'id\' ? entity.id : null;\n'
        '\n'
        '  @override\n'
        '  ZorphyBoundaryResult<Object?> decodeKey(Map<String, Object?> key) =>\n'
        "      BoundaryOk<Object?>(key['id']);\n"
        '}\n',
  );
}
