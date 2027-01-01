import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/theme_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/theme/theme_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the theme emitter (issue #2099).
///
/// The theme plugin emits a `@ZorphyValue` token class plus a reactive
/// ThemeService through its real `emitThemeSpec` path. Two cases: a full token
/// set (happy) and a single token (edge — the minimal token list).
void main() {
  const happy = ThemeSpec(
    tokens: [
      PatternField(name: 'primary', type: 'int'),
      PatternField(name: 'background', type: 'int'),
      PatternField(name: 'fontFamily', type: 'String'),
      PatternField(name: 'fontSizeBody', type: 'double'),
      PatternField(name: 'spacingSmall', type: 'double'),
      PatternField(name: 'spacingLarge', type: 'double'),
    ],
  );

  test('happy path — full token set emits the theme spec', () {
    recordGoldenSource(
      plugin: 'theme',
      caseName: 'happy',
      emit: () => ThemePlugin(spec: happy).emitThemeSpec(),
    );
  });

  test('edge — single token emits the minimal theme spec', () {
    recordGoldenSource(
      plugin: 'theme',
      caseName: 'edge',
      emit: () => ThemePlugin(
        spec: const ThemeSpec(
          tokens: [PatternField(name: 'primary', type: 'int')],
        ),
      ).emitThemeSpec(),
    );
  });
}
