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
    test(
      'buildMethod routes positional parameters to required, not optional',
      () {
        final spec = CodeBuilderFactory.buildMethod(
          name: 'greet',
          returns: refer('void'),
          parameters: [
            Parameter(
              (b) => b
                ..name = 'count'
                ..type = refer('int'),
            ),
          ],
          body: Code('print(count);'),
        );
        final out = CodeBuilderFactory.emit(spec);
        // A plain positional parameter must not be emitted as `[int count]`.
        expect(out, isNot(contains('[int count]')));
        expect(out, contains('int count'));
      },
    );

    test('emit formats a class spec across multiple lines', () {
      final spec = CodeBuilderFactory.buildClass(
        name: 'UserFields',
        abstract: true,
        modifier: ClassModifier.final$,
        fields: [
          CodeBuilderFactory.buildConstField(
            name: 'id',
            type: refer('ZorphyField<User, String>'),
            assignment: Code("ZorphyField<User, String>(name: 'id')"),
          ),
        ],
      );
      final out = CodeBuilderFactory.emit(spec);
      // dart_style output is multi-line, not one unbroken line per declaration.
      expect(out, contains('\n'));
      expect(out.trim().endsWith('}'), isTrue);
    });
  });

  group('CommonPatterns — reusable spec fragments', () {
    test(
      'fieldsClass builds an abstract final class of initialized const fields',
      () {
        final spec = CommonPatterns.fieldsClass(
          name: 'UserFields',
          entityType: 'User',
          fields: [
            PatternField(
              name: 'id',
              type: 'String',
              assignment: Code("ZorphyField<User, String>(name: 'id')"),
            ),
            PatternField(
              name: 'age',
              type: 'int',
              assignment: Code("ZorphyField<User, int>(name: 'age')"),
            ),
          ],
        );
        final out = CodeBuilderFactory.emit(spec);
        expect(out, contains('abstract final class UserFields'));
        // Each field keeps its own value type and carries an initializer.
        expect(out, contains('ZorphyField<User, String> id'));
        expect(out, contains('ZorphyField<User, int> age'));
        // An initializer is present (not a bare `static const … id;`).
        expect(out, contains('id = ZorphyField<User, String>('));
        expect(out, isNot(contains('ZorphyField<User, String> age')));
      },
    );

    test('copyWithMethod forwards every parameter into the constructor', () {
      final spec = CommonPatterns.copyWithMethod(
        returnType: 'User',
        fields: [
          const PatternField(name: 'id', type: 'String'),
          const PatternField(name: 'name', type: 'String'),
        ],
      );
      final out = CodeBuilderFactory.emit(spec);
      expect(out, contains('User copyWith('));
      // Typed nullable parameters, each forwarded (not a bare `User()`).
      expect(out, contains('String? id'));
      expect(out, contains('id: id ?? this.id'));
      expect(out, contains('name: name ?? this.name'));
      expect(out, isNot(contains('return User();')));
    });
  });
}
