import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_bridge_handlers.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

void main() {
  group('XrayBridgeHandlers unit (#46)', () {
    test('tree parses the app root', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'root': {'id': 'n1', 'name': 'Scaffold'},
            }),
          ),
        ),
      );

      final node = await handlers.tree();

      expect(node.id, 'n1');
      expect(node.name, 'Scaffold');
    });

    test('tree without a root is a misuse error naming the answer', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(connection: _FakeVm(() => '{}')),
      );

      expect(
        handlers.tree(),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            'the X-Ray tree answer carries no "root" object: {}',
          ),
        ),
      );
    });

    test('a long tree answer is briefed to 200 characters', () async {
      final encoded = jsonEncode({'root': null, 'noise': 'x' * 300});
      final answer = jsonDecode(encoded) as Map<String, Object?>;
      final oneLine = answer.toString().replaceAll('\n', ' ').trim();
      expect(oneLine.length, greaterThan(200));

      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(connection: _FakeVm(() => encoded)),
      );

      expect(
        handlers.tree(),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            'the X-Ray tree answer carries no "root" object: '
                '${oneLine.substring(0, 200)}…',
          ),
        ),
      );
    });

    test(
      'tree with a malformed root is a misuse error naming the field',
      () async {
        final handlers = XrayBridgeHandlers(
          bridge: XrayVmBridge(
            connection: _FakeVm(
              () => jsonEncode({
                'root': {'id': '', 'name': 'Scaffold'},
              }),
            ),
          ),
        );

        expect(
          handlers.tree(),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  'the X-Ray tree answer is malformed: '
                      'X-Ray node needs a non-empty string "id"',
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  'each node needs a non-empty string "id" and a string '
                      '"name", e.g. '
                      '{"id":"n1","name":"Scaffold","children":[]}',
                ),
          ),
        );
      },
    );

    test('the brief truncation boundary is 200 characters', () async {
      // The answer is echoed back through `_brief`, so its length pins both
      // halves of the boundary: exactly 200 characters come back whole (`<=`
      // is load-bearing) and 201 characters come back cut at 200 plus the
      // ellipsis.
      Future<String> messageFor(int valueLength) async {
        final handlers = XrayBridgeHandlers(
          bridge: XrayVmBridge(
            connection: _FakeVm(() => jsonEncode({'x': 'a' * valueLength})),
          ),
        );
        try {
          await handlers.tree();
        } on ZfaMisuseError catch (error) {
          return error.message;
        }
        fail('expected a ZfaMisuseError');
      }

      const lead = 'the X-Ray tree answer carries no "root" object: ';
      // `{x: <195 a's>}` is exactly 200 characters.
      final atLimit = await messageFor(195);
      expect(atLimit.length, lead.length + 200);
      expect(atLimit, endsWith('}'));
      expect(atLimit, isNot(contains('…')));

      final overLimit = await messageFor(196);
      expect(overLimit, endsWith('…'));
      expect(overLimit.length, lead.length + 201);
    });
    test(
      'diff with a malformed node is a misuse error carrying the fix hint',
      () async {
        final handlers = XrayBridgeHandlers(
          bridge: XrayVmBridge(
            connection: _FakeVm(
              () => jsonEncode({
                'before': {'id': '', 'name': 'Old'},
                'after': {'id': 'r', 'name': 'New'},
              }),
            ),
          ),
        );

        expect(
          handlers.diff(),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  'the X-Ray diff "before" tree is malformed: '
                      'X-Ray node needs a non-empty string "id"',
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  'each node needs a non-empty string "id" and a string "name"',
                ),
          ),
        );
      },
    );

    test('diff computes the structural diff', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'before': {'id': 'r', 'name': 'Old'},
              'after': {'id': 'r', 'name': 'New'},
            }),
          ),
        ),
      );

      final diff = await handlers.diff();

      expect(diff, isA<XrayDiff>());
      expect(diff.changed.single.after, 'New');
    });

    test(
      'diff with a malformed tree is a misuse error naming the tree',
      () async {
        final handlers = XrayBridgeHandlers(
          bridge: XrayVmBridge(
            connection: _FakeVm(
              () => jsonEncode({
                'before': {'id': '', 'name': 'Scaffold'},
                'after': {'id': 'r', 'name': 'New'},
              }),
            ),
          ),
        );

        expect(
          handlers.diff(),
          throwsA(
            isA<ZfaMisuseError>().having(
              (error) => error.message,
              'message',
              'the X-Ray diff "before" tree is malformed: '
                  'X-Ray node needs a non-empty string "id"',
            ),
          ),
        );
      },
    );

    test('diff without a snapshot is a misuse error naming the key', () async {
      Future<ZfaMisuseError> errorFor(String answer) async {
        final handlers = XrayBridgeHandlers(
          bridge: XrayVmBridge(connection: _FakeVm(() => answer)),
        );
        try {
          await handlers.diff();
        } on ZfaMisuseError catch (error) {
          return error;
        }
        fail('expected a ZfaMisuseError for $answer');
      }

      expect(
        (await errorFor('{"after": {"id": "r", "name": "New"}}')).message,
        'the X-Ray diff answer carries no "before" object: '
        '{after: {id: r, name: New}}',
      );
      expect(
        (await errorFor('{"before": {"id": "r", "name": "Old"}}')).message,
        'the X-Ray diff answer carries no "after" object: '
        '{before: {id: r, name: Old}}',
      );
    });
  });
}

/// The live-VM double: answers whatever [answer] returns.
final class _FakeVm implements XrayVmConnection {
  _FakeVm(this.answer);

  final String Function() answer;

  @override
  Future<List<XrayVmLibrary>> libraries() async => const [
    XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
  ];

  @override
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  }) async => answer();

  @override
  Future<void> close() async {}
}
