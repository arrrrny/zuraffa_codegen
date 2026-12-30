import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/error_mapping_config.dart';

import '../../support/zuraffa_core_gate.dart';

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

Future<void> analyzeEmitted(String source) async {
  final coreRoot = zuraffaCorePackageRoot();
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json: '
      'the compiles-clean gate needs the resolved zuraffa_core dependency',
    );
    return;
  }
  final temp = await Directory.systemTemp.createTemp('zcg_emap_boundary_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });
  File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
    'name: zcg_emap_boundary_fixture\n'
    'publish_to: none\n'
    'environment:\n  sdk: ^3.14.0\n'
    'dependencies:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n',
  );
  Directory(p.join(temp.path, 'lib')).createSync(recursive: true);
  File(p.join(temp.path, 'lib', 'fixture.dart')).writeAsStringSync(source);
  final get = await Process.run(Platform.resolvedExecutable, <String>[
    'pub',
    'get',
  ], workingDirectory: temp.path);
  expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
  final analyze = await Process.run(Platform.resolvedExecutable, <String>[
    'analyze',
    '--fatal-infos',
  ], workingDirectory: temp.path);
  expect(
    analyze.exitCode,
    0,
    reason: 'emitted output does not analyze clean:\n${analyze.stdout}',
  );
}

void main() {
  test('fromZfaConfig reads global and per-operation mappings', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    expect(config.globalMappings['InsufficientStockError'], 'business');
    expect(
      config.perOperationMappings['addItemToOrder']!['NegativeQuantityError'],
      'validation',
    );
  });

  test('fromZfaConfig rejects a non-object graphql section', () {
    expect(
      () => ErrorMappingConfig.fromZfaConfig({'graphql': 'nope'}),
      throwsFormatException,
    );
  });

  test('fromZfaConfig throws FormatException for a non-object errorMapping '
      'section', () {
    expect(
      () => ErrorMappingConfig.fromZfaConfig({
        'graphql': {'errorMapping': 'nope'},
      }),
      throwsFormatException,
    );
    expect(
      () => ErrorMappingConfig.fromZfaConfig({
        'graphql': {'errorMapping': 42},
      }),
      throwsFormatException,
    );
  });

  test('fromZfaConfig tolerates a missing errorMapping section', () {
    final config = ErrorMappingConfig.fromZfaConfig({'graphql': {}});
    expect(config.globalMappings, isEmpty);
    expect(config.getCategory('WhateverError'), 'unknown');
    expect(config.getCategory('Product'), 'success');
  });

  test('fromZfaConfig throws FormatException, not a raw TypeError, for a '
      'non-string category', () {
    expect(
      () => ErrorMappingConfig.fromZfaConfig({
        'graphql': {
          'errorMapping': {
            'global': {'InsufficientStockError': 42},
          },
        },
      }),
      throwsFormatException,
    );
    expect(
      () => ErrorMappingConfig.fromZfaConfig({
        'graphql': {
          'errorMapping': {
            'perOperation': {
              'addItemToOrder': {'NegativeQuantityError': 42},
            },
          },
        },
      }),
      throwsFormatException,
    );
  });

  test('per-operation overrides win over global mappings', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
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
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    expect(config.getCategory('OutOfStockError'), 'unknown');
  });

  test('the wildcard key is what an unmapped error variant resolves to', () {
    // A wildcard whose category differs from the `unknown` fallback, so the
    // assertion observes the `*Error` lookup itself rather than the fallback.
    final config = ErrorMappingConfig.fromZfaConfig({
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
    final config = ErrorMappingConfig.fromZfaConfig({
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
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    expect(config.getCategory('Product'), 'success');
    expect(config.isError('Product'), isFalse);
  });

  test('isError is true for every non-success category', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    expect(config.isError('InsufficientStockError'), isTrue);
    expect(config.isError('NoActiveOrderError'), isTrue);
    expect(config.isError('RateLimitError'), isTrue);
    expect(config.isError('OutOfStockError'), isTrue);
  });

  test('business/validation map to AppFailure.boundaryViolation', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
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

  test('boundaryViolation carries an empty violations list', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    final text = render(
      config.toFailureCode(
        'InsufficientStockError',
        message: 'not enough stock',
      ),
    );
    expect(
      text,
      contains('violations: const <FieldViolation>[]'),
      reason:
          'AppFailure.boundaryViolation requires the violations list; '
          'omitting it made the emitted call uncompilable',
    );
  });

  test('per-operation validation maps to the same boundary variant', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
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
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    expect(
      render(config.toFailureCode('NoActiveOrderError')),
      contains('AppFailure.policyDenied'),
    );
  });

  test('network maps to AppFailure.network', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    expect(
      render(config.toFailureCode('RateLimitError')),
      contains('AppFailure.network'),
    );
  });

  test('unknown and success fall back to AppFailure.unexpected', () {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    expect(
      render(config.toFailureCode('OutOfStockError')),
      contains('AppFailure.unexpected'),
    );
    expect(
      render(config.toFailureCode('Product')),
      contains('AppFailure.unexpected'),
    );
  });

  test('the emitted boundaryViolation call compiles clean against the resolved '
      'kernel', () async {
    final config = ErrorMappingConfig.fromZfaConfig(configJson());
    final rendered = render(
      config.toFailureCode(
        'InsufficientStockError',
        message: 'not enough stock',
      ),
    );
    await analyzeEmitted(
      "import 'package:zuraffa_core/runtime.dart';\n"
      '\n'
      'void main() {\n'
      '  final failure = $rendered;\n'
      '  print(failure.code);\n'
      '}\n',
    );
  });
}
