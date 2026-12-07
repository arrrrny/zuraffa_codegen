// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/skew/skew_contract.dart';

void main() {
  group('SkewResult generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = SkewResult.fromTrusted(
        ok: true,
        outcome: SkewOutcome.clean,
        report: 'report-alpha-2',
      );
      final clone = SkewResult.fromTrusted(
        ok: true,
        outcome: SkewOutcome.clean,
        report: 'report-alpha-2',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = SkewResult.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = SkewResult.fromTrusted(
        ok: true,
        outcome: SkewOutcome.clean,
        report: 'report-alpha-0',
      );
      expect(trusted, isA<SkewResult>());
      final rendered = baseline.toString();
      expect(rendered, contains('SkewResult'));
      expect(rendered, contains('ok'));
      expect(rendered, contains('outcome'));
      expect(rendered, contains('report'));
    });
    test('resolves every declared JSON pointer', () {
      final lensOk = SkewResult.resolvePath('/ok');
      expect(lensOk, isNotNull);
      expect(lensOk!.path, equals('/ok'));
      final lensOutcome = SkewResult.resolvePath('/outcome');
      expect(lensOutcome, isNotNull);
      expect(lensOutcome!.path, equals('/outcome'));
      final lensReport = SkewResult.resolvePath('/report');
      expect(lensReport, isNotNull);
      expect(lensReport!.path, equals('/report'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = SkewResult.fromTrusted(
        ok: true,
        outcome: SkewOutcome.clean,
        report: 'report-alpha-2',
      );
      final updated0 = baseline.copyWith(ok: false);
      expect(updated0.ok, equals(false));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(outcome: SkewOutcome.skipped);
      expect(updated1.outcome, equals(SkewOutcome.skipped));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(report: 'report-beta-3');
      expect(updated2.report, equals('report-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = SkewResult.fromTrusted(
        ok: true,
        outcome: SkewOutcome.clean,
        report: 'report-alpha-2',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['ok'] = Object();
      final bad0 = SkewResult.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<SkewResult>>());
      expect(
        (bad0 as BoundaryErr<SkewResult>).violations.any(
          (FieldViolation v) =>
              v.path == '/ok' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['outcome'] = Object();
      final bad1 = SkewResult.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<SkewResult>>());
      expect(
        (bad1 as BoundaryErr<SkewResult>).violations.any(
          (FieldViolation v) =>
              v.path == '/outcome' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['report'] = Object();
      final bad2 = SkewResult.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<SkewResult>>());
      expect(
        (bad2 as BoundaryErr<SkewResult>).violations.any(
          (FieldViolation v) =>
              v.path == '/report' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(SkewResultFields.ok.name, equals('ok'));
      expect(SkewResultFields.ok.jsonKey, equals('ok'));
      expect(SkewResultFields.ok.pointer, equals('/ok'));
      expect(SkewResultFields.outcome.name, equals('outcome'));
      expect(SkewResultFields.outcome.jsonKey, equals('outcome'));
      expect(SkewResultFields.outcome.pointer, equals('/outcome'));
      expect(SkewResultFields.report.name, equals('report'));
      expect(SkewResultFields.report.jsonKey, equals('report'));
      expect(SkewResultFields.report.pointer, equals('/report'));
      expect(SkewResultFields.all.length, 3);
      expect(SkewResultFields.all.first.name, equals('ok'));
      expect(
        SkewResultFields.all.map((f) => f.name).toSet(),
        equals(<String>{'ok', 'outcome', 'report'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = SkewResultMockData.single(seed: 3);
      expect(seededOnce, equals(SkewResultMockData.single(seed: 3)));
      final seededList = SkewResultMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(SkewResultMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(SkewResultMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(SkewResultMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(SkewResultMockData.single(seed: 3)),
      );
      expect(
        SkewResultMockData.single(seed: 3),
        isNot(equals(SkewResultMockData.single(seed: 9))),
      );
    });
  });
}
