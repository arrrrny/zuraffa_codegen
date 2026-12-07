// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';

void main() {
  group('ShardSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ShardSpec.fromTrusted(index: 100, count: 101);
      final clone = ShardSpec.fromTrusted(index: 100, count: 101);
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ShardSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ShardSpec.fromTrusted(index: 100, count: 100);
      expect(trusted, isA<ShardSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('ShardSpec'));
      expect(rendered, contains('index'));
      expect(rendered, contains('count'));
    });
    test('resolves every declared JSON pointer', () {
      final lensIndex = ShardSpec.resolvePath('/index');
      expect(lensIndex, isNotNull);
      expect(lensIndex!.path, equals('/index'));
      final lensCount = ShardSpec.resolvePath('/count');
      expect(lensCount, isNotNull);
      expect(lensCount!.path, equals('/count'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ShardSpec.fromTrusted(index: 100, count: 101);
      final updated0 = baseline.copyWith(index: 200);
      expect(updated0.index, equals(200));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(count: 201);
      expect(updated1.count, equals(201));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ShardSpec.fromTrusted(index: 100, count: 101);
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['index'] = Object();
      final bad0 = ShardSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ShardSpec>>());
      expect(
        (bad0 as BoundaryErr<ShardSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/index' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['count'] = Object();
      final bad1 = ShardSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ShardSpec>>());
      expect(
        (bad1 as BoundaryErr<ShardSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/count' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ShardSpecFields.index.name, equals('index'));
      expect(ShardSpecFields.index.jsonKey, equals('index'));
      expect(ShardSpecFields.index.pointer, equals('/index'));
      expect(ShardSpecFields.count.name, equals('count'));
      expect(ShardSpecFields.count.jsonKey, equals('count'));
      expect(ShardSpecFields.count.pointer, equals('/count'));
      expect(ShardSpecFields.all.length, 2);
      expect(ShardSpecFields.all.first.name, equals('index'));
      expect(
        ShardSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{'index', 'count'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ShardSpecMockData.single(seed: 3);
      expect(seededOnce, equals(ShardSpecMockData.single(seed: 3)));
      final seededList = ShardSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ShardSpecMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ShardSpecMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ShardSpecMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ShardSpecMockData.single(seed: 3)),
      );
      expect(
        ShardSpecMockData.single(seed: 3),
        isNot(equals(ShardSpecMockData.single(seed: 9))),
      );
    });
  });
  group('Mutant generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = Mutant.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        from: 'from-alpha-2',
        to: 'to-alpha-3',
      );
      final clone = Mutant.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        from: 'from-alpha-2',
        to: 'to-alpha-3',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = Mutant.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = Mutant.fromTrusted(
        file: 'file-alpha-0',
        line: 100,
        from: 'from-alpha-0',
        to: 'to-alpha-0',
      );
      expect(trusted, isA<Mutant>());
      final rendered = baseline.toString();
      expect(rendered, contains('Mutant'));
      expect(rendered, contains('file'));
      expect(rendered, contains('line'));
      expect(rendered, contains('from'));
      expect(rendered, contains('to'));
    });
    test('resolves every declared JSON pointer', () {
      final lensFile = Mutant.resolvePath('/file');
      expect(lensFile, isNotNull);
      expect(lensFile!.path, equals('/file'));
      final lensLine = Mutant.resolvePath('/line');
      expect(lensLine, isNotNull);
      expect(lensLine!.path, equals('/line'));
      final lensFrom = Mutant.resolvePath('/from');
      expect(lensFrom, isNotNull);
      expect(lensFrom!.path, equals('/from'));
      final lensTo = Mutant.resolvePath('/to');
      expect(lensTo, isNotNull);
      expect(lensTo!.path, equals('/to'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = Mutant.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        from: 'from-alpha-2',
        to: 'to-alpha-3',
      );
      final updated0 = baseline.copyWith(file: 'file-beta-1');
      expect(updated0.file, equals('file-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(line: 201);
      expect(updated1.line, equals(201));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(from: 'from-beta-3');
      expect(updated2.from, equals('from-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(to: 'to-beta-4');
      expect(updated3.to, equals('to-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = Mutant.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        from: 'from-alpha-2',
        to: 'to-alpha-3',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['file'] = Object();
      final bad0 = Mutant.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<Mutant>>());
      expect(
        (bad0 as BoundaryErr<Mutant>).violations.any(
          (FieldViolation v) =>
              v.path == '/file' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['line'] = Object();
      final bad1 = Mutant.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<Mutant>>());
      expect(
        (bad1 as BoundaryErr<Mutant>).violations.any(
          (FieldViolation v) =>
              v.path == '/line' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['from'] = Object();
      final bad2 = Mutant.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<Mutant>>());
      expect(
        (bad2 as BoundaryErr<Mutant>).violations.any(
          (FieldViolation v) =>
              v.path == '/from' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['to'] = Object();
      final bad3 = Mutant.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<Mutant>>());
      expect(
        (bad3 as BoundaryErr<Mutant>).violations.any(
          (FieldViolation v) =>
              v.path == '/to' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(MutantFields.file.name, equals('file'));
      expect(MutantFields.file.jsonKey, equals('file'));
      expect(MutantFields.file.pointer, equals('/file'));
      expect(MutantFields.line.name, equals('line'));
      expect(MutantFields.line.jsonKey, equals('line'));
      expect(MutantFields.line.pointer, equals('/line'));
      expect(MutantFields.from.name, equals('from'));
      expect(MutantFields.from.jsonKey, equals('from'));
      expect(MutantFields.from.pointer, equals('/from'));
      expect(MutantFields.to.name, equals('to'));
      expect(MutantFields.to.jsonKey, equals('to'));
      expect(MutantFields.to.pointer, equals('/to'));
      expect(MutantFields.all.length, 4);
      expect(MutantFields.all.first.name, equals('file'));
      expect(
        MutantFields.all.map((f) => f.name).toSet(),
        equals(<String>{'file', 'line', 'from', 'to'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = MutantMockData.single(seed: 3);
      expect(seededOnce, equals(MutantMockData.single(seed: 3)));
      final seededList = MutantMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(MutantMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(MutantMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(MutantMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(MutantMockData.single(seed: 3)));
      expect(
        MutantMockData.single(seed: 3),
        isNot(equals(MutantMockData.single(seed: 9))),
      );
    });
  });
}
