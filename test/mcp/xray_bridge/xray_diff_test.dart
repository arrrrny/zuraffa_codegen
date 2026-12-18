import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';

void main() {
  group('XrayDiff unit (#46)', () {
    test('identical trees are empty', () {
      const a = XrayTreeNode(id: 'n1', name: 'Scaffold');
      expect(xrayDiffBetween(a, a).isEmpty, isTrue);
    });

    test('a rename is one change', () {
      const before = XrayTreeNode(id: 'n1', name: 'Text');
      const after = XrayTreeNode(id: 'n1', name: 'RichText');
      final diff = xrayDiffBetween(before, after);
      expect(diff.changed.single.after, 'RichText');
    });

    test('changed nodes are sorted by id, not by tree order', () {
      const before = XrayTreeNode(
        id: 'root',
        name: 'Column',
        children: [
          XrayTreeNode(id: 'b', name: 'Text'),
          XrayTreeNode(id: 'a', name: 'Icon'),
        ],
      );
      const after = XrayTreeNode(
        id: 'root',
        name: 'Column',
        children: [
          XrayTreeNode(id: 'b', name: 'RichText'),
          XrayTreeNode(id: 'a', name: 'IconButton'),
        ],
      );
      final diff = xrayDiffBetween(before, after);
      expect(diff.changed.map((change) => change.id).toList(), ['a', 'b']);
    });

    test('added and removed ids are reported', () {
      const before = XrayTreeNode(
        id: 'r',
        name: 'Column',
        children: [XrayTreeNode(id: 'gone', name: 'A')],
      );
      const after = XrayTreeNode(
        id: 'r',
        name: 'Column',
        children: [XrayTreeNode(id: 'new', name: 'B')],
      );
      final diff = xrayDiffBetween(before, after);
      expect(diff.added, ['new']);
      expect(diff.removed, ['gone']);
    });

    test('fromJson parses nested child nodes', () {
      final node = xrayTreeNodeFromJson({
        'id': 'root',
        'name': 'Column',
        'children': [
          {'id': 'a', 'name': 'Text'},
          {
            'id': 'b',
            'name': 'Padding',
            'children': [
              {'id': 'c', 'name': 'Icon'},
            ],
          },
        ],
      });
      expect(node.children.map((child) => child.id), ['a', 'b']);
      expect(node.children[1].children.single.id, 'c');
    });

    test('fromJson skips a child entry that is not a map', () {
      final node = xrayTreeNodeFromJson({
        'id': 'root',
        'name': 'Column',
        'children': [
          42,
          {'id': 'child', 'name': 'Text'},
        ],
      });
      expect(node.children.map((child) => child.id).toList(), ['child']);
    });

    test('fromJson rejects a node without an id', () {
      expect(
        () => xrayTreeNodeFromJson({'name': 'X'}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'X-Ray node needs a non-empty string "id"',
          ),
        ),
      );
    });

    test('fromJson rejects a node without a name, naming the node', () {
      expect(
        () => xrayTreeNodeFromJson({'id': 'n1'}),
        throwsA(
          isA<FormatException>().having(
            (FormatException e) => e.message,
            'message',
            'X-Ray node "n1" needs a string "name"',
          ),
        ),
      );
    });
  });
}
