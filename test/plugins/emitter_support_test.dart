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

    test('finalClass emits a constructor when one is supplied', () {
      final spec = finalClass(
        name: 'Seeded',
        constructors: [
          Constructor((c) {
            c.initializers.add(Code('_value = 1;'));
          }),
        ],
      );
      final out = CodeBuilderFactory.emit(spec);
      expect(out, contains('Seeded('));
    });
  });
}
