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
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = I18nMessage.fromTrusted(key: 'key-alpha-0');
      final clone = I18nMessage.fromTrusted(key: 'key-alpha-0');
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = I18nMessage.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = I18nMessage.fromTrusted(key: 'key-alpha-0');
      expect(trusted, isA<I18nMessage>());
      final rendered = baseline.toString();
      expect(rendered, contains('I18nMessage'));
      expect(rendered, contains('key'));
      expect(rendered, contains('value'));
      expect(rendered, contains('plural'));
      expect(rendered, contains('gender'));
    });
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
      final lensPluralCases = I18nMessage.resolvePath('/plural/cases');
      expect(lensPluralCases, isNotNull);
      expect(lensPluralCases!.path, equals('/plural/cases'));
      final lensGender = I18nMessage.resolvePath('/gender');
      expect(lensGender, isNotNull);
      expect(lensGender!.path, equals('/gender'));
      final lensGenderCases = I18nMessage.resolvePath('/gender/cases');
      expect(lensGenderCases, isNotNull);
      expect(lensGenderCases!.path, equals('/gender/cases'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = I18nMessage.fromTrusted(key: 'key-alpha-0');
      final updated0 = baseline.copyWith(key: 'key-beta-1');
      expect(updated0.key, equals('key-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(value: 'value-beta-2');
      expect(updated1.value, equals('value-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final cleared1 = updated1.copyWith(value: null);
      expect(cleared1.value, isNull);
      expect(cleared1 != updated1, isTrue);
      expect(cleared1, isNot(equals(updated1)));
      final updated2 = baseline.copyWith(
        plural: IcuPlural.fromTrusted(
          cases: <String, String>{'casesKey-alpha-6': 'casesValue-beta-8'},
        ),
      );
      expect(
        updated2.plural,
        equals(
          IcuPlural.fromTrusted(
            cases: <String, String>{'casesKey-alpha-6': 'casesValue-beta-8'},
          ),
        ),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final cleared2 = updated2.copyWith(plural: null);
      expect(cleared2.plural, isNull);
      expect(cleared2 != updated2, isTrue);
      expect(cleared2, isNot(equals(updated2)));
      final updated3 = baseline.copyWith(
        gender: IcuGender.fromTrusted(
          cases: <String, String>{'casesKey-alpha-7': 'casesValue-beta-9'},
        ),
      );
      expect(
        updated3.gender,
        equals(
          IcuGender.fromTrusted(
            cases: <String, String>{'casesKey-alpha-7': 'casesValue-beta-9'},
          ),
        ),
      );
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final cleared3 = updated3.copyWith(gender: null);
      expect(cleared3.gender, isNull);
      expect(cleared3 != updated3, isTrue);
      expect(cleared3, isNot(equals(updated3)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = I18nMessage.fromTrusted(key: 'key-alpha-0');
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['key'] = Object();
      final bad0 = I18nMessage.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<I18nMessage>>());
      expect(
        (bad0 as BoundaryErr<I18nMessage>).violations.any(
          (FieldViolation v) =>
              v.path == '/key' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['value'] = Object();
      final bad1 = I18nMessage.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<I18nMessage>>());
      expect(
        (bad1 as BoundaryErr<I18nMessage>).violations.any(
          (FieldViolation v) =>
              v.path == '/value' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final omittedNullable_1Wire = Map<String, Object?>.of(validWire);
      omittedNullable_1Wire.remove('value');
      final omittedNullable_1 = I18nMessage.fromWire(omittedNullable_1Wire);
      expect(omittedNullable_1.isOk, isTrue);
      expect(omittedNullable_1.valueOrNull?.value, isNull);
      final nullNullable_1Wire = Map<String, Object?>.of(validWire);
      nullNullable_1Wire['value'] = null;
      final nullNullable_1 = I18nMessage.fromWire(nullNullable_1Wire);
      expect(nullNullable_1.isOk, isTrue);
      expect(nullNullable_1.valueOrNull?.value, isNull);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['plural'] = Object();
      final bad2 = I18nMessage.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<I18nMessage>>());
      expect(
        (bad2 as BoundaryErr<I18nMessage>).violations.any(
          (FieldViolation v) =>
              v.path == '/plural' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final omittedNullable_2Wire = Map<String, Object?>.of(validWire);
      omittedNullable_2Wire.remove('plural');
      final omittedNullable_2 = I18nMessage.fromWire(omittedNullable_2Wire);
      expect(omittedNullable_2.isOk, isTrue);
      expect(omittedNullable_2.valueOrNull?.plural, isNull);
      final nullNullable_2Wire = Map<String, Object?>.of(validWire);
      nullNullable_2Wire['plural'] = null;
      final nullNullable_2 = I18nMessage.fromWire(nullNullable_2Wire);
      expect(nullNullable_2.isOk, isTrue);
      expect(nullNullable_2.valueOrNull?.plural, isNull);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['gender'] = Object();
      final bad3 = I18nMessage.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<I18nMessage>>());
      expect(
        (bad3 as BoundaryErr<I18nMessage>).violations.any(
          (FieldViolation v) =>
              v.path == '/gender' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final omittedNullable_3Wire = Map<String, Object?>.of(validWire);
      omittedNullable_3Wire.remove('gender');
      final omittedNullable_3 = I18nMessage.fromWire(omittedNullable_3Wire);
      expect(omittedNullable_3.isOk, isTrue);
      expect(omittedNullable_3.valueOrNull?.gender, isNull);
      final nullNullable_3Wire = Map<String, Object?>.of(validWire);
      nullNullable_3Wire['gender'] = null;
      final nullNullable_3 = I18nMessage.fromWire(nullNullable_3Wire);
      expect(nullNullable_3.isOk, isTrue);
      expect(nullNullable_3.valueOrNull?.gender, isNull);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(I18nMessageFields.key.name, equals('key'));
      expect(I18nMessageFields.key.jsonKey, equals('key'));
      expect(I18nMessageFields.key.pointer, equals('/key'));
      expect(I18nMessageFields.value.name, equals('value'));
      expect(I18nMessageFields.value.jsonKey, equals('value'));
      expect(I18nMessageFields.value.pointer, equals('/value'));
      expect(I18nMessageFields.plural.name, equals('plural'));
      expect(I18nMessageFields.plural.jsonKey, equals('plural'));
      expect(I18nMessageFields.plural.pointer, equals('/plural'));
      expect(I18nMessageFields.gender.name, equals('gender'));
      expect(I18nMessageFields.gender.jsonKey, equals('gender'));
      expect(I18nMessageFields.gender.pointer, equals('/gender'));
      expect(I18nMessageFields.all.length, 4);
      expect(I18nMessageFields.all.first.name, equals('key'));
      expect(
        I18nMessageFields.all.map((f) => f.name).toSet(),
        equals(<String>{'key', 'value', 'plural', 'gender'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = I18nMessageMockData.single(seed: 3);
      expect(seededOnce, equals(I18nMessageMockData.single(seed: 3)));
      final seededList = I18nMessageMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(I18nMessageMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(I18nMessageMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(I18nMessageMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(I18nMessageMockData.single(seed: 3)),
      );
      expect(
        I18nMessageMockData.single(seed: 3),
        isNot(equals(I18nMessageMockData.single(seed: 9))),
      );
    });
  });
  group('I18nSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = I18nSpec.fromTrusted(
        className: 'className-alpha-0',
        defaultLocale: 'defaultLocale-alpha-1',
        messages: <I18nMessage>[I18nMessage.fromTrusted(key: 'key-alpha-4')],
      );
      final clone = I18nSpec.fromTrusted(
        className: 'className-alpha-0',
        defaultLocale: 'defaultLocale-alpha-1',
        messages: <I18nMessage>[I18nMessage.fromTrusted(key: 'key-alpha-4')],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = I18nSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = I18nSpec.fromTrusted(
        className: 'className-alpha-0',
        defaultLocale: 'defaultLocale-alpha-0',
        messages: <I18nMessage>[I18nMessage.fromTrusted(key: 'key-alpha-2')],
      );
      expect(trusted, isA<I18nSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('I18nSpec'));
      expect(rendered, contains('className'));
      expect(rendered, contains('defaultLocale'));
      expect(rendered, contains('messages'));
    });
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
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = I18nSpec.fromTrusted(
        className: 'className-alpha-0',
        defaultLocale: 'defaultLocale-alpha-1',
        messages: <I18nMessage>[I18nMessage.fromTrusted(key: 'key-alpha-4')],
      );
      final updated0 = baseline.copyWith(className: 'className-beta-1');
      expect(updated0.className, equals('className-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(defaultLocale: 'defaultLocale-beta-2');
      expect(updated1.defaultLocale, equals('defaultLocale-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        messages: <I18nMessage>[
          I18nMessage.fromTrusted(key: 'key-alpha-4'),
          I18nMessage.fromTrusted(key: 'key-beta-7'),
        ],
      );
      expect(
        updated2.messages,
        equals(<I18nMessage>[
          I18nMessage.fromTrusted(key: 'key-alpha-4'),
          I18nMessage.fromTrusted(key: 'key-beta-7'),
        ]),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = I18nSpec.fromTrusted(
        className: 'className-alpha-0',
        defaultLocale: 'defaultLocale-alpha-1',
        messages: <I18nMessage>[I18nMessage.fromTrusted(key: 'key-alpha-4')],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['className'] = Object();
      final bad0 = I18nSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<I18nSpec>>());
      expect(
        (bad0 as BoundaryErr<I18nSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/className' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['defaultLocale'] = Object();
      final bad1 = I18nSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<I18nSpec>>());
      expect(
        (bad1 as BoundaryErr<I18nSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/defaultLocale' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['messages'] = Object();
      final bad2 = I18nSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<I18nSpec>>());
      expect(
        (bad2 as BoundaryErr<I18nSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/messages' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(I18nSpecFields.className.name, equals('className'));
      expect(I18nSpecFields.className.jsonKey, equals('className'));
      expect(I18nSpecFields.className.pointer, equals('/className'));
      expect(I18nSpecFields.defaultLocale.name, equals('defaultLocale'));
      expect(I18nSpecFields.defaultLocale.jsonKey, equals('defaultLocale'));
      expect(I18nSpecFields.defaultLocale.pointer, equals('/defaultLocale'));
      expect(I18nSpecFields.messages.name, equals('messages'));
      expect(I18nSpecFields.messages.jsonKey, equals('messages'));
      expect(I18nSpecFields.messages.pointer, equals('/messages'));
      expect(I18nSpecFields.all.length, 3);
      expect(I18nSpecFields.all.first.name, equals('className'));
      expect(
        I18nSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{'className', 'defaultLocale', 'messages'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = I18nSpecMockData.single(seed: 3);
      expect(seededOnce, equals(I18nSpecMockData.single(seed: 3)));
      final seededList = I18nSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(I18nSpecMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(I18nSpecMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(I18nSpecMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(I18nSpecMockData.single(seed: 3)));
      expect(
        I18nSpecMockData.single(seed: 3),
        isNot(equals(I18nSpecMockData.single(seed: 9))),
      );
    });
  });
}
