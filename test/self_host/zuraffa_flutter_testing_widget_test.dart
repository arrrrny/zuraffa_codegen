import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The in-process backend: real tester gestures, contract-keyed tree reads
/// and frame pumping instead of sleeping.
void main() {
  final widget = emitTesting()['test/src/testing/zfa_widget_e2e_driver.dart']!;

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

    // Issue 1445 finding 7: select must resolve the option inside the opened
    // control and reject an ambiguous match, not tap the last matching text in
    // the whole tree (which could hit a different widget and leave the field
    // unchanged).
    test('select scopes the option to the control and rejects ambiguity', () {
      expect(
        widget,
        isNot(contains('find.text(option).last')),
        reason: 'the whole-tree .last pick is gone',
      );
      expect(widget, contains('find.descendant('));
      expect(widget, contains('of: _finder(contractId)'));
      expect(widget, contains('refusing to guess'));
      expect(
        widget,
        contains('if (candidates.evaluate().length > 1) {'),
        reason: 'an ambiguous option match must be rejected, not guessed',
      );
    });

    // Issue 1701 mutation survivor: builtin.if_0 negated the missing-contract
    // guard in `_element`, so a missing contract was returned/tapped while an
    // existing one threw. The old substring assertions never pinned the guard.
    test('throws a protocol error when a contract is missing from the tree', () {
      expect(
        widget,
        contains(
          'if (finder.evaluate().isEmpty) {\n'
          '      throw ZfaE2eProtocolError(\n'
          "        'ui',\n"
          '        const <String, Object?>{},\n'
          "        detail: 'contract \$contractId is not in the widget tree',\n"
          '      );\n'
          '    }\n'
          '    return finder.evaluate().first;',
        ),
        reason: 'the _element guard must throw for a contract not in the tree',
      );
      expect(
        widget,
        isNot(contains('if (!(finder.evaluate().isEmpty)) {')),
        reason: 'the negated guard would silently return a missing contract',
      );
    });
  });
}
