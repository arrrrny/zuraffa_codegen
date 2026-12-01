import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';

void main() {
  group('SpecLibrary — typed Reference builders', () {
    test('Layer 1 references point at zuraffa_core', () {
      final ref = SpecLibrary.zuraffaCore('ZfaStore');
      expect(ref.url, 'package:zuraffa_core/zuraffa_core.dart');
      expect(ref.symbol, 'ZfaStore');
    });

    test('annotation references point at zorphy_annotation', () {
      final ref = SpecLibrary.zorphyAnnotation('ZorphyField');
      expect(ref.url, 'package:zorphy_annotation/zorphy_annotation.dart');
      expect(ref.symbol, 'ZorphyField');
    });

    test('Layer 3 references point at zuraffa / zuraffa_flutter', () {
      expect(SpecLibrary.zuraffa('ZfaApp').url, 'package:zuraffa/zuraffa.dart');
      expect(
        SpecLibrary.zuraffaFlutter('ZfaWidget').url,
        'package:zuraffa_flutter/zuraffa_flutter.dart',
      );
    });

    test('zorphyField builds a typed ZorphyField reference', () {
      final ref = SpecLibrary.zorphyField();
      expect(ref.symbol, 'ZorphyField');
      expect(ref.url, 'package:zorphy_annotation/zorphy_annotation.dart');
    });
  });

  group('CodeBuilderFactory — emission without StringBuffer', () {
    test('builds a class and emits valid Dart source', () {
      final spec = CodeBuilderFactory.buildClass(
        name: 'UserFields',
        modifier: ClassModifier.final$,
        methods: [
          CodeBuilderFactory.buildMethod(
            name: 'greet',
            returns: refer('String'),
            body: Code('return "hi";'),
          ),
        ],
      );
      final out = CodeBuilderFactory.emit(spec);
      expect(out, contains('class UserFields'));
      expect(out, contains('String greet()'));
      expect(out, contains('return "hi";'));
    });

    test('emits a library with a part directive', () {
      final lib = CodeBuilderFactory.buildLibrary(
        name: 'demo',
        parts: ['demo.g.dart'],
      );
      final out = CodeBuilderFactory.emit(lib);
      expect(out, contains("part 'demo.g.dart';"));
    });

    test('emit is deterministic — same spec, same bytes', () {
      Library make() =>
          CodeBuilderFactory.buildLibrary(name: 'demo', parts: ['demo.g.dart']);
      expect(
        CodeBuilderFactory.emit(make()),
        equals(CodeBuilderFactory.emit(make())),
      );
    });
  });

  group('CommonPatterns — reusable spec fragments', () {
    test(
      'fieldsClass builds an abstract final class of static const fields',
      () {
        final spec = CommonPatterns.fieldsClass(
          name: 'UserFields',
          typeArguments: [refer('User'), refer('String')],
          fieldNames: ['id', 'name'],
        );
        final out = CodeBuilderFactory.emit(spec);
        expect(out, contains('abstract final class UserFields'));
        expect(out, contains('ZorphyField<User,String> id'));
        expect(out, contains('ZorphyField<User,String> name'));
      },
    );

    test('copyWithMethod builds a copyWith method', () {
      final spec = CommonPatterns.copyWithMethod(
        returnType: 'User',
        fields: ['id', 'name'],
      );
      final out = CodeBuilderFactory.emit(spec);
      expect(out, contains('User copyWith('));
      expect(out, contains('id'));
      expect(out, contains('name'));
    });
  });
}
