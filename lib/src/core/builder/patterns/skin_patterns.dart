/// The accessibility-bearing UI vocabulary and the design-system ASSET
/// descriptor the skin emitters build from (ZCG-010 / issues #66 and #69).
///
/// A [UiNode] is the generator-facing shape of one widget in a feature's view
/// tree: the widget kind, the children it wraps, and the three semantics
/// fields the issue names — `semanticsLabel`, `semanticsRole` and
/// `excludeFromSemantics`. Accessibility is *emitted, not optional*: whether a
/// node must carry a label is derived from its [UiNodeKind], so a caller cannot
/// forget a flag and silently drop the requirement.
///
/// A [SkinSpec] is the generator-facing shape of an app's asset surface: the
/// entries a `pubspec.yaml` declares, the asset constants they resolve to, and
/// the font families the pubspec names. The plugin is a pure function of this
/// value, so the constant set lives in exactly one place.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'skin_patterns.zorphy.dart';

/// One widget kind a [UiNode] can describe.
///
/// The interactive kinds are exactly the three the issue's acceptance criterion
/// names; [isInteractive] is the single source of truth the ZFA_A11Y_LABEL audit reads.
enum UiNodeKind {
  /// A labelled push button.
  button,

  /// A button whose content is an icon, so it has no visible text to read.
  iconButton,

  /// A text input the user types into.
  textField,

  /// A static run of text.
  text,

  /// A static image.
  image,

  /// A layout wrapper with no semantics of its own.
  container,

  /// A custom widget registered by `@ZfaWidgetComponent(contractId: ...)`.
  ///
  /// The generator cannot see inside a custom widget, so it is opaque and
  /// non-interactive: it is never one of the a11y-bearing kinds and never fails
  /// ZFA_A11Y_LABEL on its own. A custom node carries the [UiNode.contractId] it was
  /// registered under (issue #70).
  custom;

  /// Whether a node of this kind is interactive, and therefore a11y-bearing.
  bool get isInteractive => switch (this) {
    button || iconButton || textField => true,
    text || image || container || custom => false,
  };

  /// Every interactive kind, in declaration order.
  static const Set<UiNodeKind> interactiveKinds = {
    button,
    iconButton,
    textField,
  };
}

/// The semantic role a [UiNode] exposes to the platform a11y tree.
///
/// [wireName] is the stable token the emitted `semanticsRole:` argument
/// carries, so a role is never emitted as a bare Dart enum instance.
enum UiSemanticsRole {
  /// A tappable control that performs an action.
  button('button'),

  /// A tappable control that navigates.
  link('link'),

  /// An editable text field.
  textField('textField'),

  /// A static image.
  image('image'),

  /// A checkable control.
  checkbox('checkbox'),

  /// A heading that structures the screen.
  heading('heading'),

  /// No role: the node is presentational.
  none('none');

  /// Creates a role with its wire [wireName].
  const UiSemanticsRole(this.wireName);

  /// The stable token this role is emitted as.
  final String wireName;
}

/// One widget in a feature's view tree, with its accessibility semantics.
@ZorphyValue()
class $UiNode {
  /// Creates a node over [name] and [kind].
  ///
  /// Every semantics field defaults to the absent value, so a node that omits
  /// them is visibly unlabelled rather than silently carrying a placeholder.
  const $UiNode({
    required this.name,
    required this.kind,
    this.semanticsLabel,
    this.semanticsRole,
    this.excludeFromSemantics = false,
    this.contractId,
    this.children = const [],
  });

  /// The widget's source name, e.g. `'submit'`.
  final String name;

  /// What kind of widget this node is.
  final UiNodeKind kind;

  /// The registration key for a [UiNodeKind.custom] widget, e.g.
  /// `'myapp.chart'` — the `contractId` of the
  /// `@ZfaWidgetComponent(contractId: ...)` it was registered under. Null for
  /// every built-in kind.
  final String? contractId;

  /// The label a screen reader announces, or null when none was declared.
  final String? semanticsLabel;

  /// The role exposed to the a11y tree, or null when none was declared.
  final UiSemanticsRole? semanticsRole;

  /// Whether the node is dropped from the a11y tree entirely.
  final bool excludeFromSemantics;

  /// The nodes this one wraps, in declaration order.
  final List<$UiNode> children;
}

/// The accessibility predicates a [UiNode] carries.
extension UiNodeSemantics on UiNode {
  /// Whether this node is interactive, and therefore a11y-bearing.
  bool get isInteractive => kind.isInteractive;

  /// Whether this node must carry a [semanticsLabel] to pass ZFA_A11Y_LABEL.
  ///
  /// A node needs a label exactly when it is interactive and kept in the a11y
  /// tree: an excluded node is out of the tree by construction, and a
  /// presentational node has nothing to announce. A blank label is missing, not
  /// a label. A [UiNodeKind.custom] node is opaque and non-interactive, so this
  /// is always false for it — `SemanticsAudit` decides a custom widget by its
  /// [contractId] registration instead.
  bool get needsSemanticsLabel =>
      isInteractive &&
      !excludeFromSemantics &&
      (semanticsLabel?.trim().isEmpty ?? true);
}

