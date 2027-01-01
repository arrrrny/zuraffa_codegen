/// The `zfa test` command (arrrrny/zuraffa_codegen#741).
///
/// `zfa test --matrix` is the global QA harness: it emits one Flutter test
/// suite that runs a generated presentation across the LTR/RTL locale,
/// viewport, brightness and `disableAnimations` matrix, then optionally runs
/// it with `flutter test`. The matrix itself is a [PresentationMatrixSpec];
/// the suite is [PresentationMatrixTestEmitter]'s output.
library;

import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_matrix_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_matrix_test_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

/// Builds the `test` command.
///
/// [processManager] defaults to [kLocalZfaProcessManager]; a test injects its
/// own [ZfaProcessManager] so `--run` never launches the Flutter toolchain.
CliCommand testCommand({ZfaProcessManager? processManager}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  return CliCommand(
    name: 'test',
    usage: 'run generated presentation tests across the global QA matrix',
    configure: (parser) => parser
      ..addFlag(
        'matrix',
        negatable: false,
        help: 'run the global QA matrix (LTR/RTL x viewport x theme x a11y)',
      )
      ..addOption('screen', help: 'the UiScreenDocument JSON under test')
      ..addOption('registry', help: 'the codec registry Dart file under test')
      ..addOption('registry-class', help: 'the codec registry class name')
      ..addOption('group', defaultsTo: 'MatrixUi', help: 'the test group name')
      ..addOption(
        'output',
        help: 'the emitted test path (default: mirrored under test/)',
      )
      ..addOption(
        'locales',
        help:
            'comma list of tag[:ltr|rtl][:textScale] '
            '(default: en-US, de-DE:1.3, ja-JP, ar-SA:rtl)',
      )
      ..addOption(
        'viewports',
        help:
            'comma list of name:WxH '
            '(default: mobile_narrow:320x640, tablet:1024x1366, '
            'macos_desktop:1440x900)',
      )
      ..addOption('brightness', help: 'comma list of light,dark')
      ..addOption(
        'animations',
        allowed: <String>['both', 'on', 'off'],
        defaultsTo: 'both',
        help: 'which disableAnimations values to run',
      )
      ..addFlag(
        'goldens',
        negatable: false,
        help: 'record and compare a per-cell golden',
      )
      ..addFlag(
        'run',
        negatable: false,
        help: 'run the emitted suite with flutter test',
      ),
    execute: (results, context) async {
      if (results['matrix'] != true) {
        throw CliUsageException(
          'zfa test runs the global QA matrix: pass --matrix',
        );
      }
      final screen = results['screen'] as String?;
      final registry = results['registry'] as String?;
      final registryClass = results['registry-class'] as String?;
      if (screen == null || registry == null || registryClass == null) {
        throw CliUsageException(
          'zfa test --matrix needs --screen <json>, --registry <dart> and '
          '--registry-class <Name>',
        );
      }
      final test = PresentationTestSpec(
        groupName: results['group'] as String,
        screenPath: screen,
        registryPath: registry,
        registryClass: registryClass,
        visual: true,
      );
      // Every path the command touches is relative to the run context, not the
      // process cwd: `zfa -C <dir> test` must write into <dir>, and the base
      // is canonicalized so a relative `-C` cannot double-prefix the suite
      // path handed to `flutter test` (issue #2217).
      final base = p.normalize(
        p.absolute(context.cwd ?? Directory.current.path),
      );
      final output = _outputPath(results, test);
      final resolvedOutput = p.isAbsolute(output)
          ? output
          : p.join(base, output);
      final spec = PresentationMatrixSpec(
        test: test,
        locales: _locales(results['locales'] as String?),
        viewports: _viewports(results['viewports'] as String?),
        brightnesses: _brightnesses(results['brightness'] as String?),
        animationModes: _animationModes(results['animations'] as String?),
        goldens: results['goldens'] == true,
        goldenDirectory: results['goldens'] == true
            ? '${p.dirname(resolvedOutput)}/goldens'
            : null,
      );
      final source = const PresentationMatrixTestEmitter().emit(spec);
      File(resolvedOutput)
        ..createSync(recursive: true)
        ..writeAsStringSync(source);
      context.stdout.writeln(
        'zfa test --matrix: wrote $resolvedOutput (${spec.cellCount} cells)',
      );
      if (results['run'] != true) return ExitProtocol.success;
      final ZfaProcessResult run;
      try {
        run = processes.runSync(resolveFlutterExecutable(), <String>[
          'test',
          '--concurrency=2',
          resolvedOutput,
        ], workingDirectory: base);
      } on ProcessException catch (error) {
        context.stderr.writeln('flutter test could not run: ${error.message}');
        context.stderr.writeln(
          ExitProtocol.fixLine('install the Flutter SDK or emit without --run'),
        );
        return ExitProtocol.failure;
      }
      context.stdout.write(run.stdout);
      context.stderr.write(run.stderr);
      if (run.exitCode == 0) return ExitProtocol.success;
      context.stderr.writeln(
        ExitProtocol.fixLine('read the failing matrix cell above and fix it'),
      );
      return ExitProtocol.failure;
    },
  );
}

