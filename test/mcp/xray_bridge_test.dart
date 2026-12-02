import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';

void main() {
  group('XrayDiff (#46)', () {
    test('two identical trees diff to no changes', () {
      final before = const XrayTreeNode(
        id: 'n1',
        name: 'Scaffold',
        children: [XrayTreeNode(id: 'n2', name: 'Column')],
      );
      final after = const XrayTreeNode(
        id: 'n1',
        name: 'Scaffold',
        children: [XrayTreeNode(id: 'n2', name: 'Column')],
      );

      final diff = XrayDiff.between(before, after);

      expect(diff.changed, isEmpty);
      expect(diff.added, isEmpty);
      expect(diff.removed, isEmpty);
      expect(diff.isEmpty, isTrue);
    });

    test('a renamed node is a change keyed by its id', () {
      const before = XrayTreeNode(id: 'n1', name: 'Text');
      const after = XrayTreeNode(id: 'n1', name: 'RichText');

      final diff = XrayDiff.between(before, after);

      expect(diff.changed, hasLength(1));
      final change = diff.changed.single;
      expect(change.id, 'n1');
      expect(change.before, 'Text');
      expect(change.after, 'RichText');
      expect(diff.isEmpty, isFalse);
    });

    test('a new child is an addition, a dropped child a removal', () {
      const before = XrayTreeNode(
        id: 'root',
        name: 'Column',
        children: [
          XrayTreeNode(id: 'keep', name: 'A'),
          XrayTreeNode(id: 'gone', name: 'B'),
        ],
      );
      const after = XrayTreeNode(
        id: 'root',
        name: 'Column',
        children: [
          XrayTreeNode(id: 'keep', name: 'A'),
          XrayTreeNode(id: 'new', name: 'C'),
        ],
      );

      final diff = XrayDiff.between(before, after);

      expect(diff.added, ['new']);
      expect(diff.removed, ['gone']);
      expect(diff.changed, isEmpty);
    });

    test('toJson carries added/removed/changed in a stable shape', () {
      const before = XrayTreeNode(id: 'r', name: 'Old');
      const after = XrayTreeNode(
        id: 'r',
        name: 'New',
        children: [XrayTreeNode(id: 'c', name: 'Child')],
      );

      final json = XrayDiff.between(before, after).toJson();

      expect(json['added'], ['c']);
      expect(json['removed'], isEmpty);
      final changed = (json['changed'] as List).cast<Map<String, Object?>>();
      expect(changed.single['id'], 'r');
      expect(changed.single['before'], 'Old');
      expect(changed.single['after'], 'New');
    });
  });
}
