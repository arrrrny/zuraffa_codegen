import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The extension-backed UI plane: every operation is one `ext.zuraffa.*`
/// request, and a wait that does not settle reports the live state.
void main() {
  final api = emitTestingSingle(); // reassembled single facade (lossless from the #1865 split)

  group('ZfaE2eExtensionUi', () {
    test('reads the tree and diffs against the last one', () {
      expect(
        api,
        contains('final class ZfaE2eExtensionUi implements ZfaE2eUi'),
      );
      expect(
        api,
        contains("final answer = _answer('tree', await _driver.call('tree'));"),
      );
      expect(api, contains('return _lastTree = node;'));
      expect(api, contains('final previous = before ?? _lastTree;'));
    });

    test('declares the optional before parameter diff compares against', () {
      // Mutation survivor #1515: the UI emitter's diff descriptor carries
      // optional: [_named('before', 'ZfaE2eNode?')]. Its emitted body reads
      // `before ?? _lastTree`, so dropping the optional named parameter leaves
      // the generated class uncompilable, and no other assertion here notices.
      // This one pins the declaration.
      final result = parseString(content: api, throwIfDiagnostics: false);
      expect(result.errors, isEmpty);
      final ui = result.unit.declarations
          .whereType<ClassDeclaration>()
          .singleWhere(
            (c) => c.namePart.typeName.lexeme == 'ZfaE2eExtensionUi',
          );
      final diff = ui.body.members.whereType<MethodDeclaration>().singleWhere(
        (m) => m.name.lexeme == 'diff',
      );
      final before = diff.parameters!.parameters.singleWhere(
        (p) => p.name?.lexeme == 'before',
        orElse: () => fail('diff lost its optional "before" parameter'),
      );
      expect(before.type?.toSource(), 'ZfaE2eNode?');
      expect(before.isNamed, isTrue);
    });

    test('waits app-side, then re-reads the node', () {
      expect(api, contains("'action': 'waitFor',"));
      expect(api, contains("'target': contractId,"));
      expect(api, contains('throw await _timeout('));
    });

    test('throws when the wait settled without the node', () {
      // Mutation survivor (issue #1521): builtin.op.eq_0 flips the emitted
      // `if (node == null)` guard at
      // lib/src/self_host/zuraffa_flutter_testing_api_ui.dart:71 to
      // `if (node != null)`, inverting the missing-node check. The
      // marker-only assertions above stay green under that mutation, so pin
      // the emitted guard and forbid its inverted form.
      expect(
        api,
        contains(r'''
    final node = (await tree()).find(contractId);
    if (node == null) {
      throw await _timeout(
        'ui.waitFor($contractId)',
        timeout,
        detail: 'the app reported the wait settled but the node is absent',
      );
    }
    return node;'''),
      );
      expect(
        api,
        isNot(contains('if (node != null) {')),
        reason: 'inverting the absent-node guard must not pass silently',
      );
    });

    test('sends every action through ui.act', () {
      for (final action in <String>[
        "'tap'",
        "'enterText'",
        "'toggle'",
        "'select'",
        "'scrollIntoView'",
      ]) {
        expect(
          api,
          contains(action),
          reason: 'the UI plane never sends $action',
        );
      }
      expect(api, contains("'action': action,"));
      expect(api, contains("'target': contractId,"));
      expect(api, contains('...payload,'));
    });

    test(
      'scrollTo keeps contractId a required positional in the implementation',
      () {
        // The emitted implementation must declare scrollTo with a required
        // positional String contractId, matching the ZfaE2eUi interface. A
        // mutation that drops it from the required list (the
        // builtin.list.clear_0 survivor) emits scrollTo() while the body still
        // references contractId — the mutant must not pass silently.
        expect(
          api,
          contains(r'''  Future<void> scrollTo(String contractId) {
    return _act('scrollIntoView', contractId, const <String, Object?>{});
  }'''),
          reason:
              'the UI plane drops scrollTo\'s required contractId parameter',
        );
        expect(
          api,
          isNot(
            contains(r'''  Future<void> scrollTo() {
    return _act('scrollIntoView', contractId, const <String, Object?>{});
  }'''),
          ),
          reason: 'scrollTo must not lose its required contractId parameter',
        );
      },
    );

    test('tap declares contractId as a required positional parameter', () {
      // Mutation survivor (issue #1523): builtin.list.clear_0 on the
      // `required:` list of the `tap` method at
      // lib/src/self_host/zuraffa_flutter_testing_api_ui.dart:102. Emptying
      // the list drops the `contractId` positional parameter the body reads,
      // yet the body-only assertions in the groups above still pass. Pin the
      // emitted signature itself so the change cannot pass silently.
      expect(
        api,
        contains('''
  @override
  Future<void> tap(String contractId) {
    return _act('tap', contractId, const <String, Object?>{});
  }'''),
      );
    });

    test('enterText declares contractId and text as required positionals', () {
      // Mutation survivor (issue #1524): builtin.list.clear_0 empties the
      // `required:` list of the enterText descriptor at
      // lib/src/self_host/zuraffa_flutter_testing_api_ui.dart:109. The emitted
      // method then drops both positionals its body still reads, while the
      // action-name assertions above stay green. Pin the emitted signature so
      // the change cannot pass silently.
      expect(
        api,
        contains('''
  @override
  Future<void> enterText(String contractId, String text) {
    return _act('enterText', contractId, <String, Object?>{'text': text});
  }'''),
      );
    });

    test('waits idle through the app hook', () {
      expect(api, contains("'action': 'waitIdle',"));
    });

    test('toggle declares its required contractId positional', () {
      // The generated toggle must still take the contract it acts on. A
      // survivor here (builtin.list.clear_0 on the descriptor's required
      // list) would emit `Future<void> toggle()` and drop the target.
      expect(api, contains('Future<void> toggle(String contractId) {'));
    });

    test('explains a timeout with route, contract ids and pending tasks', () {
      expect(
        api,
        contains("pending = _stringList(described['pendingTasks']);"),
      );
      expect(api, contains('visibleContractIds: visible,'));
      expect(api, contains('pendingTasks: pending,'));
    });

    test(
      'keeps _timeout\'s two required positionals (mutation-survivor #1531)',
      () {
        // The UI plane's `_timeout` must declare `operation` and `timeout` as
        // required positionals. A mutation that empties that list (the
        // builtin.list.clear_0 survivor) would silently widen the signature and
        // leave the body referencing undefined identifiers. The channel driver
        // carries its own identical-looking `_timeout` earlier in the file, so
        // scope the assertion to the ZfaE2eExtensionUi class declaration.
        final uiStart = api.indexOf('class ZfaE2eExtensionUi');
        expect(
          uiStart >= 0,
          isTrue,
          reason: 'ZfaE2eExtensionUi is not emitted',
        );
        final uiRegion = api.substring(uiStart);
        final sigStart = uiRegion.indexOf('Future<ZfaE2eTimeout> _timeout(');
        expect(
          sigStart >= 0,
          isTrue,
          reason: 'ZfaE2eExtensionUi._timeout is not emitted',
        );
        final signature = uiRegion.substring(sigStart, sigStart + 300);
        expect(
          signature,
          contains('String operation,'),
          reason: '_timeout lost the required `operation` positional',
        );
        expect(
          signature,
          contains('Duration timeout,'),
          reason: '_timeout lost the required `timeout` positional',
        );
      },
    );

    test('declares the optional detail parameter _timeout passes through', () {
      // Mutation survivor #1532: the UI emitter's _timeout descriptor carries
      // optional: [_named('detail', 'String?')]. Its emitted body calls
      // _timeout(..., detail: ...) and builds ZfaE2eTimeout(detail: detail),
      // so the generated signature must keep that optional named parameter;
      // dropping it leaves the generated class uncompilable, and no other
      // assertion here notices. This one pins the declaration.
      final result = parseString(content: api, throwIfDiagnostics: false);
      expect(result.errors, isEmpty);
      final ui = result.unit.declarations
          .whereType<ClassDeclaration>()
          .singleWhere(
            (c) => c.namePart.typeName.lexeme == 'ZfaE2eExtensionUi',
          );
      final timeout = ui.body.members
          .whereType<MethodDeclaration>()
          .singleWhere((m) => m.name.lexeme == '_timeout');
      final detail = timeout.parameters!.parameters.singleWhere(
        (p) => p.name?.lexeme == 'detail',
        orElse: () => fail('_timeout lost its optional "detail" parameter'),
      );
      expect(detail.type?.toSource(), 'String?');
    });

    // Issue #1534 mutation survivor: builtin.list.clear_0 empties the
    // filtering list literal in the emitted `_stringList` helper, so every
    // pending task id is dropped. The marker-only assertions above stay green
    // under that mutation, so pin the emitted helper verbatim and reject the
    // emptied literal.
    test('pins the _stringList helper filter literal', () {
      expect(
        api,
        contains(
          'List<String> _stringList(Object? value) {\n'
          '  return value is List<Object?>\n'
          '      ? <String>[\n'
          '          for (final item in value)\n'
          '            if (item is String) item,\n'
          '        ]\n'
          '      : const <String>[];\n'
          '}',
        ),
        reason: 'the _stringList helper must keep the string-filtering literal',
      );
      expect(
        api,
        isNot(
          contains(
            '  return value is List<Object?>\n'
            '      ? <String>[]\n'
            '      : const <String>[];',
          ),
        ),
        reason: 'emptying the _stringList literal must not pass silently',
      );
    });

    test('readText keeps its required contractId positional', () {
      // The mutant `builtin.list.clear_0` empties the required list on this
      // method; the emitted IMPL declaration would drop its positional
      // parameter and the body's `contractId` would dangle. Pin the impl
      // signature (the interface form has no `async`, so this targets the
      // implementation the mutant edits) so the change cannot pass silently
      // (#1522).
      expect(
        api,
        contains('Future<String?> readText(String contractId) async {'),
      );
    });

    test('declares _act action, contractId and payload as required positional parameters', () {
      // The emitted signature is the contract this method's body depends
      // on: emptying the `required:` list drops the parameters the body
      // reads, and a body-only assertion would not notice. Pin the
      // signature itself so the change cannot pass silently. (Mutation
      // survivor: builtin.list.clear_0 on the `required:` list of the
      // `_act` method.)
      final signature = RegExp(r'Future<void> _act\(([\s\S]*?)\)\s*async')
          .firstMatch(api);
      expect(signature, isNotNull, reason: 'the emitted _act method');
      final params = signature!.group(1)!;
      expect(params, contains('String action'));
      expect(params, contains('String contractId'));
      expect(params, contains('Map<String, Object?> payload'));
      expect(params, isNot(contains('String? action')));
      expect(params, isNot(contains('String? contractId')));
      expect(params, isNot(contains('Map<String, Object?>? payload')));
    });
  });
}
