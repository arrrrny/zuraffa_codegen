import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/zfa_references.dart';

String emitType(Reference ref) => CodeBuilderFactory.emit(
  Class(
    (b) => b
      ..name = 'Holder'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.add(
        Method(
          (m) => m
            ..name = 'value'
            ..returns = ref,
        ),
      ),
  ),
);

void main() {
  group('ZfaReferences — typed references for emitted Zuraffa v8 code', () {
    test('result builds Result<Inner, AppFailure> from zuraffa_core', () {
      final ref = ZfaReferences.result('User') as TypeReference;
      expect(ref.symbol, 'Result');
      expect(ref.url, SpecUrls.zuraffaCore);
      expect(emitType(ref), contains('Result<User, AppFailure>'));
    });

    test('future and stream wrap a value reference', () {
      final f = ZfaReferences.future(refer('int')) as TypeReference;
      expect(f.symbol, 'Future');
      expect(emitType(f), contains('Future<int>'));
      final s = ZfaReferences.stream(refer('int')) as TypeReference;
      expect(s.symbol, 'Stream');
      expect(emitType(s), contains('Stream<int>'));
    });

    test('list builds List<Inner>', () {
      final ref = ZfaReferences.list('User') as TypeReference;
      expect(ref.symbol, 'List');
      expect(emitType(ref), contains('List<User>'));
    });

    test('zfaQuery and zorphyPatch carry their layer url', () {
      final q = ZfaReferences.zfaQuery('User') as TypeReference;
      expect(q.symbol, 'ZfaQuery');
      expect(q.url, SpecUrls.zuraffaCore);
      expect(emitType(q), contains('ZfaQuery<User>'));
      final p = ZfaReferences.zorphyPatch('User') as TypeReference;
      expect(p.symbol, 'ZorphyPatch');
      expect(p.url, SpecUrls.zorphyAnnotation);
      expect(emitType(p), contains('ZorphyPatch<User>'));
    });

    test('zfaContext and zfaReadonlySignal point at the kernel', () {
      final c = ZfaReferences.zfaContext();
      expect(c.url, SpecUrls.zuraffaCore);
      expect(emitType(c), contains('ZfaContext'));
      final sig = ZfaReferences.zfaReadonlySignal('int') as TypeReference;
      expect(sig.symbol, 'ZfaReadonlySignal');
      expect(sig.url, SpecUrls.zuraffaCore);
      expect(emitType(sig), contains('ZfaReadonlySignal<int>'));
    });
  });
}
