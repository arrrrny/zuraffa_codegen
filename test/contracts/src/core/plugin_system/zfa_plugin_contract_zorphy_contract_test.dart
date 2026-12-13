// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/zfa_plugin_contract.dart';

void main() {
  group('GeneratedFileSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = GeneratedFileSpec.fromTrusted(
        path: 'path-alpha-0',
        contents: 'contents-alpha-1',
      );
      final clone = GeneratedFileSpec.fromTrusted(
        path: 'path-alpha-0',
        contents: 'contents-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = GeneratedFileSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = GeneratedFileSpec.fromTrusted(
        path: 'path-alpha-0',
        contents: 'contents-alpha-0',
      );
      expect(trusted, isA<GeneratedFileSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('GeneratedFileSpec'));
      expect(rendered, contains('path'));
      expect(rendered, contains('contents'));
    });
    test('resolves every declared JSON pointer', () {
      final lensPath = GeneratedFileSpec.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
      final lensContents = GeneratedFileSpec.resolvePath('/contents');
      expect(lensContents, isNotNull);
      expect(lensContents!.path, equals('/contents'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = GeneratedFileSpec.fromTrusted(
        path: 'path-alpha-0',
        contents: 'contents-alpha-1',
      );
      final updated0 = baseline.copyWith(path: 'path-beta-1');
      expect(updated0.path, equals('path-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(contents: 'contents-beta-2');
      expect(updated1.contents, equals('contents-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = GeneratedFileSpec.fromTrusted(
        path: 'path-alpha-0',
        contents: 'contents-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['path'] = Object();
      final bad0 = GeneratedFileSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<GeneratedFileSpec>>());
      expect(
        (bad0 as BoundaryErr<GeneratedFileSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['contents'] = Object();
      final bad1 = GeneratedFileSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<GeneratedFileSpec>>());
      expect(
        (bad1 as BoundaryErr<GeneratedFileSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/contents' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(GeneratedFileSpecFields.path.name, equals('path'));
      expect(GeneratedFileSpecFields.path.jsonKey, equals('path'));
      expect(GeneratedFileSpecFields.path.pointer, equals('/path'));
      expect(GeneratedFileSpecFields.contents.name, equals('contents'));
      expect(GeneratedFileSpecFields.contents.jsonKey, equals('contents'));
      expect(GeneratedFileSpecFields.contents.pointer, equals('/contents'));
      expect(GeneratedFileSpecFields.all.length, 2);
      expect(GeneratedFileSpecFields.all.first.name, equals('path'));
      expect(
        GeneratedFileSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{'path', 'contents'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = GeneratedFileSpecMockData.single(seed: 3);
      expect(seededOnce, equals(GeneratedFileSpecMockData.single(seed: 3)));
      final seededList = GeneratedFileSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(GeneratedFileSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(GeneratedFileSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(GeneratedFileSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(GeneratedFileSpecMockData.single(seed: 3)),
      );
      expect(
        GeneratedFileSpecMockData.single(seed: 3),
        isNot(equals(GeneratedFileSpecMockData.single(seed: 9))),
      );
    });
  });
  group('ZfaPluginContract generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensPluginId = ZfaPluginContract.resolvePath('/pluginId');
      expect(lensPluginId, isNotNull);
      expect(lensPluginId!.path, equals('/pluginId'));
      final lensVersion = ZfaPluginContract.resolvePath('/version');
      expect(lensVersion, isNotNull);
      expect(lensVersion!.path, equals('/version'));
      final lensGeneratedFiles = ZfaPluginContract.resolvePath(
        '/generatedFiles',
      );
      expect(lensGeneratedFiles, isNotNull);
      expect(lensGeneratedFiles!.path, equals('/generatedFiles'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = ZfaPluginContract.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<ZfaPluginContract>>());
      expect(
        (emptyResult as BoundaryErr<ZfaPluginContract>).violations.any(
          (FieldViolation v) =>
              v.path == '/pluginId' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
}
