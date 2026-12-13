// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/external_plugin_loader.dart';

void main() {
  group('ExternalPluginConfig generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ExternalPluginConfig.fromTrusted(
        id: 'id-alpha-0',
        command: 'command-alpha-1',
        arguments: <String>['argumentsItem-alpha-3'],
      );
      final clone = ExternalPluginConfig.fromTrusted(
        id: 'id-alpha-0',
        command: 'command-alpha-1',
        arguments: <String>['argumentsItem-alpha-3'],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ExternalPluginConfig.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ExternalPluginConfig.fromTrusted(
        id: 'id-alpha-0',
        command: 'command-alpha-0',
        arguments: <String>['argumentsItem-alpha-1'],
      );
      expect(trusted, isA<ExternalPluginConfig>());
      final rendered = baseline.toString();
      expect(rendered, contains('ExternalPluginConfig'));
      expect(rendered, contains('id'));
      expect(rendered, contains('command'));
      expect(rendered, contains('arguments'));
    });
    test('resolves every declared JSON pointer', () {
      final lensId = ExternalPluginConfig.resolvePath('/id');
      expect(lensId, isNotNull);
      expect(lensId!.path, equals('/id'));
      final lensCommand = ExternalPluginConfig.resolvePath('/command');
      expect(lensCommand, isNotNull);
      expect(lensCommand!.path, equals('/command'));
      final lensArguments = ExternalPluginConfig.resolvePath('/arguments');
      expect(lensArguments, isNotNull);
      expect(lensArguments!.path, equals('/arguments'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ExternalPluginConfig.fromTrusted(
        id: 'id-alpha-0',
        command: 'command-alpha-1',
        arguments: <String>['argumentsItem-alpha-3'],
      );
      final updated0 = baseline.copyWith(id: 'id-beta-1');
      expect(updated0.id, equals('id-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(command: 'command-beta-2');
      expect(updated1.command, equals('command-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        arguments: <String>['argumentsItem-alpha-3', 'argumentsItem-beta-4'],
      );
      expect(
        updated2.arguments,
        equals(<String>['argumentsItem-alpha-3', 'argumentsItem-beta-4']),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ExternalPluginConfig.fromTrusted(
        id: 'id-alpha-0',
        command: 'command-alpha-1',
        arguments: <String>['argumentsItem-alpha-3'],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['id'] = Object();
      final bad0 = ExternalPluginConfig.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ExternalPluginConfig>>());
      expect(
        (bad0 as BoundaryErr<ExternalPluginConfig>).violations.any(
          (FieldViolation v) =>
              v.path == '/id' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['command'] = Object();
      final bad1 = ExternalPluginConfig.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ExternalPluginConfig>>());
      expect(
        (bad1 as BoundaryErr<ExternalPluginConfig>).violations.any(
          (FieldViolation v) =>
              v.path == '/command' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['arguments'] = Object();
      final bad2 = ExternalPluginConfig.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ExternalPluginConfig>>());
      expect(
        (bad2 as BoundaryErr<ExternalPluginConfig>).violations.any(
          (FieldViolation v) =>
              v.path == '/arguments' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ExternalPluginConfigFields.id.name, equals('id'));
      expect(ExternalPluginConfigFields.id.jsonKey, equals('id'));
      expect(ExternalPluginConfigFields.id.pointer, equals('/id'));
      expect(ExternalPluginConfigFields.command.name, equals('command'));
      expect(ExternalPluginConfigFields.command.jsonKey, equals('command'));
      expect(ExternalPluginConfigFields.command.pointer, equals('/command'));
      expect(ExternalPluginConfigFields.arguments.name, equals('arguments'));
      expect(ExternalPluginConfigFields.arguments.jsonKey, equals('arguments'));
      expect(
        ExternalPluginConfigFields.arguments.pointer,
        equals('/arguments'),
      );
      expect(ExternalPluginConfigFields.all.length, 3);
      expect(ExternalPluginConfigFields.all.first.name, equals('id'));
      expect(
        ExternalPluginConfigFields.all.map((f) => f.name).toSet(),
        equals(<String>{'id', 'command', 'arguments'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ExternalPluginConfigMockData.single(seed: 3);
      expect(seededOnce, equals(ExternalPluginConfigMockData.single(seed: 3)));
      final seededList = ExternalPluginConfigMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ExternalPluginConfigMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ExternalPluginConfigMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ExternalPluginConfigMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ExternalPluginConfigMockData.single(seed: 3)),
      );
      expect(
        ExternalPluginConfigMockData.single(seed: 3),
        isNot(equals(ExternalPluginConfigMockData.single(seed: 9))),
      );
    });
  });
}