/// The emitted test path: `--output`, or the screen mirrored under `test/`
/// with a `_matrix_test.dart` suffix.
String _outputPath(ArgResults results, PresentationTestSpec test) {
  final explicit = results['output'] as String?;
  if (explicit != null) return explicit;
  final mirrored = test.resolvedOutputPath;
  const suffix = '_test.dart';
  return mirrored.endsWith(suffix)
      ? '${mirrored.substring(0, mirrored.length - suffix.length)}'
            '_matrix_test.dart'
      : '${mirrored}_matrix_test.dart';
}

/// The locale axis: `tag[:ltr|rtl][:textScale]` entries, or the defaults.
List<MatrixLocale> _locales(String? raw) {
  if (raw == null) return PresentationMatrixSpec.defaultLocales;
  return <MatrixLocale>[for (final entry in _entries(raw)) _locale(entry)];
}

MatrixLocale _locale(String entry) {
  final parts = entry.split(':');
  final tag = parts.first.trim();
  if (tag.isEmpty) {
    throw CliUsageException('--locales has an empty locale tag');
  }
  var direction = _rtlLanguages.contains(tag.split('-').first)
      ? MatrixTextDirection.rtl
      : MatrixTextDirection.ltr;
  var textScale = 1.0;
  for (final part in parts.skip(1)) {
    final value = part.trim();
    switch (value) {
      case 'ltr':
        direction = MatrixTextDirection.ltr;
      case 'rtl':
        direction = MatrixTextDirection.rtl;
      default:
        final scale = double.tryParse(value);
        if (scale == null || !scale.isFinite || scale <= 0) {
          throw CliUsageException(
            '--locales entry "$entry" has "$value": expected ltr, rtl or a '
            'finite positive text scale',
          );
        }
        textScale = scale;
    }
  }
  return MatrixLocale(tag, direction: direction, textScale: textScale);
}

/// The language subtags the matrix renders right-to-left by default.
const Set<String> _rtlLanguages = <String>{'ar', 'he', 'fa', 'ur'};

/// The viewport axis: `name:WxH` entries, or the defaults.
List<MatrixViewport> _viewports(String? raw) {
  if (raw == null) return PresentationMatrixSpec.defaultViewports;
  return <MatrixViewport>[for (final entry in _entries(raw)) _viewport(entry)];
}

MatrixViewport _viewport(String entry) {
  final separator = entry.lastIndexOf(':');
  if (separator <= 0) {
    throw CliUsageException('--viewports entry "$entry" is not name:WxH');
  }
  final name = entry.substring(0, separator).trim();
  final size = entry.substring(separator + 1).trim().split('x');
  final width = size.length == 2 ? double.tryParse(size[0]) : null;
  final height = size.length == 2 ? double.tryParse(size[1]) : null;
  if (name.isEmpty ||
      width == null ||
      height == null ||
      !width.isFinite ||
      !height.isFinite ||
      width <= 0 ||
      height <= 0) {
    throw CliUsageException(
      '--viewports entry "$entry" is not name:WxH with finite positive numbers',
    );
  }
  return MatrixViewport(name, width, height);
}

/// The brightness axis, or both.
List<MatrixBrightness> _brightnesses(String? raw) {
  if (raw == null) return PresentationMatrixSpec.defaultBrightnesses;
  return <MatrixBrightness>[
    for (final entry in _entries(raw))
      switch (entry) {
        'light' => MatrixBrightness.light,
        'dark' => MatrixBrightness.dark,
        final unknown => throw CliUsageException(
          '--brightness "$unknown": expected light or dark',
        ),
      },
  ];
}

/// The animation axis from the `both|on|off` switch.
List<bool> _animationModes(String? raw) => switch (raw) {
  null || 'both' => PresentationMatrixSpec.defaultAnimationModes,
  'on' => const <bool>[false],
  'off' => const <bool>[true],
  final unknown => throw CliUsageException(
    '--animations "$unknown": expected both, on or off',
  ),
};

/// Splits a comma list, rejecting an empty entry.
List<String> _entries(String raw) {
  final entries = <String>[
    for (final entry in raw.split(','))
      if (entry.trim().isNotEmpty) entry.trim(),
  ];
  if (entries.isEmpty) {
    throw CliUsageException('expected at least one comma-separated entry');
  }
  return entries;
}