/// One asset entry as the pubspec declares it.
///
/// A declaration is kept alongside the resolved constants because verify needs
/// the DECLARATION to detect a gap: a declared directory whose files are all
/// gone expands to zero constants, and only the declaration can say that the
/// empty expansion is a missing asset rather than an empty design system.
@ZorphyValue()
class $SkinAssetDeclaration {
  /// Creates a declaration of [path]; [isDirectory] is true for the trailing
  /// slash form (`- assets/icons/`).
  const $SkinAssetDeclaration({required this.path, required this.isDirectory});

  /// The declared path, without the trailing slash.
  final String path;

  /// Whether the entry declares a directory of assets rather than one file.
  final bool isDirectory;
}

/// One typed asset constant: the emitted [name] and the asset [path] it holds.
@ZorphyValue()
class $SkinAsset {
  /// Creates an asset constant named [name] for [path].
  const $SkinAsset({required this.name, required this.path});

  /// The Dart identifier of the emitted `static const String`.
  final String name;

  /// The pubspec-relative asset path the constant holds.
  final String path;
}

/// One font family declared under `flutter: fonts:`.
@ZorphyValue()
class $SkinFont {
  /// Creates a font family named [family] over its font [assets] files, with
  /// the resolved constant [name] the emitter writes.
  const $SkinFont({
    required this.name,
    required this.family,
    required this.assets,
  });

  /// The Dart identifier of the emitted `<family>FontFamily` constant, already
  /// deduplicated against the asset constants and any earlier font family so
  /// the emitted `AppAssets` never carries a duplicate member.
  final String name;

  /// The family name the emitted constant holds (`Inter`, `Open Sans`, …).
  final String family;

  /// The declared font file paths, in declaration order.
  final List<String> assets;
}

/// One app's asset surface: what the pubspec declared, and what it resolves to.
@ZorphyValue()
class $SkinSpec {
  /// Creates a skin spec over the declared entries, resolved constants and
  /// font families.
  const $SkinSpec({
    required this.declared,
    required this.assets,
    required this.fonts,
  });

  /// Every declared entry (assets, declared directories and font files), in
  /// declaration order — the input `verify` checks against the tree.
  final List<SkinAssetDeclaration> declared;

  /// The resolved asset constants, in declaration order (a declared directory
  /// contributes its files sorted by path).
  final List<SkinAsset> assets;

  /// The declared font families, in declaration order.
  final List<SkinFont> fonts;
}

/// The constant name [path] derives to: the path below `assets/`, camel-cased,
/// with the extension dropped.
///
/// `assets/icons/arrow_left.svg` becomes `iconsArrowLeft`, and
/// `assets/images/logo.png` becomes `imagesLogo`. A name that cannot be a Dart
/// identifier (empty, digit-leading, or a reserved word) is prefixed so the
/// emitted class always compiles.
String skinAssetConstantName(String path) {
  final words = _identifierWords(path);
  if (words.isEmpty) return 'asset';
  final name = _camelCase(words);
  return _needsPrefix(name) ? 'asset${_upperFirst(name)}' : name;
}

/// The constant name a font [family] derives to, always suffixed with
/// `FontFamily`: `Inter` becomes `interFontFamily`, `Open Sans` becomes
/// `openSansFontFamily`.
String skinFontFamilyConstantName(String family) {
  final words = _identifierWords(family, stripExtension: false);
  final name = words.isEmpty ? 'font' : _camelCase(words);
  final guarded = _needsPrefix(name) ? 'asset${_upperFirst(name)}' : name;
  return '${guarded}FontFamily';
}

/// The identifier words of [value]: the leading `assets/` segment dropped,
/// the last segment's extension dropped (unless [stripExtension] is false —
/// a font family name is not a path and its dots are not an extension), and
/// everything split on separators.
List<String> _identifierWords(String value, {bool stripExtension = true}) {
  var path = value.replaceAll(r'\', '/').trim();
  if (path.startsWith('./')) path = path.substring(2);
  if (stripExtension && path.startsWith('assets/')) {
    path = path.substring('assets/'.length);
  }
  final segments = path
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .toList();
  if (segments.isEmpty) return const [];
  final last = segments.removeLast();
  final stem = stripExtension ? _stripExtension(last) : last;
  return [
    for (final segment in [...segments, stem])
      for (final word in segment.split(RegExp('[^A-Za-z0-9]+')))
        if (word.isNotEmpty) word.toLowerCase(),
  ];
}

/// Drops a file extension: everything after the last `.` in [last].
///
/// A dot at index 0 (`.well-known`) or with an empty stem keeps the segment
/// whole, so a leading dot is not treated as an extension mark.
String _stripExtension(String last) {
  final dot = last.lastIndexOf('.');
  return dot > 0 ? last.substring(0, dot) : last;
}

/// Joins [words] as `lowerCamelCase`, preserving digit runs as words.
///
/// Built with `join`, never a `StringBuffer`: the code_builder conformance gate
/// (ZCG-002) fails a `lib/` source that instantiates one.
String _camelCase(List<String> words) =>
    words.first + words.skip(1).map(_upperFirst).join();

String _upperFirst(String word) =>
    word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}';

/// Whether [name] must be prefixed before it can be a Dart identifier.
bool _needsPrefix(String name) =>
    name.isEmpty ||
    RegExp(r'^[0-9]').hasMatch(name) ||
    _reservedWords.contains(name);

/// Dart's reserved words plus the built-in identifiers a member may not shadow.
const Set<String> _reservedWords = {
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'typedef',
  'var',
  'void',
  'when',
  'while',
  'with',
  'yield',
};
