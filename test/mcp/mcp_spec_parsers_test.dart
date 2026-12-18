/// Pairs with `lib/src/mcp/mcp_spec_parsers.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_spec_parsers.dart';

void main() {
  group('McpSpecParsers.useCaseSpec', () {
    test('reads a standard use case', () {
      final spec = McpSpecParsers.useCaseSpec({
        'name': 'OrderCheckout',
        'inputType': 'OrderInput',
        'outputType': 'OrderReceipt',
        'imports': ['package:app/order.dart'],
        'executeExpression': 'repository.checkout(input, context)',
      });
      expect(spec.resolvedClassName, 'OrderCheckoutUseCase');
      expect(spec.isDurable, isFalse);
      expect(spec.imports, ['package:app/order.dart']);
    });

    test('reads a durable use case with phases and dependencies', () {
      final spec = McpSpecParsers.useCaseSpec({
        'name': 'OrderCheckout',
        'inputType': 'OrderInput',
        'outputType': 'OrderReceipt',
        'isDurable': true,
        'taskVersion': 3,
        'identityFields': ['orderId'],
        'dependencies': [
          {'type': 'OrderRepository', 'name': 'repository'},
        ],
        'phases': [
          {
            'name': 'reserve',
            'inputType': 'OrderInput',
            'outputType': 'Reservation',
            'executeExpression': 'repository.reserve(phaseInput, runtime)',
          },
        ],
      });
      expect(spec.isDurable, isTrue);
      expect(spec.taskVersion, 3);
      expect(spec.identityFields, ['orderId']);
      expect(spec.dependencies.single.type, 'OrderRepository');
      expect(spec.phases.single.name, 'reserve');
    });

    test('rejects a missing required argument', () {
      expect(
        () => McpSpecParsers.useCaseSpec({'name': 'OrderCheckout'}),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects a non-integer taskVersion naming the argument', () {
      expect(
        () => McpSpecParsers.useCaseSpec({
          'name': 'OrderCheckout',
          'inputType': 'OrderInput',
          'outputType': 'OrderReceipt',
          'taskVersion': '3',
        }),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'taskVersion')
              .having(
                (error) => error.message,
                'message',
                '"taskVersion" must be an integer',
              ),
        ),
      );
    });

    test('rejects a mistyped phases argument', () {
      expect(
        () => McpSpecParsers.useCaseSpec({
          'name': 'OrderCheckout',
          'inputType': 'OrderInput',
          'outputType': 'OrderReceipt',
          'phases': 'nope',
        }),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'phases')
              .having(
                (error) => error.message,
                'message',
                '"phases" must be an array of phase objects',
              ),
        ),
      );
    });

    test('rejects a mistyped dependencies argument, naming it', () {
      expect(
        () => McpSpecParsers.useCaseSpec({
          'name': 'OrderCheckout',
          'inputType': 'OrderInput',
          'outputType': 'OrderReceipt',
          'dependencies': 'nope',
        }),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'dependencies')
              .having(
                (error) => error.message,
                'message',
                '"dependencies" must be an array of dependency objects',
              ),
        ),
      );
    });
  });

  group('McpSpecParsers.catalogInput', () {
    test('reads the symbol inputs', () {
      final input = McpSpecParsers.catalogInput({
        'input': {
          'entities': [
            {
              'name': 'Product',
              'principalKey': 'id',
              'fields': [
                {'name': 'price', 'valueType': 'double'},
              ],
            },
          ],
          'services': [
            {'capability': 'Checkout'},
          ],
          'providers': [
            {'driver': 'Sqlite', 'capability': 'Checkout'},
          ],
          'routes': [
            {'className': 'ProductView', 'path': '/products'},
          ],
        },
      });
      expect(input.entities.single.name, 'Product');
      expect(input.entities.single.fields.single.name, 'price');
      expect(input.services.single.capability, 'Checkout');
      expect(input.providers.single.driver, 'Sqlite');
      expect(input.routes.single.path, '/products');
    });

    test('a missing input is an empty catalog input', () {
      final input = McpSpecParsers.catalogInput(null);
      expect(input.entities, isEmpty);
      expect(input.services, isEmpty);
      expect(input.providers, isEmpty);
      expect(input.routes, isEmpty);
    });
  });

  group('McpSpecParsers.makeStep', () {
    test('reads a step', () {
      final step = McpSpecParsers.makeStep({
        'plugin': 'entity',
        'target': 'product',
        'spec': {'name': 'Product'},
      });
      expect(step.plugin, 'entity');
      expect(step.target, 'product');
      expect(step.spec, {'name': 'Product'});
    });

    test('a step without a plugin is an argument error', () {
      expect(
        () => McpSpecParsers.makeStep(const {}),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
