import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/repository_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';

String emit(Spec spec) => CodeBuilderFactory.emit(spec);

void main() {
  group('RepositoryFactory — persistence axis (Repository -> DataSource)', () {
    test('repositoryInterface is an abstract interface with the seven CRUD methods', () {
      final out = emit(RepositoryFactory.repositoryInterface('User'));
      expect(out, contains('abstract interface class UserRepository'));
      expect(out, contains('getById('));
      expect(out, contains('query('));
      expect(out, contains('watch('));
      expect(out, contains('save('));
      expect(out, contains('patch('));
      expect(out, contains('compareAndSet('));
      expect(out, contains('delete('));
    });

    for (final mechanism in ['Remote', 'Local', 'InMemory']) {
      test('$mechanism dataSource is a final class implementing the repository', () {
        final out = emit(RepositoryFactory.dataSource('User', mechanism));
        expect(
          out,
          contains(
            'final class ${mechanism}UserDataSource implements UserRepository',
          ),
        );
        // No *Impl suffix anywhere in the emitted class name.
        expect(out, isNot(contains('Impl')));
      });
    }

    test('repositoryInterface carries the atomic conditional write', () {
      final out = emit(RepositoryFactory.repositoryInterface('User'));

      expect(out, contains('compareAndSet('));
      expect(out, contains('bool Function(User? current) predicate'));
      expect(out, contains('User Function(User? current) next'));
      // A repository method takes its coordination context last (ZFA006).
      expect(out, contains('ZfaContext ctx'));
    });

    test('repositoryInterface exposes disposal', () {
      // zuraffa_codegen#1338: a data source that owns a resource (the
      // store-bound one owns its watch controller) can only be closed
      // through the domain contract if the contract declares disposal.
      final out = emit(RepositoryFactory.repositoryInterface('User'));
      expect(out, contains('Future<void> dispose();'));
    });

    test('dataSource implements disposal by releasing its backend', () {
      final out = emit(RepositoryFactory.dataSource('User', 'Remote'));
      expect(out, contains('@override'));
      expect(out, contains('Future<void> dispose()'));
      expect(out, contains('return backend.dispose();'));
    });

    test('dataSource consumes ctx as a cooperative checkpoint', () {
      // zuraffa_codegen#1338: every method accepted a ZfaContext it never
      // read. The checkpoint is the value form of the kernel's abort probe,
      // so a done context answers Err instead of running the backend call.
      final out = emit(RepositoryFactory.dataSource('User', 'Remote'));
      expect(out, contains('final abort = ctx.abortFailure;'));
      expect(out, contains('if (abort != null) {'));
      expect(
        out,
        isNot(contains('if (abort != null) return Result.err(abort);')),
      );
    });

    test('dataSource forwards the conditional write to its backend', () {
      final out = emit(RepositoryFactory.dataSource('User', 'Remote'));

      expect(out, contains('await backend.compareAndSet(id, predicate, next)'));
    });

    test('dataSource decodes at the ingress boundary with fromWire', () {
      final out = emit(RepositoryFactory.dataSource('User', 'Remote'));
      expect(out, contains('User.fromWire(raw)'));
    });

    test('dataSource maps errors into AppFailure', () {
      final out = emit(RepositoryFactory.dataSource('User', 'Remote'));
      expect(out, contains('Result.err(AppFailure.from(error, stackTrace))'));
    });

    test('dataSource methods are annotated with override', () {
      final out = emit(RepositoryFactory.dataSource('User', 'Local'));
      expect(out, contains('@override'));
    });

    test('dataSource injects a final backend seam and async methods', () {
      final out = emit(RepositoryFactory.dataSource('User', 'Remote'));
      expect(out, contains('final RemoteBackend backend'));
      expect(out, contains('this.backend'));
      expect(out, contains('async'));
    });

    test('pins the emitted backend calls verbatim', () {
      final out = emit(RepositoryFactory.dataSource('OrderItem', 'Remote'));

      // The backend call is the only place the storage key is built: a
      // separator flip (`/` -> `*`) produces a key no row was ever written
      // under, and a reordered `patch` argument swaps the delta for the id —
      // both still compile.
      expect(out, contains("backend.read('/order_item/\$id')"));
      expect(out, contains('backend.patch(id, delta)'));
      expect(out, contains('backend.delete(id)'));
      expect(out, contains('backend.query(query)'));
    });

    test('emission is deterministic', () {
      String make() => emit(RepositoryFactory.dataSource('User', 'Remote'));
      expect(make(), equals(make()));
    });

    test(
      'dataSource refuses a composite key the scalar backend cannot address',
      () {
        final composite = EntityKey(
          type: 'ListingKey',
          components: ['sellerId', 'sku'],
        );

        expect(
          () =>
              RepositoryFactory.dataSource('Listing', 'Remote', key: composite),
          throwsA(isA<ArgumentError>()),
        );
      },
    );

    test('dataSource decodes through the boundary, not the raw result', () {
      final out = emit(RepositoryFactory.dataSource('User', 'Remote'));
      // Regression (#2152): the unfixed emitter returned the boundary result
      // itself (`Result.ok(User.fromWire(raw))`), which does not type-check
      // against a real Zorphy v3 entity whose `fromWire` answers
      // `ZorphyBoundaryResult<User>`. The decode must unwrap it and map a
      // violation to a typed `AppFailure.boundaryViolation`.
      expect(out, isNot(contains('Result.ok(User.fromWire(raw))')));
      expect(out, contains('BoundaryOk<User>'));
      expect(out, contains('BoundaryErr<User>'));
      expect(out, contains('AppFailure.boundaryViolation'));
    });

    test(
      'dataSource watch() checkpoints abort before the loop and guards errors',
      () {
        final out = emit(RepositoryFactory.dataSource('User', 'Remote'));
        // Regression (#2152): the emitted watch carried only a per-event abort
        // probe and no try/on Object, so a cancelled context before the first
        // event or a throwing backend escaped the `Stream<Result<…>>`
        // contract. The fix adds the pre-loop checkpoint and the catch, and
        // decodes each row through the boundary (a violation yields a typed
        // Err and closes the stream).
        expect(out, contains('watch decode failed'));
        expect(
          RegExp('on Object catch \\(error, stackTrace\\)')
              .allMatches(out)
              .length,
          7,
          reason: 'six _override methods plus the watch try/catch',
        );
      },
    );
  });
}
