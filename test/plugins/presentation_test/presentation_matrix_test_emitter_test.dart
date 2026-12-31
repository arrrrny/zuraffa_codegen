import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_matrix_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_matrix_test_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

/// `PresentationMatrixTestEmitter` emits the global QA matrix suite
/// (arrrrny/zuraffa_codegen#741).
void main() {
  const presentation = PresentationTestSpec(
    groupName: 'AgentWorkspaceUi',
    screenPath: 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
    registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    registryClass: 'AgentWorkspaceUiCodecRegistry',
    visual: true,
  );
  const emitter = PresentationMatrixTestEmitter();

  String emit([PresentationMatrixSpec? spec]) =>
      emitter.emit(spec ?? const PresentationMatrixSpec(test: presentation));

  group('PresentationMatrixTestEmitter', () {
    test('emits a valid, deterministic compilation unit', () {
      final source = emit();

      expect(source, emit());
      expect(parseString(content: source).errors, isEmpty);
    });

    test('imports the Flutter test and renderer surfaces', () {
      final source = emit();

      expect(
        source,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
      expect(source, contains("import 'package:zuraffa_ui/zfa.dart';"));
      expect(source, isNot(contains('package:zuraffa_ui_testing/')));
      expect(source, contains('Finder _byContractId(String contractId)'));
      expect(source, contains('Future<void> _pumpUiScreen('));
    });

    test('crosses every axis: 48 cells for the defaults', () {
      final source = emit();

      expect(
        RegExp(r'\n  _MatrixCell\(').allMatches(source).length,
        PresentationMatrixSpec.defaultLocales.length *
            PresentationMatrixSpec.defaultViewports.length *
            PresentationMatrixSpec.defaultBrightnesses.length *
            PresentationMatrixSpec.defaultAnimationModes.length,
      );
      expect(source, contains("'en-US'"));
      expect(source, contains("'de-DE'"));
      expect(source, contains("'ja-JP'"));
      expect(source, contains("'ar-SA'"));
      expect(source, contains('TextDirection.rtl'));
      expect(source, contains('Brightness.dark'));
    });

    test('every cell asserts RTL direction and no overflow', () {
      final source = emit();

      expect(source, contains('tester.takeException()'));
      expect(source, contains('overflowed in'));
      expect(source, contains('Directionality.of('));
      expect(source, contains('TextDirection.rtl'));
      expect(source, contains('RTL cell'));
      expect(source, contains('findsOneWidget'));
    });

    test('every cell records its accessibility text', () {
      final source = emit();

      expect(source, contains('_textByContractId'));
      expect(source, contains('does not expose'));
      expect(source, contains('getSemantics'));
      expect(source, contains('tester.ensureSemantics()'));
      expect(source, contains('semanticsHandle.dispose'));
    });

    test('imports dart:ui only when a golden scenario is emitted', () {
      expect(emit(), isNot(contains("import 'dart:ui'")));
      expect(
        emitter.emit(
          const PresentationMatrixSpec(test: presentation, goldens: true),
        ),
        contains("import 'dart:ui' as ui;"),
      );
    });

    test('adds the flutter/rendering import only for the goldens scenario', () {
      // OffsetLayer appears in the emitted golden test, so a goldens matrix
      // needs the rendering import; a non-goldens matrix must not gain an
      // unused one (#2157).
      expect(
        emit(),
        isNot(contains("import 'package:flutter/rendering.dart';")),
      );
      expect(
        emitter.emit(
          const PresentationMatrixSpec(test: presentation, goldens: true),
        ),
        contains("import 'package:flutter/rendering.dart';"),
      );
    });

    test('emits no golden scenario unless asked', () {
      expect(emit(), isNot(contains('matches its golden')));
      expect(emit(), isNot(contains('UPDATE_GOLDENS')));
    });

    test('emits a per-cell golden behind the explicit flag', () {
      final source = emitter.emit(
        const PresentationMatrixSpec(test: presentation, goldens: true),
      );

      expect(source, contains('matches its golden'));
      expect(source, contains("Platform.environment['UPDATE_GOLDENS'] != '1'"));
      expect(source, contains('test/presentation/dynamic_ui/goldens/matrix'));
      expect(source, contains('cell.label.replaceAll'));
    });

    test('a narrowed matrix emits exactly its one cell', () {
      final source = emitter.emit(
        const PresentationMatrixSpec(
          test: presentation,
          locales: [MatrixLocale('fr-FR')],
          viewports: [MatrixViewport('watch', 200, 200)],
          brightnesses: [MatrixBrightness.light],
          animationModes: [false],
        ),
      );

      expect(RegExp(r'\n  _MatrixCell\(').allMatches(source).length, 1);
      expect(source, contains("'fr-FR'"));
      expect(source, contains("'watch'"));
      // The cell list is `const`, so a `const` on each entry is
      // `unnecessary_const` under the consumer lint set (#794).
      expect(source, contains('Size(200.0, 200.0)'));
      expect(source, contains('Brightness.light'));
    });

    test('refuses a registry class that is not a Dart identifier', () {
      const malformed = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry<T>',
        visual: true,
      );

      expect(
        () => emitter.emit(const PresentationMatrixSpec(test: malformed)),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.name,
            'name',
            'registryClass',
          ),
        ),
      );
    });

    test('escapes quotes, dollars and line breaks in the group name', () {
      const multiline = PresentationTestSpec(
        groupName: "Agent's \$Workspace\nUi",
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
        registryClass: 'AgentWorkspaceUiCodecRegistry',
        visual: true,
      );
      final source = emitter.emit(
        const PresentationMatrixSpec(test: multiline),
      );

      expect(source, contains(r"Agent\'s \$Workspace\nUi"));
      expect(parseString(content: source).errors, isEmpty);
    });
  });
}
