// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/diagnostics/semantics_audit.dart';

void main() {
  group('ZfaDiagnostic generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ZfaDiagnostic.fromTrusted(
        code: ZfaDiagnosticCode.zfa008,
        nodePath: 'nodePath-alpha-1',
        message: 'message-alpha-2',
      );
      final clone = ZfaDiagnostic.fromTrusted(
        code: ZfaDiagnosticCode.zfa008,
        nodePath: 'nodePath-alpha-1',
        message: 'message-alpha-2',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ZfaDiagnostic.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ZfaDiagnostic.fromTrusted(
        code: ZfaDiagnosticCode.zfa008,
        nodePath: 'nodePath-alpha-0',
        message: 'message-alpha-0',
      );
      expect(trusted, isA<ZfaDiagnostic>());
      final rendered = baseline.toString();
      expect(rendered, contains('ZfaDiagnostic'));
      expect(rendered, contains('code'));
      expect(rendered, contains('nodePath'));
      expect(rendered, contains('message'));
    });
    test('resolves every declared JSON pointer', () {
      final lensCode = ZfaDiagnostic.resolvePath('/code');
      expect(lensCode, isNotNull);
      expect(lensCode!.path, equals('/code'));
      final lensNodePath = ZfaDiagnostic.resolvePath('/nodePath');
      expect(lensNodePath, isNotNull);
      expect(lensNodePath!.path, equals('/nodePath'));
      final lensMessage = ZfaDiagnostic.resolvePath('/message');
      expect(lensMessage, isNotNull);
      expect(lensMessage!.path, equals('/message'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ZfaDiagnostic.fromTrusted(
        code: ZfaDiagnosticCode.zfa008,
        nodePath: 'nodePath-alpha-1',
        message: 'message-alpha-2',
      );
      final updated0 = baseline.copyWith(code: ZfaDiagnosticCode.zfa008);
      expect(updated0.code, equals(ZfaDiagnosticCode.zfa008));
      final updated1 = baseline.copyWith(nodePath: 'nodePath-beta-2');
      expect(updated1.nodePath, equals('nodePath-beta-2'));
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
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ZfaDiagnostic.fromTrusted(
        code: ZfaDiagnosticCode.zfa008,
        nodePath: 'nodePath-alpha-1',
        message: 'message-alpha-2',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['code'] = Object();
      final bad0 = ZfaDiagnostic.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ZfaDiagnostic>>());
      expect(
        (bad0 as BoundaryErr<ZfaDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/code' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['nodePath'] = Object();
      final bad1 = ZfaDiagnostic.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ZfaDiagnostic>>());
      expect(
        (bad1 as BoundaryErr<ZfaDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/nodePath' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['message'] = Object();
      final bad2 = ZfaDiagnostic.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ZfaDiagnostic>>());
      expect(
        (bad2 as BoundaryErr<ZfaDiagnostic>).violations.any(
          (FieldViolation v) =>
              v.path == '/message' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ZfaDiagnosticFields.code.name, equals('code'));
      expect(ZfaDiagnosticFields.code.jsonKey, equals('code'));
      expect(ZfaDiagnosticFields.code.pointer, equals('/code'));
      expect(ZfaDiagnosticFields.nodePath.name, equals('nodePath'));
      expect(ZfaDiagnosticFields.nodePath.jsonKey, equals('nodePath'));
      expect(ZfaDiagnosticFields.nodePath.pointer, equals('/nodePath'));
      expect(ZfaDiagnosticFields.message.name, equals('message'));
      expect(ZfaDiagnosticFields.message.jsonKey, equals('message'));
      expect(ZfaDiagnosticFields.message.pointer, equals('/message'));
      expect(ZfaDiagnosticFields.all.length, 3);
      expect(ZfaDiagnosticFields.all.first.name, equals('code'));
      expect(
        ZfaDiagnosticFields.all.map((f) => f.name).toSet(),
        equals(<String>{'code', 'nodePath', 'message'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ZfaDiagnosticMockData.single(seed: 3);
      expect(seededOnce, equals(ZfaDiagnosticMockData.single(seed: 3)));
      final seededList = ZfaDiagnosticMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ZfaDiagnosticMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ZfaDiagnosticMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ZfaDiagnosticMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ZfaDiagnosticMockData.single(seed: 3)),
      );
      expect(
        ZfaDiagnosticMockData.single(seed: 3),
        isNot(equals(ZfaDiagnosticMockData.single(seed: 9))),
      );
    });
  });
}
