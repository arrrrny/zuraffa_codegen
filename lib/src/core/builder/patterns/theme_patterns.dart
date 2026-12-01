/// The design-system descriptor the theme emitter builds from (ZCG-010 /
/// issue #65).
///
/// A [ThemeSpec] is the generator-facing shape of a design system: the ordered
/// design tokens (color / typography / spacing) that become the fields of the
/// emitted `@ZorphyValue ZfaThemeSpec`, plus the reactive surface the
/// `ThemeService` exposes (a mode, a high-contrast flag and a platform-
/// brightness source). The plugin is a pure function of this value, so the
/// token set lives in exactly one place.
library;

import 'common_patterns.dart';

/// One design system's tokens and reactive theme surface.
class ThemeSpec {
  /// The ordered design tokens, in declaration order.
  ///
  /// Each [PatternField] becomes one `final` field of the emitted
  /// `ZfaThemeSpec` value class — color tokens are typically `int`, typography
  /// and spacing tokens `double`/`String` — so the token's Dart type is carried
  /// on the field, never inferred.
  final List<PatternField> tokens;

  /// Creates a theme spec over [tokens].
  const ThemeSpec({this.tokens = const []});
}
