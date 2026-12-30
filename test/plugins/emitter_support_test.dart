import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';

void main() {
  group('emitter_support — shared code_builder helpers', () {
    test('core/zfa build typed references to their layer', () {
      expect(core('ZfaStore').url, 'package:zuraffa_core/zuraffa_core.dart');
      expect(zfa('ZfaApp').url, 'package:zuraffa/zuraffa.dart');
    });

    test('generatedFile wraps an emitted spec in a create operation', () {
      final op = generatedFile(
        path: 'lib/src/demo.dart',
        spec: Library((b) => b.body.add(finalClass(name: 'Demo'))),
      );
      expect(op, isA<FileOperation>());
      expect(op.type, FileOperationType.create);
      expect(op.path, 'lib/src/demo.dart');
      expect(op.content, contains('class Demo'));
    });

    test('finalClass emits a final class with fields and methods', () {
      final spec = finalClass(
        name: 'Adapter',
        fields: [finalField(name: '_id', type: refer('int'))],
        methods: [
          method(name: 'compute', returns: refer('int'), body: 'return _id;'),
        ],
      );
      final out = CodeBuilderFactory.emit(spec);
      expect(out, contains('final class Adapter'));
      expect(out, contains('int compute()'));
      expect(out, contains('return _id;'));
    });

    test('method defaults to synchronous and honours isAsync: true', () {
      final syncSpec = finalClass(
        name: 'Sync',
        methods: [
          method(name: 'load', returns: refer('int'), body: 'return 1;'),
        ],
      );
      final syncOut = CodeBuilderFactory.emit(syncSpec);
      expect(syncOut, contains('int load()'));
      expect(syncOut, isNot(contains('int load() async')));

      final asyncSpec = finalClass(
        name: 'Async',
        methods: [
          method(
            name: 'load',
            returns: refer('int'),
            body: 'return 1;',
            isAsync: true,
          ),
        ],
      );
      final asyncOut = CodeBuilderFactory.emit(asyncSpec);
      expect(asyncOut, contains('int load() async'));
    });

    test('method carries its declared parameters into the signature', () {
      final spec = finalClass(
        name: 'Parser',
        methods: [
          method(
            name: 'parse',
            returns: refer('int'),
            parameters: [
              Parameter(
                (p) => p
                  ..name = 'raw'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'fallback'
                  ..type = refer('int'),
              ),
            ],
            body: 'return fallback;',
          ),
        ],
      );
      final out = CodeBuilderFactory.emit(spec);
      // The parameter list is emitted surface: dropping it yields a no-arg
      // signature no call site can satisfy, which still parses and still reads
      // like the intended method.
      expect(out, contains('int parse('));
      expect(out, contains('String raw'));
      expect(out, contains('int fallback'));
    });

    test('finalClass emits a constructor when one is supplied', () {
      final spec = finalClass(
        name: 'Seeded',
        constructors: [
          Constructor((c) {
            // No stray trailing semicolon in the initializer: emit must produce
            // valid Dart (issue #2055 — a FormatterException is no longer
            // swallowed, so the fixture must not emit a syntax error).
            c.initializers.add(Code('_value = 1'));
          }),
        ],
      );
      final out = CodeBuilderFactory.emit(spec);
      expect(out, contains('Seeded('));
    });
  });
}
