import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The extension-backed UI plane: every operation is one `ext.zuraffa.*`
/// request, and a wait that does not settle reports the live state.
void main() {
  final api = emitTesting()['lib/src/testing/zfa_e2e_driver.dart']!;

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

    test('waits app-side, then re-reads the node', () {
      expect(api, contains("'action': 'waitFor',"));
      expect(api, contains("'target': contractId,"));
      expect(api, contains('throw await _timeout('));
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

    test('waits idle through the app hook', () {
      expect(api, contains("'action': 'waitIdle',"));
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
  });
}
