import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/make_command.dart';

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
      'serviceField': '_scrapePhaseService',
      'executeMethod': 'fetch',
    },
    {
      'name': 'parse',
      'inputType': 'FetchedDocument',
      'outputType': 'ParsedDocument',
      'serviceField': '_scrapePhaseService',
      'executeMethod': 'parse',
    },
  ],
};

/// Runs the real `zfa make` command over [app], capturing its streams.
Future<({int exit, String stdout, String stderr})> _runMake(
  Directory app,
  List<String> args,
) async {
  final out = StringBuffer();
  final err = StringBuffer();
  final runner = CliRunner()..add(makeCommand(root: app.path));
  final exit = await runner.run(
    ['make', 'usecase:RefreshListing', '--only', ...args],
    out: out,
    err: err,
  );
  return (exit: exit, stdout: '$out', stderr: '$err');
}

/// A consumer package declaring the types the spec names.
Directory _consumerPackage(Directory coreRoot, {List<String>? only}) {
  final app = Directory.systemTemp.createTempSync('zfa_usecase_gate_');
  addTearDown(() {
    if (app.existsSync()) app.deleteSync(recursive: true);
  });
  _write(
    app,
    'pubspec.yaml',
    'name: refresh_app\n'
        'publish_to: none\n'
        'environment:\n'
        '  sdk: ^3.13.0\n'
        'dependencies:\n'
        '  zorphy_annotation: ^3.3.1\n'
        '  zuraffa_core: ^8.0.0-dev.16\n'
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
          'final class RefreshListingIntent implements ZorphyIntentBase {\n'
          '  const RefreshListingIntent({required this.id});\n'
          '\n'
          '  final String id;\n'
          '\n'
          '  Map<String, Object?> toWire() => <String, Object?>{\'id\': id};\n'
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
