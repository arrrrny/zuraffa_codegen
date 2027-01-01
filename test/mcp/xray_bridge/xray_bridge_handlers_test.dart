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

    test('tree without a tree envelope or root is a misuse error naming the answer', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(connection: _FakeVm(() => '{}')),
      );

      expect(
        handlers.tree(),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            'the X-Ray tree answer carries no "tree" or "root" object: {}',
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
            'the X-Ray tree answer carries no "tree" or "root" object: '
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

      const lead = 'the X-Ray tree answer carries no "tree" or "root" object: ';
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

    test('diff decodes the canonical ZfaXrayDiff payload', () async {
      // The exact ZfaXrayDiff.debugJson() shape zuraffa_ui's probe emits:
      // the assertion surface (added/removed/changed/moved) beside the two
      // optional root snapshots. The bridge must read it, not demand
      // `{before, after}`.
      final canonical = <String, Object?>{
        'enabled': true,
        'added': <String>['new-node'],
        'removed': <String>['gone-node'],
        'changed': <String, Object?>{
          'home.button': <String, Object?>{
            'occurrenceKey': 'home.button',
            'contractId': 'home.button',
            'fields': <String>['text'],
            'before': <String, Object?>{
              'contractId': 'home.button',
              'nodeType': 'Button',
              'text': 'Old',
            },
            'after': <String, Object?>{
              'contractId': 'home.button',
              'nodeType': 'TextField',
              'text': 'New',
            },
          },
        },
        'moved': <Object?>[
          <String, Object?>{
            'contractId': 'moved-node',
            'from': <String, Object?>{'parent': 'a', 'index': 1},
            'to': <String, Object?>{'parent': 'b', 'index': 0},
          },
        ],
        'before': <String, Object?>{'id': 'root', 'name': 'Scaffold'},
        'after': <String, Object?>{'id': 'root', 'name': 'Scaffold'},
      };
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(connection: _FakeVm(() => jsonEncode(canonical))),
      );

      final diff = await handlers.diff();

      expect(diff.added, <String>['new-node']);
      expect(diff.removed, <String>['gone-node']);
      expect(
        diff.changed.map((change) => change.id),
        containsAll(<String>['home.button', 'moved-node']),
      );
      final renamed = diff.changed.firstWhere(
        (change) => change.id == 'home.button',
      );
      expect(renamed.before, 'Button');
      expect(renamed.after, 'TextField');
      final moved = diff.changed.firstWhere(
        (change) => change.id == 'moved-node',
      );
      expect(moved.before, 'a#1');
      expect(moved.after, 'b#0');
    });

    test('diff sorts the canonical added/removed ids', () async {
      // $XrayDiff documents both id lists sorted (the legacy path sorts them
      // through xrayDiffBetween), so a hook answering wire order must not leak
      // a non-deterministic tool result.
      final canonical = <String, Object?>{
        'added': <String>['b-node', 'a-node'],
        'removed': <String>['z-node', 'y-node'],
        'changed': <String, Object?>{},
      };
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(connection: _FakeVm(() => jsonEncode(canonical))),
      );

      final diff = await handlers.diff();

      expect(diff.added, <String>['a-node', 'b-node']);
      expect(diff.removed, <String>['y-node', 'z-node']);
    });

    test('diff unwraps the generated probe diff key', () async {
      // The generated zfaXrayDiffJson answers `{"diff": <ZfaXrayDiff>}`, so a
      // real app's payload arrives one level down.
      final answer = <String, Object?>{
        'diff': <String, Object?>{
          'enabled': true,
          'added': <String>['only'],
          'removed': <String>[],
          'changed': <String, Object?>{},
          'moved': <Object?>[],
        },
      };
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(connection: _FakeVm(() => jsonEncode(answer))),
      );

      final diff = await handlers.diff();

      expect(diff.added, <String>['only']);
      expect(diff.changed, isEmpty);
    });

    test('diff decodes a canonical diff carried as a JSON string', () async {
      // The zuraffa_ui probe itself answers a JSON *string*; a hook that
      // forwards it verbatim puts a string under `diff`.
      final canonical = jsonEncode(<String, Object?>{
        'enabled': true,
        'added': <String>[],
        'removed': <String>['gone'],
        'changed': <String, Object?>{},
        'moved': <Object?>[],
      });
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode(<String, Object?>{'diff': canonical}),
          ),
        ),
      );

      final diff = await handlers.diff();

      expect(diff.removed, <String>['gone']);
    });

    test(
      'diff prefers the canonical surface over the root snapshots',
      () async {
        // A canonical payload also carries before/after roots; the assertion
        // surface is authoritative, so an identical pair of roots must not hide
        // a reported addition.
        final canonical = <String, Object?>{
          'enabled': true,
          'added': <String>['reported'],
          'removed': <String>[],
          'changed': <String, Object?>{},
          'moved': <Object?>[],
          'before': <String, Object?>{'id': 'root', 'name': 'Scaffold'},
          'after': <String, Object?>{'id': 'root', 'name': 'Scaffold'},
        };
        final handlers = XrayBridgeHandlers(
          bridge: XrayVmBridge(
            connection: _FakeVm(() => jsonEncode(canonical)),
          ),
        );

        final diff = await handlers.diff();

        expect(diff.added, <String>['reported']);
      },
    );

    test('diff rejects a malformed canonical payload', () async {
      Future<ZfaMisuseError> errorFor(Map<String, Object?> answer) async {
        final handlers = XrayBridgeHandlers(
          bridge: XrayVmBridge(connection: _FakeVm(() => jsonEncode(answer))),
        );
        try {
          await handlers.diff();
        } on ZfaMisuseError catch (error) {
          return error;
        }
        fail('expected a ZfaMisuseError for $answer');
      }

      expect(
        (await errorFor(<String, Object?>{'added': 'not-a-list'})).message,
        contains('"added"'),
      );
      expect(
        (await errorFor(<String, Object?>{
          'removed': <Object?>[1],
        })).message,
        contains('"removed"'),
      );
      expect(
        (await errorFor(<String, Object?>{'changed': <Object?>[]})).message,
        contains('"changed"'),
      );
      expect(
        (await errorFor(<String, Object?>{
          'changed': <String, Object?>{'home.button': 'not-an-object'},
        })).message,
        contains('"home.button"'),
      );
      expect(
        (await errorFor(<String, Object?>{'moved': 'not-a-list'})).message,
        contains('"moved"'),
      );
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

  group('XrayBridgeHandlers.tree wire envelope (#2144)', () {
    test('tree unwraps the zuraffa_ui tree envelope', () async {
      // The generated zfaXrayTreeJson answers {"tree": <UiNode tree>} with
      // zuraffa_ui keys (contractId/nodeType), not the legacy {"root":…}.
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'tree': {
                'contractId': 'root',
                'nodeType': 'Scaffold',
                'children': [
                  {
                    'contractId': 'n1',
                    'nodeType': 'Text',
                    'children': <Object?>[],
                  },
                ],
              },
            }),
          ),
        ),
      );

      final node = await handlers.tree();

      expect(node.id, 'root');
      expect(node.name, 'Scaffold');
      expect(node.children.single.id, 'n1');
      expect(node.children.single.name, 'Text');
    });

    test('tree unwraps a tree carried as a JSON string', () async {
      // A hook forwarding zuraffa_ui's own treeJson() puts a JSON string
      // under "tree", exactly like it does for "diff".
      final tree = jsonEncode({
        'contractId': 'root',
        'nodeType': 'Scaffold',
        'children': [
          {'contractId': 'n1', 'nodeType': 'Text'},
        ],
      });
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(() => jsonEncode({'tree': tree})),
        ),
      );

      final node = await handlers.tree();

      expect(node.id, 'root');
      expect(node.name, 'Scaffold');
      expect(node.children.single.id, 'n1');
    });

    test('tree prefers the zuraffa_ui node keys over legacy id/name', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'tree': {
                'id': 'legacy-id',
                'name': 'Legacy',
                'contractId': 'contract-id',
                'nodeType': 'ContractType',
              },
            }),
          ),
        ),
      );

      final node = await handlers.tree();

      expect(node.id, 'contract-id');
      expect(node.name, 'ContractType');
    });

    test('tree accepts the type alias when nodeType is absent', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'tree': {
                'contractId': 'root',
                'type': 'Scaffold',
                'children': <Object?>[],
              },
            }),
          ),
        ),
      );

      final node = await handlers.tree();

      expect(node.id, 'root');
      expect(node.name, 'Scaffold');
    });

    test('tree still validates the unwrapped nodes', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'tree': {
                'contractId': 'root',
                'nodeType': 'Scaffold',
                'children': [
                  {'contractId': '', 'nodeType': 'Text'},
                ],
              },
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
    });

    test('tree rejects a tree string that is not JSON', () async {
      final handlers = XrayBridgeHandlers(
        bridge: XrayVmBridge(
          connection: _FakeVm(() => jsonEncode({'tree': 'not json'})),
        ),
      );

      expect(
        handlers.tree(),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('not JSON'),
          ),
        ),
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
