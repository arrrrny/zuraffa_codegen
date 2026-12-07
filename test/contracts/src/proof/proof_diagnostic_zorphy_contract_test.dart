// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

void main() {
  group('ProofDiagnostic generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ProofDiagnostic.fromTrusted(
        code: 'code-alpha-0',
        severity: ProofSeverity.warning,
        filePath: 'filePath-alpha-2',
        line: 103,
        column: 104,
        message: 'message-alpha-5',
        fixHint: 'fixHint-alpha-6',
      );
      final clone = ProofDiagnostic.fromTrusted(
        code: 'code-alpha-0',
        severity: ProofSeverity.warning,
        filePath: 'filePath-alpha-2',
        line: 103,
        column: 104,
        message: 'message-alpha-5',
        fixHint: 'fixHint-alpha-6',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ProofDiagnostic.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ProofDiagnostic.fromTrusted(
        code: 'code-alpha-0',
        severity: ProofSeverity.warning,
        filePath: 'filePath-alpha-0',
        line: 100,
        column: 100,
        message: 'message-alpha-0',
        fixHint: 'fixHint-alpha-0',
      );
      expect(trusted, isA<ProofDiagnostic>());
      final rendered = baseline.toString();
      expect(rendered, contains('ProofDiagnostic'));
      expect(rendered, contains('code'));
      expect(rendered, contains('severity'));
      expect(rendered, contains('filePath'));
      expect(rendered, contains('line'));
      expect(rendered, contains('column'));
      expect(rendered, contains('message'));
      expect(rendered, contains('fixHint'));
    });
    test('resolves every declared JSON pointer', () {
      final lensCode = ProofDiagnostic.resolvePath('/code');
      expect(lensCode, isNotNull);
      expect(lensCode!.path, equals('/code'));
      final lensSeverity = ProofDiagnostic.resolvePath('/severity');
      expect(lensSeverity, isNotNull);
      expect(lensSeverity!.path, equals('/severity'));
      final lensFilePath = ProofDiagnostic.resolvePath('/filePath');
      expect(lensFilePath, isNotNull);
      expect(lensFilePath!.path, equals('/filePath'));
      final lensLine = ProofDiagnostic.resolvePath('/line');
      expect(lensLine, isNotNull);
      expect(lensLine!.path, equals('/line'));
      final lensColumn = ProofDiagnostic.resolvePath('/column');
      expect(lensColumn, isNotNull);
      expect(lensColumn!.path, equals('/column'));
      final lensMessage = ProofDiagnostic.resolvePath('/message');
      expect(lensMessage, isNotNull);
      expect(lensMessage!.path, equals('/message'));
      final lensFixHint = ProofDiagnostic.resolvePath('/fixHint');
      expect(lensFixHint, isNotNull);
      expect(lensFixHint!.path, equals('/fixHint'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ProofDiagnostic.fromTrusted(
        code: 'code-alpha-0',
        severity: ProofSeverity.warning,
        filePath: 'filePath-alpha-2',
        line: 103,
        column: 104,
        message: 'message-alpha-5',
        fixHint: 'fixHint-alpha-6',
      );
      final updated0 = baseline.copyWith(code: 'code-beta-1');
      expect(updated0.code, equals('code-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(severity: ProofSeverity.error);
      expect(updated1.severity, equals(ProofSeverity.error));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(filePath: 'filePath-beta-3');
      expect(updated2.filePath, equals('filePath-beta-3'));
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
      final updated5 = baseline.copyWith(message: 'message-beta-6');
      expect(updated5.message, equals('message-beta-6'));
      expect(updated5, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated5)));
      expect(updated5 != baseline, isTrue);
      expect(baseline != updated5, isTrue);
      expect(updated5.hashCode, isNot(equals(baseline.hashCode)));
      final updated6 = baseline.copyWith(fixHint: 'fixHint-beta-7');
      expect(updated6.fixHint, equals('fixHint-beta-7'));
      expect(updated6, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated6)));
      expect(updated6 != baseline, isTrue);
      expect(baseline != updated6, isTrue);
      expect(updated6.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ProofDiagnostic.fromTrusted(
        code: 'code-alpha-0',
        severity: ProofSeverity.warning,
        filePath: 'filePath-alpha-2',
        line: 103,
        column: 104,
        message: 'message-alpha-5',
        fixHint: 'fixHint-alpha-6',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['code'] = Object();
      final bad0 = ProofDiagnostic.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ProofDiagnostic>>());
      expect(
        (bad0 as BoundaryErr<ProofDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/code' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['severity'] = Object();
      final bad1 = ProofDiagnostic.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ProofDiagnostic>>());
      expect(
        (bad1 as BoundaryErr<ProofDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/severity' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['filePath'] = Object();
      final bad2 = ProofDiagnostic.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ProofDiagnostic>>());
      expect(
        (bad2 as BoundaryErr<ProofDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/filePath' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['line'] = Object();
      final bad3 = ProofDiagnostic.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<ProofDiagnostic>>());
      expect(
        (bad3 as BoundaryErr<ProofDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/line' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['column'] = Object();
      final bad4 = ProofDiagnostic.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<ProofDiagnostic>>());
      expect(
        (bad4 as BoundaryErr<ProofDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/column' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final bad5Wire = Map<String, Object?>.of(validWire);
      bad5Wire['message'] = Object();
      final bad5 = ProofDiagnostic.fromWire(bad5Wire);
      expect(bad5.isOk, isFalse);
      expect(bad5, isA<BoundaryErr<ProofDiagnostic>>());
      expect(
        (bad5 as BoundaryErr<ProofDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/message' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad5.getOrThrow(), throwsStateError);
      final bad6Wire = Map<String, Object?>.of(validWire);
      bad6Wire['fixHint'] = Object();
      final bad6 = ProofDiagnostic.fromWire(bad6Wire);
      expect(bad6.isOk, isFalse);
      expect(bad6, isA<BoundaryErr<ProofDiagnostic>>());
      expect(
        (bad6 as BoundaryErr<ProofDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/fixHint' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad6.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ProofDiagnosticFields.code.name, equals('code'));
      expect(ProofDiagnosticFields.code.jsonKey, equals('code'));
      expect(ProofDiagnosticFields.code.pointer, equals('/code'));
      expect(ProofDiagnosticFields.severity.name, equals('severity'));
      expect(ProofDiagnosticFields.severity.jsonKey, equals('severity'));
      expect(ProofDiagnosticFields.severity.pointer, equals('/severity'));
      expect(ProofDiagnosticFields.filePath.name, equals('filePath'));
      expect(ProofDiagnosticFields.filePath.jsonKey, equals('filePath'));
      expect(ProofDiagnosticFields.filePath.pointer, equals('/filePath'));
      expect(ProofDiagnosticFields.line.name, equals('line'));
      expect(ProofDiagnosticFields.line.jsonKey, equals('line'));
      expect(ProofDiagnosticFields.line.pointer, equals('/line'));
      expect(ProofDiagnosticFields.column.name, equals('column'));
      expect(ProofDiagnosticFields.column.jsonKey, equals('column'));
      expect(ProofDiagnosticFields.column.pointer, equals('/column'));
      expect(ProofDiagnosticFields.message.name, equals('message'));
      expect(ProofDiagnosticFields.message.jsonKey, equals('message'));
      expect(ProofDiagnosticFields.message.pointer, equals('/message'));
      expect(ProofDiagnosticFields.fixHint.name, equals('fixHint'));
      expect(ProofDiagnosticFields.fixHint.jsonKey, equals('fixHint'));
      expect(ProofDiagnosticFields.fixHint.pointer, equals('/fixHint'));
      expect(ProofDiagnosticFields.all.length, 7);
      expect(ProofDiagnosticFields.all.first.name, equals('code'));
      expect(
        ProofDiagnosticFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'code',
          'severity',
          'filePath',
          'line',
          'column',
          'message',
          'fixHint',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ProofDiagnosticMockData.single(seed: 3);
      expect(seededOnce, equals(ProofDiagnosticMockData.single(seed: 3)));
      final seededList = ProofDiagnosticMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ProofDiagnosticMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ProofDiagnosticMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ProofDiagnosticMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ProofDiagnosticMockData.single(seed: 3)),
      );
      expect(
        ProofDiagnosticMockData.single(seed: 3),
        isNot(equals(ProofDiagnosticMockData.single(seed: 9))),
      );
    });
  });
}
