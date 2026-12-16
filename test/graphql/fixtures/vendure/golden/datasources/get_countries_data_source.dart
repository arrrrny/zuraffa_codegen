import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import '../operations/get_countries_operation.dart';

abstract class GetCountriesRepository {
  Future<Result<GetCountriesData, AppFailure>> call(ZfaContext context);
}

class GraphqlGetCountriesDataSource implements GetCountriesRepository {
  const GraphqlGetCountriesDataSource(this._port);

  final GraphqlPort _port;

  @override
  Future<Result<GetCountriesData, AppFailure>> call(ZfaContext context) async {
    final result = await _port.execute(getCountriesOperation, context: context);
    return result.flatMap((envelope) {
      final data = envelope.data;
      if (data == null) {
        return Err(
          AppFailure.unexpected(message: 'GraphQL response carried no data'),
        );
      }
      return Ok(data);
    });
  }
}

class FakeGetCountriesDataSource implements GetCountriesRepository {
  FakeGetCountriesDataSource({Result<GetCountriesData, AppFailure>? result})
    : _result = result;

  Result<GetCountriesData, AppFailure>? _result;

  set result(Result<GetCountriesData, AppFailure>? value) {
    _result = value;
  }

  @override
  Future<Result<GetCountriesData, AppFailure>> call(ZfaContext context) async {
    final canned = _result;
    if (canned == null) {
      return Err(AppFailure.unexpected(message: 'no canned result'));
    }
    return canned;
  }
}

GetCountriesRepository getCountriesRepository(GraphqlPort port) =>
    GraphqlGetCountriesDataSource(port);
