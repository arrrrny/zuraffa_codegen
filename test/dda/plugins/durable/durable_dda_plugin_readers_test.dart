import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';

const _task = '''
@ZfaDurableTask(
  name: 'RefreshListings',
  version: 2,
  identity: [#sellerId],
)
class RefreshListings {
  @ZfaPhase(name: 'fetch', memoized: true)
  Future<Result<FetchOutput, AppFailure>> fetch(
    RefreshInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

void main() {
  group('DurableDdaPluginReaders', () {
    test('reads the task name, version and identity fields', () {
      const scanner = AstScanner();
      final node = scanner
          .scan(_task, origin: 'lib/src/domain/tasks/refresh_listings.dart')
          .single;
      final source = CodeBuilderFactory.emit(
        Library(
          (library) => library.body.addAll(DurableDdaPlugin().emitAll(node)),
        ),
      );

      expect(source, contains("name: 'RefreshListings'"));
      expect(source, contains('version: 2'));
      expect(
        source,
        contains("'sellerId': _zfaIdentityWireValue(input.sellerId)"),
      );
      expect(source, contains('runtime.memoize<FetchOutput>('));
    });
  });
}
