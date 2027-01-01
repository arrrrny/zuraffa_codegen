import 'dart:io';

import 'package:test/test.dart';

/// The golden-test inventory ratchet (issue #2099) — the golden-test twin of
/// the compiles-clean gate inventory
/// (`test/release/compiles_clean_inventory_test.dart:31-34`).
///
/// Every plugin directory under `lib/src/plugins/` must ship a golden test at
/// the flat path `test/plugins/<plugin>_golden_test.dart`, and the count is
/// floored at 32 so a plugin can never ship without a golden again. The
/// failure message names the missing plugin(s) and the floor, exactly like the
/// compiles-clean gate names the removed gate.
///
/// The `.golden` expected-output files live under
/// `test/plugins/golden/<plugin>/<case>/<output>.golden` and are read by the
/// per-plugin golden tests through `test/support/plugin_golden_harness.dart`;
/// this inventory pins the test files, not the fixtures.
void main() {
  group('plugin golden inventory', () {
    test('every plugin directory has a golden test and the floor holds', () {
      final pluginDirs = Directory('lib/src/plugins')
          .listSync()
          .whereType<Directory>()
          .map(
            (Directory dir) =>
                dir.uri.pathSegments.where((s) => s.isNotEmpty).last,
          )
          .toSet();

      final offenders = <String>[];
      for (final plugin in pluginDirs) {
        if (!File('test/plugins/${plugin}_golden_test.dart').existsSync()) {
          offenders.add('$plugin -> test/plugins/${plugin}_golden_test.dart');
        }
      }

      expect(
        offenders,
        isEmpty,
        reason:
            'A plugin golden test was removed. The floor is $_goldenFloor '
            '(${_goldenFloorExamples.join(', ')}); add the golden test for a '
            'new emitter in the same PR that adds the plugin, and only raise '
            'the floor.',
      );

      final present = pluginDirs
          .where(
            (String plugin) =>
                File('test/plugins/${plugin}_golden_test.dart').existsSync(),
          )
          .length;

      expect(
        present,
        greaterThanOrEqualTo(_goldenFloor),
        reason:
            'A plugin golden test was removed. The floor is $_goldenFloor; '
            'add the golden test for a new emitter in the same PR that adds '
            'the plugin, and only raise the floor.',
      );
    });
  });
}

/// The plugins that have a golden test today (the 32 under `lib/src/plugins/`).
/// Raising this number is the point of the rule; lowering it is how a test
/// gets deleted without anyone noticing.
const int _goldenFloor = 32;

const List<String> _goldenFloorExamples = <String>[
  'controller',
  'entity',
  'form',
  'i18n',
  'mock',
  'presenter',
  'repository',
  'view',
];
