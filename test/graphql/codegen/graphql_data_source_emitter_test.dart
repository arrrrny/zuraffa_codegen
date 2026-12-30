import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_data_source_emitter.dart';

String emit({
  String operationName = 'GetProduct',
  bool hasVariables = true,
  bool subscription = false,
}) => const GraphqlDataSourceEmitter()
    .emit(
      operationName: operationName,
      operationImport: 'get_product_operation.dart',
      operationConstant: 'getProductOperation',
      hasVariables: hasVariables,
      subscription: subscription,
    )
    .accept(DartEmitter())
    .toString();

void main() {
  test('emits the repository seam with a Result-returning, context-trailing '
      'method', () {
    final code = emit();

    expect(code, contains('abstract class GetProductRepository'));
    expect(
      code,
      contains(
        'Future<Result<GetProductData, AppFailure>> call('
        'GetProductVariables variables, ZfaContext context',
      ),
    );
  });

  test('emits the GraphqlPort-backed datasource', () {
    final code = emit();

    expect(
      code,
      contains(
        'class GraphqlGetProductDataSource implements '
        'GetProductRepository',
      ),
    );
    expect(code, contains('const GraphqlGetProductDataSource(this._port);'));
    expect(code, contains('final GraphqlPort _port;'));
    expect(
      code,
      contains(
        'final result = await _port.execute(getProductOperation, '
        'variables: variables, context: context);',
      ),
    );
    expect(code, contains('return result.flatMap((envelope) {'));
    expect(code, contains('return Ok(data);'));
    expect(code, contains('GraphQL response carried no data'));
  });

  test('a partial response with envelope.errors maps them via GraphqlFailureMapper',
      () {
    final code = emit();

    // #2193: server-side errors beside (or instead of) data must surface as a
    // mapped AppFailure, not be silently dropped; the happy path still returns
    // Ok(data) when there are no errors.
    expect(code, contains('envelope.errors.isNotEmpty'));
    expect(
      code,
      contains(
        'GraphqlFailureMapper.fromGraphqlErrors(envelope.errors, '
        'statusCode: envelope.statusCode)',
      ),
    );
    expect(code, contains('return Ok(data);'));
  });

  test('emits a canned-result fake and the repository factory', () {
    final code = emit();

    expect(code, contains('class FakeGetProductDataSource'));
    expect(
      code,
      contains(
        'FakeGetProductDataSource({Result<GetProductData, AppFailure>? '
        'result})',
      ),
    );
    expect(
      code,
      contains('set result(Result<GetProductData, AppFailure>? value)'),
    );
    expect(
      code,
      contains('GetProductRepository getProductRepository(GraphqlPort port'),
    );
  });

  test('a variable-less operation takes only the context', () {
    final code = emit(operationName: 'ActiveOrder', hasVariables: false);

    expect(
      code,
      contains(
        'Future<Result<ActiveOrderData, AppFailure>> call('
        'ZfaContext context);',
      ),
    );
    expect(
      code,
      contains('_port.execute(getProductOperation, context: context)'),
    );
    expect(code, isNot(contains('variables:')));
    expect(code, isNot(contains('ActiveOrderVariables')));
  });

  test('a subscription returns a stream through the port subscribe API', () {
    final code = emit(
      operationName: 'OnOrderUpdated',
      hasVariables: false,
      subscription: true,
    );

    expect(
      code,
      contains(
        'Stream<Result<OnOrderUpdatedData, AppFailure>> call('
        'ZfaContext context)',
      ),
    );
    expect(code, contains('_port.subscribe('));
    expect(code, contains('Stream.value(canned)'));
    expect(code, isNot(contains('Future<')));
  });

  test('imports the kernel, the graphql runtime and the operation library', () {
    final code = emit();

    expect(code, contains("import 'package:zuraffa_core/zuraffa_core.dart';"));
    expect(
      code,
      contains("import 'package:zuraffa_graphql/zuraffa_graphql.dart';"),
    );
    expect(code, contains("import 'get_product_operation.dart';"));
  });

  test('output is deterministic', () {
    expect(emit(), emit());
  });
}
