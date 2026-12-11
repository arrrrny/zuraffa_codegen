import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/error_mapping_config.dart';

Map<String, dynamic> configJson() => {
  'graphql': {
    'errorMapping': {
      'global': {
        'InsufficientStockError': 'business',
        'NoActiveOrderError': 'session',
        'RateLimitError': 'network',
        '*Error': 'unknown',
      },
      'perOperation': {
        'addItemToOrder': {'NegativeQuantityError': 'validation'},
      },
    },
  },
};

String render(Expression expression) =>
    expression.accept(DartEmitter()).toString();

void main() {
  test('fromJson reads global and per-operation mappings', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(config.globalMappings['InsufficientStockError'], 'business');
    expect(
      config.perOperationMappings['addItemToOrder']!['NegativeQuantityError'],
      'validation',
    );
  });

  test('fromJson rejects a non-object graphql section', () {
    expect(
      () => ErrorMappingConfig.fromJson({'graphql': 'nope'}),
      throwsFormatException,
    );
  });

  test('fromJson tolerates a missing errorMapping section', () {
    final config = ErrorMappingConfig.fromJson({'graphql': {}});
    expect(config.globalMappings, isEmpty);
    expect(config.getCategory('WhateverError'), 'unknown');
    expect(config.getCategory('Product'), 'success');
  });

  test('per-operation overrides win over global mappings', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(
      config.getCategory(
        'NegativeQuantityError',
        operationName: 'addItemToOrder',
      ),
      'validation',
    );
    expect(config.getCategory('NegativeQuantityError'), 'unknown');
  });

  test('unmapped Error-suffixed variants fall back to the wildcard', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(config.getCategory('OutOfStockError'), 'unknown');
  });

  test('the wildcard key is what an unmapped error variant resolves to', () {
    // A wildcard whose category differs from the `unknown` fallback, so the
    // assertion observes the `*Error` lookup itself rather than the fallback.
    final config = ErrorMappingConfig.fromJson({
      'graphql': {
        'errorMapping': {
          'global': {'*Error': 'validation'},
        },
      },
    });
    expect(config.getCategory('WhateverError'), 'validation');
    expect(config.getCategory('PaymentDeclinedError'), 'validation');
    expect(
      config.getCategory('Product'),
      'success',
      reason: 'the wildcard only applies to Error-suffixed names',
    );
  });

  test('the wildcard mapping supplies the category, not the fallback', () {
    final config = ErrorMappingConfig.fromJson({
      'graphql': {
        'errorMapping': {
          'global': {'*Error': 'business'},
        },
      },
    });
    expect(config.getCategory('OutOfStockError'), 'business');
    expect(config.isError('OutOfStockError'), isTrue);
  });

  test('unmapped non-error variants are success variants', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(config.getCategory('Product'), 'success');
    expect(config.isError('Product'), isFalse);
  });

  test('isError is true for every non-success category', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(config.isError('InsufficientStockError'), isTrue);
    expect(config.isError('NoActiveOrderError'), isTrue);
    expect(config.isError('RateLimitError'), isTrue);
    expect(config.isError('OutOfStockError'), isTrue);
  });

  test('business/validation map to AppFailure.boundaryViolation', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    final text = render(
      config.toFailureCode(
        'InsufficientStockError',
        message: 'not enough stock',
      ),
    );
    expect(text, contains('AppFailure.boundaryViolation'));
    expect(text, contains("message: 'not enough stock'"));
    expect(text, contains("code: 'InsufficientStockError'"));
  });

  test('per-operation validation maps to the same boundary variant', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    final text = render(
      config.toFailureCode(
        'NegativeQuantityError',
        operationName: 'addItemToOrder',
      ),
    );
    expect(text, contains('AppFailure.boundaryViolation'));
    expect(
      text,
      contains("message: 'NegativeQuantityError'"),
      reason: 'the error name doubles as the message when none is given',
    );
  });

  test('session maps to AppFailure.policyDenied', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(
      render(config.toFailureCode('NoActiveOrderError')),
      contains('AppFailure.policyDenied'),
    );
  });

  test('network maps to AppFailure.network', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(
      render(config.toFailureCode('RateLimitError')),
      contains('AppFailure.network'),
    );
  });

  test('unknown and success fall back to AppFailure.unexpected', () {
    final config = ErrorMappingConfig.fromJson(configJson());
    expect(
      render(config.toFailureCode('OutOfStockError')),
      contains('AppFailure.unexpected'),
    );
    expect(
      render(config.toFailureCode('Product')),
      contains('AppFailure.unexpected'),
    );
  });
}
