/// Regression guard for #2585: two source-form defects on `master` failed the
/// release gate (`dart format --set-exit-if-changed lib bin test` and
/// `dart analyze lib bin test --fatal-infos`) and blocked the 8.0.0-dev.73
/// publish.
///
/// These are SOURCE-FORM defects, not behaviour. A behavioural mirror would
/// pass on the unfixed tree — the package still compiles (the CFE picks one of
/// the two identical `_navigateProbe` extensions) and the directive order does
/// not change runtime behaviour — which would make it a mask. The regression
/// is therefore the gate itself: the real formatter and analyzer over the exact
/// files the issue names, asserted clean.
///
/// * `lib/src/make/make_runner.dart` — the `export` sat after the `part`
///   (`export_directive_after_part_directive`, exit 65 under `dart format`).
/// * `lib/src/app/xray_seam_factory.dart` — `_navigateProbe` was defined in
///   both `XrayProbeEmitterExtra` and `XrayUiProbeEmitter`
///   (`ambiguous_extension_member_access`, exit 3 under `dart analyze`).
library;

import 'dart:io';

import 'package:test/test.dart';

import '../support/package_root.dart';

/// Runs the real `dart` tool for [arguments] from the package root and returns
/// its result — the same tool and working directory the release gate uses.
ProcessResult _runDart(List<String> arguments) {
  final root = packageRoot();
  return Process.runSync(
    Platform.resolvedExecutable,
    arguments,
    workingDirectory: root.path,
  );
}

String _output(ProcessResult result) => '${result.stdout}\n${result.stderr}';

void main() {
  test(
    'make_runner.dart exports precede its part (format and analyze clean)',
    () {
      const file = 'lib/src/make/make_runner.dart';
      const directiveCode = 'export_directive_after_part_directive';

      final format = _runDart([
        'format',
        '--output=none',
        '--set-exit-if-changed',
        file,
      ]);
      expect(
        format.exitCode,
        0,
        reason:
            'make_runner.dart is not dart format clean — the export must '
            'precede the part directive:\n'
            '${_output(format)}',
      );

      final analyze = _runDart(['analyze', '--fatal-infos', file]);
      expect(
        analyze.exitCode,
        0,
        reason:
            'dart analyze --fatal-infos reports issues in make_runner.dart '
            '— the export must precede the part directive:\n'
            '${_output(analyze)}',
      );
      expect(
        _output(analyze),
        isNot(contains(directiveCode)),
        reason:
            'make_runner.dart still reports $directiveCode:\n'
            '${_output(analyze)}',
      );
    },
  );

  test(
    'xray_seam_factory.dart has no ambiguous extension member (analyze clean)',
    () {
      const file = 'lib/src/app/xray_seam_factory.dart';
      const ambiguousCode = 'ambiguous_extension_member_access';

      final analyze = _runDart(['analyze', '--fatal-infos', file]);
      expect(
        analyze.exitCode,
        0,
        reason:
            'dart analyze --fatal-infos reports issues in '
            'xray_seam_factory.dart — the _navigateProbe extension is '
            'ambiguous:\n'
            '${_output(analyze)}',
      );
      expect(
        _output(analyze),
        isNot(contains(ambiguousCode)),
        reason:
            'xray_seam_factory.dart still reports $ambiguousCode '
            '— _navigateProbe is defined in two extensions:\n'
            '${_output(analyze)}',
      );
    },
  );
}
