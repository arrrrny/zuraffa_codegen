import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';

void main() {
  group('XrayDiff unit (#46)', () {
    test('identical trees are empty', () {
      const a = XrayTreeNode(id: 'n1', name: 'Scaffold');
      expect(XrayDiff.between(a, a).isEmpty, isTrue);
    });

    test('a rename is one change', () {
      const before = XrayTreeNode(id: 'n1', name: 'Text');
      const after = XrayTreeNode(id: 'n1', name: 'RichText');
      final diff = XrayDiff.between(before, after);
      expect(diff.changed.single.after, 'RichText');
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
      final diff = XrayDiff.between(before, after);
      expect(diff.added, ['new']);
      expect(diff.removed, ['gone']);
    });

    test('fromJson rejects a node without an id', () {
      expect(
        () => XrayTreeNode.fromJson({'name': 'X'}),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
