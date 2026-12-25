import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';

const _task = '''
@ZfaDurableTask(
  name: 'Reindex',
  identity: [#id],
  decodeFinalOutput: 'decodeReceipt',
)
class Reindex {
  @ZfaPhase(name: 'run', decodeInput: 'decodeIntent')
  Future<Result<Receipt, AppFailure>> run(
    Intent input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

void main() {
  group('DurableDdaPluginCodecReader', () {
    test('reads codec strings into the emitted phase and task closures', () {
      const scanner = AstScanner();
      final node = scanner
          .scan(_task, origin: 'lib/src/domain/tasks/reindex.dart')
          .single;
      final source = CodeBuilderFactory.emit(
        Library(
          (library) => library.body.addAll(DurableDdaPlugin().emitAll(node)),
        ),
      );

      expect(source, contains('decodeInput: (wire) => decodeIntent(wire)'));
      expect(
        source,
        contains('decodeFinalOutput: (wire) => decodeReceipt(wire)'),
      );
    });
  });
}
