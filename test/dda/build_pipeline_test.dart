import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';

/// End-to-end ZCG-008 acceptance: the full 6-stage pipeline turns annotated
/// sources into the four committed `*.g.dart` files (issue #42).
GenerationContext _context(InMemoryFileSystem fs) => GenerationContext(
  fileSystem: fs,
  store: ContextStore(),
  options: const GenerationOptions(outputDir: 'lib/src'),
);

const _sources = '''
@Repository()
class UserRepository {
  final int id;
  UserRepository(this.id);
}

@Datasource()
class ApiDatasource {
  final String url;
  ApiDatasource(this.url);
}

@Service()
class UserService {
  final int id;
  UserService(this.id);
}

@Provider()
class AnalyticsProvider {
  final int id;
  AnalyticsProvider(this.id);
}

@ZfaRoute(path: '/orders')
class OrdersController {
  final int id;
  OrdersController(this.id);
}

@Cacheable(ttl: 60)
class CachedUserService {
  final int id;
  CachedUserService(this.id);
}

@Auth()
class SecuredHandler {
  final int id;
  SecuredHandler(this.id);
}

@Retry()
class FlakyHandler {
  final int id;
  FlakyHandler(this.id);
}

@TrackEvent()
class MeasuredHandler {
  final int id;
  MeasuredHandler(this.id);
}
''';

void main() {
  test('the 6-stage pipeline writes all four generated files', () async {
    final fs = InMemoryFileSystem()..seed('lib/src/app.dart', _sources);

    final result = await BuildPipeline().run(_context(fs));

    expect(result.success, isTrue);
    expect(
      fs.files.keys.where((k) => k.endsWith('.g.dart')).toSet(),
      containsAll(<String>[
        'lib/src/zfa_di.g.dart',
        'lib/src/zfa_routes.g.dart',
        'lib/src/zfa_cache.g.dart',
        'lib/src/zfa_middleware.g.dart',
      ]),
    );
  });

  test(
    'each generated file carries the bindings for its annotations',
    () async {
      final fs = InMemoryFileSystem()..seed('lib/src/app.dart', _sources);

      await BuildPipeline().run(_context(fs));

      final di = fs.files['lib/src/zfa_di.g.dart']!;
      expect(di, contains('UserRepositoryDiBinding'));
      expect(di, contains('ApiDatasourceDiBinding'));
      expect(di, contains('UserServiceDiBinding'));
      expect(di, contains('AnalyticsProviderDiBinding'));

      final routes = fs.files['lib/src/zfa_routes.g.dart']!;
      expect(routes, contains('OrdersControllerRoute'));
      expect(routes, contains("'/orders'"));

      final cache = fs.files['lib/src/zfa_cache.g.dart']!;
      expect(cache, contains('CachedUserServiceCache'));

      final middleware = fs.files['lib/src/zfa_middleware.g.dart']!;
      expect(middleware, contains('SecuredHandlerMiddleware'));
      expect(middleware, contains('PolicyGateMiddleware'));
      expect(middleware, contains('TimeoutAndRetryMiddleware'));
      expect(middleware, contains('TelemetryCostMiddleware'));
    },
  );

  test('no stage emits a StringBuffer (100% code_builder)', () async {
    final fs = InMemoryFileSystem()..seed('lib/src/app.dart', _sources);

    await BuildPipeline().run(_context(fs));

    for (final entry in fs.files.entries) {
      expect(
        entry.value,
        isNot(contains('StringBuffer')),
        reason: '${entry.key} must be code_builder output',
      );
    }
  });
}
