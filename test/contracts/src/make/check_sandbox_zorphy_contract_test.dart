// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/make/check_sandbox.dart';

void main() {
  group('CheckOutcome generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = CheckOutcome.fromTrusted(
        ok: true,
        report: 'report-alpha-1',
      );
      final clone = CheckOutcome.fromTrusted(
        ok: true,
        report: 'report-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = CheckOutcome.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = CheckOutcome.fromTrusted(
        ok: true,
        report: 'report-alpha-0',
      );
      expect(trusted, isA<CheckOutcome>());
      final rendered = baseline.toString();
      expect(rendered, contains('CheckOutcome'));
      expect(rendered, contains('ok'));
      expect(rendered, contains('report'));
      expect(rendered, contains('sandboxPath'));
    });
    test('resolves every declared JSON pointer', () {
      final lensOk = CheckOutcome.resolvePath('/ok');
      expect(lensOk, isNotNull);
      expect(lensOk!.path, equals('/ok'));
      final lensReport = CheckOutcome.resolvePath('/report');
      expect(lensReport, isNotNull);
      expect(lensReport!.path, equals('/report'));
      final lensSandboxPath = CheckOutcome.resolvePath('/sandboxPath');
      expect(lensSandboxPath, isNotNull);
      expect(lensSandboxPath!.path, equals('/sandboxPath'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = CheckOutcome.fromTrusted(
        ok: true,
        report: 'report-alpha-1',
      );
      final updated0 = baseline.copyWith(ok: false);
      expect(updated0.ok, equals(false));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(report: 'report-beta-2');
      expect(updated1.report, equals('report-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(sandboxPath: 'sandboxPath-beta-3');
      expect(updated2.sandboxPath, equals('sandboxPath-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final cleared2 = updated2.copyWith(sandboxPath: null);
      expect(cleared2.sandboxPath, isNull);
      expect(cleared2 != updated2, isTrue);
      expect(cleared2, isNot(equals(updated2)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = CheckOutcome.fromTrusted(
        ok: true,
        report: 'report-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['ok'] = Object();
      final bad0 = CheckOutcome.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<CheckOutcome>>());
      expect(
        (bad0 as BoundaryErr<CheckOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/ok' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['report'] = Object();
      final bad1 = CheckOutcome.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<CheckOutcome>>());
      expect(
        (bad1 as BoundaryErr<CheckOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/report' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['sandboxPath'] = Object();
      final bad2 = CheckOutcome.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<CheckOutcome>>());
      expect(
        (bad2 as BoundaryErr<CheckOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/sandboxPath' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final omittedNullable_2Wire = Map<String, Object?>.of(validWire);
      omittedNullable_2Wire.remove('sandboxPath');
      final omittedNullable_2 = CheckOutcome.fromWire(omittedNullable_2Wire);
      expect(omittedNullable_2.isOk, isTrue);
      expect(omittedNullable_2.valueOrNull?.sandboxPath, isNull);
      final nullNullable_2Wire = Map<String, Object?>.of(validWire);
      nullNullable_2Wire['sandboxPath'] = null;
      final nullNullable_2 = CheckOutcome.fromWire(nullNullable_2Wire);
      expect(nullNullable_2.isOk, isTrue);
      expect(nullNullable_2.valueOrNull?.sandboxPath, isNull);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(CheckOutcomeFields.ok.name, equals('ok'));
      expect(CheckOutcomeFields.ok.jsonKey, equals('ok'));
      expect(CheckOutcomeFields.ok.pointer, equals('/ok'));
      expect(CheckOutcomeFields.report.name, equals('report'));
      expect(CheckOutcomeFields.report.jsonKey, equals('report'));
      expect(CheckOutcomeFields.report.pointer, equals('/report'));
      expect(CheckOutcomeFields.sandboxPath.name, equals('sandboxPath'));
      expect(CheckOutcomeFields.sandboxPath.jsonKey, equals('sandboxPath'));
      expect(CheckOutcomeFields.sandboxPath.pointer, equals('/sandboxPath'));
      expect(CheckOutcomeFields.all.length, 3);
      expect(CheckOutcomeFields.all.first.name, equals('ok'));
      expect(
        CheckOutcomeFields.all.map((f) => f.name).toSet(),
        equals(<String>{'ok', 'report', 'sandboxPath'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = CheckOutcomeMockData.single(seed: 3);
      expect(seededOnce, equals(CheckOutcomeMockData.single(seed: 3)));
      final seededList = CheckOutcomeMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(CheckOutcomeMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(CheckOutcomeMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(CheckOutcomeMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(CheckOutcomeMockData.single(seed: 3)),
      );
      expect(
        CheckOutcomeMockData.single(seed: 3),
        isNot(equals(CheckOutcomeMockData.single(seed: 9))),
      );
    });
  });
}
