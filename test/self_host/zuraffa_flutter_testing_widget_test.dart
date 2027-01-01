import 'dart:io';

import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Extract a method body (signature through its closing brace) from emitted
/// [source] by declaration name, so assertions stay scoped to one method and
/// cannot accidentally match a sibling (e.g. `_element`'s protocol error vs
/// `select`'s). Calls are indented 4+ and contain `=`, so the 2-space
/// declaration line with no `=` before the name is unique.
String _methodBody(String source, String name) {
  final lines = source.split('\n');
  var start = -1;
  final decl = RegExp(r'^  \S[^\n(]*?\b' + RegExp.escape(name) + r'\s*\(');
  for (var i = 0; i < lines.length; i++) {
    if (decl.hasMatch(lines[i])) {
      start = i;
      break;
    }
  }
  expect(
    start,
    greaterThanOrEqualTo(0),
    reason: 'declaration of $name not found',
  );
  final text = lines.sublist(start).join('\n');
  final open = text.indexOf('{');
  var depth = 0;
  for (var k = open; k < text.length; k++) {
    if (text[k] == '{') depth++;
    if (text[k] == '}') {
      depth--;
      if (depth == 0) return text.substring(open, k + 1);
    }
  }
  throw StateError('unbalanced braces for $name');
}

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
      // issue 2111: key -> contractId normalization is shared and contract:-aware
      // (matches ZfaFlutterXrayDriver._contractIdOf): contract:X -> X,
      // zfa:X -> zfa.X, zfa.X -> zfa.X.
      expect(widget, contains('String? _normalizeContractId(String raw)'));
      expect(widget, contains("raw.startsWith('contract:')"));
      expect(widget, contains("'zfa.\${raw.substring('zfa:'.length)}"));
      expect(widget, contains("raw.startsWith('zfa.')"));
      expect(
        _methodBody(widget, '_nodeFor'),
        contains('_normalizeContractId(key.value)'),
      );
    });

    test('drives real gestures and pumps frames', () {
      expect(widget, contains('await _tester.tap(finder);'));
      expect(widget, contains('await _tester.enterText(editable, text);'));
      expect(widget, contains('await _tester.pumpAndSettle();'));
      expect(widget, contains('await Scrollable.ensureVisible(element);'));
      expect(widget, isNot(contains('Future.delayed')));
    });

    // Mutation survivor: builtin.if_0 at
    // lib/src/self_host/zuraffa_flutter_testing_widget.dart:401 negated the
    // scrollable guard
    // (`if (Scrollable.maybeOf(element) != null)` -> `if (!(...))`), which
    // skipped the scroll for a scrollable contract — and ran it for a
    // non-scrollable one — while the bare `ensureVisible` assertion still
    // matched. Pin the exact guard around the scroll and forbid the negated
    // form (issue #1704).
    test('scrolls a contract into view only inside a scrollable', () {
      expect(
        widget,
        contains(r'''
    final element = finder.evaluate().first;
    if (Scrollable.maybeOf(element) != null) {
      await Scrollable.ensureVisible(element);
      await _tester.pumpAndSettle();
    }'''),
      );
      expect(
        widget,
        isNot(contains('if (!(Scrollable.maybeOf(element) != null)) {')),
      );
    });

    test('scrolls an element into view only when it has a scrollable', () {
      // Mutation survivor: builtin.op.neq_0 at
      // lib/src/self_host/zuraffa_flutter_testing_widget.dart:401 inverted the
      // guard (`Scrollable.maybeOf(element) != null` -> `== null`), which
      // skipped the scroll for a scrollable element and ran it for a
      // non-scrollable one; the old substring assertion on
      // `Scrollable.ensureVisible` still matched. Pin the exact emitted guard
      // and forbid the inverted form (issue #1705).
      expect(widget, contains('if (Scrollable.maybeOf(element) != null) {'));
      expect(
        widget,
        isNot(contains('if (Scrollable.maybeOf(element) == null) {')),
      );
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

    // Issue 1707: a timeout explains itself from the last describe probe,
    // collecting every String entry of `pendingTasks` and skipping the rest.
    // Emptying the collection literal (`pending = <String>[]`) passed the
    // suite, so pin the comprehension itself.
    test('reports the pending task names collected on timeout', () {
      expect(widget, contains("final tasks = described['pendingTasks'];"));
      expect(widget, contains('if (tasks is List<Object?>) {'));
      expect(
        widget,
        contains('''
        pending = <String>[
          for (final task in tasks)
            if (task is String) task,
        ];'''),
      );
      expect(widget, contains('pendingTasks: pending,'));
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

    test('declares _timeout operation and timeout as required positional parameters', () {
      // The emitted signature is the contract this method's body
      // depends on: emptying the `required:` list would drop the
      // parameters the body uses, and a body-only assertion would not
      // notice. Pin the signature itself so the change cannot pass
      // silently. (Mutation survivor: builtin.list.clear_0 on the
      // `required:` list of the `_timeout` method.)
      final signature = RegExp(
        r'Future<ZfaE2eTimeout> _timeout\(([\s\S]*?)\)\s*async',
      ).firstMatch(widget);
      expect(signature, isNotNull, reason: 'the emitted _timeout method');
      final params = signature!.group(1)!;
      expect(params, contains('String operation'));
      expect(params, contains('Duration timeout'));
      expect(params, isNot(contains('String? operation')));
      expect(params, isNot(contains('Duration? timeout')));
    });

    // Issue 2111: a zero-match option must raise ZfaE2eProtocolError naming the
    // contract and option — not a raw StateError from `candidates.first`. The
    // ambiguous (>1) refusal is unchanged.
    test('select throws a protocol error when the option matches nothing', () {
      final select = _methodBody(widget, 'select');
      expect(select, contains('final count = candidates.evaluate().length;'));
      expect(select, contains('if (count == 0) {'));
      expect(select, contains('throw ZfaE2eProtocolError('));
      expect(select, contains("'ui.select'"));
      expect(select, contains("'target': contractId"));
      expect(select, contains("'option': option"));
      expect(select, contains(r'no option "$option" found for "$contractId"'));
      // the empty-match branch fires before the ambiguous-guess refusal
      expect(
        select.indexOf('if (count == 0)'),
        lessThan(select.indexOf('refusing to guess')),
      );
    });

    // Issue 2111: `_nodeFor` must reject an unattached / zero-size render box,
    // not just an absent size — the old guard read `hasSize` without
    // `attached`.
    test('_nodeFor requires an attached, sized render box', () {
      final nodeFor = _methodBody(widget, '_nodeFor');
      expect(nodeFor, contains('renderObject.attached'));
      expect(nodeFor, contains('renderObject.hasSize'));
      expect(
        nodeFor,
        isNot(contains('renderObject is RenderBox && renderObject.hasSize')),
        reason: 'the guard must require attached, not only hasSize',
      );
    });

    // Issue 2111: `_finder` maps a bare contractId to the contract:<id> key
    // (canonical, per the driver) and still resolves the zfa: spellings.
    test('_finder maps a bare contractId to the contract: key', () {
      final finder = _methodBody(widget, '_finder');
      expect(finder, contains("'contract:\$contractId'"));
      expect(finder, contains("'zfa:\$rest'"));
      // a zfa.-prefixed id is looked up under both the zfa.<rest> and zfa:<rest> keys
      expect(finder, contains(r"contractId.startsWith('zfa.')"));
    });

    // Issue 2111: `_textUnder` stops at a nested contract key so nested
    // subtrees are collected once, not re-walked for every ancestor (O(N^2)).
    test('_textUnder stops at nested contract keys instead of re-walking', () {
      final textUnder = _methodBody(widget, '_textUnder');
      expect(textUnder, contains('hasContractKey'));
      expect(
        textUnder,
        contains(r'if (!isRoot && hasContractKey(node)) return;'),
      );
    });
  });

  group('issue 2665: _normalizeContractId preserves dotted ids (defect 4)', () {
    test('a bare dotted id is preserved (not dropped) and zfa.-dotted is not double-prefixed', () async {
      final normalize = _extractFunction(
        widget,
        'String? _normalizeContractId(String raw)',
      );
      final observed = await _runNormalizeContractId(normalize);
      expect(
        observed['foo.bar'],
        'foo.bar',
        reason: 'a bare dotted id must be preserved, not return null (dropped)',
      );
      expect(
        observed['zfa.foo.bar'],
        'zfa.foo.bar',
        reason:
            'an already-qualified zfa. dotted id is preserved verbatim, '
            'never double-prefixed',
      );
      expect(
        observed['zfa:foo.bar'],
        'zfa.foo.bar',
        reason: 'the zfa: colon form converts to the dotted zfa. form',
      );
      expect(
        observed['contract:foo.bar'],
        'foo.bar',
        reason:
            'the contract: dotted id reduces to its bare dotted form '
            '(resolved by the finder)',
      );
    });
  });
}

/// Extracts one declared function (signature through its closing brace).
String _extractFunction(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, isNot(-1), reason: 'emitted source declares no $signature');
  var depth = 0;
  for (var index = start; index < source.length; index++) {
    final char = source[index];
    if (char == '{') {
      depth++;
    } else if (char == '}') {
      depth--;
      if (depth == 0) {
        return source.substring(start, index + 1);
      }
    }
  }
  fail('unbalanced braces in $signature');
}

/// Runs the extracted `_normalizeContractId` against dotted inputs in a spawned
/// Dart isolate; returns input -> observed value (`NULL` for null).
Future<Map<String, String?>> _runNormalizeContractId(
  String normalizeBody,
) async {
  final dir = Directory.systemTemp.createTempSync('zcg_norm_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  final probe = File('${dir.path}/normalize_probe.dart');
  probe.writeAsStringSync('''
$normalizeBody

void main() {
  for (final raw in <String>[
    'foo.bar',
    'zfa.foo.bar',
    'zfa:foo.bar',
    'contract:foo.bar',
  ]) {
    print('\$raw=\${_normalizeContractId(raw) ?? 'NULL'}');
  }
}
''');
  final run = await Process.run(Platform.resolvedExecutable, [probe.path]);
  expect(
    run.exitCode,
    0,
    reason: 'normalize probe failed:\n${run.stdout}\n${run.stderr}',
  );
  final observed = <String, String?>{};
  for (final line in (run.stdout as String).split('\n')) {
    final eq = line.indexOf('=');
    if (eq <= 0) continue;
    final key = line.substring(0, eq);
    final val = line.substring(eq + 1);
    observed[key] = val == 'NULL' ? null : val;
  }
  return observed;
}
