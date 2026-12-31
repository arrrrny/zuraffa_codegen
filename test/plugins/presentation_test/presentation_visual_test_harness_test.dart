import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_visual_test_harness.dart';

/// The support half of the emitted visual suite: every helper the scenario
/// groups call must be declared here, and the half must stop at `main()` so the
/// emitter's scenario string starts with it.
void main() {
  test('declares every support symbol the scenario groups call', () {
    for (final symbol in <String>[
      'final class _RecordingController',
      'final class _MapPatch',
      'ZorphyPatch<Object> _decodePatch',
      'String _resolvePath',
      'List<String> _contractIds',
      'Map<String, String> _textByContractId',
      'Iterable<UiNode> _nodes',
      'Finder _byContractId',
      'Future<void> _pumpUiScreen',
      'Element _singleContractMarker',
      'void _expectContractVisible',
      'void _sizeView',
      'Future<void> _pumpWorkspace',
      'Future<void> _pumpWire',
    ]) {
      expect(visualTestHarness, contains(symbol));
    }
  });

  test('stops at main(), leaving the scenario groups to the emitter', () {
    expect(visualTestHarness, endsWith('\n'));
    expect(visualTestHarness, isNot(contains('void main()')));
    expect(visualTestHarness, isNot(contains('group(')));
  });

  test('reads the media query from the live view and threads the brightness '
      'into the shad theme', () {
    expect(
      visualTestHarness,
      contains('MediaQueryData.fromView(tester.view)'),
      reason:
          'the harness builds MediaQueryData from scratch instead of '
          'inheriting the test view size (#2157)',
    );
    expect(visualTestHarness, contains('.copyWith('));
    expect(
      visualTestHarness,
      contains('brightness: effective.platformBrightness'),
      reason:
          'the shad theme stays light-only and ignores the brightness '
          'axis (#2157)',
    );
  });
}
