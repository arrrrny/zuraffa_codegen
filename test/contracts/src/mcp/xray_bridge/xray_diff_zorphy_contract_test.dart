// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';

void main() {
  group('XrayTreeNode generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = XrayTreeNode.fromTrusted(
        id: 'id-alpha-0',
        name: 'name-alpha-1',
        children: <XrayTreeNode>[
          XrayTreeNode.fromTrusted(
            id: 'id-alpha-4',
            name: 'name-alpha-5',
            children: <XrayTreeNode>[],
          ),
        ],
      );
      final clone = XrayTreeNode.fromTrusted(
        id: 'id-alpha-0',
        name: 'name-alpha-1',
        children: <XrayTreeNode>[
          XrayTreeNode.fromTrusted(
            id: 'id-alpha-4',
            name: 'name-alpha-5',
            children: <XrayTreeNode>[],
          ),
        ],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = XrayTreeNode.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = XrayTreeNode.fromTrusted(
        id: 'id-alpha-0',
        name: 'name-alpha-0',
        children: <XrayTreeNode>[
          XrayTreeNode.fromTrusted(
            id: 'id-alpha-2',
            name: 'name-alpha-3',
            children: <XrayTreeNode>[],
          ),
        ],
      );
      expect(trusted, isA<XrayTreeNode>());
      final rendered = baseline.toString();
      expect(rendered, contains('XrayTreeNode'));
      expect(rendered, contains('id'));
      expect(rendered, contains('name'));
      expect(rendered, contains('children'));
    });
    test('resolves every declared JSON pointer', () {
      final lensId = XrayTreeNode.resolvePath('/id');
      expect(lensId, isNotNull);
      expect(lensId!.path, equals('/id'));
      final lensName = XrayTreeNode.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensChildren = XrayTreeNode.resolvePath('/children');
      expect(lensChildren, isNotNull);
      expect(lensChildren!.path, equals('/children'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = XrayTreeNode.fromTrusted(
        id: 'id-alpha-0',
        name: 'name-alpha-1',
        children: <XrayTreeNode>[
          XrayTreeNode.fromTrusted(
            id: 'id-alpha-4',
            name: 'name-alpha-5',
            children: <XrayTreeNode>[],
          ),
        ],
      );
      final updated0 = baseline.copyWith(id: 'id-beta-1');
      expect(updated0.id, equals('id-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(name: 'name-beta-2');
      expect(updated1.name, equals('name-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        children: <XrayTreeNode>[
          XrayTreeNode.fromTrusted(
            id: 'id-alpha-4',
            name: 'name-alpha-5',
            children: <XrayTreeNode>[],
          ),
          XrayTreeNode.fromTrusted(
            id: 'id-beta-7',
            name: 'name-beta-8',
            children: <XrayTreeNode>[],
          ),
        ],
      );
      expect(
        updated2.children,
        equals(<XrayTreeNode>[
          XrayTreeNode.fromTrusted(
            id: 'id-alpha-4',
            name: 'name-alpha-5',
            children: <XrayTreeNode>[],
          ),
          XrayTreeNode.fromTrusted(
            id: 'id-beta-7',
            name: 'name-beta-8',
            children: <XrayTreeNode>[],
          ),
        ]),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = XrayTreeNode.fromTrusted(
        id: 'id-alpha-0',
        name: 'name-alpha-1',
        children: <XrayTreeNode>[
          XrayTreeNode.fromTrusted(
            id: 'id-alpha-4',
            name: 'name-alpha-5',
            children: <XrayTreeNode>[],
          ),
        ],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['id'] = Object();
      final bad0 = XrayTreeNode.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<XrayTreeNode>>());
      expect(
        (bad0 as BoundaryErr<XrayTreeNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/id' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['name'] = Object();
      final bad1 = XrayTreeNode.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<XrayTreeNode>>());
      expect(
        (bad1 as BoundaryErr<XrayTreeNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['children'] = Object();
      final bad2 = XrayTreeNode.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<XrayTreeNode>>());
      expect(
        (bad2 as BoundaryErr<XrayTreeNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/children' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(XrayTreeNodeFields.id.name, equals('id'));
      expect(XrayTreeNodeFields.id.jsonKey, equals('id'));
      expect(XrayTreeNodeFields.id.pointer, equals('/id'));
      expect(XrayTreeNodeFields.name.name, equals('name'));
      expect(XrayTreeNodeFields.name.jsonKey, equals('name'));
      expect(XrayTreeNodeFields.name.pointer, equals('/name'));
      expect(XrayTreeNodeFields.children.name, equals('children'));
      expect(XrayTreeNodeFields.children.jsonKey, equals('children'));
      expect(XrayTreeNodeFields.children.pointer, equals('/children'));
      expect(XrayTreeNodeFields.all.length, 3);
      expect(XrayTreeNodeFields.all.first.name, equals('id'));
      expect(
        XrayTreeNodeFields.all.map((f) => f.name).toSet(),
        equals(<String>{'id', 'name', 'children'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = XrayTreeNodeMockData.single(seed: 3);
      expect(seededOnce, equals(XrayTreeNodeMockData.single(seed: 3)));
      final seededList = XrayTreeNodeMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(XrayTreeNodeMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(XrayTreeNodeMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(XrayTreeNodeMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(XrayTreeNodeMockData.single(seed: 3)),
      );
      expect(
        XrayTreeNodeMockData.single(seed: 3),
        isNot(equals(XrayTreeNodeMockData.single(seed: 9))),
      );
    });
  });
  group('XrayNodeChange generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = XrayNodeChange.fromTrusted(
        id: 'id-alpha-0',
        before: 'before-alpha-1',
        after: 'after-alpha-2',
      );
      final clone = XrayNodeChange.fromTrusted(
        id: 'id-alpha-0',
        before: 'before-alpha-1',
        after: 'after-alpha-2',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = XrayNodeChange.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = XrayNodeChange.fromTrusted(
        id: 'id-alpha-0',
        before: 'before-alpha-0',
        after: 'after-alpha-0',
      );
      expect(trusted, isA<XrayNodeChange>());
      final rendered = baseline.toString();
      expect(rendered, contains('XrayNodeChange'));
      expect(rendered, contains('id'));
      expect(rendered, contains('before'));
      expect(rendered, contains('after'));
    });
    test('resolves every declared JSON pointer', () {
      final lensId = XrayNodeChange.resolvePath('/id');
      expect(lensId, isNotNull);
      expect(lensId!.path, equals('/id'));
      final lensBefore = XrayNodeChange.resolvePath('/before');
      expect(lensBefore, isNotNull);
      expect(lensBefore!.path, equals('/before'));
      final lensAfter = XrayNodeChange.resolvePath('/after');
      expect(lensAfter, isNotNull);
      expect(lensAfter!.path, equals('/after'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = XrayNodeChange.fromTrusted(
        id: 'id-alpha-0',
        before: 'before-alpha-1',
        after: 'after-alpha-2',
      );
      final updated0 = baseline.copyWith(id: 'id-beta-1');
      expect(updated0.id, equals('id-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(before: 'before-beta-2');
      expect(updated1.before, equals('before-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(after: 'after-beta-3');
      expect(updated2.after, equals('after-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = XrayNodeChange.fromTrusted(
        id: 'id-alpha-0',
        before: 'before-alpha-1',
        after: 'after-alpha-2',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['id'] = Object();
      final bad0 = XrayNodeChange.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<XrayNodeChange>>());
      expect(
        (bad0 as BoundaryErr<XrayNodeChange>).violations.any(
          (FieldViolation v) =>
              v.path == '/id' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['before'] = Object();
      final bad1 = XrayNodeChange.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<XrayNodeChange>>());
      expect(
        (bad1 as BoundaryErr<XrayNodeChange>).violations.any(
          (FieldViolation v) =>
              v.path == '/before' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['after'] = Object();
      final bad2 = XrayNodeChange.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<XrayNodeChange>>());
      expect(
        (bad2 as BoundaryErr<XrayNodeChange>).violations.any(
          (FieldViolation v) =>
              v.path == '/after' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(XrayNodeChangeFields.id.name, equals('id'));
      expect(XrayNodeChangeFields.id.jsonKey, equals('id'));
      expect(XrayNodeChangeFields.id.pointer, equals('/id'));
      expect(XrayNodeChangeFields.before.name, equals('before'));
      expect(XrayNodeChangeFields.before.jsonKey, equals('before'));
      expect(XrayNodeChangeFields.before.pointer, equals('/before'));
      expect(XrayNodeChangeFields.after.name, equals('after'));
      expect(XrayNodeChangeFields.after.jsonKey, equals('after'));
      expect(XrayNodeChangeFields.after.pointer, equals('/after'));
      expect(XrayNodeChangeFields.all.length, 3);
      expect(XrayNodeChangeFields.all.first.name, equals('id'));
      expect(
        XrayNodeChangeFields.all.map((f) => f.name).toSet(),
        equals(<String>{'id', 'before', 'after'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = XrayNodeChangeMockData.single(seed: 3);
      expect(seededOnce, equals(XrayNodeChangeMockData.single(seed: 3)));
      final seededList = XrayNodeChangeMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(XrayNodeChangeMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(XrayNodeChangeMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(XrayNodeChangeMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(XrayNodeChangeMockData.single(seed: 3)),
      );
      expect(
        XrayNodeChangeMockData.single(seed: 3),
        isNot(equals(XrayNodeChangeMockData.single(seed: 9))),
      );
    });
  });
  group('XrayDiff generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = XrayDiff.fromTrusted(
        added: <String>['addedItem-alpha-1'],
        removed: <String>['removedItem-alpha-2'],
        changed: <XrayNodeChange>[
          XrayNodeChange.fromTrusted(
            id: 'id-alpha-4',
            before: 'before-alpha-5',
            after: 'after-alpha-6',
          ),
        ],
      );
      final clone = XrayDiff.fromTrusted(
        added: <String>['addedItem-alpha-1'],
        removed: <String>['removedItem-alpha-2'],
        changed: <XrayNodeChange>[
          XrayNodeChange.fromTrusted(
            id: 'id-alpha-4',
            before: 'before-alpha-5',
            after: 'after-alpha-6',
          ),
        ],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = XrayDiff.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = XrayDiff.fromTrusted(
        added: <String>['addedItem-alpha-1'],
        removed: <String>['removedItem-alpha-1'],
        changed: <XrayNodeChange>[
          XrayNodeChange.fromTrusted(
            id: 'id-alpha-2',
            before: 'before-alpha-3',
            after: 'after-alpha-4',
          ),
        ],
      );
      expect(trusted, isA<XrayDiff>());
      final rendered = baseline.toString();
      expect(rendered, contains('XrayDiff'));
      expect(rendered, contains('added'));
      expect(rendered, contains('removed'));
      expect(rendered, contains('changed'));
    });
    test('resolves every declared JSON pointer', () {
      final lensAdded = XrayDiff.resolvePath('/added');
      expect(lensAdded, isNotNull);
      expect(lensAdded!.path, equals('/added'));
      final lensRemoved = XrayDiff.resolvePath('/removed');
      expect(lensRemoved, isNotNull);
      expect(lensRemoved!.path, equals('/removed'));
      final lensChanged = XrayDiff.resolvePath('/changed');
      expect(lensChanged, isNotNull);
      expect(lensChanged!.path, equals('/changed'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = XrayDiff.fromTrusted(
        added: <String>['addedItem-alpha-1'],
        removed: <String>['removedItem-alpha-2'],
        changed: <XrayNodeChange>[
          XrayNodeChange.fromTrusted(
            id: 'id-alpha-4',
            before: 'before-alpha-5',
            after: 'after-alpha-6',
          ),
        ],
      );
      final updated0 = baseline.copyWith(
        added: <String>['addedItem-alpha-1', 'addedItem-beta-2'],
      );
      expect(
        updated0.added,
        equals(<String>['addedItem-alpha-1', 'addedItem-beta-2']),
      );
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(
        removed: <String>['removedItem-alpha-2', 'removedItem-beta-3'],
      );
      expect(
        updated1.removed,
        equals(<String>['removedItem-alpha-2', 'removedItem-beta-3']),
      );
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        changed: <XrayNodeChange>[
          XrayNodeChange.fromTrusted(
            id: 'id-alpha-4',
            before: 'before-alpha-5',
            after: 'after-alpha-6',
          ),
          XrayNodeChange.fromTrusted(
            id: 'id-beta-7',
            before: 'before-beta-8',
            after: 'after-beta-9',
          ),
        ],
      );
      expect(
        updated2.changed,
        equals(<XrayNodeChange>[
          XrayNodeChange.fromTrusted(
            id: 'id-alpha-4',
            before: 'before-alpha-5',
            after: 'after-alpha-6',
          ),
          XrayNodeChange.fromTrusted(
            id: 'id-beta-7',
            before: 'before-beta-8',
            after: 'after-beta-9',
          ),
        ]),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = XrayDiff.fromTrusted(
        added: <String>['addedItem-alpha-1'],
        removed: <String>['removedItem-alpha-2'],
        changed: <XrayNodeChange>[
          XrayNodeChange.fromTrusted(
            id: 'id-alpha-4',
            before: 'before-alpha-5',
            after: 'after-alpha-6',
          ),
        ],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['added'] = Object();
      final bad0 = XrayDiff.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<XrayDiff>>());
      expect(
        (bad0 as BoundaryErr<XrayDiff>).violations.any(
          (FieldViolation v) =>
              v.path == '/added' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['removed'] = Object();
      final bad1 = XrayDiff.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<XrayDiff>>());
      expect(
        (bad1 as BoundaryErr<XrayDiff>).violations.any(
          (FieldViolation v) =>
              v.path == '/removed' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['changed'] = Object();
      final bad2 = XrayDiff.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<XrayDiff>>());
      expect(
        (bad2 as BoundaryErr<XrayDiff>).violations.any(
          (FieldViolation v) =>
              v.path == '/changed' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(XrayDiffFields.added.name, equals('added'));
      expect(XrayDiffFields.added.jsonKey, equals('added'));
      expect(XrayDiffFields.added.pointer, equals('/added'));
      expect(XrayDiffFields.removed.name, equals('removed'));
      expect(XrayDiffFields.removed.jsonKey, equals('removed'));
      expect(XrayDiffFields.removed.pointer, equals('/removed'));
      expect(XrayDiffFields.changed.name, equals('changed'));
      expect(XrayDiffFields.changed.jsonKey, equals('changed'));
      expect(XrayDiffFields.changed.pointer, equals('/changed'));
      expect(XrayDiffFields.all.length, 3);
      expect(XrayDiffFields.all.first.name, equals('added'));
      expect(
        XrayDiffFields.all.map((f) => f.name).toSet(),
        equals(<String>{'added', 'removed', 'changed'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = XrayDiffMockData.single(seed: 3);
      expect(seededOnce, equals(XrayDiffMockData.single(seed: 3)));
      final seededList = XrayDiffMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(XrayDiffMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(XrayDiffMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(XrayDiffMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(XrayDiffMockData.single(seed: 3)));
    });
  });
}
