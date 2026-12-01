import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';

/// Compiles-clean gate for the i18n emitter (AGENTS.md rule 4 / issue #67).
///
/// The per-plugin suite asserts substrings and `parseString(...).errors.isEmpty`
/// — syntax, never semantics — so an emitted getter that references an undeclared
/// ICU helper or a mistyped signal member would still pass green. This gate
/// writes the emitted `strings.dart` + `app_strings.dart` into a real package
/// (with the `intl` ICU helpers the plural/gender bodies call) and runs
/// `dart analyze` over them.
void main() {
  test('strings and app_strings emit compilable Dart', () {
    final zuraffaRoot = _zuraffaPackageRoot();
    if (zuraffaRoot == null) {
      markTestSkipped(
        'zuraffa package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa dependency',
      );
      return;
    }

    final temp = Directory.systemTemp.createTempSync('zcg_i18n_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_i18n_compiles\n'
      'environment:\n'
      '  sdk: ^3.11.0\n'
      'dependencies:\n'
      '  zuraffa:\n'
      '    path: ${zuraffaRoot.path}\n'
      '  intl: ^0.20.0\n',
    );

    final plugin = I18nPlugin(spec: _spec);
    File('${lib.path}/strings.dart').writeAsStringSync(plugin.emitStrings());
    File(
      '${lib.path}/app_strings.dart',
    ).writeAsStringSync(plugin.emitAppStrings());

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: temp.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not compile:\n${analyze.stdout}',
    );
  });
}

const _spec = I18nSpec(
  className: 'AppStrings',
  defaultLocale: 'en',
  messages: [
    I18nMessage(key: 'greeting', value: 'Hello'),
    I18nMessage(
      key: 'itemCount',
      plural: IcuPlural(
        cases: {
          'zero': 'No items',
          'one': 'One item',
          'other': '{count} items',
        },
      ),
    ),
    I18nMessage(
      key: 'welcomeBack',
      gender: IcuGender(
        cases: {
          'female': 'Welcome back, ma’am',
          'male': 'Welcome back, sir',
          'other': 'Welcome back',
        },
      ),
    ),
  ],
);

/// Resolves the `zuraffa` package root from this package's resolved
/// `package_config.json` (the parent of the `zuraffa_core` git checkout), or
/// `null` when it cannot be found.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  String? coreRoot;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      coreRoot = entry['rootUri'] as String?;
      break;
    }
  }
  if (coreRoot == null) return null;
  var uri = coreRoot;
  if (uri.startsWith('file://')) {
    uri = uri.substring('file://'.length);
  }
  // zuraffa_core lives at <zuraffa-root>/zuraffa_core.
  final root = Directory(uri).parent;
  return root.existsSync() ? root : null;
}
