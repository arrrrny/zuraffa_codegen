import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/repository_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';

String emit(Method method) => CodeBuilderFactory.emit(
  Class(
    (b) => b
      ..name = 'Contract'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.add(method),
  ),
);

void main() {
  group('RepositoryPatterns — context-last CRUD & reactive query methods', () {
    test('the point read returns Future<Result<Entity, AppFailure>>', () {
      final out = emit(RepositoryPatterns.pointRead('User'));
      expect(out, contains('Future<Result<User, AppFailure>> getById('));
      expect(out, contains('String id'));
      expect(out, contains('ZfaContext ctx'));
    });

    test('query takes a ZfaQuery<Entity> and returns a Future Result list', () {
      final out = emit(RepositoryPatterns.query('User'));
      expect(out, contains('Future<Result<List<User>, AppFailure>> query('));
      expect(out, contains('ZfaQuery<User> query'));
      expect(out, contains('ZfaContext ctx'));
    });

    test('watch returns a Stream of Result lists', () {
      final out = emit(RepositoryPatterns.watch('User'));
      expect(out, contains('Stream<Result<List<User>, AppFailure>> watch('));
      expect(out, contains('ZfaQuery<User> query'));
    });

    test('save takes the entity and returns a Future Result', () {
      final out = emit(RepositoryPatterns.save('User'));
      expect(out, contains('Future<Result<User, AppFailure>> save('));
      expect(out, contains('User entity'));
    });

    test('patch takes a key and a ZorphyPatch delta', () {
      final out = emit(RepositoryPatterns.patch('User'));
      expect(out, contains('Future<Result<User, AppFailure>> patch('));
      expect(out, contains('String id'));
      expect(out, contains('ZorphyPatch<User> delta'));
    });

    test('delete returns Future<Result<void, AppFailure>>', () {
      final out = emit(RepositoryPatterns.delete('User'));
      expect(out, contains('Future<Result<void, AppFailure>> delete('));
      expect(out, contains('String id'));
    });

    test(
      'a composite key is one typed argument on every addressing method',
      () {
        final key = EntityKey(
          type: 'ListingKey',
          components: ['sellerId', 'sku'],
        );

        final read = emit(RepositoryPatterns.pointRead('Listing', key: key));
        expect(read, contains('getByKey(ListingKey id'));
        expect(read, isNot(contains('getById')));

        final patch = emit(RepositoryPatterns.patch('Listing', key: key));
        expect(patch, contains('ListingKey id'));

        final delete = emit(RepositoryPatterns.delete('Listing', key: key));
        expect(delete, contains('ListingKey id'));
      },
    );

    test('dispose is a parameterless lifecycle release', () {
      // zuraffa_codegen#1338: the contract must be able to close what an
      // implementation owns (a watch controller, a backend handle). A
      // lifecycle release has no subject to address and no context to order,
      // so it takes no parameters and answers no Result.
      final out = emit(RepositoryPatterns.dispose());
      expect(out, contains('Future<void> dispose();'));
      expect(out, isNot(contains('ZfaContext')));
    });

    test('crudMethods returns all seven methods in order', () {
      final methods = RepositoryPatterns.crudMethods('User');
      expect(methods.map((m) => m.name), [
        'getById',
        'query',
        'watch',
        'save',
        'patch',
        'compareAndSet',
        'delete',
      ]);
    });

    test('every method is context-last', () {
      for (final method in RepositoryPatterns.crudMethods('User')) {
        final last = method.requiredParameters.last;
        expect(last.name, 'ctx', reason: '${method.name} must end with ctx');
      }
    });

    test('leadingParametersFor names each method pre-context parameters', () {
      expect(RepositoryPatterns.leadingParametersFor('getById'), ['id']);
      expect(RepositoryPatterns.leadingParametersFor('query'), ['query']);
      expect(RepositoryPatterns.leadingParametersFor('save'), ['entity']);
      expect(RepositoryPatterns.leadingParametersFor('patch'), ['id', 'delta']);
      expect(RepositoryPatterns.leadingParametersFor('compareAndSet'), [
        'id',
        'predicate',
        'next',
      ]);
      // The composite point read is only declared under the composite key.
      expect(RepositoryPatterns.leadingParametersFor('getByKey'), ['id']);
      expect(RepositoryPatterns.leadingParametersFor('count'), isNull);
    });
  });
}
