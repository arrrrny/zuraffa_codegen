import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// Compiles-clean gate for the TUI emitter (AGENTS.md rule 15, issue #1252).
///
/// The per-plugin suite asserts substrings and
/// `parseString(...).errors.isEmpty` — syntax, never semantics. This gate
/// writes the emitted screens into a real package that resolves the actual
/// `zuraffa_tui` line and runs `dart analyze --fatal-infos` over them, with the
/// consumer lint set the emitted code must survive.
///
/// It is the gate the ecosystem slice excludes by construction
/// (`test/plugins/ecosystem_compiles_clean_test.dart`): `zuraffa_tui` is not a
/// dependency of this generator, so the fixture declares it as a hosted
/// dependency instead of resolving it from this package's
/// `package_config.json`.
void main() {
  test('the emitted screens compile and analyze clean against zuraffa_tui', () {
    final temp = Directory.systemTemp.createTempSync('zcg_tui_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_tui_compiles\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  # The v8 TUI runtime the `tui` atom targets (zuraffa_tui#57).\n'
      '  zuraffa_tui: ^8.0.0-dev.51\n'
      'dev_dependencies:\n'
      '  lints: ^6.0.0\n',
    );
    File('${temp.path}/analysis_options.yaml').writeAsStringSync(
      'include: package:lints/recommended.yaml\n'
      'analyzer:\n'
      '  language:\n'
      '    strict-casts: true\n'
      '    strict-inference: true\n'
      '    strict-raw-types: true\n'
      '  errors:\n'
      '    unused_import: error\n'
      '    unused_local_variable: error\n'
      '    dead_code: error\n',
    );

    File('${lib.path}/operator_console_screen.dart').writeAsStringSync(
      TuiPlugin(
        screen: const TuiScreen(
          name: 'OperatorConsole',
          widgets: ['table', 'text'],
        ),
      ).emit(),
    );
    File('${lib.path}/empty_screen.dart').writeAsStringSync(
      TuiPlugin(screen: const TuiScreen(name: 'Empty')).emit(),
    );
    File('${lib.path}/mount_check.dart').writeAsStringSync(
      "import 'package:zuraffa_tui/zuraffa_tui.dart';\n"
      '\n'
      "import 'empty_screen.dart';\n"
      "import 'operator_console_screen.dart';\n"
      '\n'
      'const OperatorConsoleScreen operatorConsole =\n'
      '    OperatorConsoleScreen();\n'
      '\n'
      '/// The empty-widgets screen is mountable too.\n'
      'const EmptyScreen empty = EmptyScreen();\n'
      '\n'
      '/// Both emitted screens satisfy the documented screen base, so a\n'
      '/// `zuraffa_tui` app can mount them ([TuiApp.home]).\n'
      'const Screen mountable = operatorConsole;\n'
      '\n'
      '/// The empty-widgets screen is mountable as well.\n'
      'const Screen emptyMountable = empty;\n'
      '\n'
      '/// The spec widgets survive to the emitted contract.\n'
      'final List<String> operatorConsoleWidgets =\n'
      '    operatorConsole.widgets();\n',
    );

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
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not compile:\n${analyze.stdout}',
    );
  });
}
