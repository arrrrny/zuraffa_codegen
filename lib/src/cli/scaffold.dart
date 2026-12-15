/// Greenfield project scaffold for `zfa init` (issue #62; full layout #131).
///
/// A scaffold is the set of starter files — `pubspec.yaml`, an `analysis_options.yaml`,
/// a zorphy `build.yaml`, a replayable `chain.yaml`, an entrypoint, a README and a
/// real seed test — that together form a compiling, `zfa verify`-clean starter app
/// whose `lib/src/domain/` feature tree is produced by `zfa make --all --from chain.yaml`
/// (issue #131). Every template here is a pure function of its inputs returning a
/// deterministic string: same inputs → byte-identical output (AGENTS.md rule 3), and no
/// `StringBuffer` is used to build Zuraffa code (rule 2) — these are project files, not
/// emitted parts.
library;

import '../version.dart';

/// The seed feature every scaffold wires: one `@ZorphyEntity` (`Workout`) and its
/// `WorkoutRepository` contract, emitted by `zfa make` from `chain.yaml`.
const String seedEntity = 'Workout';

/// The descriptor of one file the scaffold writes.
class ScaffoldFile {
  const ScaffoldFile(this.path, this.content);

  /// Path relative to the app root (e.g. `lib/main.dart`).
  final String path;

  /// The file's full text.
  final String content;
}

/// Whether [appName] is a valid Dart package name.
///
/// Lowercase, starts with a letter or underscore, contains only lowercase
/// letters, digits and underscores — the `pub` package-name rule — and is not a
/// Dart reserved word (which `pub` also rejects as a package name).
bool isValidAppName(String appName) {
  if (appName.isEmpty) return false;
  if (!RegExp(r'^[a-z_]').hasMatch(appName)) return false;
  if (!RegExp(r'^[a-z0-9_]+$').hasMatch(appName)) return false;
  return !_dartReservedWords.contains(appName);
}

/// Dart reserved words that `pub` rejects as package names.
const Set<String> _dartReservedWords = {
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'function',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'of',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'type',
  'typedef',
  'var',
  'void',
  'when',
  'while',
  'with',
  'yield',
};

/// The full set of non-domain starter files for an app named [appName].
///
/// The `lib/src/domain/` feature tree is NOT here — `zfa init` seeds it by
/// running `zfa make` over [seedChainYaml], so the scaffold and the replay
/// (`zfa make --all --from chain.yaml`) share one emitter and are byte-identical
/// by construction (issue #131 acceptance).
///
/// When [withFlutter] is true the app targets Flutter (a `widget` entrypoint,
/// the `flutter` SDK dependency and a widget test); otherwise it is a pure-Dart app.
List<ScaffoldFile> scaffoldFiles(String appName, {bool withFlutter = false}) {
  final files = <ScaffoldFile>[
    ScaffoldFile('pubspec.yaml', _pubspec(appName, withFlutter: withFlutter)),
    ScaffoldFile('analysis_options.yaml', _analysisOptions),
    ScaffoldFile('build.yaml', _buildYaml),
    ScaffoldFile('chain.yaml', seedChainYaml),
    ScaffoldFile('.gitignore', _gitignore),
    ScaffoldFile('README.md', _readme(appName)),
  ];
  if (withFlutter) {
    files.add(ScaffoldFile('lib/main.dart', _flutterMain(appName)));
    files.add(ScaffoldFile('lib/app.dart', _flutterApp(appName)));
    files.add(
      ScaffoldFile('test/widget_test.dart', _flutterWidgetTest(appName)),
    );
  } else {
    files.add(ScaffoldFile('lib/main.dart', _dartMain(appName)));
    files.add(ScaffoldFile('lib/app.dart', _app()));
  }
  files.add(ScaffoldFile('test/seed_test.dart', _seedTest(appName)));
  return files;
}

/// The replayable make chain `zfa init` seeds and `zfa make --all --from
/// chain.yaml` replays: one entity and its repository contract.
const String seedChainYaml =
    '''# Replay the seeded feature: `zfa make --all --from chain.yaml`
steps:
  - entity:$seedEntity
  - repository:$seedEntity
''';

/// The zorphy builder line a scaffolded app declares as a dev dependency.
///
/// The generator reads `zorphy_annotation` as its input contract, so a
/// scaffold that pinned an older line emitted parts its own resolved
/// annotation could not read.
const String scaffoldZorphyConstraint = packageZorphyConstraint;

String _pubspec(String appName, {required bool withFlutter}) {
  final flutterDep = withFlutter
      ? '''
  flutter:
    sdk: flutter
  zuraffa_flutter: ^$layerLine
'''
      : '';
  final flutterDevDep = withFlutter
      ? '''
  flutter_test:
    sdk: flutter
'''
      : '';
  return '''name: $appName
description: A Zuraffa v8 starter app scaffolded by `zfa init`.
publish_to: none
version: 0.1.0
environment:
  sdk: $emittedSdkConstraint
dependencies:
$flutterDep  zuraffa: ^$layerLine
  zuraffa_core: ^$layerLine
  zorphy_annotation: $packageZorphyAnnotationConstraint
dev_dependencies:
  zorphy: $scaffoldZorphyConstraint
  build_runner: ^2.17.1
$flutterDevDep  lints: ^6.1.0
  test: ^1.32.0
''';
}

const _analysisOptions = '''include: package:lints/recommended.yaml
''';

