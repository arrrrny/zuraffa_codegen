// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';

void main() {
  group('StalenessReport generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = StalenessReport.fromTrusted(
        binaryDir: 'binaryDir-alpha-0',
        buildCommit: 'buildCommit-alpha-1',
        checkoutRoot: 'checkoutRoot-alpha-2',
        checkoutHead: 'checkoutHead-alpha-3',
      );
      final clone = StalenessReport.fromTrusted(
        binaryDir: 'binaryDir-alpha-0',
        buildCommit: 'buildCommit-alpha-1',
        checkoutRoot: 'checkoutRoot-alpha-2',
        checkoutHead: 'checkoutHead-alpha-3',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = StalenessReport.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = StalenessReport.fromTrusted(
        binaryDir: 'binaryDir-alpha-0',
        buildCommit: 'buildCommit-alpha-0',
        checkoutRoot: 'checkoutRoot-alpha-0',
        checkoutHead: 'checkoutHead-alpha-0',
      );
      expect(trusted, isA<StalenessReport>());
      final rendered = baseline.toString();
      expect(rendered, contains('StalenessReport'));
      expect(rendered, contains('binaryDir'));
      expect(rendered, contains('buildCommit'));
      expect(rendered, contains('checkoutRoot'));
      expect(rendered, contains('checkoutHead'));
    });
    test('resolves every declared JSON pointer', () {
      final lensBinaryDir = StalenessReport.resolvePath('/binaryDir');
      expect(lensBinaryDir, isNotNull);
      expect(lensBinaryDir!.path, equals('/binaryDir'));
      final lensBuildCommit = StalenessReport.resolvePath('/buildCommit');
      expect(lensBuildCommit, isNotNull);
      expect(lensBuildCommit!.path, equals('/buildCommit'));
      final lensCheckoutRoot = StalenessReport.resolvePath('/checkoutRoot');
      expect(lensCheckoutRoot, isNotNull);
      expect(lensCheckoutRoot!.path, equals('/checkoutRoot'));
      final lensCheckoutHead = StalenessReport.resolvePath('/checkoutHead');
      expect(lensCheckoutHead, isNotNull);
      expect(lensCheckoutHead!.path, equals('/checkoutHead'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = StalenessReport.fromTrusted(
        binaryDir: 'binaryDir-alpha-0',
        buildCommit: 'buildCommit-alpha-1',
        checkoutRoot: 'checkoutRoot-alpha-2',
        checkoutHead: 'checkoutHead-alpha-3',
      );
      final updated0 = baseline.copyWith(binaryDir: 'binaryDir-beta-1');
      expect(updated0.binaryDir, equals('binaryDir-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(buildCommit: 'buildCommit-beta-2');
      expect(updated1.buildCommit, equals('buildCommit-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(checkoutRoot: 'checkoutRoot-beta-3');
      expect(updated2.checkoutRoot, equals('checkoutRoot-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(checkoutHead: 'checkoutHead-beta-4');
      expect(updated3.checkoutHead, equals('checkoutHead-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = StalenessReport.fromTrusted(
        binaryDir: 'binaryDir-alpha-0',
        buildCommit: 'buildCommit-alpha-1',
        checkoutRoot: 'checkoutRoot-alpha-2',
        checkoutHead: 'checkoutHead-alpha-3',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['binaryDir'] = Object();
      final bad0 = StalenessReport.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<StalenessReport>>());
      expect(
        (bad0 as BoundaryErr<StalenessReport>).violations.any(
          (FieldViolation v) =>
              v.path == '/binaryDir' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['buildCommit'] = Object();
      final bad1 = StalenessReport.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<StalenessReport>>());
      expect(
        (bad1 as BoundaryErr<StalenessReport>).violations.any(
          (FieldViolation v) =>
              v.path == '/buildCommit' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['checkoutRoot'] = Object();
      final bad2 = StalenessReport.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<StalenessReport>>());
      expect(
        (bad2 as BoundaryErr<StalenessReport>).violations.any(
          (FieldViolation v) =>
              v.path == '/checkoutRoot' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['checkoutHead'] = Object();
      final bad3 = StalenessReport.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<StalenessReport>>());
      expect(
        (bad3 as BoundaryErr<StalenessReport>).violations.any(
          (FieldViolation v) =>
              v.path == '/checkoutHead' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(StalenessReportFields.binaryDir.name, equals('binaryDir'));
      expect(StalenessReportFields.binaryDir.jsonKey, equals('binaryDir'));
      expect(StalenessReportFields.binaryDir.pointer, equals('/binaryDir'));
      expect(StalenessReportFields.buildCommit.name, equals('buildCommit'));
      expect(StalenessReportFields.buildCommit.jsonKey, equals('buildCommit'));
      expect(StalenessReportFields.buildCommit.pointer, equals('/buildCommit'));
      expect(StalenessReportFields.checkoutRoot.name, equals('checkoutRoot'));
      expect(
        StalenessReportFields.checkoutRoot.jsonKey,
        equals('checkoutRoot'),
      );
      expect(
        StalenessReportFields.checkoutRoot.pointer,
        equals('/checkoutRoot'),
      );
      expect(StalenessReportFields.checkoutHead.name, equals('checkoutHead'));
      expect(
        StalenessReportFields.checkoutHead.jsonKey,
        equals('checkoutHead'),
      );
      expect(
        StalenessReportFields.checkoutHead.pointer,
        equals('/checkoutHead'),
      );
      expect(StalenessReportFields.all.length, 4);
      expect(StalenessReportFields.all.first.name, equals('binaryDir'));
      expect(
        StalenessReportFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'binaryDir',
          'buildCommit',
          'checkoutRoot',
          'checkoutHead',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = StalenessReportMockData.single(seed: 3);
      expect(seededOnce, equals(StalenessReportMockData.single(seed: 3)));
      final seededList = StalenessReportMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(StalenessReportMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(StalenessReportMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(StalenessReportMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(StalenessReportMockData.single(seed: 3)),
      );
      expect(
        StalenessReportMockData.single(seed: 3),
        isNot(equals(StalenessReportMockData.single(seed: 9))),
      );
    });
  });
}
