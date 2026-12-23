import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The in-process backend: real tester gestures, contract-keyed tree reads
/// and frame pumping instead of sleeping.
void main() {
  final widget = emitTesting()['lib/src/testing/zfa_widget_e2e_driver.dart']!;

  group('ZfaWidgetE2eDriver', () {
    test('is a channel driver over a WidgetTester', () {
      expect(
        widget,
        contains('final class ZfaWidgetE2eDriver extends ZfaE2eChannelDriver'),
      );
      expect(widget, contains('final WidgetTester tester;'));
      expect(widget, contains('final ZfaE2eProbe? probes;'));
    });

    test('refuses the state plane without probes', () {
      expect(widget, contains('if (probes == null) {'));
      expect(widget, contains('throw ZfaE2eUnavailable('));
    });
  });

  group('ZfaWidgetE2eUi', () {
    test('resolves a contract by its zfa: key, either spelling', () {
      expect(
        widget,
        contains('final class ZfaWidgetE2eUi implements ZfaE2eUi'),
      );
      expect(
        widget,
        contains("find.byKey(ValueKey<String>('zfa:\$contractId'))"),
      );
      expect(widget, contains("contractId.startsWith('zfa.')"));
    });

    test('collects contract-keyed nodes depth first', () {
      expect(widget, contains('List<ZfaE2eNode> _collect(Element element)'));
      expect(widget, contains('final rawId = raw.substring(\'zfa:\'.length);'));
      expect(
        widget,
        contains(
          "final contractId = rawId.startsWith('zfa.') ? rawId : 'zfa.\$rawId';",
        ),
      );
    });

    test('drives real gestures and pumps frames', () {
      expect(widget, contains('await _tester.tap(finder);'));
      expect(widget, contains('await _tester.enterText(editable, text);'));
      expect(widget, contains('await _tester.pumpAndSettle();'));
      expect(widget, contains('await Scrollable.ensureVisible(element);'));
      expect(widget, isNot(contains('Future.delayed')));
    });

    test('waits by pumping until the contract appears', () {
      expect(widget, contains('final budget = timeout ?? _driver.timeout;'));
      expect(widget, contains('final watch = Stopwatch()..start();'));
      expect(widget, contains('if (watch.elapsed >= budget) {'));
      expect(
        widget,
        contains('await _tester.pump(const Duration(milliseconds: 16));'),
      );
    });
  });
}
