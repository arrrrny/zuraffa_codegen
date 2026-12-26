// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Paired test for `lib/src/self_host/zuraffa_flutter_testing_xray.dart`
/// (AGENTS.md rule 11).
///
/// The X-Ray driver emitter is a private part of the
/// `ZuraffaFlutterTestingEmitter` library, so it is exercised through the
/// public entry point: the driver and its widget test must both be emitted,
/// parse, carry the proof header, and respect the production constraint — the
/// driver file must not import `flutter_test` (no test dependency in the
/// shipped lib), while the emitted test file may.
void main() {
  test('the xray driver and its widget test are emitted and parse', () {
    final files = emitTesting();
    final driver = files['lib/src/testing/zfa_flutter_xray_driver.dart'];
    final test = files['test/testing/zfa_flutter_xray_driver_test.dart'];
    expect(driver, isNotNull, reason: 'the driver file is not emitted');
    expect(test, isNotNull, reason: 'the widget test file is not emitted');
    for (final path in <String>[
      'lib/src/testing/zfa_flutter_xray_driver.dart',
      'test/testing/zfa_flutter_xray_driver_test.dart',
    ]) {
      expect(
        parseString(
          content: files[path]!,
          throwIfDiagnostics: false,
        ).errors.isEmpty,
        isTrue,
        reason: '$path does not parse',
      );
      expect(
        files[path],
        contains(
          '// proof.v2 | package:zuraffa_flutter | layer:3 | '
          'source:zuraffa_core@8.0.0-dev.1',
        ),
      );
    }
  });

  test(
    'the driver is production-only: no flutter_test in lib/, test imports it',
    () {
      final files = emitTesting();
      final driver = files['lib/src/testing/zfa_flutter_xray_driver.dart']!;
      final test = files['test/testing/zfa_flutter_xray_driver_test.dart']!;
      expect(driver, isNot(contains('flutter_test')));
      expect(driver, contains('package:flutter/widgets.dart'));
      expect(test, contains('package:flutter_test/flutter_test.dart'));
    },
  );

  test('the driver exposes the injection surface and the release guard', () {
    final driver =
        emitTesting()['lib/src/testing/zfa_flutter_xray_driver.dart']!;
    for (final member in <String>[
      'final class ZfaFlutterXrayDriver',
      'WidgetsBinding.instance.rootElement',
      'hitTestInView',
      'mouseTracker.updateWithEvent',
      'FlutterError.reportError',
      'EditableTextState',
      'Scrollable.ensureVisible',
      'kReleaseMode',
      'Future<void> tap(',
      'Future<void> longPress(',
      'Future<void> enterText(',
      'Future<void> scrollIntoView(',
      'Future<void> waitIdle(',
    ]) {
      expect(driver, contains(member), reason: 'the driver is missing $member');
    }
    expect(
      driver,
      isNot(contains('handlePointerEvent')),
      reason: '#1860: no handlePointerEvent routing',
    );
    expect(
      driver,
      contains('buttons: 0'),
      reason: '#1860: PointerUpEvent must carry buttons: 0',
    );
    expect(
      driver,
      contains('kPrimaryButton'),
      reason: '#1860: PointerDownEvent should use kPrimaryButton',
    );
    expect(
      driver,
      contains('kLongPressTimeout'),
      reason: '#1860: longPress must hold kLongPressTimeout',
    );
    expect(
      driver,
      contains("startsWith('zfa:')"),
      reason: '#1860: _contractIdOf accepts zfa:',
    );
    expect(
      driver,
      contains("startsWith('zfa.')"),
      reason: '#1860: _contractIdOf accepts zfa.',
    );
    expect(
      driver,
      contains("substring('zfa:'.length)"),
      reason: '#1860: _contractIdOf strips the zfa: prefix',
    );
  });

  test(
    'the widget test walks a real tree, an overlay, and injects gestures',
    () {
      final test =
          emitTesting()['test/testing/zfa_flutter_xray_driver_test.dart']!;
      expect(test, contains('testWidgets('));
      expect(test, contains('ZfaFlutterXrayDriver'));
      expect(test, contains('showDialog'));
      expect(test, contains('enterText'));
      expect(test, contains('scrollIntoView'));
      expect(test, contains('waitIdle'));
      expect(test, isNot(contains('Future.delayed')));
    },
  );

  test('xray emission is byte-deterministic', () {
    expect(emitTesting(), emitTesting());
  });
}