/// The zorphy build seam: the colocated `.zorphy.dart` part builder over the
/// same MakeRunner-produced libraries (issue #131: "build_runner over the same
/// MakeRunner seam"). `source_gen|combining_builder` is disabled so it cannot
/// claim the same `.g.dart`/`.zorphy.dart` outputs (zorphy build.yaml contract).
const _buildYaml = '''targets:
  \$default:
    builders:
      zorphy:zorphy:
        enabled: true
      source_gen|combining_builder:
        enabled: false
''';

const _gitignore = '''.dart_tool/
build/
*.lock
''';

String _readme(String appName) => '''# $appName

A Zuraffa v8 starter app scaffolded by `zfa init`.

The next command is `zfa make --all --from chain.yaml`.
''';

String _dartMain(String appName) =>
    '''import 'app.dart';

/// The $appName entrypoint.
///
/// The composition root boots once, wires the container and releases the
/// storage handle on exit. The seeded feature under `lib/src/domain/` is
/// produced by `zfa make`.
Future<void> main() async {
  final booted = await App.boot();
  final app = booted.valueOrNull;
  if (app == null) {
    print('failed: \${booted.errorOrNull!.message}');
    return;
  }
  print('hello from $appName');
  await app.dispose();
}
''';

/// The composition root: one `ZuraffaBootstrap` and the `ZfaContainer` it
/// wires, with no service locator.
///
/// Everything it names is reached through the `zuraffa` facade, so the
/// scaffold is also a proof that the curated barrel carries the bootstrap
/// surface an application needs.
String _app() => '''import 'package:zuraffa/zuraffa.dart';

/// The application composition root.
final class App {
  const App({required this.bootstrap});

  /// The booted application root.
  final ZuraffaBootstrap bootstrap;

  /// The typed container the bootstrap built.
  ZfaContainer get container => bootstrap.container;

  /// Boots the application root.
  static Future<Result<App, AppFailure>> boot() async {
    final booted = await ZuraffaBootstrap.run(
      descriptors: const <ZorphyEntityDescriptor>[],
      persistence: const ZfaPersistenceDescriptor.inMemory(),
    );
    final failure = booted.errorOrNull;
    if (failure != null) {
      return Result<App, AppFailure>.err(failure);
    }
    return Result<App, AppFailure>.ok(
      App(bootstrap: booted.valueOrNull!),
    );
  }

  /// Releases the bootstrap's modules and storage handle.
  Future<void> dispose() => bootstrap.dispose();
}
''';

String _flutterMain(String appName) =>
    '''import 'package:flutter/material.dart';

import 'app.dart';

/// The $appName Flutter entrypoint.
void main() => runApp(const ${_pascal(appName)}App());
''';

/// The Flutter composition root: a [ZuraffaAppRunner] owns the bootstrap's
/// lifecycle and mounts the widget tree once it resolves.
///
/// The runner is the Flutter half of the same boot the pure-Dart `app.dart`
/// performs by hand: one `ZuraffaBootstrap.run`, its container scoped to the
/// subtree, and disposal on teardown.
String _flutterApp(String appName) =>
    '''import 'package:flutter/material.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

/// The application composition root.
class ${_pascal(appName)}App extends StatelessWidget {
  const ${_pascal(appName)}App({super.key});

  /// Boots the application root.
  static Future<Result<ZuraffaBootstrap, AppFailure>> boot() =>
      ZuraffaBootstrap.run(
        descriptors: const <ZorphyEntityDescriptor>[],
        persistence: const ZfaPersistenceDescriptor.inMemory(),
      );

  @override
  Widget build(BuildContext context) => ZuraffaAppRunner(
    bootstrap: boot,
    builder: (context, bootstrap) => MaterialApp(
      title: '$appName',
      home: Scaffold(
        appBar: AppBar(title: const Text('$appName')),
        body: const Center(child: Text('hello from $appName')),
      ),
    ),
  );
}
''';

/// A real assertion over the seeded feature: the generated `Workout` entity
/// carries its principal key and round-trips through the wire codec.
String _seedTest(String appName) =>
    '''import 'package:test/test.dart';
import 'package:$appName/src/domain/entities/workout/workout.dart';

/// Proves the seeded feature is real: the generated Workout entity (zorphy
/// archetype) carries its principal key and round-trips through toWire.
void main() {
  test('the seeded Workout entity carries its principal key', () {
    final workout = Workout.fromTrusted(id: 'w-1');
    expect(workout.principalKey, 'w-1');
    expect(workout.toWire()['id'], 'w-1');
  });
}
''';

/// A widget test that mounts the scaffolded Flutter app — the proof `zfa
/// verify` ran `flutter test` (issue #131 acceptance, Layer 3 flutter half).
String _flutterWidgetTest(String appName) =>
    '''import 'package:flutter_test/flutter_test.dart';
import 'package:$appName/app.dart';

void main() {
  testWidgets('mounts the scaffolded app', (tester) async {
    await tester.pumpWidget(const ${_pascal(appName)}App());
    // The runner boots asynchronously, so the first frame is its loading
    // surface; settle until the booted tree is mounted.
    await tester.pumpAndSettle();
    expect(find.text('hello from $appName'), findsOneWidget);
  });
}
''';

/// `my_app` → `MyApp` (PascalCase), for Flutter widget class names.
String _pascal(String appName) {
  final parts = appName.split('_');
  final buffer = <String>[];
  for (final part in parts) {
    if (part.isEmpty) continue;
    buffer.add(part[0].toUpperCase() + part.substring(1));
  }
  return buffer.join();
}
