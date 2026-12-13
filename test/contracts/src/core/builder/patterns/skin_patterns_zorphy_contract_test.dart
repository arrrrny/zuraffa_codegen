// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/skin_patterns.dart';

void main() {
  group('UiNode generated contract', () {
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
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = UiNode.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<UiNode>>());
      expect(
        (emptyResult as BoundaryErr<UiNode>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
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
}
