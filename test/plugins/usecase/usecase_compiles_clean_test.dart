import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/make_command.dart';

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
