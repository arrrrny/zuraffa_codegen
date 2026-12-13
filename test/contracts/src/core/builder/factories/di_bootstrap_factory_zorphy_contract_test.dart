// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

void main() {
  group('DurableUseCaseBindingSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'useCaseName-alpha-0',
        fieldName: 'fieldName-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-4': 'constructorArgsValue-alpha-5',
        },
      );
      final clone = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'useCaseName-alpha-0',
        fieldName: 'fieldName-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-4': 'constructorArgsValue-alpha-5',
        },
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = DurableUseCaseBindingSpec.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'useCaseName-alpha-0',
        fieldName: 'fieldName-alpha-0',
        importUri: 'importUri-alpha-0',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-1': 'constructorArgsValue-alpha-2',
        },
      );
      expect(trusted, isA<DurableUseCaseBindingSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('DurableUseCaseBindingSpec'));
      expect(rendered, contains('useCaseName'));
      expect(rendered, contains('fieldName'));
      expect(rendered, contains('importUri'));
      expect(rendered, contains('constructorArgs'));
    });
    test('resolves every declared JSON pointer', () {
      final lensUseCaseName = DurableUseCaseBindingSpec.resolvePath(
        '/useCaseName',
      );
      expect(lensUseCaseName, isNotNull);
      expect(lensUseCaseName!.path, equals('/useCaseName'));
      final lensFieldName = DurableUseCaseBindingSpec.resolvePath('/fieldName');
      expect(lensFieldName, isNotNull);
      expect(lensFieldName!.path, equals('/fieldName'));
      final lensImportUri = DurableUseCaseBindingSpec.resolvePath('/importUri');
      expect(lensImportUri, isNotNull);
      expect(lensImportUri!.path, equals('/importUri'));
      final lensConstructorArgs = DurableUseCaseBindingSpec.resolvePath(
        '/constructorArgs',
      );
      expect(lensConstructorArgs, isNotNull);
      expect(lensConstructorArgs!.path, equals('/constructorArgs'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'useCaseName-alpha-0',
        fieldName: 'fieldName-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-4': 'constructorArgsValue-alpha-5',
        },
      );
      final updated0 = baseline.copyWith(useCaseName: 'useCaseName-beta-1');
      expect(updated0.useCaseName, equals('useCaseName-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(fieldName: 'fieldName-beta-2');
      expect(updated1.fieldName, equals('fieldName-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(importUri: 'importUri-beta-3');
      expect(updated2.importUri, equals('importUri-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-4': 'constructorArgsValue-beta-6',
        },
      );
      expect(
        updated3.constructorArgs,
        equals(<String, String>{
          'constructorArgsKey-alpha-4': 'constructorArgsValue-beta-6',
        }),
      );
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'useCaseName-alpha-0',
        fieldName: 'fieldName-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-4': 'constructorArgsValue-alpha-5',
        },
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['useCaseName'] = Object();
      final bad0 = DurableUseCaseBindingSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<DurableUseCaseBindingSpec>>());
      expect(
        (bad0 as BoundaryErr<DurableUseCaseBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/useCaseName' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['fieldName'] = Object();
      final bad1 = DurableUseCaseBindingSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<DurableUseCaseBindingSpec>>());
      expect(
        (bad1 as BoundaryErr<DurableUseCaseBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/fieldName' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['importUri'] = Object();
      final bad2 = DurableUseCaseBindingSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<DurableUseCaseBindingSpec>>());
      expect(
        (bad2 as BoundaryErr<DurableUseCaseBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/importUri' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['constructorArgs'] = Object();
      final bad3 = DurableUseCaseBindingSpec.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<DurableUseCaseBindingSpec>>());
      expect(
        (bad3 as BoundaryErr<DurableUseCaseBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/constructorArgs' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
    });
    test('names the offending entry path inside a map-typed field', () {
      final baseline = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'useCaseName-alpha-0',
        fieldName: 'fieldName-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-4': 'constructorArgsValue-alpha-5',
        },
      );
      final validWire = baseline.toWire();
      final badEntry0Wire = Map<String, Object?>.of(validWire);
      badEntry0Wire['constructorArgs'] = <String, Object?>{'entry': Object()};
      final badEntry0 = DurableUseCaseBindingSpec.fromWire(badEntry0Wire);
      expect(badEntry0.isOk, isFalse);
      expect(badEntry0, isA<BoundaryErr<DurableUseCaseBindingSpec>>());
      expect(
        (badEntry0 as BoundaryErr<DurableUseCaseBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/constructorArgs/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(
        DurableUseCaseBindingSpecFields.useCaseName.name,
        equals('useCaseName'),
      );
      expect(
        DurableUseCaseBindingSpecFields.useCaseName.jsonKey,
        equals('useCaseName'),
      );
      expect(
        DurableUseCaseBindingSpecFields.useCaseName.pointer,
        equals('/useCaseName'),
      );
      expect(
        DurableUseCaseBindingSpecFields.fieldName.name,
        equals('fieldName'),
      );
      expect(
        DurableUseCaseBindingSpecFields.fieldName.jsonKey,
        equals('fieldName'),
      );
      expect(
        DurableUseCaseBindingSpecFields.fieldName.pointer,
        equals('/fieldName'),
      );
      expect(
        DurableUseCaseBindingSpecFields.importUri.name,
        equals('importUri'),
      );
      expect(
        DurableUseCaseBindingSpecFields.importUri.jsonKey,
        equals('importUri'),
      );
      expect(
        DurableUseCaseBindingSpecFields.importUri.pointer,
        equals('/importUri'),
      );
      expect(
        DurableUseCaseBindingSpecFields.constructorArgs.name,
        equals('constructorArgs'),
      );
      expect(
        DurableUseCaseBindingSpecFields.constructorArgs.jsonKey,
        equals('constructorArgs'),
      );
      expect(
        DurableUseCaseBindingSpecFields.constructorArgs.pointer,
        equals('/constructorArgs'),
      );
      expect(DurableUseCaseBindingSpecFields.all.length, 4);
      expect(
        DurableUseCaseBindingSpecFields.all.first.name,
        equals('useCaseName'),
      );
      expect(
        DurableUseCaseBindingSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'useCaseName',
          'fieldName',
          'importUri',
          'constructorArgs',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = DurableUseCaseBindingSpecMockData.single(seed: 3);
      expect(
        seededOnce,
        equals(DurableUseCaseBindingSpecMockData.single(seed: 3)),
      );
      final seededList = DurableUseCaseBindingSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(DurableUseCaseBindingSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(DurableUseCaseBindingSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(DurableUseCaseBindingSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(DurableUseCaseBindingSpecMockData.single(seed: 3)),
      );
      expect(
        DurableUseCaseBindingSpecMockData.single(seed: 3),
        isNot(equals(DurableUseCaseBindingSpecMockData.single(seed: 9))),
      );
    });
  });
  group('SupervisedIntentBindingSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = SupervisedIntentBindingSpec.fromTrusted(
        intentName: 'intentName-alpha-0',
        intentType: 'intentType-alpha-1',
        outputType: 'outputType-alpha-2',
        useCaseParamName: 'useCaseParamName-alpha-3',
        useCaseType: 'useCaseType-alpha-4',
        importUris: <String>['importUrisItem-alpha-6'],
      );
      final clone = SupervisedIntentBindingSpec.fromTrusted(
        intentName: 'intentName-alpha-0',
        intentType: 'intentType-alpha-1',
        outputType: 'outputType-alpha-2',
        useCaseParamName: 'useCaseParamName-alpha-3',
        useCaseType: 'useCaseType-alpha-4',
        importUris: <String>['importUrisItem-alpha-6'],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = SupervisedIntentBindingSpec.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = SupervisedIntentBindingSpec.fromTrusted(
        intentName: 'intentName-alpha-0',
        intentType: 'intentType-alpha-0',
        outputType: 'outputType-alpha-0',
        useCaseParamName: 'useCaseParamName-alpha-0',
        useCaseType: 'useCaseType-alpha-0',
        importUris: <String>['importUrisItem-alpha-1'],
      );
      expect(trusted, isA<SupervisedIntentBindingSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('SupervisedIntentBindingSpec'));
      expect(rendered, contains('intentName'));
      expect(rendered, contains('intentType'));
      expect(rendered, contains('outputType'));
      expect(rendered, contains('useCaseParamName'));
      expect(rendered, contains('useCaseType'));
      expect(rendered, contains('importUris'));
    });
    test('resolves every declared JSON pointer', () {
      final lensIntentName = SupervisedIntentBindingSpec.resolvePath(
        '/intentName',
      );
      expect(lensIntentName, isNotNull);
      expect(lensIntentName!.path, equals('/intentName'));
      final lensIntentType = SupervisedIntentBindingSpec.resolvePath(
        '/intentType',
      );
      expect(lensIntentType, isNotNull);
      expect(lensIntentType!.path, equals('/intentType'));
      final lensOutputType = SupervisedIntentBindingSpec.resolvePath(
        '/outputType',
      );
      expect(lensOutputType, isNotNull);
      expect(lensOutputType!.path, equals('/outputType'));
      final lensUseCaseParamName = SupervisedIntentBindingSpec.resolvePath(
        '/useCaseParamName',
      );
      expect(lensUseCaseParamName, isNotNull);
      expect(lensUseCaseParamName!.path, equals('/useCaseParamName'));
      final lensUseCaseType = SupervisedIntentBindingSpec.resolvePath(
        '/useCaseType',
      );
      expect(lensUseCaseType, isNotNull);
      expect(lensUseCaseType!.path, equals('/useCaseType'));
      final lensImportUris = SupervisedIntentBindingSpec.resolvePath(
        '/importUris',
      );
      expect(lensImportUris, isNotNull);
      expect(lensImportUris!.path, equals('/importUris'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = SupervisedIntentBindingSpec.fromTrusted(
        intentName: 'intentName-alpha-0',
        intentType: 'intentType-alpha-1',
        outputType: 'outputType-alpha-2',
        useCaseParamName: 'useCaseParamName-alpha-3',
        useCaseType: 'useCaseType-alpha-4',
        importUris: <String>['importUrisItem-alpha-6'],
      );
      final updated0 = baseline.copyWith(intentName: 'intentName-beta-1');
      expect(updated0.intentName, equals('intentName-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(intentType: 'intentType-beta-2');
      expect(updated1.intentType, equals('intentType-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(outputType: 'outputType-beta-3');
      expect(updated2.outputType, equals('outputType-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(
        useCaseParamName: 'useCaseParamName-beta-4',
      );
      expect(updated3.useCaseParamName, equals('useCaseParamName-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final updated4 = baseline.copyWith(useCaseType: 'useCaseType-beta-5');
      expect(updated4.useCaseType, equals('useCaseType-beta-5'));
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
      final updated5 = baseline.copyWith(
        importUris: <String>['importUrisItem-alpha-6', 'importUrisItem-beta-7'],
      );
      expect(
        updated5.importUris,
        equals(<String>['importUrisItem-alpha-6', 'importUrisItem-beta-7']),
      );
      expect(updated5, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated5)));
      expect(updated5 != baseline, isTrue);
      expect(baseline != updated5, isTrue);
      expect(updated5.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = SupervisedIntentBindingSpec.fromTrusted(
        intentName: 'intentName-alpha-0',
        intentType: 'intentType-alpha-1',
        outputType: 'outputType-alpha-2',
        useCaseParamName: 'useCaseParamName-alpha-3',
        useCaseType: 'useCaseType-alpha-4',
        importUris: <String>['importUrisItem-alpha-6'],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['intentName'] = Object();
      final bad0 = SupervisedIntentBindingSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<SupervisedIntentBindingSpec>>());
      expect(
        (bad0 as BoundaryErr<SupervisedIntentBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/intentName' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['intentType'] = Object();
      final bad1 = SupervisedIntentBindingSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<SupervisedIntentBindingSpec>>());
      expect(
        (bad1 as BoundaryErr<SupervisedIntentBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/intentType' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['outputType'] = Object();
      final bad2 = SupervisedIntentBindingSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<SupervisedIntentBindingSpec>>());
      expect(
        (bad2 as BoundaryErr<SupervisedIntentBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/outputType' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['useCaseParamName'] = Object();
      final bad3 = SupervisedIntentBindingSpec.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<SupervisedIntentBindingSpec>>());
      expect(
        (bad3 as BoundaryErr<SupervisedIntentBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/useCaseParamName' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['useCaseType'] = Object();
      final bad4 = SupervisedIntentBindingSpec.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<SupervisedIntentBindingSpec>>());
      expect(
        (bad4 as BoundaryErr<SupervisedIntentBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/useCaseType' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final bad5Wire = Map<String, Object?>.of(validWire);
      bad5Wire['importUris'] = Object();
      final bad5 = SupervisedIntentBindingSpec.fromWire(bad5Wire);
      expect(bad5.isOk, isFalse);
      expect(bad5, isA<BoundaryErr<SupervisedIntentBindingSpec>>());
      expect(
        (bad5 as BoundaryErr<SupervisedIntentBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/importUris' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad5.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(
        SupervisedIntentBindingSpecFields.intentName.name,
        equals('intentName'),
      );
      expect(
        SupervisedIntentBindingSpecFields.intentName.jsonKey,
        equals('intentName'),
      );
      expect(
        SupervisedIntentBindingSpecFields.intentName.pointer,
        equals('/intentName'),
      );
      expect(
        SupervisedIntentBindingSpecFields.intentType.name,
        equals('intentType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.intentType.jsonKey,
        equals('intentType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.intentType.pointer,
        equals('/intentType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.outputType.name,
        equals('outputType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.outputType.jsonKey,
        equals('outputType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.outputType.pointer,
        equals('/outputType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.useCaseParamName.name,
        equals('useCaseParamName'),
      );
      expect(
        SupervisedIntentBindingSpecFields.useCaseParamName.jsonKey,
        equals('useCaseParamName'),
      );
      expect(
        SupervisedIntentBindingSpecFields.useCaseParamName.pointer,
        equals('/useCaseParamName'),
      );
      expect(
        SupervisedIntentBindingSpecFields.useCaseType.name,
        equals('useCaseType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.useCaseType.jsonKey,
        equals('useCaseType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.useCaseType.pointer,
        equals('/useCaseType'),
      );
      expect(
        SupervisedIntentBindingSpecFields.importUris.name,
        equals('importUris'),
      );
      expect(
        SupervisedIntentBindingSpecFields.importUris.jsonKey,
        equals('importUris'),
      );
      expect(
        SupervisedIntentBindingSpecFields.importUris.pointer,
        equals('/importUris'),
      );
      expect(SupervisedIntentBindingSpecFields.all.length, 6);
      expect(
        SupervisedIntentBindingSpecFields.all.first.name,
        equals('intentName'),
      );
      expect(
        SupervisedIntentBindingSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'intentName',
          'intentType',
          'outputType',
          'useCaseParamName',
          'useCaseType',
          'importUris',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = SupervisedIntentBindingSpecMockData.single(seed: 3);
      expect(
        seededOnce,
        equals(SupervisedIntentBindingSpecMockData.single(seed: 3)),
      );
      final seededList = SupervisedIntentBindingSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(SupervisedIntentBindingSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(SupervisedIntentBindingSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(SupervisedIntentBindingSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(SupervisedIntentBindingSpecMockData.single(seed: 3)),
      );
      expect(
        SupervisedIntentBindingSpecMockData.single(seed: 3),
        isNot(equals(SupervisedIntentBindingSpecMockData.single(seed: 9))),
      );
    });
  });
  group('ReactionBindingSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ReactionBindingSpec.fromTrusted(
        inputType: 'inputType-alpha-0',
        outputType: 'outputType-alpha-1',
        reactionId: 'reactionId-alpha-2',
        toIntent: 'toIntent-alpha-3',
        importUri: 'importUri-alpha-4',
      );
      final clone = ReactionBindingSpec.fromTrusted(
        inputType: 'inputType-alpha-0',
        outputType: 'outputType-alpha-1',
        reactionId: 'reactionId-alpha-2',
        toIntent: 'toIntent-alpha-3',
        importUri: 'importUri-alpha-4',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ReactionBindingSpec.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ReactionBindingSpec.fromTrusted(
        inputType: 'inputType-alpha-0',
        outputType: 'outputType-alpha-0',
        reactionId: 'reactionId-alpha-0',
        toIntent: 'toIntent-alpha-0',
        importUri: 'importUri-alpha-0',
      );
      expect(trusted, isA<ReactionBindingSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('ReactionBindingSpec'));
      expect(rendered, contains('inputType'));
      expect(rendered, contains('outputType'));
      expect(rendered, contains('reactionId'));
      expect(rendered, contains('toIntent'));
      expect(rendered, contains('importUri'));
      expect(rendered, contains('maxDepth'));
      expect(rendered, contains('retryKey'));
    });
    test('resolves every declared JSON pointer', () {
      final lensInputType = ReactionBindingSpec.resolvePath('/inputType');
      expect(lensInputType, isNotNull);
      expect(lensInputType!.path, equals('/inputType'));
      final lensOutputType = ReactionBindingSpec.resolvePath('/outputType');
      expect(lensOutputType, isNotNull);
      expect(lensOutputType!.path, equals('/outputType'));
      final lensReactionId = ReactionBindingSpec.resolvePath('/reactionId');
      expect(lensReactionId, isNotNull);
      expect(lensReactionId!.path, equals('/reactionId'));
      final lensToIntent = ReactionBindingSpec.resolvePath('/toIntent');
      expect(lensToIntent, isNotNull);
      expect(lensToIntent!.path, equals('/toIntent'));
      final lensImportUri = ReactionBindingSpec.resolvePath('/importUri');
      expect(lensImportUri, isNotNull);
      expect(lensImportUri!.path, equals('/importUri'));
      final lensMaxDepth = ReactionBindingSpec.resolvePath('/maxDepth');
      expect(lensMaxDepth, isNotNull);
      expect(lensMaxDepth!.path, equals('/maxDepth'));
      final lensRetryKey = ReactionBindingSpec.resolvePath('/retryKey');
      expect(lensRetryKey, isNotNull);
      expect(lensRetryKey!.path, equals('/retryKey'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ReactionBindingSpec.fromTrusted(
        inputType: 'inputType-alpha-0',
        outputType: 'outputType-alpha-1',
        reactionId: 'reactionId-alpha-2',
        toIntent: 'toIntent-alpha-3',
        importUri: 'importUri-alpha-4',
      );
      final updated0 = baseline.copyWith(inputType: 'inputType-beta-1');
      expect(updated0.inputType, equals('inputType-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(outputType: 'outputType-beta-2');
      expect(updated1.outputType, equals('outputType-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(reactionId: 'reactionId-beta-3');
      expect(updated2.reactionId, equals('reactionId-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(toIntent: 'toIntent-beta-4');
      expect(updated3.toIntent, equals('toIntent-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final updated4 = baseline.copyWith(importUri: 'importUri-beta-5');
      expect(updated4.importUri, equals('importUri-beta-5'));
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
      final updated5 = baseline.copyWith(maxDepth: 205);
      expect(updated5.maxDepth, equals(205));
      expect(updated5, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated5)));
      expect(updated5 != baseline, isTrue);
      expect(baseline != updated5, isTrue);
      expect(updated5.hashCode, isNot(equals(baseline.hashCode)));
      final cleared5 = updated5.copyWith(maxDepth: null);
      expect(cleared5.maxDepth, isNull);
      expect(cleared5 != updated5, isTrue);
      expect(cleared5, isNot(equals(updated5)));
      final updated6 = baseline.copyWith(retryKey: 'retryKey-beta-7');
      expect(updated6.retryKey, equals('retryKey-beta-7'));
      expect(updated6, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated6)));
      expect(updated6 != baseline, isTrue);
      expect(baseline != updated6, isTrue);
      expect(updated6.hashCode, isNot(equals(baseline.hashCode)));
      final cleared6 = updated6.copyWith(retryKey: null);
      expect(cleared6.retryKey, isNull);
      expect(cleared6 != updated6, isTrue);
      expect(cleared6, isNot(equals(updated6)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ReactionBindingSpec.fromTrusted(
        inputType: 'inputType-alpha-0',
        outputType: 'outputType-alpha-1',
        reactionId: 'reactionId-alpha-2',
        toIntent: 'toIntent-alpha-3',
        importUri: 'importUri-alpha-4',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['inputType'] = Object();
      final bad0 = ReactionBindingSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ReactionBindingSpec>>());
      expect(
        (bad0 as BoundaryErr<ReactionBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/inputType' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['outputType'] = Object();
      final bad1 = ReactionBindingSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ReactionBindingSpec>>());
      expect(
        (bad1 as BoundaryErr<ReactionBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/outputType' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['reactionId'] = Object();
      final bad2 = ReactionBindingSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ReactionBindingSpec>>());
      expect(
        (bad2 as BoundaryErr<ReactionBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/reactionId' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['toIntent'] = Object();
      final bad3 = ReactionBindingSpec.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<ReactionBindingSpec>>());
      expect(
        (bad3 as BoundaryErr<ReactionBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/toIntent' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['importUri'] = Object();
      final bad4 = ReactionBindingSpec.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<ReactionBindingSpec>>());
      expect(
        (bad4 as BoundaryErr<ReactionBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/importUri' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final bad5Wire = Map<String, Object?>.of(validWire);
      bad5Wire['maxDepth'] = Object();
      final bad5 = ReactionBindingSpec.fromWire(bad5Wire);
      expect(bad5.isOk, isFalse);
      expect(bad5, isA<BoundaryErr<ReactionBindingSpec>>());
      expect(
        (bad5 as BoundaryErr<ReactionBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/maxDepth' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad5.getOrThrow(), throwsStateError);
      final omittedNullable_5Wire = Map<String, Object?>.of(validWire);
      omittedNullable_5Wire.remove('maxDepth');
      final omittedNullable_5 = ReactionBindingSpec.fromWire(
        omittedNullable_5Wire,
      );
      expect(omittedNullable_5.isOk, isTrue);
      expect(omittedNullable_5.valueOrNull?.maxDepth, isNull);
      final nullNullable_5Wire = Map<String, Object?>.of(validWire);
      nullNullable_5Wire['maxDepth'] = null;
      final nullNullable_5 = ReactionBindingSpec.fromWire(nullNullable_5Wire);
      expect(nullNullable_5.isOk, isTrue);
      expect(nullNullable_5.valueOrNull?.maxDepth, isNull);
      final bad6Wire = Map<String, Object?>.of(validWire);
      bad6Wire['retryKey'] = Object();
      final bad6 = ReactionBindingSpec.fromWire(bad6Wire);
      expect(bad6.isOk, isFalse);
      expect(bad6, isA<BoundaryErr<ReactionBindingSpec>>());
      expect(
        (bad6 as BoundaryErr<ReactionBindingSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/retryKey' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad6.getOrThrow(), throwsStateError);
      final omittedNullable_6Wire = Map<String, Object?>.of(validWire);
      omittedNullable_6Wire.remove('retryKey');
      final omittedNullable_6 = ReactionBindingSpec.fromWire(
        omittedNullable_6Wire,
      );
      expect(omittedNullable_6.isOk, isTrue);
      expect(omittedNullable_6.valueOrNull?.retryKey, isNull);
      final nullNullable_6Wire = Map<String, Object?>.of(validWire);
      nullNullable_6Wire['retryKey'] = null;
      final nullNullable_6 = ReactionBindingSpec.fromWire(nullNullable_6Wire);
      expect(nullNullable_6.isOk, isTrue);
      expect(nullNullable_6.valueOrNull?.retryKey, isNull);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ReactionBindingSpecFields.inputType.name, equals('inputType'));
      expect(ReactionBindingSpecFields.inputType.jsonKey, equals('inputType'));
      expect(ReactionBindingSpecFields.inputType.pointer, equals('/inputType'));
      expect(ReactionBindingSpecFields.outputType.name, equals('outputType'));
      expect(
        ReactionBindingSpecFields.outputType.jsonKey,
        equals('outputType'),
      );
      expect(
        ReactionBindingSpecFields.outputType.pointer,
        equals('/outputType'),
      );
      expect(ReactionBindingSpecFields.reactionId.name, equals('reactionId'));
      expect(
        ReactionBindingSpecFields.reactionId.jsonKey,
        equals('reactionId'),
      );
      expect(
        ReactionBindingSpecFields.reactionId.pointer,
        equals('/reactionId'),
      );
      expect(ReactionBindingSpecFields.toIntent.name, equals('toIntent'));
      expect(ReactionBindingSpecFields.toIntent.jsonKey, equals('toIntent'));
      expect(ReactionBindingSpecFields.toIntent.pointer, equals('/toIntent'));
      expect(ReactionBindingSpecFields.importUri.name, equals('importUri'));
      expect(ReactionBindingSpecFields.importUri.jsonKey, equals('importUri'));
      expect(ReactionBindingSpecFields.importUri.pointer, equals('/importUri'));
      expect(ReactionBindingSpecFields.maxDepth.name, equals('maxDepth'));
      expect(ReactionBindingSpecFields.maxDepth.jsonKey, equals('maxDepth'));
      expect(ReactionBindingSpecFields.maxDepth.pointer, equals('/maxDepth'));
      expect(ReactionBindingSpecFields.retryKey.name, equals('retryKey'));
      expect(ReactionBindingSpecFields.retryKey.jsonKey, equals('retryKey'));
      expect(ReactionBindingSpecFields.retryKey.pointer, equals('/retryKey'));
      expect(ReactionBindingSpecFields.all.length, 7);
      expect(ReactionBindingSpecFields.all.first.name, equals('inputType'));
      expect(
        ReactionBindingSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'inputType',
          'outputType',
          'reactionId',
          'toIntent',
          'importUri',
          'maxDepth',
          'retryKey',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ReactionBindingSpecMockData.single(seed: 3);
      expect(seededOnce, equals(ReactionBindingSpecMockData.single(seed: 3)));
      final seededList = ReactionBindingSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ReactionBindingSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ReactionBindingSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ReactionBindingSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ReactionBindingSpecMockData.single(seed: 3)),
      );
      expect(
        ReactionBindingSpecMockData.single(seed: 3),
        isNot(equals(ReactionBindingSpecMockData.single(seed: 9))),
      );
    });
  });
}
