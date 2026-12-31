/// The global QA matrix emitter behind `zfa test --matrix`
/// (arrrrny/zuraffa_codegen#741).
///
/// Emits one Flutter test suite that crosses every axis of a
/// [PresentationMatrixSpec] and, for each cell, proves the generated
/// presentation renders without overflow, keeps every codec-registry
/// contract id on screen, exposes its text to the screen reader, asserts the
/// cell actually rendered right-to-left when the locale is RTL, and (opt-in)
/// matches a per-cell golden. Overflow is read through
/// `tester.takeException()` before and after settling: a Flutter overflow
/// reports as a paint-time exception, so a cell that overflows its viewport
/// fails instead of passing quietly.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import 'presentation_matrix_spec.dart';
import 'presentation_visual_test_harness.dart';

/// Emits the matrix suite for one [PresentationMatrixSpec].
final class PresentationMatrixTestEmitter {
  /// Creates an emitter.
  const PresentationMatrixTestEmitter();

  /// The generated test library for [spec].
  String emit(PresentationMatrixSpec spec, {String? packageName}) {
    return CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..directives.addAll([
            Directive.import('dart:convert'),
            Directive.import('dart:io'),
            if (spec.goldens) Directive.import('dart:ui', as: 'ui'),
            Directive.import('package:flutter/widgets.dart'),
            // The emitted golden test reads the root layer as OffsetLayer,
            // which lives in rendering.dart, not widgets.dart (#2157).
            if (spec.goldens)
              Directive.import('package:flutter/rendering.dart'),
            Directive.import('package:flutter_test/flutter_test.dart'),
            Directive.import(
              'package:zorphy_annotation/zorphy_annotation.dart',
            ),
            Directive.import('package:zuraffa_core/durable.dart'),
            Directive.import('package:zuraffa_core/runtime.dart'),
            Directive.import('package:zuraffa_ui/zfa.dart'),
            Directive.import(
              spec.test.registryImport(packageName: packageName),
            ),
          ])
          ..body.add(Code(_body(spec))),
      ),
    );
  }

  String _body(PresentationMatrixSpec spec) => _template
      .replaceAll('{{GROUP}}', _literal(spec.test.groupName))
      .replaceAll('{{SCREEN}}', _literal(spec.test.screenPath))
      .replaceAll('{{REGISTRY}}', _registryClass(spec.test.registryClass))
      .replaceAll('{{CELLS}}', _cells(spec))
      .replaceAll('{{GOLDEN_TEST}}', spec.goldens ? _goldenTest : '')
      .replaceAll('{{GOLDEN_DIR}}', _literal(spec.resolvedGoldenDirectory));

  /// The `_cells` literal: one constructor call per axis cross, in axis order.
  static String _cells(PresentationMatrixSpec spec) {
    final cells = <String>[];
    for (final locale in spec.locales) {
      for (final viewport in spec.viewports) {
        for (final brightness in spec.brightnesses) {
          for (final animations in spec.animationModes) {
            cells.add(
              '    _MatrixCell('
              "'${_literal(locale.tag)}', "
              'TextDirection.${locale.direction.name}, '
              '${_double(locale.textScale)}, '
              "'${_literal(viewport.name)}', "
              'Size(${_double(viewport.width)}, '
              '${_double(viewport.height)}), '
              'Brightness.${brightness.name}, '
              '$animations),',
            );
          }
        }
      }
    }
    return cells.join('\n');
  }

  /// [value] as a Dart double literal (`1` -> `1.0`).
  static String _double(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}.0' : '$value';

  /// A Dart identifier: the template splices it as a type name and reads
  /// `.codecs` off it, so anything else is an [ArgumentError] instead of an
  /// uncompilable test with no actionable error.
  static final RegExp _identifier = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

  static String _registryClass(String value) {
    if (!_identifier.hasMatch(value)) {
      throw ArgumentError.value(
        value,
        'registryClass',
        'is not a Dart identifier; the emitted test uses it as a type name',
      );
    }
    return value;
  }

  static String _literal(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll('\r', r'\r')
      .replaceAll('\n', r'\n');

  /// The optional per-cell golden scenario.
  static const String _goldenTest = r'''
      testWidgets('matches its golden', (tester) async {
        _sizeView(tester, cell.size);
        await _pumpWorkspace(
          tester,
          screen,
          textDirection: cell.direction,
          textScale: cell.textScale,
          brightness: cell.brightness,
          disableAnimations: cell.disableAnimations,
        );
        final layer = tester.binding.renderViews.first.debugLayer;
        if (layer is! OffsetLayer) {
          throw TestFailure(
            'the root layer is ${layer.runtimeType}, not an OffsetLayer',
          );
        }
        final viewport = tester.view.physicalSize;
        final image = await tester.runAsync(
          () => layer.toImage(Offset.zero & viewport, pixelRatio: 1),
        );
        expect(image, isNotNull);
        final bytes = await tester.runAsync(
          () => image!.toByteData(format: ui.ImageByteFormat.png),
        );
        expect(bytes, isNotNull);
        final rendered = bytes!.buffer.asUint8List(
          bytes.offsetInBytes,
          bytes.lengthInBytes,
        );
        final slug = cell.label.replaceAll(RegExp('[^A-Za-z0-9_-]+'), '_');
        final golden = File('{{GOLDEN_DIR}}/$slug.png');
        if (!golden.existsSync()) {
          if (Platform.environment['UPDATE_GOLDENS'] != '1') {
            fail(
              'missing golden ${golden.path}; '
              'run with UPDATE_GOLDENS=1 to record it',
            );
          }
          golden.parent.createSync(recursive: true);
          golden.writeAsBytesSync(rendered);
          return;
        }
        expect(
          rendered,
          equals(golden.readAsBytesSync()),
          reason:
              'golden drifted: delete ${golden.path} and re-record it with '
              'UPDATE_GOLDENS=1',
        );
      });
''';

  static const String _template =
      '''
$visualTestHarnessCore
/// One axis-cross of the QA matrix.
final class _MatrixCell {
  const _MatrixCell(
    this.tag,
    this.direction,
    this.textScale,
    this.viewport,
    this.size,
    this.brightness,
    this.disableAnimations,
  );

  final String tag;
  final TextDirection direction;
  final double textScale;
  final String viewport;
  final Size size;
  final Brightness brightness;
  final bool disableAnimations;

  String get label =>
      '\$tag/\$viewport/\${brightness.name}/'
      'disableAnimations=\$disableAnimations/\${textScale}x';
}

const List<_MatrixCell> _cells = <_MatrixCell>[
{{CELLS}}
];

void main() {
  final screenPath = _resolvePath('{{SCREEN}}');
  late Map<String, Object?> wire;
  late UiScreenDocument screen;

  UiScreenDocument parse(Map<String, Object?> payload) =>
      switch (const UiScreenBoundaryParser().parse(payload)) {
        BoundaryOk<UiScreenDocument>(:final value) => value,
        BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
          'document rejected: '
          '\${violations.map((violation) => violation.path).join(', ')}',
        ),
      };

  setUpAll(() {
    wire =
        jsonDecode(File(screenPath).readAsStringSync()) as Map<String, Object?>;
    screen = parse(wire);
  });

  for (final cell in _cells) {
    group('{{GROUP}} \${cell.label}', () {
      testWidgets('renders without overflow', (tester) async {
        _sizeView(tester, cell.size);
        await _pumpWorkspace(
          tester,
          screen,
          textDirection: cell.direction,
          textScale: cell.textScale,
          brightness: cell.brightness,
          disableAnimations: cell.disableAnimations,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'overflowed in \${cell.label}',
        );
        for (final contractId in {{REGISTRY}}.codecs.keys) {
          expect(
            _byContractId(contractId),
            findsOneWidget,
            reason: '"\$contractId" is not rendered in \${cell.label}',
          );
        }
        if (cell.direction == TextDirection.rtl) {
          expect(
            Directionality.of(
              tester.element(_byContractId(screen.root.contractId)),
            ),
            TextDirection.rtl,
            reason: 'RTL cell \${cell.label} rendered LTR',
          );
        }
        expect(
          tester.takeException(),
          isNull,
          reason: 'overflowed in \${cell.label} after settling',
        );
      });

      testWidgets('exposes its text to the screen reader', (tester) async {
        final semanticsHandle = tester.ensureSemantics();
        // flutter_test verifies every handle BEFORE tear-downs run, so a
        // tearDown-registered dispose still fails the test: dispose here.
        try {
          _sizeView(tester, cell.size);
          await _pumpWorkspace(
            tester,
            screen,
            textDirection: cell.direction,
            textScale: cell.textScale,
            brightness: cell.brightness,
            disableAnimations: cell.disableAnimations,
          );
          final texts = _textByContractId(wire['root']);
          expect(texts, isNotEmpty);
          for (final entry in texts.entries) {
            final rendered = find.descendant(
              of: _byContractId(entry.key),
              matching: find.text(entry.value),
            );
            expect(
              rendered,
              findsWidgets,
              reason:
                  '\${entry.key} does not render "\${entry.value}" in '
                  '\${cell.label}',
            );
            final semantics = tester.getSemantics(rendered.first);
            expect(
              semantics.label,
              contains(entry.value),
              reason:
                  '\${entry.key} does not expose "\${entry.value}" in '
                  '\${cell.label}',
            );
          }
        } finally {
          semanticsHandle.dispose();
        }
      });
{{GOLDEN_TEST}}    });
  }
}
''';
}
