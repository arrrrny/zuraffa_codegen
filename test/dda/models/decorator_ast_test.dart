import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

void main() {
  group('DecoratorAST', () {
    test('exposes the annotated declaration name and kind', () {
      const node = DecoratorAST(
        name: 'UserRepository',
        decorators: [DecoratorAnnotation(name: 'Repository')],
      );

      expect(node.name, 'UserRepository');
      expect(node.kind, DecoratorKind.classDeclaration);
      expect(node.fields, isEmpty);
    });

    test('annotationNames yields every decorator name in order', () {
      const node = DecoratorAST(
        name: 'CachedUserService',
        decorators: [
          DecoratorAnnotation(name: 'Service'),
          DecoratorAnnotation(name: 'Cacheable', arguments: {'ttl': 60}),
        ],
      );

      expect(node.annotationNames, ['Service', 'Cacheable']);
    });

    test('hasAnnotation reports whether a decorator is present', () {
      const node = DecoratorAST(
        name: 'Thing',
        decorators: [DecoratorAnnotation(name: 'Retry')],
      );

      expect(node.hasAnnotation('Retry'), isTrue);
      expect(node.hasAnnotation('Auth'), isFalse);
    });

    test('annotation returns the matching decorator with its arguments', () {
      const node = DecoratorAST(
        name: 'OrdersController',
        decorators: [
          DecoratorAnnotation(name: 'ZfaRoute', arguments: {'path': '/orders'}),
        ],
      );

      final route = node.annotation('ZfaRoute');

      expect(route, isNotNull);
      expect(route!.arguments['path'], '/orders');
      expect(node.annotation('Missing'), isNull);
    });

    test('DecoratorField carries a name and a source type', () {
      const field = DecoratorField(name: 'id', type: 'String');

      expect(field.name, 'id');
      expect(field.type, 'String');
    });

    test('DecoratorInvocation hashes arguments order-insensitively', () {
      // Equality compares argument maps entry-by-entry, so a hash that folds
      // them in entry order would put equal values in different buckets.
      const a = DecoratorInvocation(
        name: 'ZfaTaskRetryPolicy',
        arguments: {'maxAttempts': 3, 'jitter': 0.25},
      );
      const b = DecoratorInvocation(
        name: 'ZfaTaskRetryPolicy',
        arguments: {'jitter': 0.25, 'maxAttempts': 3},
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
