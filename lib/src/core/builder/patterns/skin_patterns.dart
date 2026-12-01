/// The design-system ASSET descriptor the skin emitter builds from (ZCG-010 /
/// issue #69).
///
/// A [SkinSpec] is the generator-facing shape of an app's asset surface: the
/// entries a `pubspec.yaml` declares, the asset constants they resolve to, and
/// the font families the pubspec names. The plugin is a pure function of this
/// value, so the constant set lives in exactly one place.
library;

/// One asset entry as the pubspec declares it.
///
/// A declaration is kept alongside the resolved constants because verify needs
/// the DECLARATION to detect a gap: a declared directory whose files are all
/// gone expands to zero constants, and only the declaration can say that the
/// empty expansion is a missing asset rather than an empty design system.
class SkinAssetDeclaration {
  /// Creates a declaration of [path]; [isDirectory] is true for the trailing
  /// slash form (`- assets/icons/`).
  const SkinAssetDeclaration({required this.path, required this.isDirectory});

  /// The declared path, without the trailing slash.
  final String path;

  /// Whether the entry declares a directory of assets rather than one file.
  final bool isDirectory;
}

/// One typed asset constant: the emitted [name] and the asset [path] it holds.
class SkinAsset {
  /// Creates an asset constant named [name] for [path].
  const SkinAsset({required this.name, required this.path});

  /// The Dart identifier of the emitted `static const String`.
  final String name;

  /// The pubspec-relative asset path the constant holds.
  final String path;
}

/// One font family declared under `flutter: fonts:`.
class SkinFont {
  /// Creates a font family named [family] over its font [assets] files.
  const SkinFont({required this.family, required this.assets});

  /// The family name the emitted constant holds (`Inter`, `Open Sans`, …).
  final String family;

  /// The declared font file paths, in declaration order.
  final List<String> assets;
}

/// One app's asset surface: what the pubspec declared, and what it resolves to.
class SkinSpec {
  /// Creates a skin spec over the declared entries, resolved constants and
  /// font families.
  const SkinSpec({
    this.declared = const [],
    this.assets = const [],
    this.fonts = const [],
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
  final words = _identifierWords(family);
  final name = words.isEmpty ? 'font' : _camelCase(words);
  final guarded = _needsPrefix(name) ? 'asset${_upperFirst(name)}' : name;
  return '${guarded}FontFamily';
}

/// The identifier words of [value]: the leading `assets/` segment dropped, the
/// last segment's extension dropped, and everything split on separators.
List<String> _identifierWords(String value) {
  var path = value.replaceAll(r'\', '/').trim();
  if (path.startsWith('./')) path = path.substring(2);
  if (path.startsWith('assets/')) path = path.substring('assets/'.length);
  final segments = path
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .toList();
  if (segments.isEmpty) return const [];
  final last = segments.removeLast();
  final dot = last.lastIndexOf('.');
  final stem = dot > 0 ? last.substring(0, dot) : last;
  return [
    for (final segment in [...segments, stem])
      for (final word in segment.split(RegExp('[^A-Za-z0-9]+')))
        if (word.isNotEmpty) word.toLowerCase(),
  ];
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
