import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/theme_patterns.dart';

/// `ThemeSpec` — the design-system descriptor the theme emitter builds from
/// (ZCG-010 / issue #65).
///
/// The contract under test: a [ThemeSpec] is a pure, const-constructible value
/// that carries the ordered design tokens in declaration order, defaulting to
/// the empty token set. The token order is the field order of the emitted
/// `ZfaThemeSpec`, so it is pinned here rather than inferred downstream.
void main() {
  group('ThemeSpec', () {
    test('defaults to an empty token set', () {
      const spec = ThemeSpec();
      expect(spec.tokens, isEmpty);
    });

    test('carries the design tokens in declaration order', () {
      const spec = ThemeSpec(
        tokens: [
          PatternField(name: 'primary', type: 'int'),
          PatternField(name: 'fontFamily', type: 'String'),
          PatternField(name: 'spacingSmall', type: 'double'),
        ],
      );

      expect(spec.tokens.map((t) => t.name), [
        'primary',
        'fontFamily',
        'spacingSmall',
      ]);
      expect(spec.tokens.map((t) => t.type), ['int', 'String', 'double']);
    });

    test('is const-constructible over a fixed token list', () {
      const a = ThemeSpec(
        tokens: [PatternField(name: 'primary', type: 'int')],
      );
      const b = ThemeSpec(
        tokens: [PatternField(name: 'primary', type: 'int')],
      );
      expect(a.tokens, b.tokens);
      expect(a.tokens.single.name, 'primary');
    });
  });
}
