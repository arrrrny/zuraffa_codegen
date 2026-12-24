import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The generated suite: one E2E function against both backends, plus the
/// protocol-level checks that do not need a widget tree.
void main() {
  final suite = emitTesting()['test/testing/zfa_e2e_driver_test.dart']!;

  group('the generated suite', () {
    test('runs the same function against both backends', () {
      expect(suite, contains('one E2E test runs green against both backends'));
      expect(suite, contains('Future<void> _runE2eSuite(ZfaE2eDriver driver)'));
      expect(suite, contains('_runE2eSuite(await _widgetBackend(tester));'));
      expect(suite, contains('_runE2eSuite(await _vmBackend(tester));'));
    });

    test('the VM backend is the real driver over one fake client', () {
      expect(
        suite,
        contains('ZfaVmServiceE2eDriver.withClient(_FakeVmClient('),
      );
      expect(
        suite,
        contains('return ZfaWidgetE2eDriver(tester, probes: _FakeApp().call);'),
      );
    });

    test('exercises every plane of the API', () {
      for (final call in <String>[
        'driver.describe()',
        'driver.seedStore(_products,',
        'driver.queryStore(_products)',
        "driver.dispatch('RefreshProducts')",
        'driver.navigate(',
        'driver.waitForTaskIdle(',
        "driver.ui.waitFor('zfa.button.save')",
        "driver.ui.readText('zfa.label.count')",
        "driver.ui.tap('zfa.button.save')",
        "driver.ui.enterText('zfa.form.name', 'hello')",
        "driver.ui.toggle('zfa.toggle.active')",
        "driver.ui.select('zfa.select.color', 'blue')",
        "driver.ui.scrollTo('zfa.button.far')",
        'driver.ui.tree()',
        'driver.ui.diff(before: before)',
        'driver.ui.waitIdle()',
      ]) {
        expect(suite, contains(call), reason: 'the suite never runs $call');
      }
    });

    test('pins the label-count assertion after the save tap', () {
      // The mutant `builtin.function.arg2_0` swaps the readText arguments on
      // this line (issue #1758): the generated suite must still carry the
      // exact `'1'` expectation, which a swapped-argument emission drops.
      expect(
        suite,
        contains("expect(await driver.ui.readText('zfa.label.count'), '1');"),
        reason:
            'the suite must assert the count is 1 after tapping save; '
            'a swapped-argument readText emission would drop this assertion',
      );
    });

    test('the first save tap is asserted to produce count 1', () {
      // The mutation survivor removed this assertion from the generated
      // template and the suite still passed: the old 'exercises every plane'
      // check only proved the readText call exists, which the '0' assertion
      // before the tap also satisfies. Pin the adjacency instead — the first
      // tap must be followed by the assertion that it produced count 1.
      const tap = "await driver.ui.tap('zfa.button.save');";
      const counted =
          "expect(await driver.ui.readText('zfa.label.count'), '1');";
      final firstTap = suite.indexOf(tap);
      expect(firstTap, isNot(-1), reason: 'the suite never taps save');
      final afterFirstTap = suite.substring(firstTap + tap.length);
      expect(
        afterFirstTap,
        contains(counted),
        reason: 'the first save tap is not asserted to have produced count 1',
      );
    });

    test('pins the URI, the isolate and the timeout contracts', () {
      expect(suite, contains("Uri.parse('http://127.0.0.1:1234/abc=/')"));
      expect(
        suite,
        contains("selectMainFlutterIsolate(isolates), 'isolates/3'"),
      );
      expect(suite, contains('on ZfaE2eTimeout catch (timeout)'));
      expect(suite, contains("expect(timeout.route, '/');"));
    });
  });
}
