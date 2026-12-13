// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';

void main() {
  group('XrayTreeNode generated contract', () {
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
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = XrayTreeNode.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<XrayTreeNode>>());
      expect(
        (emptyResult as BoundaryErr<XrayTreeNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/id' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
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
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = XrayDiff.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<XrayDiff>>());
      expect(
        (emptyResult as BoundaryErr<XrayDiff>).violations.any(
          (FieldViolation v) =>
              v.path == '/added' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
}
