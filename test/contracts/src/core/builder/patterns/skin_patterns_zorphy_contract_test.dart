// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';

void main() {
  group('UiNode generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = UiNode.fromTrusted(
        name: 'name-alpha-0',
        kind: UiNodeKind.button,
        excludeFromSemantics: true,
        children: <UiNode>[],
      );
      final clone = UiNode.fromTrusted(
        name: 'name-alpha-0',
        kind: UiNodeKind.button,
        excludeFromSemantics: true,
        children: <UiNode>[],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = UiNode.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = UiNode.fromTrusted(
        name: 'name-alpha-0',
        kind: UiNodeKind.button,
        excludeFromSemantics: true,
        children: <UiNode>[],
      );
      expect(trusted, isA<UiNode>());
      final rendered = baseline.toString();
      expect(rendered, contains('UiNode'));
      expect(rendered, contains('name'));
      expect(rendered, contains('kind'));
      expect(rendered, contains('contractId'));
      expect(rendered, contains('semanticsLabel'));
      expect(rendered, contains('semanticsRole'));
      expect(rendered, contains('excludeFromSemantics'));
      expect(rendered, contains('children'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = UiNode.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensKind = UiNode.resolvePath('/kind');
      expect(lensKind, isNotNull);
      expect(lensKind!.path, equals('/kind'));
      final lensContractId = UiNode.resolvePath('/contractId');
      expect(lensContractId, isNotNull);
      expect(lensContractId!.path, equals('/contractId'));
      final lensSemanticsLabel = UiNode.resolvePath('/semanticsLabel');
      expect(lensSemanticsLabel, isNotNull);
      expect(lensSemanticsLabel!.path, equals('/semanticsLabel'));
      final lensSemanticsRole = UiNode.resolvePath('/semanticsRole');
      expect(lensSemanticsRole, isNotNull);
      expect(lensSemanticsRole!.path, equals('/semanticsRole'));
      final lensExcludeFromSemantics = UiNode.resolvePath(
        '/excludeFromSemantics',
      );
      expect(lensExcludeFromSemantics, isNotNull);
      expect(lensExcludeFromSemantics!.path, equals('/excludeFromSemantics'));
      final lensChildren = UiNode.resolvePath('/children');
      expect(lensChildren, isNotNull);
      expect(lensChildren!.path, equals('/children'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = UiNode.fromTrusted(
        name: 'name-alpha-0',
        kind: UiNodeKind.button,
        excludeFromSemantics: true,
        children: <UiNode>[],
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(kind: UiNodeKind.iconButton);
      expect(updated1.kind, equals(UiNodeKind.iconButton));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(contractId: 'contractId-beta-3');
      expect(updated2.contractId, equals('contractId-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final cleared2 = updated2.copyWith(contractId: null);
      expect(cleared2.contractId, isNull);
      expect(cleared2 != updated2, isTrue);
      expect(cleared2, isNot(equals(updated2)));
      final updated3 = baseline.copyWith(
        semanticsLabel: 'semanticsLabel-beta-4',
      );
      expect(updated3.semanticsLabel, equals('semanticsLabel-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final cleared3 = updated3.copyWith(semanticsLabel: null);
      expect(cleared3.semanticsLabel, isNull);
      expect(cleared3 != updated3, isTrue);
      expect(cleared3, isNot(equals(updated3)));
      final updated4 = baseline.copyWith(semanticsRole: UiSemanticsRole.link);
      expect(updated4.semanticsRole, equals(UiSemanticsRole.link));
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
      final cleared4 = updated4.copyWith(semanticsRole: null);
      expect(cleared4.semanticsRole, isNull);
      expect(cleared4 != updated4, isTrue);
      expect(cleared4, isNot(equals(updated4)));
      final updated5 = baseline.copyWith(excludeFromSemantics: false);
      expect(updated5.excludeFromSemantics, equals(false));
      expect(updated5, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated5)));
      expect(updated5 != baseline, isTrue);
      expect(baseline != updated5, isTrue);
      expect(updated5.hashCode, isNot(equals(baseline.hashCode)));
      final updated6 = baseline.copyWith(children: <UiNode>[]);
      expect(updated6.children, equals(<UiNode>[]));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = UiNode.fromTrusted(
        name: 'name-alpha-0',
        kind: UiNodeKind.button,
        excludeFromSemantics: true,
        children: <UiNode>[],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = UiNode.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<UiNode>>());
      expect(
        (bad0 as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['kind'] = Object();
      final bad1 = UiNode.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<UiNode>>());
      expect(
        (bad1 as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/kind' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['contractId'] = Object();
      final bad2 = UiNode.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<UiNode>>());
      expect(
        (bad2 as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/contractId' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final omittedNullable_2Wire = Map<String, Object?>.of(validWire);
      omittedNullable_2Wire.remove('contractId');
      final omittedNullable_2 = UiNode.fromWire(omittedNullable_2Wire);
      expect(omittedNullable_2.isOk, isTrue);
      expect(omittedNullable_2.valueOrNull?.contractId, isNull);
      final nullNullable_2Wire = Map<String, Object?>.of(validWire);
      nullNullable_2Wire['contractId'] = null;
      final nullNullable_2 = UiNode.fromWire(nullNullable_2Wire);
      expect(nullNullable_2.isOk, isTrue);
      expect(nullNullable_2.valueOrNull?.contractId, isNull);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['semanticsLabel'] = Object();
      final bad3 = UiNode.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<UiNode>>());
      expect(
        (bad3 as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/semanticsLabel' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final omittedNullable_3Wire = Map<String, Object?>.of(validWire);
      omittedNullable_3Wire.remove('semanticsLabel');
      final omittedNullable_3 = UiNode.fromWire(omittedNullable_3Wire);
      expect(omittedNullable_3.isOk, isTrue);
      expect(omittedNullable_3.valueOrNull?.semanticsLabel, isNull);
      final nullNullable_3Wire = Map<String, Object?>.of(validWire);
      nullNullable_3Wire['semanticsLabel'] = null;
      final nullNullable_3 = UiNode.fromWire(nullNullable_3Wire);
      expect(nullNullable_3.isOk, isTrue);
      expect(nullNullable_3.valueOrNull?.semanticsLabel, isNull);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['semanticsRole'] = Object();
      final bad4 = UiNode.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<UiNode>>());
      expect(
        (bad4 as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/semanticsRole' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final omittedNullable_4Wire = Map<String, Object?>.of(validWire);
      omittedNullable_4Wire.remove('semanticsRole');
      final omittedNullable_4 = UiNode.fromWire(omittedNullable_4Wire);
      expect(omittedNullable_4.isOk, isTrue);
      expect(omittedNullable_4.valueOrNull?.semanticsRole, isNull);
      final nullNullable_4Wire = Map<String, Object?>.of(validWire);
      nullNullable_4Wire['semanticsRole'] = null;
      final nullNullable_4 = UiNode.fromWire(nullNullable_4Wire);
      expect(nullNullable_4.isOk, isTrue);
      expect(nullNullable_4.valueOrNull?.semanticsRole, isNull);
      final bad5Wire = Map<String, Object?>.of(validWire);
      bad5Wire['excludeFromSemantics'] = Object();
      final bad5 = UiNode.fromWire(bad5Wire);
      expect(bad5.isOk, isFalse);
      expect(bad5, isA<BoundaryErr<UiNode>>());
      expect(
        (bad5 as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/excludeFromSemantics' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad5.getOrThrow(), throwsStateError);
      final bad6Wire = Map<String, Object?>.of(validWire);
      bad6Wire['children'] = Object();
      final bad6 = UiNode.fromWire(bad6Wire);
      expect(bad6.isOk, isFalse);
      expect(bad6, isA<BoundaryErr<UiNode>>());
      expect(
        (bad6 as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/children' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad6.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(UiNodeFields.name.name, equals('name'));
      expect(UiNodeFields.name.jsonKey, equals('name'));
      expect(UiNodeFields.name.pointer, equals('/name'));
      expect(UiNodeFields.kind.name, equals('kind'));
      expect(UiNodeFields.kind.jsonKey, equals('kind'));
      expect(UiNodeFields.kind.pointer, equals('/kind'));
      expect(UiNodeFields.contractId.name, equals('contractId'));
      expect(UiNodeFields.contractId.jsonKey, equals('contractId'));
      expect(UiNodeFields.contractId.pointer, equals('/contractId'));
      expect(UiNodeFields.semanticsLabel.name, equals('semanticsLabel'));
      expect(UiNodeFields.semanticsLabel.jsonKey, equals('semanticsLabel'));
      expect(UiNodeFields.semanticsLabel.pointer, equals('/semanticsLabel'));
      expect(UiNodeFields.semanticsRole.name, equals('semanticsRole'));
      expect(UiNodeFields.semanticsRole.jsonKey, equals('semanticsRole'));
      expect(UiNodeFields.semanticsRole.pointer, equals('/semanticsRole'));
      expect(
        UiNodeFields.excludeFromSemantics.name,
        equals('excludeFromSemantics'),
      );
      expect(
        UiNodeFields.excludeFromSemantics.jsonKey,
        equals('excludeFromSemantics'),
      );
      expect(
        UiNodeFields.excludeFromSemantics.pointer,
        equals('/excludeFromSemantics'),
      );
      expect(UiNodeFields.children.name, equals('children'));
      expect(UiNodeFields.children.jsonKey, equals('children'));
      expect(UiNodeFields.children.pointer, equals('/children'));
      expect(UiNodeFields.all.length, 7);
      expect(UiNodeFields.all.first.name, equals('name'));
      expect(
        UiNodeFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'name',
          'kind',
          'contractId',
          'semanticsLabel',
          'semanticsRole',
          'excludeFromSemantics',
          'children',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = UiNodeMockData.single(seed: 3);
      expect(seededOnce, equals(UiNodeMockData.single(seed: 3)));
      final seededList = UiNodeMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(UiNodeMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(UiNodeMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(UiNodeMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(UiNodeMockData.single(seed: 3)));
      expect(
        UiNodeMockData.single(seed: 3),
        isNot(equals(UiNodeMockData.single(seed: 9))),
      );
    });
  });
  group('SkinAssetDeclaration generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = SkinAssetDeclaration.fromTrusted(
        path: 'path-alpha-0',
        isDirectory: true,
      );
      final clone = SkinAssetDeclaration.fromTrusted(
        path: 'path-alpha-0',
        isDirectory: true,
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = SkinAssetDeclaration.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = SkinAssetDeclaration.fromTrusted(
        path: 'path-alpha-0',
        isDirectory: true,
      );
      expect(trusted, isA<SkinAssetDeclaration>());
      final rendered = baseline.toString();
      expect(rendered, contains('SkinAssetDeclaration'));
      expect(rendered, contains('path'));
      expect(rendered, contains('isDirectory'));
    });
    test('resolves every declared JSON pointer', () {
      final lensPath = SkinAssetDeclaration.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
      final lensIsDirectory = SkinAssetDeclaration.resolvePath('/isDirectory');
      expect(lensIsDirectory, isNotNull);
      expect(lensIsDirectory!.path, equals('/isDirectory'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = SkinAssetDeclaration.fromTrusted(
        path: 'path-alpha-0',
        isDirectory: true,
      );
      final updated0 = baseline.copyWith(path: 'path-beta-1');
      expect(updated0.path, equals('path-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(isDirectory: false);
      expect(updated1.isDirectory, equals(false));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = SkinAssetDeclaration.fromTrusted(
        path: 'path-alpha-0',
        isDirectory: true,
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['path'] = Object();
      final bad0 = SkinAssetDeclaration.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<SkinAssetDeclaration>>());
      expect(
        (bad0 as BoundaryErr<SkinAssetDeclaration>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['isDirectory'] = Object();
      final bad1 = SkinAssetDeclaration.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<SkinAssetDeclaration>>());
      expect(
        (bad1 as BoundaryErr<SkinAssetDeclaration>).violations.any(
          (FieldViolation v) =>
              v.path == '/isDirectory' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(SkinAssetDeclarationFields.path.name, equals('path'));
      expect(SkinAssetDeclarationFields.path.jsonKey, equals('path'));
      expect(SkinAssetDeclarationFields.path.pointer, equals('/path'));
      expect(
        SkinAssetDeclarationFields.isDirectory.name,
        equals('isDirectory'),
      );
      expect(
        SkinAssetDeclarationFields.isDirectory.jsonKey,
        equals('isDirectory'),
      );
      expect(
        SkinAssetDeclarationFields.isDirectory.pointer,
        equals('/isDirectory'),
      );
      expect(SkinAssetDeclarationFields.all.length, 2);
      expect(SkinAssetDeclarationFields.all.first.name, equals('path'));
      expect(
        SkinAssetDeclarationFields.all.map((f) => f.name).toSet(),
        equals(<String>{'path', 'isDirectory'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = SkinAssetDeclarationMockData.single(seed: 3);
      expect(seededOnce, equals(SkinAssetDeclarationMockData.single(seed: 3)));
      final seededList = SkinAssetDeclarationMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(SkinAssetDeclarationMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(SkinAssetDeclarationMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(SkinAssetDeclarationMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(SkinAssetDeclarationMockData.single(seed: 3)),
      );
      expect(
        SkinAssetDeclarationMockData.single(seed: 3),
        isNot(equals(SkinAssetDeclarationMockData.single(seed: 9))),
      );
    });
  });
  group('SkinAsset generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = SkinAsset.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-1',
      );
      final clone = SkinAsset.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = SkinAsset.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = SkinAsset.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-0',
      );
      expect(trusted, isA<SkinAsset>());
      final rendered = baseline.toString();
      expect(rendered, contains('SkinAsset'));
      expect(rendered, contains('name'));
      expect(rendered, contains('path'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = SkinAsset.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensPath = SkinAsset.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = SkinAsset.fromTrusted(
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
      final baseline = SkinAsset.fromTrusted(
        name: 'name-alpha-0',
        path: 'path-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = SkinAsset.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<SkinAsset>>());
      expect(
        (bad0 as BoundaryErr<SkinAsset>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['path'] = Object();
      final bad1 = SkinAsset.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<SkinAsset>>());
      expect(
        (bad1 as BoundaryErr<SkinAsset>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(SkinAssetFields.name.name, equals('name'));
      expect(SkinAssetFields.name.jsonKey, equals('name'));
      expect(SkinAssetFields.name.pointer, equals('/name'));
      expect(SkinAssetFields.path.name, equals('path'));
      expect(SkinAssetFields.path.jsonKey, equals('path'));
      expect(SkinAssetFields.path.pointer, equals('/path'));
      expect(SkinAssetFields.all.length, 2);
      expect(SkinAssetFields.all.first.name, equals('name'));
      expect(
        SkinAssetFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'path'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = SkinAssetMockData.single(seed: 3);
      expect(seededOnce, equals(SkinAssetMockData.single(seed: 3)));
      final seededList = SkinAssetMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(SkinAssetMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(SkinAssetMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(SkinAssetMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(SkinAssetMockData.single(seed: 3)),
      );
      expect(
        SkinAssetMockData.single(seed: 3),
        isNot(equals(SkinAssetMockData.single(seed: 9))),
      );
    });
  });
  group('SkinFont generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = SkinFont.fromTrusted(
        name: 'name-alpha-0',
        family: 'family-alpha-1',
        assets: <String>['assetsItem-alpha-3'],
      );
      final clone = SkinFont.fromTrusted(
        name: 'name-alpha-0',
        family: 'family-alpha-1',
        assets: <String>['assetsItem-alpha-3'],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = SkinFont.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = SkinFont.fromTrusted(
        name: 'name-alpha-0',
        family: 'family-alpha-0',
        assets: <String>['assetsItem-alpha-1'],
      );
      expect(trusted, isA<SkinFont>());
      final rendered = baseline.toString();
      expect(rendered, contains('SkinFont'));
      expect(rendered, contains('name'));
      expect(rendered, contains('family'));
      expect(rendered, contains('assets'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = SkinFont.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensFamily = SkinFont.resolvePath('/family');
      expect(lensFamily, isNotNull);
      expect(lensFamily!.path, equals('/family'));
      final lensAssets = SkinFont.resolvePath('/assets');
      expect(lensAssets, isNotNull);
      expect(lensAssets!.path, equals('/assets'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = SkinFont.fromTrusted(
        name: 'name-alpha-0',
        family: 'family-alpha-1',
        assets: <String>['assetsItem-alpha-3'],
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(family: 'family-beta-2');
      expect(updated1.family, equals('family-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        assets: <String>['assetsItem-alpha-3', 'assetsItem-beta-4'],
      );
      expect(
        updated2.assets,
        equals(<String>['assetsItem-alpha-3', 'assetsItem-beta-4']),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = SkinFont.fromTrusted(
        name: 'name-alpha-0',
        family: 'family-alpha-1',
        assets: <String>['assetsItem-alpha-3'],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = SkinFont.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<SkinFont>>());
      expect(
        (bad0 as BoundaryErr<SkinFont>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['family'] = Object();
      final bad1 = SkinFont.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<SkinFont>>());
      expect(
        (bad1 as BoundaryErr<SkinFont>).violations.any(
          (FieldViolation v) =>
              v.path == '/family' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['assets'] = Object();
      final bad2 = SkinFont.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<SkinFont>>());
      expect(
        (bad2 as BoundaryErr<SkinFont>).violations.any(
          (FieldViolation v) =>
              v.path == '/assets' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(SkinFontFields.name.name, equals('name'));
      expect(SkinFontFields.name.jsonKey, equals('name'));
      expect(SkinFontFields.name.pointer, equals('/name'));
      expect(SkinFontFields.family.name, equals('family'));
      expect(SkinFontFields.family.jsonKey, equals('family'));
      expect(SkinFontFields.family.pointer, equals('/family'));
      expect(SkinFontFields.assets.name, equals('assets'));
      expect(SkinFontFields.assets.jsonKey, equals('assets'));
      expect(SkinFontFields.assets.pointer, equals('/assets'));
      expect(SkinFontFields.all.length, 3);
      expect(SkinFontFields.all.first.name, equals('name'));
      expect(
        SkinFontFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'family', 'assets'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = SkinFontMockData.single(seed: 3);
      expect(seededOnce, equals(SkinFontMockData.single(seed: 3)));
      final seededList = SkinFontMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(SkinFontMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(SkinFontMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(SkinFontMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(SkinFontMockData.single(seed: 3)));
      expect(
        SkinFontMockData.single(seed: 3),
        isNot(equals(SkinFontMockData.single(seed: 9))),
      );
    });
  });
  group('SkinSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = SkinSpec.fromTrusted(
        declared: <SkinAssetDeclaration>[
          SkinAssetDeclaration.fromTrusted(
            path: 'path-alpha-2',
            isDirectory: true,
          ),
        ],
        assets: <SkinAsset>[
          SkinAsset.fromTrusted(name: 'name-alpha-3', path: 'path-alpha-4'),
        ],
        fonts: <SkinFont>[
          SkinFont.fromTrusted(
            name: 'name-alpha-4',
            family: 'family-alpha-5',
            assets: <String>['assetsItem-alpha-7'],
          ),
        ],
      );
      final clone = SkinSpec.fromTrusted(
        declared: <SkinAssetDeclaration>[
          SkinAssetDeclaration.fromTrusted(
            path: 'path-alpha-2',
            isDirectory: true,
          ),
        ],
        assets: <SkinAsset>[
          SkinAsset.fromTrusted(name: 'name-alpha-3', path: 'path-alpha-4'),
        ],
        fonts: <SkinFont>[
          SkinFont.fromTrusted(
            name: 'name-alpha-4',
            family: 'family-alpha-5',
            assets: <String>['assetsItem-alpha-7'],
          ),
        ],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = SkinSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = SkinSpec.fromTrusted(
        declared: <SkinAssetDeclaration>[
          SkinAssetDeclaration.fromTrusted(
            path: 'path-alpha-2',
            isDirectory: true,
          ),
        ],
        assets: <SkinAsset>[
          SkinAsset.fromTrusted(name: 'name-alpha-2', path: 'path-alpha-3'),
        ],
        fonts: <SkinFont>[
          SkinFont.fromTrusted(
            name: 'name-alpha-2',
            family: 'family-alpha-3',
            assets: <String>['assetsItem-alpha-5'],
          ),
        ],
      );
      expect(trusted, isA<SkinSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('SkinSpec'));
      expect(rendered, contains('declared'));
      expect(rendered, contains('assets'));
      expect(rendered, contains('fonts'));
    });
    test('resolves every declared JSON pointer', () {
      final lensDeclared = SkinSpec.resolvePath('/declared');
      expect(lensDeclared, isNotNull);
      expect(lensDeclared!.path, equals('/declared'));
      final lensAssets = SkinSpec.resolvePath('/assets');
      expect(lensAssets, isNotNull);
      expect(lensAssets!.path, equals('/assets'));
      final lensFonts = SkinSpec.resolvePath('/fonts');
      expect(lensFonts, isNotNull);
      expect(lensFonts!.path, equals('/fonts'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = SkinSpec.fromTrusted(
        declared: <SkinAssetDeclaration>[
          SkinAssetDeclaration.fromTrusted(
            path: 'path-alpha-2',
            isDirectory: true,
          ),
        ],
        assets: <SkinAsset>[
          SkinAsset.fromTrusted(name: 'name-alpha-3', path: 'path-alpha-4'),
        ],
        fonts: <SkinFont>[
          SkinFont.fromTrusted(
            name: 'name-alpha-4',
            family: 'family-alpha-5',
            assets: <String>['assetsItem-alpha-7'],
          ),
        ],
      );
      final updated0 = baseline.copyWith(
        declared: <SkinAssetDeclaration>[
          SkinAssetDeclaration.fromTrusted(
            path: 'path-alpha-2',
            isDirectory: true,
          ),
          SkinAssetDeclaration.fromTrusted(
            path: 'path-beta-5',
            isDirectory: false,
          ),
        ],
      );
      expect(
        updated0.declared,
        equals(<SkinAssetDeclaration>[
          SkinAssetDeclaration.fromTrusted(
            path: 'path-alpha-2',
            isDirectory: true,
          ),
          SkinAssetDeclaration.fromTrusted(
            path: 'path-beta-5',
            isDirectory: false,
          ),
        ]),
      );
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(
        assets: <SkinAsset>[
          SkinAsset.fromTrusted(name: 'name-alpha-3', path: 'path-alpha-4'),
          SkinAsset.fromTrusted(name: 'name-beta-6', path: 'path-beta-7'),
        ],
      );
      expect(
        updated1.assets,
        equals(<SkinAsset>[
          SkinAsset.fromTrusted(name: 'name-alpha-3', path: 'path-alpha-4'),
          SkinAsset.fromTrusted(name: 'name-beta-6', path: 'path-beta-7'),
        ]),
      );
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        fonts: <SkinFont>[
          SkinFont.fromTrusted(
            name: 'name-alpha-4',
            family: 'family-alpha-5',
            assets: <String>['assetsItem-alpha-7'],
          ),
          SkinFont.fromTrusted(
            name: 'name-beta-7',
            family: 'family-beta-8',
            assets: <String>['assetsItem-alpha-9', 'assetsItem-beta-10'],
          ),
        ],
      );
      expect(
        updated2.fonts,
        equals(<SkinFont>[
          SkinFont.fromTrusted(
            name: 'name-alpha-4',
            family: 'family-alpha-5',
            assets: <String>['assetsItem-alpha-7'],
          ),
          SkinFont.fromTrusted(
            name: 'name-beta-7',
            family: 'family-beta-8',
            assets: <String>['assetsItem-alpha-9', 'assetsItem-beta-10'],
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
      final baseline = SkinSpec.fromTrusted(
        declared: <SkinAssetDeclaration>[
          SkinAssetDeclaration.fromTrusted(
            path: 'path-alpha-2',
            isDirectory: true,
          ),
        ],
        assets: <SkinAsset>[
          SkinAsset.fromTrusted(name: 'name-alpha-3', path: 'path-alpha-4'),
        ],
        fonts: <SkinFont>[
          SkinFont.fromTrusted(
            name: 'name-alpha-4',
            family: 'family-alpha-5',
            assets: <String>['assetsItem-alpha-7'],
          ),
        ],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['declared'] = Object();
      final bad0 = SkinSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<SkinSpec>>());
      expect(
        (bad0 as BoundaryErr<SkinSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/declared' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['assets'] = Object();
      final bad1 = SkinSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<SkinSpec>>());
      expect(
        (bad1 as BoundaryErr<SkinSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/assets' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['fonts'] = Object();
      final bad2 = SkinSpec.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<SkinSpec>>());
      expect(
        (bad2 as BoundaryErr<SkinSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/fonts' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(SkinSpecFields.declared.name, equals('declared'));
      expect(SkinSpecFields.declared.jsonKey, equals('declared'));
      expect(SkinSpecFields.declared.pointer, equals('/declared'));
      expect(SkinSpecFields.assets.name, equals('assets'));
      expect(SkinSpecFields.assets.jsonKey, equals('assets'));
      expect(SkinSpecFields.assets.pointer, equals('/assets'));
      expect(SkinSpecFields.fonts.name, equals('fonts'));
      expect(SkinSpecFields.fonts.jsonKey, equals('fonts'));
      expect(SkinSpecFields.fonts.pointer, equals('/fonts'));
      expect(SkinSpecFields.all.length, 3);
      expect(SkinSpecFields.all.first.name, equals('declared'));
      expect(
        SkinSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{'declared', 'assets', 'fonts'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = SkinSpecMockData.single(seed: 3);
      expect(seededOnce, equals(SkinSpecMockData.single(seed: 3)));
      final seededList = SkinSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(SkinSpecMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(SkinSpecMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(SkinSpecMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(SkinSpecMockData.single(seed: 3)));
    });
  });
}
