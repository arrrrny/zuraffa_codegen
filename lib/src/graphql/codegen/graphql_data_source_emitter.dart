import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';
import '../mapping/dart_type_namer.dart';
import '../mapping/type_mapper.dart';

/// Emits the [GraphqlPort]-backed datasource, its repository seam and a
/// canned-result fake for one generated operation.
///
/// The shape follows the v8 rules the proof auditor enforces on consumer
/// code: the repository method returns `Result<…, AppFailure>` and takes the
/// trailing `ZfaContext` (`ZFA006`), the datasource depends on the port (a
/// capability) rather than a transport (`ZFA005`), and the fake lets use-case
/// tests answer without a network. Output is 100% `package:code_builder`.
class GraphqlDataSourceEmitter {
  const GraphqlDataSourceEmitter();

  /// Emits the datasource library for the operation called [operationName].
  ///
  /// [operationImport] is the operation library's import URI and
  /// [operationConstant] the `GraphqlOperation` constant it declares (or the
  /// document constant for a raw map operation). [subscription] switches the
  /// method to the port's stream API.
  Library emit({
    required String operationName,
    required String operationImport,
    required String operationConstant,
    bool hasVariables = true,
    bool subscription = false,
  }) {
    final base = TypeMapper.className(operationName);
    final field = DartTypeNamer.fieldName(operationName);
    final repository = '${base}Repository';
    final dataSource = 'Graphql${base}DataSource';
    final fake = 'Fake${base}DataSource';
    final variables = hasVariables ? '${base}Variables' : null;
    final resultType = 'Result<${base}Data, AppFailure>';
    final returnType = subscription
        ? 'Stream<$resultType>'
        : 'Future<$resultType>';
    final parameters = <Parameter>[
      if (variables != null)
        Parameter(
          (p) => p
            ..name = 'variables'
            ..type = refer(variables),
        ),
      Parameter(
        (p) => p
          ..name = 'context'
          ..type = refer('ZfaContext'),
      ),
    ];
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(SpecUrls.zuraffaGraphql))
        ..directives.add(Directive.import(operationImport))
        ..body.addAll([
          Class(
            (c) => c
              ..name = repository
              ..abstract = true
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'call'
                    ..returns = refer(returnType)
                    ..requiredParameters.addAll(parameters),
                ),
              ),
          ),
          Class(
            (c) => c
              ..name = dataSource
              ..implements.add(refer(repository))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..constant = true
                    ..requiredParameters.add(
                      Parameter(
                        (p) => p
                          ..name = '_port'
                          ..toThis = true,
                      ),
                    ),
                ),
              )
              ..fields.add(
                Field(
                  (f) => f
                    ..name = '_port'
                    ..modifier = FieldModifier.final$
                    ..type = refer('GraphqlPort'),
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'call'
                    ..annotations.add(refer('override'))
                    ..returns = refer(returnType)
                    ..requiredParameters.addAll(parameters)
                    ..modifier = subscription ? null : MethodModifier.async
                    ..body = _dataSourceBody(
                      subscription: subscription,
                      operationConstant: operationConstant,
                      hasVariables: variables != null,
                    ),
                ),
              ),
          ),
          Class(
            (c) => c
              ..name = fake
              ..implements.add(refer(repository))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..optionalParameters.add(
                      Parameter(
                        (p) => p
                          ..name = 'result'
                          ..named = true
                          ..type = refer('$resultType?'),
                      ),
                    )
                    ..initializers.add(
                      refer('_result').assign(refer('result')).code,
                    ),
                ),
              )
              ..fields.add(
                Field(
                  (f) => f
                    ..name = '_result'
                    ..type = refer('$resultType?'),
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'result'
                    ..type = MethodType.setter
                    ..requiredParameters.add(
                      Parameter(
                        (p) => p
                          ..name = 'value'
                          ..type = refer('$resultType?'),
                      ),
                    )
                    ..body = refer('_result').assign(refer('value')).statement,
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'call'
                    ..annotations.add(refer('override'))
                    ..returns = refer(returnType)
                    ..requiredParameters.addAll(parameters)
                    ..modifier = subscription ? null : MethodModifier.async
                    ..body = _fakeBody(subscription: subscription),
                ),
              ),
          ),
          Method(
            (m) => m
              ..name = '${field}Repository'
              ..returns = refer(repository)
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'port'
                    ..type = refer('GraphqlPort'),
                ),
              )
              ..lambda = true
              ..body = refer(dataSource).call([refer('port')]).code,
          ),
        ]),
    );
  }

  Code _dataSourceBody({
    required bool subscription,
    required String operationConstant,
    required bool hasVariables,
  }) {
    final variables = hasVariables ? ', variables: variables' : '';
    const decode =
        'final data = envelope.data;\n'
        'if (envelope.errors.isNotEmpty) {\n'
        '  return Err(GraphqlFailureMapper.fromGraphqlErrors('
        'envelope.errors, statusCode: envelope.statusCode));\n'
        '}\n'
        'if (data == null) {\n'
        "  return Err(AppFailure.unexpected(message: 'GraphQL response carried "
        "no data'));\n"
        '}\n'
        'return Ok(data);';
    if (subscription) {
      return Code(
        'return _port.subscribe($operationConstant$variables, '
        'context: context).map((result) => result.flatMap((envelope) {\n'
        '$decode\n'
        '}));',
      );
    }
    return Code(
      'final result = await _port.execute($operationConstant$variables, '
      'context: context);\n'
      'return result.flatMap((envelope) {\n'
      '$decode\n'
      '});',
    );
  }

  Code _fakeBody({required bool subscription}) {
    if (subscription) {
      return Code(
        'final canned = _result;\n'
        'if (canned == null) {\n'
        "  return Stream.value(Err(AppFailure.unexpected(message: 'no "
        "canned result')));\n"
        '}\n'
        'return Stream.value(canned);',
      );
    }
    return Code(
      'final canned = _result;\n'
      'if (canned == null) {\n'
      "  return Err(AppFailure.unexpected(message: 'no canned result'));\n"
      '}\n'
      'return canned;',
    );
  }
}
