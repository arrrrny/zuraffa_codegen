import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../../support/compiles_clean_gate.dart';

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
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zcg_tui_compiles_'));
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the emitted screens compile and analyze clean against zuraffa_tui', () async {
    final files = <String, String>{
      'pubspec.yaml':
          'name: zcg_tui_compiles\n'
          'environment:\n'
          '  sdk: $emittedSdkConstraint\n'
          'dependencies:\n'
          '  # The v8 TUI runtime the `tui` atom targets (zuraffa_tui#57).\n'
          '  zuraffa_tui: ^8.0.0-dev.51\n'
          'dev_dependencies:\n'
          '  lints: ^6.0.0\n',
      'analysis_options.yaml':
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
      'lib/operator_console_screen.dart': TuiPlugin(
        screen: const TuiScreen(
          name: 'OperatorConsole',
          widgets: ['table', 'text'],
        ),
      ).emit(),
      'lib/empty_screen.dart': TuiPlugin(screen: const TuiScreen(name: 'Empty'))
          .emit(),
      'lib/mount_check.dart':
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
    };

    final report = await PooledCompilesCleanGate(
      processes: const LocalZfaProcessManager(),
      workspace: temp,
      concurrency: 1,
    ).run([CompilesCleanFixture(name: 'tui_screens', files: files)]);

    final outcome = report.outcomes.single;
    expect(
      outcome.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
    );
    expect(
      outcome.analyze?.exitCode,
      0,
      reason: 'emitted output does not compile:\n${outcome.analyze?.stdout}',
    );
    expect(report.passed, isTrue, reason: report.describe());
  }, timeout: const Timeout(Duration(minutes: 5)));
}
