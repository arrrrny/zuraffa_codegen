import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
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

    test('a codec function whose name contains "_" resolves and emits', () {
      // codecFunctionName must accept "_" in non-leading positions, so
      // decode_order / codec_v2 are valid public codec names (issue #2056).
      const source = '''
String decode_order(Map<String, Object?> wire) => wire;
String codec_v2(Map<String, Object?> wire) => wire;

@ZfaDurableTask(
  name: 'Reindex',
  identity: [#id],
  decodeInitialInput: 'decode_order',
  encodeInitialInput: 'codec_v2',
)
class Reindex {
  @ZfaPhase(name: 'run')
  Future<Result<Receipt, AppFailure>> run(
    Intent input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
      final fs = InMemoryFileSystem()..seed('lib/task.dart', source);
      final node = const AstScanner()
          .scan(source, origin: 'lib/task.dart')
          .single;
      final emitted = CodeBuilderFactory.emit(
        Library(
          (library) => library.body.addAll(
            DurableDdaPlugin(fileSystem: fs).emitAll(node),
          ),
        ),
      );
      expect(emitted, contains('decode_order'));
      expect(emitted, contains('codec_v2'));
    });
  });
}
