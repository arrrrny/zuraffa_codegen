// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

void main() {
  group('XrayVmLibrary generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = XrayVmLibrary.fromTrusted(
        id: 'id-alpha-0',
        uri: 'uri-alpha-1',
      );
      final clone = XrayVmLibrary.fromTrusted(
        id: 'id-alpha-0',
        uri: 'uri-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = XrayVmLibrary.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = XrayVmLibrary.fromTrusted(
        id: 'id-alpha-0',
        uri: 'uri-alpha-0',
      );
      expect(trusted, isA<XrayVmLibrary>());
      final rendered = baseline.toString();
      expect(rendered, contains('XrayVmLibrary'));
      expect(rendered, contains('id'));
      expect(rendered, contains('uri'));
    });
    test('resolves every declared JSON pointer', () {
      final lensId = XrayVmLibrary.resolvePath('/id');
      expect(lensId, isNotNull);
      expect(lensId!.path, equals('/id'));
      final lensUri = XrayVmLibrary.resolvePath('/uri');
      expect(lensUri, isNotNull);
      expect(lensUri!.path, equals('/uri'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = XrayVmLibrary.fromTrusted(
        id: 'id-alpha-0',
        uri: 'uri-alpha-1',
      );
      final updated0 = baseline.copyWith(id: 'id-beta-1');
      expect(updated0.id, equals('id-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(uri: 'uri-beta-2');
      expect(updated1.uri, equals('uri-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = XrayVmLibrary.fromTrusted(
        id: 'id-alpha-0',
        uri: 'uri-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['id'] = Object();
      final bad0 = XrayVmLibrary.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<XrayVmLibrary>>());
      expect(
        (bad0 as BoundaryErr<XrayVmLibrary>).violations.any(
          (FieldViolation v) =>
              v.path == '/id' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['uri'] = Object();
      final bad1 = XrayVmLibrary.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<XrayVmLibrary>>());
      expect(
        (bad1 as BoundaryErr<XrayVmLibrary>).violations.any(
          (FieldViolation v) =>
              v.path == '/uri' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(XrayVmLibraryFields.id.name, equals('id'));
      expect(XrayVmLibraryFields.id.jsonKey, equals('id'));
      expect(XrayVmLibraryFields.id.pointer, equals('/id'));
      expect(XrayVmLibraryFields.uri.name, equals('uri'));
      expect(XrayVmLibraryFields.uri.jsonKey, equals('uri'));
      expect(XrayVmLibraryFields.uri.pointer, equals('/uri'));
      expect(XrayVmLibraryFields.all.length, 2);
      expect(XrayVmLibraryFields.all.first.name, equals('id'));
      expect(
        XrayVmLibraryFields.all.map((f) => f.name).toSet(),
        equals(<String>{'id', 'uri'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = XrayVmLibraryMockData.single(seed: 3);
      expect(seededOnce, equals(XrayVmLibraryMockData.single(seed: 3)));
      final seededList = XrayVmLibraryMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(XrayVmLibraryMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(XrayVmLibraryMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(XrayVmLibraryMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(XrayVmLibraryMockData.single(seed: 3)),
      );
      expect(
        XrayVmLibraryMockData.single(seed: 3),
        isNot(equals(XrayVmLibraryMockData.single(seed: 9))),
      );
    });
  });
  group('XrayIntentOutcome generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = XrayIntentOutcome.fromTrusted(
        intent: 'intent-alpha-0',
        accepted: true,
      );
      final clone = XrayIntentOutcome.fromTrusted(
        intent: 'intent-alpha-0',
        accepted: true,
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = XrayIntentOutcome.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = XrayIntentOutcome.fromTrusted(
        intent: 'intent-alpha-0',
        accepted: true,
      );
      expect(trusted, isA<XrayIntentOutcome>());
      final rendered = baseline.toString();
      expect(rendered, contains('XrayIntentOutcome'));
      expect(rendered, contains('intent'));
      expect(rendered, contains('accepted'));
      expect(rendered, contains('data'));
      expect(rendered, contains('rejection'));
      expect(rendered, contains('pending'));
    });
    test('resolves every declared JSON pointer', () {
      final lensIntent = XrayIntentOutcome.resolvePath('/intent');
      expect(lensIntent, isNotNull);
      expect(lensIntent!.path, equals('/intent'));
      final lensAccepted = XrayIntentOutcome.resolvePath('/accepted');
      expect(lensAccepted, isNotNull);
      expect(lensAccepted!.path, equals('/accepted'));
      final lensData = XrayIntentOutcome.resolvePath('/data');
      expect(lensData, isNotNull);
      expect(lensData!.path, equals('/data'));
      final lensRejection = XrayIntentOutcome.resolvePath('/rejection');
      expect(lensRejection, isNotNull);
      expect(lensRejection!.path, equals('/rejection'));
      final lensPending = XrayIntentOutcome.resolvePath('/pending');
      expect(lensPending, isNotNull);
      expect(lensPending!.path, equals('/pending'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = XrayIntentOutcome.fromTrusted(
        intent: 'intent-alpha-0',
        accepted: true,
      );
      final updated0 = baseline.copyWith(intent: 'intent-beta-1');
      expect(updated0.intent, equals('intent-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(accepted: false);
      expect(updated1.accepted, equals(false));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        data: <String, Object?>{'dataKey-alpha-3': 'dataValue-beta-5'},
      );
      expect(
        updated2.data,
        equals(<String, Object?>{'dataKey-alpha-3': 'dataValue-beta-5'}),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final cleared2 = updated2.copyWith(data: null);
      expect(cleared2.data, isNull);
      expect(cleared2 != updated2, isTrue);
      expect(cleared2, isNot(equals(updated2)));
      final updated3 = baseline.copyWith(rejection: 'rejection-beta-4');
      expect(updated3.rejection, equals('rejection-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final cleared3 = updated3.copyWith(rejection: null);
      expect(cleared3.rejection, isNull);
      expect(cleared3 != updated3, isTrue);
      expect(cleared3, isNot(equals(updated3)));
      final updated4 = baseline.copyWith(pending: false);
      expect(updated4.pending, equals(false));
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
      final cleared4 = updated4.copyWith(pending: null);
      expect(cleared4.pending, isNull);
      expect(cleared4 != updated4, isTrue);
      expect(cleared4, isNot(equals(updated4)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = XrayIntentOutcome.fromTrusted(
        intent: 'intent-alpha-0',
        accepted: true,
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['intent'] = Object();
      final bad0 = XrayIntentOutcome.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<XrayIntentOutcome>>());
      expect(
        (bad0 as BoundaryErr<XrayIntentOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/intent' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['accepted'] = Object();
      final bad1 = XrayIntentOutcome.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<XrayIntentOutcome>>());
      expect(
        (bad1 as BoundaryErr<XrayIntentOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/accepted' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['data'] = Object();
      final bad2 = XrayIntentOutcome.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<XrayIntentOutcome>>());
      expect(
        (bad2 as BoundaryErr<XrayIntentOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/data' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final omittedNullable_2Wire = Map<String, Object?>.of(validWire);
      omittedNullable_2Wire.remove('data');
      final omittedNullable_2 = XrayIntentOutcome.fromWire(
        omittedNullable_2Wire,
      );
      expect(omittedNullable_2.isOk, isTrue);
      expect(omittedNullable_2.valueOrNull?.data, isNull);
      final nullNullable_2Wire = Map<String, Object?>.of(validWire);
      nullNullable_2Wire['data'] = null;
      final nullNullable_2 = XrayIntentOutcome.fromWire(nullNullable_2Wire);
      expect(nullNullable_2.isOk, isTrue);
      expect(nullNullable_2.valueOrNull?.data, isNull);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['rejection'] = Object();
      final bad3 = XrayIntentOutcome.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<XrayIntentOutcome>>());
      expect(
        (bad3 as BoundaryErr<XrayIntentOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/rejection' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final omittedNullable_3Wire = Map<String, Object?>.of(validWire);
      omittedNullable_3Wire.remove('rejection');
      final omittedNullable_3 = XrayIntentOutcome.fromWire(
        omittedNullable_3Wire,
      );
      expect(omittedNullable_3.isOk, isTrue);
      expect(omittedNullable_3.valueOrNull?.rejection, isNull);
      final nullNullable_3Wire = Map<String, Object?>.of(validWire);
      nullNullable_3Wire['rejection'] = null;
      final nullNullable_3 = XrayIntentOutcome.fromWire(nullNullable_3Wire);
      expect(nullNullable_3.isOk, isTrue);
      expect(nullNullable_3.valueOrNull?.rejection, isNull);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['pending'] = Object();
      final bad4 = XrayIntentOutcome.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<XrayIntentOutcome>>());
      expect(
        (bad4 as BoundaryErr<XrayIntentOutcome>).violations.any(
          (FieldViolation v) =>
              v.path == '/pending' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final omittedNullable_4Wire = Map<String, Object?>.of(validWire);
      omittedNullable_4Wire.remove('pending');
      final omittedNullable_4 = XrayIntentOutcome.fromWire(
        omittedNullable_4Wire,
      );
      expect(omittedNullable_4.isOk, isTrue);
      expect(omittedNullable_4.valueOrNull?.pending, isNull);
      final nullNullable_4Wire = Map<String, Object?>.of(validWire);
      nullNullable_4Wire['pending'] = null;
      final nullNullable_4 = XrayIntentOutcome.fromWire(nullNullable_4Wire);
      expect(nullNullable_4.isOk, isTrue);
      expect(nullNullable_4.valueOrNull?.pending, isNull);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(XrayIntentOutcomeFields.intent.name, equals('intent'));
      expect(XrayIntentOutcomeFields.intent.jsonKey, equals('intent'));
      expect(XrayIntentOutcomeFields.intent.pointer, equals('/intent'));
      expect(XrayIntentOutcomeFields.accepted.name, equals('accepted'));
      expect(XrayIntentOutcomeFields.accepted.jsonKey, equals('accepted'));
      expect(XrayIntentOutcomeFields.accepted.pointer, equals('/accepted'));
      expect(XrayIntentOutcomeFields.data.name, equals('data'));
      expect(XrayIntentOutcomeFields.data.jsonKey, equals('data'));
      expect(XrayIntentOutcomeFields.data.pointer, equals('/data'));
      expect(XrayIntentOutcomeFields.rejection.name, equals('rejection'));
      expect(XrayIntentOutcomeFields.rejection.jsonKey, equals('rejection'));
      expect(XrayIntentOutcomeFields.rejection.pointer, equals('/rejection'));
      expect(XrayIntentOutcomeFields.pending.name, equals('pending'));
      expect(XrayIntentOutcomeFields.pending.jsonKey, equals('pending'));
      expect(XrayIntentOutcomeFields.pending.pointer, equals('/pending'));
      expect(XrayIntentOutcomeFields.all.length, 5);
      expect(XrayIntentOutcomeFields.all.first.name, equals('intent'));
      expect(
        XrayIntentOutcomeFields.all.map((f) => f.name).toSet(),
        equals(<String>{'intent', 'accepted', 'data', 'rejection', 'pending'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = XrayIntentOutcomeMockData.single(seed: 3);
      expect(seededOnce, equals(XrayIntentOutcomeMockData.single(seed: 3)));
      final seededList = XrayIntentOutcomeMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(XrayIntentOutcomeMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(XrayIntentOutcomeMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(XrayIntentOutcomeMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(XrayIntentOutcomeMockData.single(seed: 3)),
      );
      expect(
        XrayIntentOutcomeMockData.single(seed: 3),
        isNot(equals(XrayIntentOutcomeMockData.single(seed: 9))),
      );
    });
  });
}
