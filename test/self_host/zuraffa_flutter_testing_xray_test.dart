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
      reason: '#1860/#1926: normalizeId strips the zfa: prefix and re-attaches it with the canonical dot',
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

  test('_contractIdOf normalizes zfa: to the canonical dotted prefix and '
      'preserves zfa., through one shared helper', () {
    final driver =
        emitTesting()['lib/src/testing/zfa_flutter_xray_driver.dart']!;
    // Collapse whitespace so the assertions do not depend on formatter layout.
    final flat = driver.replaceAll(RegExp(r'\s+'), ' ');

    // One shared helper, defined once and used by both the ValueKey path and
    // the Semantics label path (issue #1926 acceptance item 1).
    expect(flat, contains(r'String? normalizeId(String value) {'));
    expect(flat, contains(r'return normalizeId(key.value);'));
    expect(flat, contains(r'return normalizeId(label);'));

    // zfa:foo.bar -> zfa.foo.bar: the zfa: prefix is kept, re-attached with
    // the canonical dot (issue #1926).
    expect(
      flat,
      contains(
        r"if (value.startsWith('zfa:')) { return 'zfa.${value.substring('zfa:'.length)}'; }",
      ),
    );
    // zfa.foo.bar -> zfa.foo.bar: the canonical prefix is preserved, not
    // stripped — the #1926 bug. The emitting branch keeps an explanatory
    // comment, so assert the full emitted form (whitespace-flattened).
    expect(
      flat,
      contains(
        r"if (value.startsWith('zfa.')) { return value; // already-qualified "
        r'zfa. — preserve verbatim, never double-prefix }',
      ),
    );
    // contract:btn.ok -> btn.ok still works (backward compatibility).
    expect(flat, contains(r"return value.substring('contract:'.length);"));

    // The buggy unconditional strips are gone from both paths.
    expect(flat, isNot(contains(r"return value.substring('zfa.'.length);")));
    expect(flat, isNot(contains(r"return label.substring('zfa:'.length);")));
    expect(flat, isNot(contains(r"label.startsWith('zfa:')")));
  });

  test('the dispatch error context carries the X-Ray pointer message '
      '(kills the arg4_0 stranded-message variant; arg4_1 / #2482 is a '
      'whitespace-only re-indent of the closing parens — equivalent for the '
      'formatted driver, not killable by this formatted assertion; #2482 '
      'stays open)', () {
    final driver =
        emitTesting()['lib/src/testing/zfa_flutter_xray_driver.dart']!;
    // Collapse whitespace so the assertion does not depend on formatter layout.
    final flat = driver.replaceAll(RegExp(r'\s+'), ' ');
    // The message must sit INSIDE the context ErrorDescription(...) — the
    // arg4_0 mutant empties it (`ErrorDescription(),` then a stray string), so
    // this fails while arg4_0 is in place and passes on the correct
    // emitter. (arg4_1 / #2482 is a whitespace-only re-indentation of the
    // closing parens — equivalent for the formatted driver, not killable by
    // this assertion; see the PR and #2482.)
    expect(
      flat,
      contains(
        'context: ErrorDescription( '
        "'while dispatching an X-Ray pointer event', )",
      ),
      reason:
          'the X-Ray dispatch error lost its ErrorDescription message '
          '(arg4_0 stranded-message mutant; arg4_1/#2482 is whitespace-equivalent)',
    );
  });

  test('xray emission is byte-deterministic', () {
    expect(emitTesting(), emitTesting());
  });

  test('#2110 the emitted driver guards unlaid-out boxes and releases '
      '_hitTests on a failed tap/longPress', () {
    final driver =
        emitTesting()['lib/src/testing/zfa_flutter_xray_driver.dart']!;
    final flat = driver.replaceAll(RegExp(r'\s+'), ' ');

    // _nodeFor must not touch localToGlobal/size on an unlaid-out box
    // (issue 2110: the `if (box != null)` guard threw on unlaid-out boxes).
    expect(
      flat,
      contains('if (box != null && box.attached && box.hasSize) {'),
      reason:
          '#2110: _nodeFor must check box.attached && box.hasSize '
          'before localToGlobal/size',
    );

    // _pointer must bail out on a box that is not attached or unlaid-out.
    expect(
      flat,
      contains('if (box == null || !box.attached || !box.hasSize) return;'),
      reason:
          '#2110: _pointer must check box.attached && box.hasSize '
          'before localToGlobal/size',
    );

    // tap/longPress release _hitTests[pointer] through try/finally, so a throw
    // between pointer-down and pointer-up cannot leak the entry forever.
    expect(
      flat,
      contains('try { await _pointer(element, down: true, pointer: pointer);'),
      reason: '#2110: tap/longPress must wrap the pointer-down in try/finally',
    );
    expect(
      flat,
      contains('finally { _hitTests.remove(pointer); }'),
      reason:
          '#2110: tap/longPress must remove _hitTests[pointer] in a finally',
    );
  });
}
