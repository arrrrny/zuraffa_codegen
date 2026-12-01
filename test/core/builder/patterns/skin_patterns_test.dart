import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';

/// The skin descriptor's identifier rules (ZCG-010 / issue #69).
///
/// The constant names are the emitted `AppAssets` member names, so they are a
/// contract: a rename here renames every call site, and a name that is not a
/// Dart identifier is a class that does not compile.
void main() {
  group('skinAssetConstantName', () {
    test('camel-cases the path below assets/', () {
      expect(skinAssetConstantName('assets/images/logo.png'), 'imagesLogo');
      expect(
        skinAssetConstantName('assets/icons/arrow_left.svg'),
        'iconsArrowLeft',
      );
      expect(skinAssetConstantName('assets/logo.png'), 'logo');
    });

    test('normalizes separators, extensions and a trailing slash', () {
      expect(skinAssetConstantName('assets/img/app-logo.png'), 'imgAppLogo');
      expect(skinAssetConstantName('assets//splash/'), 'splash');
      expect(skinAssetConstantName('assets/images/Loader.GIF'), 'imagesLoader');
    });

    test('guards a name that cannot be an identifier', () {
      expect(skinAssetConstantName('assets/2.0x/logo.png'), 'asset20xLogo');
      expect(skinAssetConstantName('assets/class.png'), 'assetClass');
      expect(skinAssetConstantName('assets/'), 'asset');
      expect(skinAssetConstantName(''), 'asset');
    });
  });

  group('skinFontFamilyConstantName', () {
    test('suffixes the camel-cased family with FontFamily', () {
      expect(skinFontFamilyConstantName('Inter'), 'interFontFamily');
      expect(skinFontFamilyConstantName('Open Sans'), 'openSansFontFamily');
      expect(skinFontFamilyConstantName('IBM-Plex'), 'ibmPlexFontFamily');
    });

    test('guards a family name that cannot start an identifier', () {
      expect(skinFontFamilyConstantName('2 Plex'), 'asset2PlexFontFamily');
      expect(skinFontFamilyConstantName('  '), 'fontFontFamily');
    });
  });
}
