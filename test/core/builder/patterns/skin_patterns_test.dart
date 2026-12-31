import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';

/// `UiNode` / `UiNodeKind` / `UiSemanticsRole` — the accessibility-bearing UI
/// vocabulary (ZCG-010 / issue #66).
///
/// The contract under test: a [UiNode] is a pure, const-constructible value
/// carrying the three semantics fields the issue names — `semanticsLabel`,
/// `semanticsRole`, `excludeFromSemantics` — plus the children the audit walks.
/// Which kinds are interactive is a property of the kind, never of the node, so
/// a caller cannot opt a `button` out of the a11y requirement by forgetting a
/// flag.
void main() {
  group('UiNodeKind', () {
    test('names the interactive kinds the issue lists', () {
      expect(UiNodeKind.button.isInteractive, isTrue);
      expect(UiNodeKind.iconButton.isInteractive, isTrue);
      expect(UiNodeKind.textField.isInteractive, isTrue);
    });

    test('leaves the presentational kinds non-interactive', () {
      for (final kind in const [
        UiNodeKind.text,
        UiNodeKind.image,
        UiNodeKind.container,
      ]) {
        expect(kind.isInteractive, isFalse, reason: '$kind');
      }
    });

    test('exposes the set of interactive kinds', () {
      expect(UiNodeKind.interactiveKinds, {
        UiNodeKind.button,
        UiNodeKind.iconButton,
        UiNodeKind.textField,
      });
    });

    test('treats a custom widget as non-interactive', () {
      // A `@ZfaWidgetComponent(contractId: ...)` custom widget is opaque to the
      // generator: it is not one of the three a11y-bearing kinds, so it never
      // fails ZFA008 on its own (issue #70).
      expect(UiNodeKind.custom.isInteractive, isFalse);
      expect(UiNodeKind.interactiveKinds, isNot(contains(UiNodeKind.custom)));
    });
  });

  group('UiSemanticsRole', () {
    test('carries a stable wire name per role', () {
      expect(UiSemanticsRole.button.wireName, 'button');
      expect(UiSemanticsRole.textField.wireName, 'textField');
      expect(UiSemanticsRole.none.wireName, 'none');
    });
  });

  group('UiNode', () {
    test('defaults to no semantics and no children', () {
      const node = UiNode(name: 'submit', kind: UiNodeKind.button);

      expect(node.semanticsLabel, isNull);
      expect(node.semanticsRole, isNull);
      expect(node.excludeFromSemantics, isFalse);
      expect(node.children, isEmpty);
    });

    test('carries the three semantics fields', () {
      const node = UiNode(
        name: 'submit',
        kind: UiNodeKind.button,
        semanticsLabel: 'Submit order',
        semanticsRole: UiSemanticsRole.button,
        excludeFromSemantics: true,
      );

      expect(node.semanticsLabel, 'Submit order');
      expect(node.semanticsRole, UiSemanticsRole.button);
      expect(node.excludeFromSemantics, isTrue);
    });

    test('reports whether it is interactive from its kind', () {
      const button = UiNode(name: 'submit', kind: UiNodeKind.button);
      const text = UiNode(name: 'title', kind: UiNodeKind.text);

      expect(button.isInteractive, isTrue);
      expect(text.isInteractive, isFalse);
    });

    test('needs a semantics label exactly when it is interactive and kept', () {
      const labelled = UiNode(
        name: 'submit',
        kind: UiNodeKind.button,
        semanticsLabel: 'Submit order',
      );
      const unlabelled = UiNode(name: 'submit', kind: UiNodeKind.button);
      const excluded = UiNode(
        name: 'submit',
        kind: UiNodeKind.button,
        excludeFromSemantics: true,
      );
      const presentational = UiNode(name: 'title', kind: UiNodeKind.text);

      expect(labelled.needsSemanticsLabel, isFalse);
      expect(unlabelled.needsSemanticsLabel, isTrue);
      expect(excluded.needsSemanticsLabel, isFalse);
      expect(presentational.needsSemanticsLabel, isFalse);
    });

    test('treats a blank label as missing', () {
      const node = UiNode(
        name: 'submit',
        kind: UiNodeKind.button,
        semanticsLabel: '   ',
      );

      expect(node.needsSemanticsLabel, isTrue);
    });

    test('is const-constructible over a fixed child list', () {
      const a = UiNode(
        name: 'form',
        kind: UiNodeKind.container,
        children: [UiNode(name: 'submit', kind: UiNodeKind.button)],
      );
      const b = UiNode(
        name: 'form',
        kind: UiNodeKind.container,
        children: [UiNode(name: 'submit', kind: UiNodeKind.button)],
      );

      expect(a.children.single.name, b.children.single.name);
      expect(a.children.single.kind, UiNodeKind.button);
    });
  });

  // The skin descriptor's identifier rules (ZCG-010 / issue #69).
  //
  // The constant names are the emitted `AppAssets` member names, so they are a
  // contract: a rename here renames every call site, and a name that is not a
  // Dart identifier is a class that does not compile.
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

    test('keeps versioned dotted families distinct instead of truncating', () {
      expect(skinFontFamilyConstantName('Inter 4.0'), 'inter40FontFamily');
      expect(skinFontFamilyConstantName('Inter 4.1'), 'inter41FontFamily');
      expect(
        skinFontFamilyConstantName('Inter 4.0'),
        isNot(skinFontFamilyConstantName('Inter 4.1')),
      );
    });

    test('does not truncate a dotted family at its dot', () {
      expect(skinFontFamilyConstantName('M.Plus'), 'mPlusFontFamily');
    });
  });
}
