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

    test('tree without a root is a misuse error', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(connection: _FakeVm(() => '{}')),
      );

      expect(handlers.tree(), throwsA(isA<ZfaMisuseError>()));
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
            isA<ZfaMisuseError>().having(
              (error) => error.message,
              'message',
              'the X-Ray tree answer is malformed: '
                  'X-Ray node needs a non-empty string "id"',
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
