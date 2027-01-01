// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/cli/proof_header_skew.dart';

void main() {
  group('ProofHeaderSkew generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ProofHeaderSkew.fromTrusted(
        path: 'path-alpha-0',
        headerVersion: 'headerVersion-alpha-1',
      );
      final clone = ProofHeaderSkew.fromTrusted(
        path: 'path-alpha-0',
        headerVersion: 'headerVersion-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ProofHeaderSkew.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ProofHeaderSkew.fromTrusted(
        path: 'path-alpha-0',
        headerVersion: 'headerVersion-alpha-0',
      );
      expect(trusted, isA<ProofHeaderSkew>());
      final rendered = baseline.toString();
      expect(rendered, contains('ProofHeaderSkew'));
      expect(rendered, contains('path'));
      expect(rendered, contains('headerVersion'));
    });
    test('resolves every declared JSON pointer', () {
      final lensPath = ProofHeaderSkew.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
      final lensHeaderVersion = ProofHeaderSkew.resolvePath('/headerVersion');
      expect(lensHeaderVersion, isNotNull);
      expect(lensHeaderVersion!.path, equals('/headerVersion'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ProofHeaderSkew.fromTrusted(
        path: 'path-alpha-0',
        headerVersion: 'headerVersion-alpha-1',
      );
      final updated0 = baseline.copyWith(path: 'path-beta-1');
      expect(updated0.path, equals('path-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(headerVersion: 'headerVersion-beta-2');
      expect(updated1.headerVersion, equals('headerVersion-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ProofHeaderSkew.fromTrusted(
        path: 'path-alpha-0',
        headerVersion: 'headerVersion-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['path'] = Object();
      final bad0 = ProofHeaderSkew.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ProofHeaderSkew>>());
      expect(
        (bad0 as BoundaryErr<ProofHeaderSkew>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['headerVersion'] = Object();
      final bad1 = ProofHeaderSkew.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ProofHeaderSkew>>());
      expect(
        (bad1 as BoundaryErr<ProofHeaderSkew>).violations.any(
          (FieldViolation v) =>
              v.path == '/headerVersion' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ProofHeaderSkewFields.path.name, equals('path'));
      expect(ProofHeaderSkewFields.path.jsonKey, equals('path'));
      expect(ProofHeaderSkewFields.path.pointer, equals('/path'));
      expect(ProofHeaderSkewFields.headerVersion.name, equals('headerVersion'));
      expect(
        ProofHeaderSkewFields.headerVersion.jsonKey,
        equals('headerVersion'),
      );
      expect(
        ProofHeaderSkewFields.headerVersion.pointer,
        equals('/headerVersion'),
      );
      expect(ProofHeaderSkewFields.all.length, 2);
      expect(ProofHeaderSkewFields.all.first.name, equals('path'));
      expect(
        ProofHeaderSkewFields.all.map((f) => f.name).toSet(),
        equals(<String>{'path', 'headerVersion'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ProofHeaderSkewMockData.single(seed: 3);
      expect(seededOnce, equals(ProofHeaderSkewMockData.single(seed: 3)));
      final seededList = ProofHeaderSkewMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ProofHeaderSkewMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ProofHeaderSkewMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ProofHeaderSkewMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ProofHeaderSkewMockData.single(seed: 3)),
      );
      expect(
        ProofHeaderSkewMockData.single(seed: 3),
        isNot(equals(ProofHeaderSkewMockData.single(seed: 9))),
      );
    });
  });
  group('ProofHeaderSkewReport generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ProofHeaderSkewReport.fromTrusted(
        generatedPaths: <String>['generatedPathsItem-alpha-1'],
        skews: <ProofHeaderSkew>[
          ProofHeaderSkew.fromTrusted(
            path: 'path-alpha-4',
            headerVersion: 'headerVersion-alpha-5',
          ),
        ],
      );
      final clone = ProofHeaderSkewReport.fromTrusted(
        generatedPaths: <String>['generatedPathsItem-alpha-1'],
        skews: <ProofHeaderSkew>[
          ProofHeaderSkew.fromTrusted(
            path: 'path-alpha-4',
            headerVersion: 'headerVersion-alpha-5',
          ),
        ],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ProofHeaderSkewReport.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ProofHeaderSkewReport.fromTrusted(
        generatedPaths: <String>['generatedPathsItem-alpha-1'],
        skews: <ProofHeaderSkew>[
          ProofHeaderSkew.fromTrusted(
            path: 'path-alpha-2',
            headerVersion: 'headerVersion-alpha-3',
          ),
        ],
      );
      expect(trusted, isA<ProofHeaderSkewReport>());
      final rendered = baseline.toString();
      expect(rendered, contains('ProofHeaderSkewReport'));
      expect(rendered, contains('generatedPaths'));
      expect(rendered, contains('lockedVersion'));
      expect(rendered, contains('skews'));
    });
    test('resolves every declared JSON pointer', () {
      final lensGeneratedPaths = ProofHeaderSkewReport.resolvePath(
        '/generatedPaths',
      );
      expect(lensGeneratedPaths, isNotNull);
      expect(lensGeneratedPaths!.path, equals('/generatedPaths'));
      final lensLockedVersion = ProofHeaderSkewReport.resolvePath(
        '/lockedVersion',
      );
      expect(lensLockedVersion, isNotNull);
      expect(lensLockedVersion!.path, equals('/lockedVersion'));
      final lensSkews = ProofHeaderSkewReport.resolvePath('/skews');
      expect(lensSkews, isNotNull);
      expect(lensSkews!.path, equals('/skews'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ProofHeaderSkewReport.fromTrusted(
        generatedPaths: <String>['generatedPathsItem-alpha-1'],
        skews: <ProofHeaderSkew>[
          ProofHeaderSkew.fromTrusted(
            path: 'path-alpha-4',
            headerVersion: 'headerVersion-alpha-5',
          ),
        ],
      );
      final updated0 = baseline.copyWith(
        generatedPaths: <String>[
          'generatedPathsItem-alpha-1',
          'generatedPathsItem-beta-2',
        ],
      );
      expect(
        updated0.generatedPaths,
        equals(<String>[
          'generatedPathsItem-alpha-1',
          'generatedPathsItem-beta-2',
        ]),
      );
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(lockedVersion: 'lockedVersion-beta-2');
      expect(updated1.lockedVersion, equals('lockedVersion-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final cleared1 = updated1.copyWith(lockedVersion: null);
      expect(cleared1.lockedVersion, isNull);
      expect(cleared1 != updated1, isTrue);
      expect(cleared1, isNot(equals(updated1)));
      final updated2 = baseline.copyWith(
        skews: <ProofHeaderSkew>[
          ProofHeaderSkew.fromTrusted(
            path: 'path-alpha-4',
            headerVersion: 'headerVersion-alpha-5',
          ),
          ProofHeaderSkew.fromTrusted(
            path: 'path-beta-7',
            headerVersion: 'headerVersion-beta-8',
          ),
        ],
      );
      expect(
        updated2.skews,
        equals(<ProofHeaderSkew>[
          ProofHeaderSkew.fromTrusted(
            path: 'path-alpha-4',
            headerVersion: 'headerVersion-alpha-5',
          ),
          ProofHeaderSkew.fromTrusted(
            path: 'path-beta-7',
            headerVersion: 'headerVersion-beta-8',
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
      final baseline = ProofHeaderSkewReport.fromTrusted(
        generatedPaths: <String>['generatedPathsItem-alpha-1'],
        skews: <ProofHeaderSkew>[
          ProofHeaderSkew.fromTrusted(
            path: 'path-alpha-4',
            headerVersion: 'headerVersion-alpha-5',
          ),
        ],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['generatedPaths'] = Object();
      final bad0 = ProofHeaderSkewReport.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ProofHeaderSkewReport>>());
      expect(
        (bad0 as BoundaryErr<ProofHeaderSkewReport>).violations.any(
          (FieldViolation v) =>
              v.path == '/generatedPaths' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['lockedVersion'] = Object();
      final bad1 = ProofHeaderSkewReport.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ProofHeaderSkewReport>>());
      expect(
        (bad1 as BoundaryErr<ProofHeaderSkewReport>).violations.any(
          (FieldViolation v) =>
              v.path == '/lockedVersion' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final omittedNullable_1Wire = Map<String, Object?>.of(validWire);
      omittedNullable_1Wire.remove('lockedVersion');
      final omittedNullable_1 = ProofHeaderSkewReport.fromWire(
        omittedNullable_1Wire,
      );
      expect(omittedNullable_1.isOk, isTrue);
      expect(omittedNullable_1.valueOrNull?.lockedVersion, isNull);
      final nullNullable_1Wire = Map<String, Object?>.of(validWire);
      nullNullable_1Wire['lockedVersion'] = null;
      final nullNullable_1 = ProofHeaderSkewReport.fromWire(nullNullable_1Wire);
      expect(nullNullable_1.isOk, isTrue);
      expect(nullNullable_1.valueOrNull?.lockedVersion, isNull);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['skews'] = Object();
      final bad2 = ProofHeaderSkewReport.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ProofHeaderSkewReport>>());
      expect(
        (bad2 as BoundaryErr<ProofHeaderSkewReport>).violations.any(
          (FieldViolation v) =>
              v.path == '/skews' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(
        ProofHeaderSkewReportFields.generatedPaths.name,
        equals('generatedPaths'),
      );
      expect(
        ProofHeaderSkewReportFields.generatedPaths.jsonKey,
        equals('generatedPaths'),
      );
      expect(
        ProofHeaderSkewReportFields.generatedPaths.pointer,
        equals('/generatedPaths'),
      );
      expect(
        ProofHeaderSkewReportFields.lockedVersion.name,
        equals('lockedVersion'),
      );
      expect(
        ProofHeaderSkewReportFields.lockedVersion.jsonKey,
        equals('lockedVersion'),
      );
      expect(
        ProofHeaderSkewReportFields.lockedVersion.pointer,
        equals('/lockedVersion'),
      );
      expect(ProofHeaderSkewReportFields.skews.name, equals('skews'));
      expect(ProofHeaderSkewReportFields.skews.jsonKey, equals('skews'));
      expect(ProofHeaderSkewReportFields.skews.pointer, equals('/skews'));
      expect(ProofHeaderSkewReportFields.all.length, 3);
      expect(
        ProofHeaderSkewReportFields.all.first.name,
        equals('generatedPaths'),
      );
      expect(
        ProofHeaderSkewReportFields.all.map((f) => f.name).toSet(),
        equals(<String>{'generatedPaths', 'lockedVersion', 'skews'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ProofHeaderSkewReportMockData.single(seed: 3);
      expect(seededOnce, equals(ProofHeaderSkewReportMockData.single(seed: 3)));
      final seededList = ProofHeaderSkewReportMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ProofHeaderSkewReportMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ProofHeaderSkewReportMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ProofHeaderSkewReportMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ProofHeaderSkewReportMockData.single(seed: 3)),
      );
      expect(
        ProofHeaderSkewReportMockData.single(seed: 3),
        isNot(equals(ProofHeaderSkewReportMockData.single(seed: 9))),
      );
    });
  });
}
