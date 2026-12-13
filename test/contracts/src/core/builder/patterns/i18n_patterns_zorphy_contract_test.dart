// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';

void main() {
  group('IcuPlural generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = IcuPlural.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final clone = IcuPlural.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = IcuPlural.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = IcuPlural.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      expect(trusted, isA<IcuPlural>());
      final rendered = baseline.toString();
      expect(rendered, contains('IcuPlural'));
      expect(rendered, contains('cases'));
    });
    test('resolves every declared JSON pointer', () {
      final lensCases = IcuPlural.resolvePath('/cases');
      expect(lensCases, isNotNull);
      expect(lensCases!.path, equals('/cases'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = IcuPlural.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final updated0 = baseline.copyWith(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-beta-3'},
      );
      expect(
        updated0.cases,
        equals(<String, String>{'casesKey-alpha-1': 'casesValue-beta-3'}),
      );
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = IcuPlural.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['cases'] = Object();
      final bad0 = IcuPlural.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<IcuPlural>>());
      expect(
        (bad0 as BoundaryErr<IcuPlural>).violations.any(
          (FieldViolation v) =>
              v.path == '/cases' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
    });
    test('names the offending entry path inside a map-typed field', () {
      final baseline = IcuPlural.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final validWire = baseline.toWire();
      final badEntry0Wire = Map<String, Object?>.of(validWire);
      badEntry0Wire['cases'] = <String, Object?>{'entry': Object()};
      final badEntry0 = IcuPlural.fromWire(badEntry0Wire);
      expect(badEntry0.isOk, isFalse);
      expect(badEntry0, isA<BoundaryErr<IcuPlural>>());
      expect(
        (badEntry0 as BoundaryErr<IcuPlural>).violations.any(
          (FieldViolation v) =>
              v.path == '/cases/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(IcuPluralFields.cases.name, equals('cases'));
      expect(IcuPluralFields.cases.jsonKey, equals('cases'));
      expect(IcuPluralFields.cases.pointer, equals('/cases'));
      expect(IcuPluralFields.all.length, 1);
      expect(IcuPluralFields.all.first.name, equals('cases'));
      expect(
        IcuPluralFields.all.map((f) => f.name).toSet(),
        equals(<String>{'cases'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = IcuPluralMockData.single(seed: 3);
      expect(seededOnce, equals(IcuPluralMockData.single(seed: 3)));
      final seededList = IcuPluralMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(IcuPluralMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(IcuPluralMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(IcuPluralMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(IcuPluralMockData.single(seed: 3)),
      );
    });
  });
  group('IcuGender generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = IcuGender.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final clone = IcuGender.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = IcuGender.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = IcuGender.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      expect(trusted, isA<IcuGender>());
      final rendered = baseline.toString();
      expect(rendered, contains('IcuGender'));
      expect(rendered, contains('cases'));
    });
    test('resolves every declared JSON pointer', () {
      final lensCases = IcuGender.resolvePath('/cases');
      expect(lensCases, isNotNull);
      expect(lensCases!.path, equals('/cases'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = IcuGender.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final updated0 = baseline.copyWith(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-beta-3'},
      );
      expect(
        updated0.cases,
        equals(<String, String>{'casesKey-alpha-1': 'casesValue-beta-3'}),
      );
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = IcuGender.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['cases'] = Object();
      final bad0 = IcuGender.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<IcuGender>>());
      expect(
        (bad0 as BoundaryErr<IcuGender>).violations.any(
          (FieldViolation v) =>
              v.path == '/cases' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
    });
    test('names the offending entry path inside a map-typed field', () {
      final baseline = IcuGender.fromTrusted(
        cases: <String, String>{'casesKey-alpha-1': 'casesValue-alpha-2'},
      );
      final validWire = baseline.toWire();
      final badEntry0Wire = Map<String, Object?>.of(validWire);
      badEntry0Wire['cases'] = <String, Object?>{'entry': Object()};
      final badEntry0 = IcuGender.fromWire(badEntry0Wire);
      expect(badEntry0.isOk, isFalse);
      expect(badEntry0, isA<BoundaryErr<IcuGender>>());
      expect(
        (badEntry0 as BoundaryErr<IcuGender>).violations.any(
          (FieldViolation v) =>
              v.path == '/cases/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(IcuGenderFields.cases.name, equals('cases'));
      expect(IcuGenderFields.cases.jsonKey, equals('cases'));
      expect(IcuGenderFields.cases.pointer, equals('/cases'));
      expect(IcuGenderFields.all.length, 1);
      expect(IcuGenderFields.all.first.name, equals('cases'));
      expect(
        IcuGenderFields.all.map((f) => f.name).toSet(),
        equals(<String>{'cases'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = IcuGenderMockData.single(seed: 3);
      expect(seededOnce, equals(IcuGenderMockData.single(seed: 3)));
      final seededList = IcuGenderMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(IcuGenderMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(IcuGenderMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(IcuGenderMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(IcuGenderMockData.single(seed: 3)),
      );
    });
  });
  group('I18nMessage generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensKey = I18nMessage.resolvePath('/key');
      expect(lensKey, isNotNull);
      expect(lensKey!.path, equals('/key'));
      final lensValue = I18nMessage.resolvePath('/value');
      expect(lensValue, isNotNull);
      expect(lensValue!.path, equals('/value'));
      final lensPlural = I18nMessage.resolvePath('/plural');
      expect(lensPlural, isNotNull);
      expect(lensPlural!.path, equals('/plural'));
      final lensGender = I18nMessage.resolvePath('/gender');
      expect(lensGender, isNotNull);
      expect(lensGender!.path, equals('/gender'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = I18nMessage.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<I18nMessage>>());
      expect(
        (emptyResult as BoundaryErr<I18nMessage>).violations.any(
          (FieldViolation v) =>
              v.path == '/key' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
  group('I18nSpec generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensClassName = I18nSpec.resolvePath('/className');
      expect(lensClassName, isNotNull);
      expect(lensClassName!.path, equals('/className'));
      final lensDefaultLocale = I18nSpec.resolvePath('/defaultLocale');
      expect(lensDefaultLocale, isNotNull);
      expect(lensDefaultLocale!.path, equals('/defaultLocale'));
      final lensMessages = I18nSpec.resolvePath('/messages');
      expect(lensMessages, isNotNull);
      expect(lensMessages!.path, equals('/messages'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = I18nSpec.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<I18nSpec>>());
      expect(
        (emptyResult as BoundaryErr<I18nSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/className' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
}
