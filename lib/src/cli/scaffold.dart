/// Greenfield project scaffold for `zfa init` (issue #62).
///
/// A scaffold is a set of starter files — `pubspec.yaml`, an entrypoint, an
/// `analysis_options.yaml` and a `ZfaProofHarness` test — that together form a
/// compiling, `zfa verify`-clean starter app. Every template here is a pure
/// function of its inputs returning a deterministic string: same inputs →
/// byte-identical output (AGENTS.md rule 3), and no `StringBuffer` is used to
/// build Zuraffa code (rule 2) — these are project files, not emitted parts.
library;

/// The descriptor of one file the scaffold writes.
class ScaffoldFile {
  const ScaffoldFile(this.path, this.content);

  /// Path relative to the app root (e.g. `bin/main.dart`).
  final String path;

  /// The file's full text.
  final String content;
}

/// Whether [appName] is a valid Dart package name.
///
/// Lowercase, starts with a letter or underscore, contains only lowercase
/// letters, digits and underscores — the `pub` package-name rule — and is not
/// a Dart reserved word (which `pub` also rejects as a package name).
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

/// The full set of starter files for an app named [appName].
///
/// When [withFlutter] is true the app targets Flutter (a `widget` entrypoint
/// and the `flutter` SDK dependency); otherwise it is a pure-Dart app.
List<ScaffoldFile> scaffoldFiles(String appName, {bool withFlutter = false}) {
  final files = <ScaffoldFile>[
    ScaffoldFile('pubspec.yaml', _pubspec(appName, withFlutter: withFlutter)),
    ScaffoldFile('analysis_options.yaml', _analysisOptions),
    ScaffoldFile('.gitignore', _gitignore),
  ];
  if (withFlutter) {
    files.add(ScaffoldFile('lib/main.dart', _flutterMain(appName)));
  } else {
    files.add(ScaffoldFile('bin/main.dart', _dartMain(appName)));
  }
  files.add(
    ScaffoldFile('test/proof_harness_test.dart', _proofHarness(appName)),
  );
  return files;
}

String _pubspec(String appName, {required bool withFlutter}) {
  final dependencies = withFlutter
      ? '''
dependencies:
  flutter:
    sdk: flutter
  zuraffa_core:
    git:
      url: https://github.com/arrrrny/zuraffa.git
      path: zuraffa_core
      ref: 052f54d5d0135bd91e4f8f8c37cbccde36e1bffa
dev_dependencies:
  lints: ^6.1.0
  test: ^1.32.0
'''
      : '''
dependencies:
  zuraffa_core:
    git:
      url: https://github.com/arrrrny/zuraffa.git
      path: zuraffa_core
      ref: 052f54d5d0135bd91e4f8f8c37cbccde36e1bffa
dev_dependencies:
  lints: ^6.1.0
  test: ^1.32.0
''';
  return '''name: $appName
description: A Zuraffa v8 starter app scaffolded by `zfa init`.
publish_to: none
version: 0.1.0
environment:
  sdk: ^3.11.0
$dependencies''';
}

const _analysisOptions = '''include: package:lints/recommended.yaml
''';

const _gitignore = '''.dart_tool/
build/
*.lock
''';

String _dartMain(String appName) =>
    '''import 'package:zuraffa_core/zuraffa_core.dart';

/// The $appName entrypoint.
///
/// A Zuraffa app is a composition of use cases behind a [ZfaContext]; this
/// starter wires the kernel and runs one [Result]-returning call so the
/// generated app compiles and `zfa verify` passes out of the box.
Future<void> main() async {
  final context = ZfaContext.root();
  final result = await _greet(context);
  result.fold(
    (message) => print(message),
    (failure) => print('failed: \${failure.message}'),
  );
}

Future<Result<String, AppFailure>> _greet(ZfaContext context) async {
  return const Result<String, AppFailure>.success('hello from $appName');
}
''';

String _flutterMain(String appName) =>
    '''import 'package:flutter/material.dart';

/// The $appName Flutter entrypoint.
void main() => runApp(const ${_pascal(appName)}App());

class ${_pascal(appName)}App extends StatelessWidget {
  const ${_pascal(appName)}App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '$appName',
    home: Scaffold(
      appBar: AppBar(title: const Text('$appName')),
      body: const Center(child: Text('hello from $appName')),
    ),
  );
}
''';

String _proofHarness(String appName) =>
    '''import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// The ZfaProofHarness for $appName.
///
/// `zfa init` ships this test so a freshly scaffolded app proves its kernel
/// wiring on the first `dart test` / `zfa verify` run: a [Result.success]
/// folds to its value, and the app's [AppFailure] taxonomy is reachable.
void main() {
  test('ZfaProofHarness: a successful Result folds to its value', () {
    const result = Result<int, AppFailure>.success(42);
    final folded = result.fold((value) => value, (_) => -1);
    expect(folded, 42);
  });

  test('ZfaProofHarness: AppFailure is constructible', () {
    final failure = AppFailure.network(message: 'offline');
    expect(failure.message, 'offline');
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
