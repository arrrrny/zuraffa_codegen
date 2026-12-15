/// The declarative matrix behind `zfa test --matrix`
/// (arrrrny/zuraffa_codegen#741).
///
/// One [PresentationMatrixSpec] crosses the axes the global QA harness runs
/// every generated presentation test over: locale (with its text direction and
/// text scale), viewport, brightness and the `disableAnimations` accessibility
/// flag. The screen and codec registry under test are the [test] spec the
/// document and visual suites already consume.
library;

import 'presentation_test_spec.dart';

/// The text direction a locale renders in.
enum MatrixTextDirection {
  /// Left-to-right (`en-US`, `de-DE`, `ja-JP`).
  ltr,

  /// Right-to-left (`ar-SA`, `he-IL`, `fa-IR`).
  rtl,
}

/// One locale cell: the tag, its direction and the text scale it renders at.
///
/// [textScale] is the "long language" axis: `de-DE` at `1.3` expands every
/// label the way the longest German strings do, which is what surfaces an
/// overflow a `1.0` run hides.
final class MatrixLocale {
  /// Creates a locale cell.
  const MatrixLocale(
    this.tag, {
    this.direction = MatrixTextDirection.ltr,
    this.textScale = 1,
  });

  /// The BCP-47 tag (`en-US`).
  final String tag;

  /// The direction the locale renders in.
  final MatrixTextDirection direction;

  /// The text scale multiplier.
  final double textScale;

  /// The label this cell carries in the generated test.
  String get label => textScale == 1 ? tag : '$tag@${textScale}x';
}

/// One viewport cell: a name and its logical size.
final class MatrixViewport {
  /// Creates a viewport cell.
  const MatrixViewport(this.name, this.width, this.height);

  /// The name used in the generated test's labels.
  final String name;

  /// The logical width.
  final double width;

  /// The logical height.
  final double height;

  /// The cell's label.
  String get label => '$name(${width.toInt()}x${height.toInt()})';
}

/// The brightness axis.
enum MatrixBrightness {
  /// Light theme.
  light,

  /// Dark theme.
  dark,
}

/// One axis-cross of the QA matrix.
final class PresentationMatrixSpec {
  /// Creates a matrix.
  const PresentationMatrixSpec({
    required this.test,
    this.locales = defaultLocales,
    this.viewports = defaultViewports,
    this.brightnesses = defaultBrightnesses,
    this.animationModes = defaultAnimationModes,
    this.goldens = false,
    this.goldenDirectory,
  });

  /// The presentation test the matrix drives.
  final PresentationTestSpec test;

  /// The locale axis.
  final List<MatrixLocale> locales;

  /// The viewport axis.
  final List<MatrixViewport> viewports;

  /// The brightness axis.
  final List<MatrixBrightness> brightnesses;

  /// The `disableAnimations` axis: `false` animates, `true` disables.
  final List<bool> animationModes;

  /// Whether each cell records and compares a golden.
  final bool goldens;

  /// Where the per-cell goldens live; defaults beside the generated test.
  final String? goldenDirectory;

  /// The default locale axis: three LTR shapes plus RTL Arabic.
  static const List<MatrixLocale> defaultLocales = <MatrixLocale>[
    MatrixLocale('en-US'),
    MatrixLocale('de-DE', textScale: 1.3),
    MatrixLocale('ja-JP'),
    MatrixLocale('ar-SA', direction: MatrixTextDirection.rtl),
  ];

  /// The default viewport axis: phone, tablet and desktop.
  static const List<MatrixViewport> defaultViewports = <MatrixViewport>[
    MatrixViewport('mobile_narrow', 320, 640),
    MatrixViewport('tablet', 1024, 1366),
    MatrixViewport('macos_desktop', 1440, 900),
  ];

  /// The default brightness axis.
  static const List<MatrixBrightness> defaultBrightnesses = <MatrixBrightness>[
    MatrixBrightness.light,
    MatrixBrightness.dark,
  ];

  /// The default animation axis: animations on and `disableAnimations` on.
  static const List<bool> defaultAnimationModes = <bool>[false, true];

  /// The number of cells this matrix runs.
  int get cellCount =>
      locales.length *
      viewports.length *
      brightnesses.length *
      animationModes.length;

  /// The directory per-cell goldens live in.
  String get resolvedGoldenDirectory =>
      goldenDirectory ?? '${test.resolvedGoldenDirectory}/matrix';
}
