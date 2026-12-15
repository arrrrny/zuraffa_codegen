import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_matrix_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

/// `PresentationMatrixSpec` declares the QA matrix's axes
/// (arrrrny/zuraffa_codegen#741).
void main() {
  const presentation = PresentationTestSpec(
    groupName: 'AgentWorkspaceUi',
    screenPath: 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
    registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    registryClass: 'AgentWorkspaceUiCodecRegistry',
    visual: true,
  );

  group('PresentationMatrixSpec', () {
    test(
      'the defaults are the four locales, three viewports and both axes',
      () {
        const spec = PresentationMatrixSpec(test: presentation);

        expect(spec.locales.map((locale) => locale.tag), [
          'en-US',
          'de-DE',
          'ja-JP',
          'ar-SA',
        ]);
        expect(spec.locales.map((locale) => locale.direction), [
          MatrixTextDirection.ltr,
          MatrixTextDirection.ltr,
          MatrixTextDirection.ltr,
          MatrixTextDirection.rtl,
        ]);
        expect(spec.locales.map((locale) => locale.textScale), [1, 1.3, 1, 1]);
        expect(spec.viewports.map((viewport) => viewport.name), [
          'mobile_narrow',
          'tablet',
          'macos_desktop',
        ]);
        expect(spec.brightnesses, [
          MatrixBrightness.light,
          MatrixBrightness.dark,
        ]);
        expect(spec.animationModes, [false, true]);
        expect(spec.goldens, isFalse);
      },
    );

    test('cellCount is the product of every axis', () {
      const spec = PresentationMatrixSpec(test: presentation);

      expect(spec.cellCount, 4 * 3 * 2 * 2);
    });

    test('a narrowed matrix counts only its own cells', () {
      const spec = PresentationMatrixSpec(
        test: presentation,
        locales: [MatrixLocale('fr-FR')],
        viewports: [MatrixViewport('watch', 200, 200)],
        brightnesses: [MatrixBrightness.light],
        animationModes: [false],
      );

      expect(spec.cellCount, 1);
    });

    test('labels carry the axis values that distinguish a cell', () {
      expect(const MatrixLocale('ar-SA').label, 'ar-SA');
      expect(
        const MatrixLocale(
          'de-DE',
          direction: MatrixTextDirection.rtl,
          textScale: 1.3,
        ).label,
        'de-DE@1.3x',
      );
      expect(
        const MatrixViewport('tablet', 1024, 1366).label,
        'tablet(1024x1366)',
      );
    });

    test('the default golden directory hangs off the screen test', () {
      const spec = PresentationMatrixSpec(test: presentation);

      expect(
        spec.resolvedGoldenDirectory,
        'test/presentation/dynamic_ui/goldens/matrix',
      );
    });

    test('an explicit golden directory wins', () {
      const spec = PresentationMatrixSpec(
        test: presentation,
        goldenDirectory: 'test/visual_baselines/matrix',
      );

      expect(spec.resolvedGoldenDirectory, 'test/visual_baselines/matrix');
    });
  });
}
