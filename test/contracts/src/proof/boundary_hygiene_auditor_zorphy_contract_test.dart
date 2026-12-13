// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

void main() {
  group('BoundaryViolation generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = BoundaryViolation.fromTrusted(
        rule: BoundaryRule.crudAxis,
        path: 'path-alpha-1',
        message: 'message-alpha-2',
        line: 103,
        column: 104,
      );
      final clone = BoundaryViolation.fromTrusted(
        rule: BoundaryRule.crudAxis,
        path: 'path-alpha-1',
        message: 'message-alpha-2',
        line: 103,
        column: 104,
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = BoundaryViolation.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = BoundaryViolation.fromTrusted(
        rule: BoundaryRule.crudAxis,
        path: 'path-alpha-0',
        message: 'message-alpha-0',
        line: 100,
        column: 100,
      );
      expect(trusted, isA<BoundaryViolation>());
      final rendered = baseline.toString();
      expect(rendered, contains('BoundaryViolation'));
      expect(rendered, contains('rule'));
      expect(rendered, contains('path'));
      expect(rendered, contains('message'));
      expect(rendered, contains('line'));
      expect(rendered, contains('column'));
    });
    test('resolves every declared JSON pointer', () {
      final lensRule = BoundaryViolation.resolvePath('/rule');
      expect(lensRule, isNotNull);
      expect(lensRule!.path, equals('/rule'));
      final lensPath = BoundaryViolation.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
      final lensMessage = BoundaryViolation.resolvePath('/message');
      expect(lensMessage, isNotNull);
      expect(lensMessage!.path, equals('/message'));
      final lensLine = BoundaryViolation.resolvePath('/line');
      expect(lensLine, isNotNull);
      expect(lensLine!.path, equals('/line'));
      final lensColumn = BoundaryViolation.resolvePath('/column');
      expect(lensColumn, isNotNull);
      expect(lensColumn!.path, equals('/column'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = BoundaryViolation.fromTrusted(
        rule: BoundaryRule.crudAxis,
        path: 'path-alpha-1',
        message: 'message-alpha-2',
        line: 103,
        column: 104,
      );
      final updated0 = baseline.copyWith(rule: BoundaryRule.behavioralAxis);
      expect(updated0.rule, equals(BoundaryRule.behavioralAxis));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(path: 'path-beta-2');
      expect(updated1.path, equals('path-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(message: 'message-beta-3');
      expect(updated2.message, equals('message-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(line: 203);
      expect(updated3.line, equals(203));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final updated4 = baseline.copyWith(column: 204);
      expect(updated4.column, equals(204));
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = BoundaryViolation.fromTrusted(
        rule: BoundaryRule.crudAxis,
        path: 'path-alpha-1',
        message: 'message-alpha-2',
        line: 103,
        column: 104,
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['rule'] = Object();
      final bad0 = BoundaryViolation.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<BoundaryViolation>>());
      expect(
        (bad0 as BoundaryErr<BoundaryViolation>).violations.any(
          (FieldViolation v) =>
              v.path == '/rule' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['path'] = Object();
      final bad1 = BoundaryViolation.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<BoundaryViolation>>());
      expect(
        (bad1 as BoundaryErr<BoundaryViolation>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['message'] = Object();
      final bad2 = BoundaryViolation.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<BoundaryViolation>>());
      expect(
        (bad2 as BoundaryErr<BoundaryViolation>).violations.any(
          (FieldViolation v) =>
              v.path == '/message' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['line'] = Object();
      final bad3 = BoundaryViolation.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<BoundaryViolation>>());
      expect(
        (bad3 as BoundaryErr<BoundaryViolation>).violations.any(
          (FieldViolation v) =>
              v.path == '/line' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['column'] = Object();
      final bad4 = BoundaryViolation.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<BoundaryViolation>>());
      expect(
        (bad4 as BoundaryErr<BoundaryViolation>).violations.any(
          (FieldViolation v) =>
              v.path == '/column' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(BoundaryViolationFields.rule.name, equals('rule'));
      expect(BoundaryViolationFields.rule.jsonKey, equals('rule'));
      expect(BoundaryViolationFields.rule.pointer, equals('/rule'));
      expect(BoundaryViolationFields.path.name, equals('path'));
      expect(BoundaryViolationFields.path.jsonKey, equals('path'));
      expect(BoundaryViolationFields.path.pointer, equals('/path'));
      expect(BoundaryViolationFields.message.name, equals('message'));
      expect(BoundaryViolationFields.message.jsonKey, equals('message'));
      expect(BoundaryViolationFields.message.pointer, equals('/message'));
      expect(BoundaryViolationFields.line.name, equals('line'));
      expect(BoundaryViolationFields.line.jsonKey, equals('line'));
      expect(BoundaryViolationFields.line.pointer, equals('/line'));
      expect(BoundaryViolationFields.column.name, equals('column'));
      expect(BoundaryViolationFields.column.jsonKey, equals('column'));
      expect(BoundaryViolationFields.column.pointer, equals('/column'));
      expect(BoundaryViolationFields.all.length, 5);
      expect(BoundaryViolationFields.all.first.name, equals('rule'));
      expect(
        BoundaryViolationFields.all.map((f) => f.name).toSet(),
        equals(<String>{'rule', 'path', 'message', 'line', 'column'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = BoundaryViolationMockData.single(seed: 3);
      expect(seededOnce, equals(BoundaryViolationMockData.single(seed: 3)));
      final seededList = BoundaryViolationMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(BoundaryViolationMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(BoundaryViolationMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(BoundaryViolationMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(BoundaryViolationMockData.single(seed: 3)),
      );
      expect(
        BoundaryViolationMockData.single(seed: 3),
        isNot(equals(BoundaryViolationMockData.single(seed: 9))),
      );
    });
  });
}
