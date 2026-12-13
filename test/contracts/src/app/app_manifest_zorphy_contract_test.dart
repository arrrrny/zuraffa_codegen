// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';

void main() {
  group('AppTaskSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = AppTaskSpec.fromTrusted(
        name: 'name-alpha-0',
        useCase: 'useCase-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-5': 'constructorArgsValue-alpha-6',
        },
      );
      final clone = AppTaskSpec.fromTrusted(
        name: 'name-alpha-0',
        useCase: 'useCase-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-5': 'constructorArgsValue-alpha-6',
        },
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = AppTaskSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = AppTaskSpec.fromTrusted(
        name: 'name-alpha-0',
        useCase: 'useCase-alpha-0',
        importUri: 'importUri-alpha-0',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-1': 'constructorArgsValue-alpha-2',
        },
      );
      expect(trusted, isA<AppTaskSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('AppTaskSpec'));
      expect(rendered, contains('name'));
      expect(rendered, contains('useCase'));
      expect(rendered, contains('importUri'));
      expect(rendered, contains('fieldName'));
      expect(rendered, contains('constructorArgs'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = AppTaskSpec.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensUseCase = AppTaskSpec.resolvePath('/useCase');
      expect(lensUseCase, isNotNull);
      expect(lensUseCase!.path, equals('/useCase'));
      final lensImportUri = AppTaskSpec.resolvePath('/importUri');
      expect(lensImportUri, isNotNull);
      expect(lensImportUri!.path, equals('/importUri'));
      final lensFieldName = AppTaskSpec.resolvePath('/fieldName');
      expect(lensFieldName, isNotNull);
      expect(lensFieldName!.path, equals('/fieldName'));
      final lensConstructorArgs = AppTaskSpec.resolvePath('/constructorArgs');
      expect(lensConstructorArgs, isNotNull);
      expect(lensConstructorArgs!.path, equals('/constructorArgs'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = AppTaskSpec.fromTrusted(
        name: 'name-alpha-0',
        useCase: 'useCase-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-5': 'constructorArgsValue-alpha-6',
        },
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(useCase: 'useCase-beta-2');
      expect(updated1.useCase, equals('useCase-beta-2'));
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
      final updated3 = baseline.copyWith(fieldName: 'fieldName-beta-4');
      expect(updated3.fieldName, equals('fieldName-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final cleared3 = updated3.copyWith(fieldName: null);
      expect(cleared3.fieldName, isNull);
      expect(cleared3 != updated3, isTrue);
      expect(cleared3, isNot(equals(updated3)));
      final updated4 = baseline.copyWith(
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-5': 'constructorArgsValue-beta-7',
        },
      );
      expect(
        updated4.constructorArgs,
        equals(<String, String>{
          'constructorArgsKey-alpha-5': 'constructorArgsValue-beta-7',
        }),
      );
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = AppTaskSpec.fromTrusted(
        name: 'name-alpha-0',
        useCase: 'useCase-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-5': 'constructorArgsValue-alpha-6',
        },
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = AppTaskSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<AppTaskSpec>>());
      expect(
        (bad0 as BoundaryErr<AppTaskSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['useCase'] = Object();
      final bad1 = AppTaskSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<AppTaskSpec>>());
      expect(
        (bad1 as BoundaryErr<AppTaskSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/useCase' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['importUri'] = Object();
      final bad2 = AppTaskSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<AppTaskSpec>>());
      expect(
        (bad2 as BoundaryErr<AppTaskSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/importUri' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['fieldName'] = Object();
      final bad3 = AppTaskSpec.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<AppTaskSpec>>());
      expect(
        (bad3 as BoundaryErr<AppTaskSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/fieldName' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final omittedNullable_3Wire = Map<String, Object?>.of(validWire);
      omittedNullable_3Wire.remove('fieldName');
      final omittedNullable_3 = AppTaskSpec.fromWire(omittedNullable_3Wire);
      expect(omittedNullable_3.isOk, isTrue);
      expect(omittedNullable_3.valueOrNull?.fieldName, isNull);
      final nullNullable_3Wire = Map<String, Object?>.of(validWire);
      nullNullable_3Wire['fieldName'] = null;
      final nullNullable_3 = AppTaskSpec.fromWire(nullNullable_3Wire);
      expect(nullNullable_3.isOk, isTrue);
      expect(nullNullable_3.valueOrNull?.fieldName, isNull);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['constructorArgs'] = Object();
      final bad4 = AppTaskSpec.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<AppTaskSpec>>());
      expect(
        (bad4 as BoundaryErr<AppTaskSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/constructorArgs' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
    });
    test('names the offending entry path inside a map-typed field', () {
      final baseline = AppTaskSpec.fromTrusted(
        name: 'name-alpha-0',
        useCase: 'useCase-alpha-1',
        importUri: 'importUri-alpha-2',
        constructorArgs: <String, String>{
          'constructorArgsKey-alpha-5': 'constructorArgsValue-alpha-6',
        },
      );
      final validWire = baseline.toWire();
      final badEntry0Wire = Map<String, Object?>.of(validWire);
      badEntry0Wire['constructorArgs'] = <String, Object?>{'entry': Object()};
      final badEntry0 = AppTaskSpec.fromWire(badEntry0Wire);
      expect(badEntry0.isOk, isFalse);
      expect(badEntry0, isA<BoundaryErr<AppTaskSpec>>());
      expect(
        (badEntry0 as BoundaryErr<AppTaskSpec>).violations.any(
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
      expect(AppTaskSpecFields.name.name, equals('name'));
      expect(AppTaskSpecFields.name.jsonKey, equals('name'));
      expect(AppTaskSpecFields.name.pointer, equals('/name'));
      expect(AppTaskSpecFields.useCase.name, equals('useCase'));
      expect(AppTaskSpecFields.useCase.jsonKey, equals('useCase'));
      expect(AppTaskSpecFields.useCase.pointer, equals('/useCase'));
      expect(AppTaskSpecFields.importUri.name, equals('importUri'));
      expect(AppTaskSpecFields.importUri.jsonKey, equals('importUri'));
      expect(AppTaskSpecFields.importUri.pointer, equals('/importUri'));
      expect(AppTaskSpecFields.fieldName.name, equals('fieldName'));
      expect(AppTaskSpecFields.fieldName.jsonKey, equals('fieldName'));
      expect(AppTaskSpecFields.fieldName.pointer, equals('/fieldName'));
      expect(AppTaskSpecFields.constructorArgs.name, equals('constructorArgs'));
      expect(
        AppTaskSpecFields.constructorArgs.jsonKey,
        equals('constructorArgs'),
      );
      expect(
        AppTaskSpecFields.constructorArgs.pointer,
        equals('/constructorArgs'),
      );
      expect(AppTaskSpecFields.all.length, 5);
      expect(AppTaskSpecFields.all.first.name, equals('name'));
      expect(
        AppTaskSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'name',
          'useCase',
          'importUri',
          'fieldName',
          'constructorArgs',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = AppTaskSpecMockData.single(seed: 3);
      expect(seededOnce, equals(AppTaskSpecMockData.single(seed: 3)));
      final seededList = AppTaskSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(AppTaskSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(AppTaskSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(AppTaskSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(AppTaskSpecMockData.single(seed: 3)),
      );
      expect(
        AppTaskSpecMockData.single(seed: 3),
        isNot(equals(AppTaskSpecMockData.single(seed: 9))),
      );
    });
  });
  group('AppReactionSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = AppReactionSpec.fromTrusted(
        on: 'on-alpha-0',
        output: 'output-alpha-1',
        reactionId: 'reactionId-alpha-2',
        intent: 'intent-alpha-3',
        importUri: 'importUri-alpha-4',
        arguments: <String, String>{
          'argumentsKey-alpha-6': 'argumentsValue-alpha-7',
        },
        retryKey: <String>['retryKeyItem-alpha-8'],
      );
      final clone = AppReactionSpec.fromTrusted(
        on: 'on-alpha-0',
        output: 'output-alpha-1',
        reactionId: 'reactionId-alpha-2',
        intent: 'intent-alpha-3',
        importUri: 'importUri-alpha-4',
        arguments: <String, String>{
          'argumentsKey-alpha-6': 'argumentsValue-alpha-7',
        },
        retryKey: <String>['retryKeyItem-alpha-8'],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = AppReactionSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = AppReactionSpec.fromTrusted(
        on: 'on-alpha-0',
        output: 'output-alpha-0',
        reactionId: 'reactionId-alpha-0',
        intent: 'intent-alpha-0',
        importUri: 'importUri-alpha-0',
        arguments: <String, String>{
          'argumentsKey-alpha-1': 'argumentsValue-alpha-2',
        },
        retryKey: <String>['retryKeyItem-alpha-1'],
      );
      expect(trusted, isA<AppReactionSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('AppReactionSpec'));
      expect(rendered, contains('on'));
      expect(rendered, contains('output'));
      expect(rendered, contains('reactionId'));
      expect(rendered, contains('intent'));
      expect(rendered, contains('importUri'));
      expect(rendered, contains('arguments'));
      expect(rendered, contains('maxDepth'));
      expect(rendered, contains('retryKey'));
    });
    test('resolves every declared JSON pointer', () {
      final lensOn = AppReactionSpec.resolvePath('/on');
      expect(lensOn, isNotNull);
      expect(lensOn!.path, equals('/on'));
      final lensOutput = AppReactionSpec.resolvePath('/output');
      expect(lensOutput, isNotNull);
      expect(lensOutput!.path, equals('/output'));
      final lensReactionId = AppReactionSpec.resolvePath('/reactionId');
      expect(lensReactionId, isNotNull);
      expect(lensReactionId!.path, equals('/reactionId'));
      final lensIntent = AppReactionSpec.resolvePath('/intent');
      expect(lensIntent, isNotNull);
      expect(lensIntent!.path, equals('/intent'));
      final lensImportUri = AppReactionSpec.resolvePath('/importUri');
      expect(lensImportUri, isNotNull);
      expect(lensImportUri!.path, equals('/importUri'));
      final lensArguments = AppReactionSpec.resolvePath('/arguments');
      expect(lensArguments, isNotNull);
      expect(lensArguments!.path, equals('/arguments'));
      final lensMaxDepth = AppReactionSpec.resolvePath('/maxDepth');
      expect(lensMaxDepth, isNotNull);
      expect(lensMaxDepth!.path, equals('/maxDepth'));
      final lensRetryKey = AppReactionSpec.resolvePath('/retryKey');
      expect(lensRetryKey, isNotNull);
      expect(lensRetryKey!.path, equals('/retryKey'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = AppReactionSpec.fromTrusted(
        on: 'on-alpha-0',
        output: 'output-alpha-1',
        reactionId: 'reactionId-alpha-2',
        intent: 'intent-alpha-3',
        importUri: 'importUri-alpha-4',
        arguments: <String, String>{
          'argumentsKey-alpha-6': 'argumentsValue-alpha-7',
        },
        retryKey: <String>['retryKeyItem-alpha-8'],
      );
      final updated0 = baseline.copyWith(on: 'on-beta-1');
      expect(updated0.on, equals('on-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(output: 'output-beta-2');
      expect(updated1.output, equals('output-beta-2'));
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
      final updated3 = baseline.copyWith(intent: 'intent-beta-4');
      expect(updated3.intent, equals('intent-beta-4'));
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
      final updated5 = baseline.copyWith(
        arguments: <String, String>{
          'argumentsKey-alpha-6': 'argumentsValue-beta-8',
        },
      );
      expect(
        updated5.arguments,
        equals(<String, String>{
          'argumentsKey-alpha-6': 'argumentsValue-beta-8',
        }),
      );
      expect(updated5, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated5)));
      expect(updated5 != baseline, isTrue);
      expect(baseline != updated5, isTrue);
      expect(updated5.hashCode, isNot(equals(baseline.hashCode)));
      final updated6 = baseline.copyWith(maxDepth: 206);
      expect(updated6.maxDepth, equals(206));
      expect(updated6, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated6)));
      expect(updated6 != baseline, isTrue);
      expect(baseline != updated6, isTrue);
      expect(updated6.hashCode, isNot(equals(baseline.hashCode)));
      final cleared6 = updated6.copyWith(maxDepth: null);
      expect(cleared6.maxDepth, isNull);
      expect(cleared6 != updated6, isTrue);
      expect(cleared6, isNot(equals(updated6)));
      final updated7 = baseline.copyWith(
        retryKey: <String>['retryKeyItem-alpha-8', 'retryKeyItem-beta-9'],
      );
      expect(
        updated7.retryKey,
        equals(<String>['retryKeyItem-alpha-8', 'retryKeyItem-beta-9']),
      );
      expect(updated7, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated7)));
      expect(updated7 != baseline, isTrue);
      expect(baseline != updated7, isTrue);
      expect(updated7.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = AppReactionSpec.fromTrusted(
        on: 'on-alpha-0',
        output: 'output-alpha-1',
        reactionId: 'reactionId-alpha-2',
        intent: 'intent-alpha-3',
        importUri: 'importUri-alpha-4',
        arguments: <String, String>{
          'argumentsKey-alpha-6': 'argumentsValue-alpha-7',
        },
        retryKey: <String>['retryKeyItem-alpha-8'],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['on'] = Object();
      final bad0 = AppReactionSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad0 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/on' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['output'] = Object();
      final bad1 = AppReactionSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad1 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/output' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['reactionId'] = Object();
      final bad2 = AppReactionSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad2 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/reactionId' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['intent'] = Object();
      final bad3 = AppReactionSpec.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad3 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/intent' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['importUri'] = Object();
      final bad4 = AppReactionSpec.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad4 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/importUri' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final bad5Wire = Map<String, Object?>.of(validWire);
      bad5Wire['arguments'] = Object();
      final bad5 = AppReactionSpec.fromWire(bad5Wire);
      expect(bad5.isOk, isFalse);
      expect(bad5, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad5 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/arguments' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad5.getOrThrow(), throwsStateError);
      final bad6Wire = Map<String, Object?>.of(validWire);
      bad6Wire['maxDepth'] = Object();
      final bad6 = AppReactionSpec.fromWire(bad6Wire);
      expect(bad6.isOk, isFalse);
      expect(bad6, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad6 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/maxDepth' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad6.getOrThrow(), throwsStateError);
      final omittedNullable_6Wire = Map<String, Object?>.of(validWire);
      omittedNullable_6Wire.remove('maxDepth');
      final omittedNullable_6 = AppReactionSpec.fromWire(omittedNullable_6Wire);
      expect(omittedNullable_6.isOk, isTrue);
      expect(omittedNullable_6.valueOrNull?.maxDepth, isNull);
      final nullNullable_6Wire = Map<String, Object?>.of(validWire);
      nullNullable_6Wire['maxDepth'] = null;
      final nullNullable_6 = AppReactionSpec.fromWire(nullNullable_6Wire);
      expect(nullNullable_6.isOk, isTrue);
      expect(nullNullable_6.valueOrNull?.maxDepth, isNull);
      final bad7Wire = Map<String, Object?>.of(validWire);
      bad7Wire['retryKey'] = Object();
      final bad7 = AppReactionSpec.fromWire(bad7Wire);
      expect(bad7.isOk, isFalse);
      expect(bad7, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (bad7 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/retryKey' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad7.getOrThrow(), throwsStateError);
    });
    test('names the offending entry path inside a map-typed field', () {
      final baseline = AppReactionSpec.fromTrusted(
        on: 'on-alpha-0',
        output: 'output-alpha-1',
        reactionId: 'reactionId-alpha-2',
        intent: 'intent-alpha-3',
        importUri: 'importUri-alpha-4',
        arguments: <String, String>{
          'argumentsKey-alpha-6': 'argumentsValue-alpha-7',
        },
        retryKey: <String>['retryKeyItem-alpha-8'],
      );
      final validWire = baseline.toWire();
      final badEntry0Wire = Map<String, Object?>.of(validWire);
      badEntry0Wire['arguments'] = <String, Object?>{'entry': Object()};
      final badEntry0 = AppReactionSpec.fromWire(badEntry0Wire);
      expect(badEntry0.isOk, isFalse);
      expect(badEntry0, isA<BoundaryErr<AppReactionSpec>>());
      expect(
        (badEntry0 as BoundaryErr<AppReactionSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/arguments/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(AppReactionSpecFields.on.name, equals('on'));
      expect(AppReactionSpecFields.on.jsonKey, equals('on'));
      expect(AppReactionSpecFields.on.pointer, equals('/on'));
      expect(AppReactionSpecFields.output.name, equals('output'));
      expect(AppReactionSpecFields.output.jsonKey, equals('output'));
      expect(AppReactionSpecFields.output.pointer, equals('/output'));
      expect(AppReactionSpecFields.reactionId.name, equals('reactionId'));
      expect(AppReactionSpecFields.reactionId.jsonKey, equals('reactionId'));
      expect(AppReactionSpecFields.reactionId.pointer, equals('/reactionId'));
      expect(AppReactionSpecFields.intent.name, equals('intent'));
      expect(AppReactionSpecFields.intent.jsonKey, equals('intent'));
      expect(AppReactionSpecFields.intent.pointer, equals('/intent'));
      expect(AppReactionSpecFields.importUri.name, equals('importUri'));
      expect(AppReactionSpecFields.importUri.jsonKey, equals('importUri'));
      expect(AppReactionSpecFields.importUri.pointer, equals('/importUri'));
      expect(AppReactionSpecFields.arguments.name, equals('arguments'));
      expect(AppReactionSpecFields.arguments.jsonKey, equals('arguments'));
      expect(AppReactionSpecFields.arguments.pointer, equals('/arguments'));
      expect(AppReactionSpecFields.maxDepth.name, equals('maxDepth'));
      expect(AppReactionSpecFields.maxDepth.jsonKey, equals('maxDepth'));
      expect(AppReactionSpecFields.maxDepth.pointer, equals('/maxDepth'));
      expect(AppReactionSpecFields.retryKey.name, equals('retryKey'));
      expect(AppReactionSpecFields.retryKey.jsonKey, equals('retryKey'));
      expect(AppReactionSpecFields.retryKey.pointer, equals('/retryKey'));
      expect(AppReactionSpecFields.all.length, 8);
      expect(AppReactionSpecFields.all.first.name, equals('on'));
      expect(
        AppReactionSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'on',
          'output',
          'reactionId',
          'intent',
          'importUri',
          'arguments',
          'maxDepth',
          'retryKey',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = AppReactionSpecMockData.single(seed: 3);
      expect(seededOnce, equals(AppReactionSpecMockData.single(seed: 3)));
      final seededList = AppReactionSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(AppReactionSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(AppReactionSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(AppReactionSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(AppReactionSpecMockData.single(seed: 3)),
      );
      expect(
        AppReactionSpecMockData.single(seed: 3),
        isNot(equals(AppReactionSpecMockData.single(seed: 9))),
      );
    });
  });
  group('AppRouteSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = AppRouteSpec.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-1',
      );
      final clone = AppRouteSpec.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = AppRouteSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = AppRouteSpec.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-0',
      );
      expect(trusted, isA<AppRouteSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('AppRouteSpec'));
      expect(rendered, contains('name'));
      expect(rendered, contains('path'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = AppRouteSpec.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensPath = AppRouteSpec.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = AppRouteSpec.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-1',
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(path: 'path-beta-2');
      expect(updated1.path, equals('path-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = AppRouteSpec.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = AppRouteSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<AppRouteSpec>>());
      expect(
        (bad0 as BoundaryErr<AppRouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['path'] = Object();
      final bad1 = AppRouteSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<AppRouteSpec>>());
      expect(
        (bad1 as BoundaryErr<AppRouteSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(AppRouteSpecFields.name.name, equals('name'));
      expect(AppRouteSpecFields.name.jsonKey, equals('name'));
      expect(AppRouteSpecFields.name.pointer, equals('/name'));
      expect(AppRouteSpecFields.path.name, equals('path'));
      expect(AppRouteSpecFields.path.jsonKey, equals('path'));
      expect(AppRouteSpecFields.path.pointer, equals('/path'));
      expect(AppRouteSpecFields.all.length, 2);
      expect(AppRouteSpecFields.all.first.name, equals('name'));
      expect(
        AppRouteSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'path'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = AppRouteSpecMockData.single(seed: 3);
      expect(seededOnce, equals(AppRouteSpecMockData.single(seed: 3)));
      final seededList = AppRouteSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(AppRouteSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(AppRouteSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(AppRouteSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(AppRouteSpecMockData.single(seed: 3)),
      );
      expect(
        AppRouteSpecMockData.single(seed: 3),
        isNot(equals(AppRouteSpecMockData.single(seed: 9))),
      );
    });
  });
}
