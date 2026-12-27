import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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

    test('a non-fan-out phase with an extra parameter that is not the original '
        'task input is refused (issue #1861)', () {
      // The task input is `Mid`; the second phase's extra parameter is some
      // other type, so the generator has no argument to thread there and must
      // refuse rather than emit a call that drops it.
      const bad = '''
@ZfaDurableTask(
  name: 'RefreshListings',
  version: 1,
  identity: [#sellerId],
)
class RefreshListings {
  @ZfaPhase(name: 'fetch')
  Future<Result<FetchOutput, AppFailure>> fetch(
    RefreshInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  @ZfaPhase(name: 'verify')
  Future<Result<FetchOutput, AppFailure>> verify(
    FetchOutput input,
    NotTheTaskInput extra,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
      final node = const AstScanner()
          .scan(bad, origin: 'lib/src/domain/tasks/refresh_listings.dart')
          .single;
      expect(
        () => DurableDdaPlugin().emitAll(node),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });
}
